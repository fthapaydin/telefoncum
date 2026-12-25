// Dükkânın kayıtları ve bütün işlemler. Karşılığı: lib/data/defter.dart
import { gunFarki, para, paraCoz } from '../cekirdek/bicim';
import {
  Sinir, adHatasi, istegeBagliTutar, kimlikHatasi, pilHatasi, tarihHatasi, telefonDuzelt, telefonHatasi,
  temizle, temizleCokSatir, tutarHatasi, uzunlukHatasi, type Hata,
} from '../cekirdek/denetim';
import { ayOzeti, borcHesapla, kalanBorc, maliyet, siradakiVade } from '../cekirdek/hesap';
import {
  baslik, kimlikOf, stokta, type Cihaz, type Dukkan, type Hareket, type Kayit, type Kisi, type Odeme, type Satis, type Sorgu,
} from '../cekirdek/kayitlar';
import type { Depo } from './depo';

/** Yapılamayan işlem. Mesaj kullanıcıya olduğu gibi gösterilir. */
export class IslemHatasi extends Error {
  constructor(mesaj: string, readonly cihazId?: string) { super(mesaj); }
}

/** Formdaki hâliyle alış; bütün alanlar kutudaki yazıdır. */
export interface AlisGirdi {
  seriIle: boolean; kimlik: string; model: string; hafiza: string; renk: string; pil: string;
  alis: string; etiket: string; saticiAd: string; saticiTel: string; aciklama: string; sorgu?: Sorgu;
  /** Yalnızca toplu alışta; boşsa bugün. */
  tarih?: number;
}
export const bosAlis = (): AlisGirdi => ({
  seriIle: false, kimlik: '', model: '', hafiza: '', renk: '', pil: '', alis: '', etiket: '', saticiAd: '', saticiTel: '', aciklama: '',
});

export type AlisHatalari = Partial<Record<keyof AlisGirdi, string>>;
export function alisHatalari(g: AlisGirdi, simdi: number): AlisHatalari {
  const h: Record<string, Hata> = {
    kimlik: kimlikHatasi(g.kimlik, g.seriIle),
    model: adHatasi(g.model, 'Model'),
    hafiza: uzunlukHatasi(g.hafiza, 'Hafıza', Sinir.hafizaEnCok),
    renk: uzunlukHatasi(g.renk, 'Renk', Sinir.renkEnCok),
    pil: pilHatasi(g.pil),
    alis: tutarHatasi(paraCoz(g.alis), 'Alış fiyatı'),
    etiket: istegeBagliTutar(g.etiket, 'Etiket fiyatı'),
    saticiAd: g.saticiAd.trim() ? adHatasi(g.saticiAd) : null,
    saticiTel: telefonHatasi(g.saticiTel),
    aciklama: uzunlukHatasi(g.aciklama, 'Not', Sinir.notEnCok),
    tarih: g.tarih === undefined ? null : tarihHatasi(g.tarih, simdi),
  };
  return Object.fromEntries(Object.entries(h).filter(([, v]) => v !== null)) as AlisHatalari;
}

export interface TakasGirdi { kimlik: string; seriIle?: boolean; model: string; hafiza?: string; renk?: string; tutar: number }
export interface SatisGirdi {
  fiyat: number; pesin: number; odeme: Odeme; takas?: TakasGirdi;
  kisiId?: string; kisiAd?: string; kisiTel?: string; vade?: number;
}
export interface IadeSonucu { geriVerilecek: number; kapananBorc: number; takasCihaz?: Cihaz }
export interface Alacak { kisi: Kisi; kalan: number; vade: number | null }
export type CihazDegisikligi = Partial<Pick<Cihaz, 'model' | 'hafiza' | 'renk' | 'pil' | 'aciklama' | 'alis' | 'saticiAd' | 'saticiTel' | 'etiket' | 'sorgu'>>;

