// Eşitleme: her işlem önce bilgisayara yazılır, internet varken sırayla
// gönderilir (H-3, H-4, W-1, W-7). Telefondaki karşılığı lib/data/esitle.dart
import type { Kayit } from '../cekirdek/kayitlar';
import { birlestir, Catisma, type Veri } from './birlestir';
import type { Depo } from './depo';
import { anahtar, type Imlec, type Is, type Kalem, type SunucuKaydi, type Yerel } from './yerel';

/** Sunucunun kalıcı reddi; işi yeniden denemek sonucu değiştirmez. */
export class Red extends Error {}
/** Oturum bitmiş; yeniden girilene kadar iş gönderilmez. */
export class OturumBitti extends Error {}
/** Günlük ücretsiz kota doldu; ertesi gün kendiliğinden gider. */
export class KotaDoldu extends Error {}

export interface Gelen { kayitlar: SunucuKaydi[]; silinen: string[]; imlec: Imlec }
export interface Sunucu {
  /** İşi tek seferde yazar ve sunucudaki yeni hâli döndürür. */
  gonder(is: Is): Promise<{ kayitlar: SunucuKaydi[]; silinen: string[] }>;
  dinle(imlec: Imlec, geldi: (g: Gelen) => void, baglanti: (var_: boolean) => void, ilk: () => void, hata: (h: Error) => void): () => void;
}

export interface Durum {
  /** Sunucuya bağlı mı? Açılışta henüz bilinmiyorsa null. */
  bagli: boolean | null;
  bekleyen: number;
  reddedilen: Is[];
  sonEsitleme: number | null;
  /** Kullanıcının bir şey yapmasını gerektiren sorun. */
  sorun: 'oturum' | 'kota' | null;
  /** Sunucudaki kayıtlar en az bir kez tam alındı mı? */
  hazir: boolean;
}

const BEKLEME = [2, 5, 15, 30, 60];
let sira = 0;
/** Zaman sırasını koruyan iş numarası. */
const isNo = () => `${String(Date.now()).padStart(15, '0')}-${String(sira++ % 1e6).padStart(6, '0')}-${crypto.randomUUID().slice(0, 8)}`;

export class EsitDepo implements Depo {
  private sunucuda = new Map<string, SunucuKaydi>();
  private kuyruk: Is[] = [];
  private imlec: Imlec = {};
  private gorunen = new Map<string, SunucuKaydi>();
  private kapat: (() => void) | null = null;
  private zamanlayici: ReturnType<typeof setTimeout> | undefined;
  private deneme = 0;
  private gonderiyor: Promise<void> | null = null;
  private dinleyenler = new Set<() => void>();
  durum: Durum = { bagli: null, bekleyen: 0, reddedilen: [], sonEsitleme: null, sorun: null, hazir: false };
  /** Başka cihazdan gelen veya reddedildiği için geri dönen değişiklikler. */
  degisti: (kayitlar: Kayit[], silinen: string[]) => void = () => {};

  constructor(private yerel: Yerel, private sunucu: Sunucu, private saat: () => number = Date.now) {}

  abone = (f: () => void) => { this.dinleyenler.add(f); return () => { this.dinleyenler.delete(f); }; };
  private durumYaz(d: Partial<Durum> = {}) {
    this.durum = {
      ...this.durum, ...d,
      bekleyen: this.kuyruk.filter((i) => !i.red).length,
      reddedilen: this.kuyruk.filter((i) => i.red),
    };
    this.dinleyenler.forEach((f) => f());
  }

  // ---- Depo ----

  async yukle(): Promise<Kayit[]> {
    const h = await this.yerel.yukle();
    this.sunucuda = new Map(h.sunucu.map((r) => [anahtar(r.tur, r.id), r]));
    this.kuyruk = h.kuyruk.sort((a, b) => (a.no < b.no ? -1 : 1));
    this.imlec = h.imlec;
    this.gorunen.clear();
    for (const a of new Set([...this.sunucuda.keys(), ...this.kuyruk.flatMap((i) => i.kalemler.map((k) => anahtar(k.tur, k.id)))])) this.hesapla(a);
    this.durumYaz({ hazir: this.durum.hazir || this.sunucuda.has('dukkan/dukkan') });
    return [...this.gorunen.values()].map(kayitYap);
  }

  /** Sunucudaki hâlin üstüne bekleyen işleri uygular. */
  private hesapla(a: string): SunucuKaydi | undefined {
    const s = this.sunucuda.get(a);
    let v: Veri | null = s?.veri ?? null;
    let kim = s;
    for (const i of this.kuyruk) {
      if (i.red) continue;
      for (const k of i.kalemler) {
        if (anahtar(k.tur, k.id) !== a) continue;
        kim ??= { tur: k.tur, id: k.id, veri: {} };
        try {
          v = k.yeni ? birlestir(k.eski, k.yeni, v) : null;
        } catch (h) {
          if (!(h instanceof Catisma)) throw h;
          // Gönderirken reddedilecek; ekranda sunucudaki hâli kalır.
        }
      }
    }
    if (!v || !kim) { this.gorunen.delete(a); return undefined; }
    const son = { tur: kim.tur, id: kim.id, veri: v };
    this.gorunen.set(a, son);
    return son;
  }