const harfler = 'abcdefghijkmnpqrstuvwxyzABCDEFGHJKLMNPQRSTUVWXYZ23456789';
/** 20 harf ve rakam; Firestore kuralı bu biçimi ister. */
export function yeniId(): string {
  let s = '';
  while (s.length < 20) {
    // 56'nın katından büyük bayt atılır, yoksa bazı harfler daha sık çıkar.
    for (const b of crypto.getRandomValues(new Uint8Array(32))) {
      if (b < 224 && s.length < 20) s += harfler[b % harfler.length];
    }
  }
  return s;
}

const denetle = (h: Hata | undefined) => { if (h) throw new IslemHatasi(h); };
const dolu = <T extends object>(o: T): T =>
  Object.fromEntries(Object.entries(o).filter(([, v]) => v !== undefined && v !== null)) as T;
const bosYok = (s: string | undefined) => temizle(s ?? '') || undefined;

export class Defter {
  dukkan: Dukkan | null = null;
  private c = new Map<string, Cihaz>();
  private k = new Map<string, Kisi>();
  private h = new Map<string, Hareket>();
  private dinleyenler = new Set<() => void>();
  private sira: Promise<unknown> = Promise.resolve();
  /** Her değişiklikte artar; ekranlar buna bakıp yenilenir. */
  surum = 0;

  constructor(private depo: Depo, public saat: () => number = Date.now) {}

  abone = (f: () => void) => { this.dinleyenler.add(f); return () => { this.dinleyenler.delete(f); }; };
  private bildir() { this.surum++; this.dinleyenler.forEach((f) => f()); }

  // ---- okuma ----

  get cihazlar() { return [...this.c.values()]; }
  get kisiler() { return [...this.k.values()]; }
  cihaz(id?: string) { return id ? this.c.get(id) : undefined; }
  kisi(id?: string) { return id ? this.k.get(id) : undefined; }
  get stok() { return this.cihazlar.filter(stokta).sort((a, b) => b.alisTarih - a.alisTarih); }
  get cop() { return this.cihazlar.filter((c) => c.silindi !== undefined).sort((a, b) => b.silindi! - a.silindi!); }
  get stoktakiPara() { return this.stok.reduce((a, c) => a + maliyet(c), 0); }
  stokGunu(c: Cihaz) { return gunFarki(c.alisTarih, this.saat()); }
  bekliyor(c: Cihaz) { return this.stokGunu(c) > Sinir.bekleyenGun; }
  gecmisi(kimlik: string, haric?: string) {
    return this.cihazlar
      .filter((c) => kimlikOf(c) === kimlik && c.id !== haric && c.silindi === undefined)
      .sort((a, b) => b.alisTarih - a.alisTarih);
  }
  stoktaki(kimlik: string) { return kimlik ? this.gecmisi(kimlik).find(stokta) : undefined; }
  get sonModeller() { return [...new Set(this.cihazlar.sort((a, b) => b.alisTarih - a.alisTarih).map((c) => c.model))]; }
  hareketleri(kisiId: string) { return [...this.h.values()].filter((h) => h.kisiId === kisiId).sort((a, b) => b.tarih - a.tarih); }
  kalan(kisiId: string) { return kalanBorc(this.hareketleri(kisiId)); }
  terslendi(h: Hareket) { return [...this.h.values()].some((x) => x.tersi === h.id); }
  ozet(ay: Date) { return ayOzeti(this.c.values(), ay); }

  /** Borcu olanlar; günü geçen ve günü yakın olan üstte. */
  get alacaklar(): Alacak[] {
    const g = new Map<string, Hareket[]>();
    for (const h of this.h.values()) g.set(h.kisiId, [...(g.get(h.kisiId) ?? []), h]);
    return [...g]
      .map(([id, l]) => ({ kisi: this.k.get(id)!, kalan: kalanBorc(l), vade: siradakiVade(l) }))
      .filter((a) => a.kisi && a.kalan > 0)
      .sort((a, b) => (a.vade ?? Infinity) - (b.vade ?? Infinity) || b.kalan - a.kalan);
  }

  // ---- yazma ----

  /** İşlemler sıraya girer: aynı anda iki kez basılan "Kaydet" iki kayıt açmaz. */
  private sirayla<T>(is: () => Promise<T>): Promise<T> {
    const s = this.sira.then(is);
    this.sira = s.catch(() => {});
    return s;
  }

  private isle(k: Kayit) {
    if (k.tur === 'dukkan') this.dukkan = k.veri;
    else if (k.tur === 'cihaz') this.c.set(k.veri.id, k.veri);
    else if (k.tur === 'kisi') this.k.set(k.veri.id, k.veri);
    else this.h.set(k.veri.id, k.veri);
  }

  private async yaz(l: Kayit[]) {
    const temiz = l.map((k) => ({ ...k, veri: dolu(k.veri) }) as Kayit);
    let son: Kayit[];
    try {
      // Eşitlemede depo, başka cihazdan gelenle birleşmiş son hâli döndürür.
      son = (await this.depo.yaz(temiz)) ?? temiz;
    } catch {
      throw new IslemHatasi('Kayıt yazılamadı. Tarayıcıda boş yer olduğuna bakıp yeniden deneyin.');
    }
    son.forEach((k) => this.isle(k));
    this.bildir();
  }

  /** Başka cihazdan gelen veya sunucunun kabul etmediği için geri dönen kayıtlar. */
  disaridan = (kayitlar: Kayit[], silinen: string[]) => {
    kayitlar.forEach((k) => this.isle(k));
    for (const a of silinen) {
      const [tur, id = ''] = a.split('/');
      if (tur === 'cihaz') this.c.delete(id);
      else if (tur === 'kisi') this.k.delete(id);
      else if (tur === 'hareket') this.h.delete(id);
      else this.dukkan = null;
    }
    this.bildir();
  };

  async yukle() {
    const l = await this.depo.yukle();
    this.dukkan = null;
    this.c.clear(); this.k.clear(); this.h.clear();
    l.forEach((k) => this.isle(k));
    const eski = this.cop.filter((c) => gunFarki(c.silindi!, this.saat()) > Sinir.copGun).map((c) => c.id);
    if (eski.length) {
      await this.depo.cihazSil(eski);
      eski.forEach((id) => this.c.delete(id));
    }
    this.bildir();
  }

  bosalt = () => this.sirayla(async () => { await this.depo.bosalt(); await this.yukle(); });

  dukkanKaydet = (d: Dukkan) => this.sirayla(async () => {
    denetle(adHatasi(d.ad, 'Dükkân adı'));
    denetle(telefonHatasi(d.telefon, true));
    denetle(uzunlukHatasi(d.adres, 'Adres', Sinir.adresEnCok));
    await this.yaz([{ tur: 'dukkan', veri: { ad: temizle(d.ad), telefon: telefonDuzelt(d.telefon)!, adres: temizle(d.adres) } }]);
  });

  private bul(id: string) {
    const c = this.c.get(id);
    if (!c) throw new IslemHatasi('Bu kayıt bulunamadı. Silinmiş olabilir.');
    return c;
  }
  private stoktaDegil(kimlik: string) {
    const v = this.stoktaki(kimlik);
    if (v) throw new IslemHatasi(`Bu telefon stokta kayıtlı: ${baslik(v)}.`, v.id);
  }
  private yerVar(n: number) {
    if (this.c.size + n > Sinir.cihaz) throw new IslemHatasi('Cihaz sınırı doldu (5.000).');
  }
  private hareketYeri() {
    if (this.h.size >= Sinir.hareket) throw new IslemHatasi('Veresiye hareketi sınırı doldu (20.000).');
  }