  private async ekle(gruplar: Kalem[][]) {
    const isler = gruplar.map((kalemler): Is => ({ no: isNo(), zaman: this.saat(), kalemler }));
    await this.yerel.isYaz(isler);
    this.kuyruk.push(...isler);
    const etkilenen = gruplar.flat().map((k) => anahtar(k.tur, k.id));
    const son = etkilenen.map((a) => this.hesapla(a)).filter((x) => x !== undefined);
    this.durumYaz();
    void this.gonder();
    return son.map(kayitYap);
  }

  async yaz(l: Kayit[]): Promise<Kayit[]> {
    const kalemler = l.map((k): Kalem => {
      const id = k.tur === 'dukkan' ? 'dukkan' : k.veri.id;
      return { tur: k.tur, id, eski: this.gorunen.get(anahtar(k.tur, id))?.veri ?? null, yeni: k.veri as unknown as Veri };
    });
    // Sayaç kuralı bir işte her türden tek yeni kayda izin verir (G-7). Toplu
    // alışta kayıtlar birbirinden bağımsızdır, ayrı ayrı gider.
    const yeniler = kalemler.filter((k) => !k.eski && k.tur === 'cihaz');
    return this.ekle(yeniler.length > 1 ? kalemler.map((k) => [k]) : [kalemler]);
  }

  async cihazSil(idler: string[]) {
    await this.ekle(idler.map((id): Kalem[] => [{ tur: 'cihaz', id, eski: this.gorunen.get(`cihaz/${id}`)?.veri ?? null, yeni: null }]));
  }

  bosalt(): Promise<void> { throw new Error('Gerçek dükkân toplu boşaltılmaz.'); }

  // ---- eşitleme ----

  basla() {
    if (this.kapat) return;
    this.kapat = this.sunucu.dinle(
      this.imlec,
      (g) => void this.al(g),
      (bagli) => {
        this.durumYaz({ bagli, ...(bagli && { sonEsitleme: this.saat() }) });
        if (bagli) { this.deneme = 0; void this.gonder(); }
      },
      () => this.durumYaz({ hazir: true }),
      (h) => this.durumYaz({ sorun: h instanceof KotaDoldu ? 'kota' : h instanceof OturumBitti ? 'oturum' : this.durum.sorun, bagli: false }),
    );
    void this.gonder();
  }
  durdur() {
    this.kapat?.();
    this.kapat = null;
    clearTimeout(this.zamanlayici);
  }

  private alma: Promise<void> = Promise.resolve();
  private al(g: Gelen) {
    // Gelenler geliş sırasıyla işlenir.
    this.alma = this.alma.then(async () => {
      await this.yerel.geldi(g.kayitlar, g.silinen, g.imlec);
      Object.assign(this.imlec, g.imlec);
      this.sunucuYaz(g.kayitlar, g.silinen);
      this.durumYaz({ sonEsitleme: this.saat() });
    });
    return this.alma;
  }

  private sunucuYaz(l: SunucuKaydi[], silinen: string[], ek: string[] = []) {
    for (const r of l) this.sunucuda.set(anahtar(r.tur, r.id), r);
    for (const a of silinen) this.sunucuda.delete(a);
    const kayitlar: Kayit[] = [];
    const giden: string[] = [];
    for (const a of new Set([...l.map((r) => anahtar(r.tur, r.id)), ...silinen, ...ek])) {
      const s = this.hesapla(a);
      if (s) kayitlar.push(kayitYap(s));
      else giden.push(a);
    }
    if (kayitlar.length + giden.length) this.degisti(kayitlar, giden);
  }

  /** Bekleyen işleri sırayla gönderir. Aynı anda tek gönderici çalışır. */
  gonder(): Promise<void> {
    if (!this.kapat || this.durum.sorun === 'oturum') return Promise.resolve();
    clearTimeout(this.zamanlayici);
    return (this.gonderiyor ??= this.gonderHepsi().finally(() => { this.gonderiyor = null; }));
  }

  private async gonderHepsi() {
    for (;;) {
      const is = this.kuyruk.find((i) => !i.red);
      if (!is || !this.kapat) return;
      try {
        const s = await this.sunucu.gonder(is);
        await this.yerel.gitti(is.no, s.kayitlar, s.silinen);
        this.kuyruk = this.kuyruk.filter((i) => i !== is);
        this.sunucuYaz(s.kayitlar, s.silinen);
        this.deneme = 0;
        this.durumYaz({ sonEsitleme: this.saat(), sorun: null });
      } catch (h) {
        if (h instanceof Catisma || h instanceof Red) {
          is.red = h.message;
          await this.yerel.isYaz([is]);
          // Ekrandaki hâl sunucudakine döner; yapılan iş listede nedeniyle durur.
          this.sunucuYaz([], [], is.kalemler.map((k) => anahtar(k.tur, k.id)));
          this.durumYaz();
          continue;
        }
        if (h instanceof OturumBitti) return this.durumYaz({ sorun: 'oturum' });
        if (h instanceof KotaDoldu) this.durumYaz({ sorun: 'kota' });
        const sn = h instanceof KotaDoldu ? 1800 : BEKLEME[Math.min(this.deneme++, BEKLEME.length - 1)]!;
        this.zamanlayici = setTimeout(() => void this.gonder(), sn * 1000);
        return;
      }
    }
  }

  /** Telefoncu reddedilen kaydı gördü ve elle düzeltti; listeden kalkar. */
  async redSil(no: string) {
    await this.yerel.isSil(no);
    this.kuyruk = this.kuyruk.filter((i) => i.no !== no);
    this.durumYaz();
  }
}

const kayitYap = (r: SunucuKaydi) => ({ tur: r.tur, veri: r.veri }) as unknown as Kayit;