  private cihazKur(g: AlisGirdi): Cihaz {
    denetle(Object.values(alisHatalari(g, this.saat()))[0]);
    const kimlik = g.kimlik.toUpperCase();
    this.stoktaDegil(kimlik);
    return {
      id: yeniId(),
      ...(g.seriIle ? { seri: kimlik } : { imei: kimlik }),
      model: temizle(g.model),
      hafiza: bosYok(g.hafiza),
      renk: bosYok(g.renk),
      pil: g.pil ? Number(g.pil) : undefined,
      aciklama: temizleCokSatir(g.aciklama),
      alis: paraCoz(g.alis)!,
      alisTarih: g.tarih ?? this.saat(),
      etiket: paraCoz(g.etiket) ?? undefined,
      saticiAd: temizle(g.saticiAd),
      saticiTel: telefonDuzelt(g.saticiTel) ?? '',
      sorgu: g.sorgu,
      tutanak: false,
      masraflar: [],
      iadeler: [],
    };
  }

  alisYap = (g: AlisGirdi) => this.sirayla(async () => {
    this.yerVar(1);
    const c = this.cihazKur(g);
    await this.yaz([{ tur: 'cihaz', veri: c }]);
    return this.bul(c.id);
  });

  /** Excel'den alma: ya bütün satırlar yazılır ya hiçbiri (W-5). */
  topluAl = (l: AlisGirdi[]) => this.sirayla(async () => {
    this.yerVar(l.length);
    const gorulen = new Set<string>();
    const cihazlar = l.map((g) => {
      const c = this.cihazKur(g);
      if (gorulen.has(kimlikOf(c))) throw new IslemHatasi(`${kimlikOf(c)} listede iki kez geçiyor.`);
      gorulen.add(kimlikOf(c));
      return c;
    });
    await this.yaz(cihazlar.map((veri) => ({ tur: 'cihaz', veri })));
    return cihazlar.length;
  });

  /** Model, renk, etiket gibi alanlar. İmzalı tutanaktaki bilgi sonradan değişmez. */
  cihazDuzelt = (id: string, d: CihazDegisikligi) => this.sirayla(async () => {
    const eski = this.bul(id);
    const { alis, saticiAd, saticiTel, ...serbest } = d;
    const c: Cihaz = { ...eski, ...serbest };
    if (!eski.tutanak) {
      if (alis !== undefined) c.alis = alis;
      if (saticiAd !== undefined) c.saticiAd = temizle(saticiAd);
      if (saticiTel !== undefined) { denetle(telefonHatasi(saticiTel)); c.saticiTel = telefonDuzelt(saticiTel) ?? ''; }
    }
    c.model = temizle(c.model);
    c.hafiza = bosYok(c.hafiza);
    c.renk = bosYok(c.renk);
    c.aciklama = temizleCokSatir(c.aciklama);
    denetle(adHatasi(c.model, 'Model'));
    denetle(uzunlukHatasi(c.hafiza ?? '', 'Hafıza', Sinir.hafizaEnCok));
    denetle(uzunlukHatasi(c.renk ?? '', 'Renk', Sinir.renkEnCok));
    denetle(uzunlukHatasi(c.aciklama, 'Not', Sinir.notEnCok));
    denetle(pilHatasi(c.pil === undefined ? '' : String(c.pil)));
    denetle(c.saticiAd ? adHatasi(c.saticiAd) : null);
    denetle(tutarHatasi(c.alis, 'Alış fiyatı'));
    if (c.etiket !== undefined) denetle(tutarHatasi(c.etiket, 'Etiket fiyatı'));
    await this.yaz([{ tur: 'cihaz', veri: c }]);
  });

  masrafEkle = (cihazId: string, ad: string, tutar: number | null) => this.sirayla(async () => {
    const c = this.bul(cihazId);
    const a = temizle(ad);
    if (!a || a.length > Sinir.masrafAdEnCok) throw new IslemHatasi('Masrafın adını yazın, en çok 40 harf.');
    denetle(tutarHatasi(tutar));
    if (c.masraflar.length >= Sinir.masrafSatiri) throw new IslemHatasi('Bir cihaza en çok 30 masraf eklenir.');
    await this.yaz([{ tur: 'cihaz', veri: { ...c, masraflar: [...c.masraflar, { id: yeniId(), ad: a, tutar: tutar!, tarih: this.saat() }] } }]);
  });

  masrafSil = (cihazId: string, masrafId: string) => this.sirayla(async () => {
    const c = this.bul(cihazId);
    await this.yaz([{ tur: 'cihaz', veri: { ...c, masraflar: c.masraflar.filter((m) => m.id !== masrafId) } }]);
  });

  sat = (cihazId: string, g: SatisGirdi) => this.sirayla(async () => {
    const c = this.bul(cihazId);
    if (c.satis) throw new IslemHatasi('Bu telefon zaten satılmış.', c.id);
    if (c.silindi !== undefined) throw new IslemHatasi('Bu kayıt çöp kutusunda. Önce geri alın.');
    denetle(tutarHatasi(g.fiyat, 'Satış fiyatı'));
    const takasTutar = g.takas?.tutar ?? 0;
    const borc = borcHesapla({ fiyat: g.fiyat, takas: takasTutar, pesin: g.pesin });
    if (g.pesin < 0 || borc < 0) throw new IslemHatasi('Takas ve alınan para satış fiyatını geçiyor.');

    const satisId = yeniId();
    const simdi = this.saat();
    const ek: Kayit[] = [];

    let yeni: Cihaz | undefined;
    if (g.takas) {
      const t = g.takas;
      const kimlik = t.kimlik.toUpperCase();
      denetle(kimlikHatasi(kimlik, t.seriIle ?? false));
      denetle(adHatasi(t.model, 'Takas telefonunun modeli'));
      denetle(tutarHatasi(t.tutar, 'Takas bedeli'));
      if (kimlik === kimlikOf(c)) throw new IslemHatasi('Takas telefonu, sattığınız telefonla aynı.');
      this.yerVar(1);
      this.stoktaDegil(kimlik);
      yeni = {
        id: yeniId(),
        ...(t.seriIle ? { seri: kimlik } : { imei: kimlik }),
        model: temizle(t.model), hafiza: bosYok(t.hafiza), renk: bosYok(t.renk),
        aciklama: '', alis: t.tutar, alisTarih: simdi, takasSatisId: satisId,
        saticiAd: temizle(g.kisiAd ?? ''), saticiTel: telefonDuzelt(g.kisiTel ?? '') ?? '',
        tutanak: false, masraflar: [], iadeler: [],
      };
      ek.push({ tur: 'cihaz', veri: yeni });
    }

    let kisi = this.kisi(g.kisiId);
    if (!kisi && (borc > 0 || g.kisiAd?.trim())) {
      denetle(adHatasi(g.kisiAd ?? '', 'Müşterinin adı'));
      denetle(telefonHatasi(g.kisiTel ?? ''));
      const tel = telefonDuzelt(g.kisiTel ?? '') ?? '';
      kisi = tel ? this.kisiler.find((k) => k.telefon === tel) : undefined;
      if (!kisi) {
        if (this.k.size >= Sinir.kisi) throw new IslemHatasi('Kişi sınırı doldu (2.000).');
        kisi = { id: yeniId(), ad: temizle(g.kisiAd!), telefon: tel };
        ek.push({ tur: 'kisi', veri: kisi });
      }
    }
    if (borc > 0) {
      this.hareketYeri();
      ek.push({ tur: 'hareket', veri: { id: yeniId(), kisiId: kisi!.id, tip: 'borc', tutar: borc, tarih: simdi, vade: g.vade, cihazId: c.id } });
    }
    const satis: Satis = dolu({
      id: satisId, fiyat: g.fiyat, pesin: g.pesin, takas: takasTutar, odeme: g.odeme, tarih: simdi, takasCihazId: yeni?.id, kisiId: kisi?.id,
    });
    await this.yaz([{ tur: 'cihaz', veri: { ...c, satis } }, ...ek]);
    return this.bul(c.id);
  });

  /** İade edilirse ne olacağını hesaplar, bir şey yazmaz. */
  iadeOnizle(cihazId: string): IadeSonucu {
    const s = this.bul(cihazId).satis;
    if (!s) throw new IslemHatasi('Bu telefon satılmış görünmüyor.');
    const kapananBorc = s.kisiId ? Math.max(0, Math.min(this.kalan(s.kisiId), borcHesapla(s))) : 0;
    const t = this.cihaz(s.takasCihazId);
    return { geriVerilecek: s.fiyat - s.takas - kapananBorc, kapananBorc, takasCihaz: t && stokta(t) ? t : undefined };
  }

  iade = (cihazId: string) => this.sirayla(async () => {
    const sonuc = this.iadeOnizle(cihazId);
    const { satis, ...c } = this.bul(cihazId);
    const v = this.stoktaki(kimlikOf(c));
    if (v) throw new IslemHatasi('Bu telefon yeniden alınmış, stokta duruyor.', v.id);
    if (c.iadeler.length >= Sinir.iadeSatiri) throw new IslemHatasi('Bir cihazda en çok 20 iade yazılır.');
    const l: Kayit[] = [{ tur: 'cihaz', veri: { ...c, iadeler: [...c.iadeler, { ...satis!, iadeTarih: this.saat() }] } }];
    if (sonuc.kapananBorc > 0) {
      this.hareketYeri();
      const borc = [...this.h.values()].find((h) => h.cihazId === c.id && h.tip === 'borc' && !this.terslendi(h));
      l.push({
        tur: 'hareket',
        veri: { id: yeniId(), kisiId: satis!.kisiId!, tip: 'borcTersi', tutar: sonuc.kapananBorc, tarih: this.saat(), cihazId: c.id, tersi: borc?.id },
      });
    }
    await this.yaz(l);
    return sonuc;
  });

  tahsilat = (kisiId: string, tutar: number | null) => this.sirayla(async () => {
    denetle(tutarHatasi(tutar));
    const k = this.kalan(kisiId);
    if (tutar! > k) throw new IslemHatasi(`Kalan borç ${para(k)}. Daha fazlası yazılamaz.`);
    this.hareketYeri();
    await this.yaz([{ tur: 'hareket', veri: { id: yeniId(), kisiId, tip: 'tahsilat', tutar: tutar!, tarih: this.saat() } }]);
  });

  /** Yanlış girilen tahsilatı ters kayıtla düzeltir; eski satır durur. */
  tahsilatDuzelt = (hareketId: string) => this.sirayla(async () => {
    const h = this.h.get(hareketId);
    if (!h || h.tip !== 'tahsilat' || this.terslendi(h)) throw new IslemHatasi('Bu satır düzeltilemez.');
    this.hareketYeri();
    await this.yaz([{ tur: 'hareket', veri: { id: yeniId(), kisiId: h.kisiId, tip: 'tahsilatTersi', tutar: h.tutar, tarih: this.saat(), tersi: h.id } }]);
  });

  sil = (cihazId: string) => this.sirayla(async () => {
    const c = this.bul(cihazId);
    if (c.satis) throw new IslemHatasi('Satılan telefon silinmez. Yanlışsa önce iade alın.');
    await this.yaz([{ tur: 'cihaz', veri: { ...c, silindi: this.saat() } }]);
  });

  geriAl = (cihazId: string) => this.sirayla(async () => {
    const { silindi: _, ...c } = this.bul(cihazId);
    this.stoktaDegil(kimlikOf(c));
    await this.yaz([{ tur: 'cihaz', veri: c }]);
  });
}
