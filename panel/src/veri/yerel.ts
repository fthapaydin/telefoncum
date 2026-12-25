// Bilgisayardaki kopya: sunucudan gelen son hâl ve gönderilmeyi bekleyen işler.
import type { Kayit } from '../cekirdek/kayitlar';
import type { Veri } from './birlestir';

export type Tur = Kayit['tur'];
export type Kalem = { tur: Tur; id: string; eski: Veri | null; /** null: kalıcı silme */ yeni: Veri | null };
/** Tek işlemde olan değişiklikler; hepsi gider ya da hiçbiri gitmez. */
export interface Is { no: string; zaman: number; kalemler: Kalem[]; /** Doluysa sunucu kabul etmedi, telefoncuya gösterilir. */ red?: string }
export interface SunucuKaydi { tur: Tur; id: string; veri: Veri }
export type Imlec = Partial<Record<Tur, number>>;
export interface YerelHal { sunucu: SunucuKaydi[]; kuyruk: Is[]; imlec: Imlec }

export interface Yerel {
  yukle(): Promise<YerelHal>;
  isYaz(isler: Is[]): Promise<void>;
  /** İş gitti: sunucudaki yeni hâli yazar, işi kuyruktan düşürür. */
  gitti(no: string, kayitlar: SunucuKaydi[], silinen: string[]): Promise<void>;
  isSil(no: string): Promise<void>;
  geldi(kayitlar: SunucuKaydi[], silinen: string[], imlec: Imlec): Promise<void>;
  sil(): Promise<void>;
}

export const anahtar = (tur: Tur, id: string) => `${tur}/${id}`;

/** Ortak bilgisayar: sekme kapanınca hiçbir şey kalmaz (W-8). */
export class BellekYerel implements Yerel {
  s = new Map<string, SunucuKaydi>();
  k = new Map<string, Is>();
  i: Imlec = {};
  async yukle() { return structuredClone({ sunucu: [...this.s.values()], kuyruk: [...this.k.values()], imlec: this.i }); }
  async isYaz(l: Is[]) { for (const x of l) this.k.set(x.no, structuredClone(x)); }
  async isSil(no: string) { this.k.delete(no); }
  async gitti(no: string, l: SunucuKaydi[], silinen: string[]) { this.k.delete(no); await this.geldi(l, silinen, {}); }
  async geldi(l: SunucuKaydi[], silinen: string[], imlec: Imlec) {
    for (const r of l) this.s.set(anahtar(r.tur, r.id), structuredClone(r));
    for (const a of silinen) this.s.delete(a);
    Object.assign(this.i, imlec);
  }
  async sil() { this.s.clear(); this.k.clear(); this.i = {}; }
}

const bekle = <T>(r: IDBRequest<T>) => new Promise<T>((ok, hata) => { r.onsuccess = () => ok(r.result); r.onerror = () => hata(r.error); });

/** Dükkânın kendi bilgisayarı: internet yokken de açılır, gönderilmeyen iş kaybolmaz. */
export class DiskYerel implements Yerel {
  private constructor(private db: IDBDatabase) {}

  static async ac(uid: string): Promise<DiskYerel> {
    const r = indexedDB.open(`dukkan_${uid}`, 1);
    r.onupgradeneeded = () => { for (const ad of ['sunucu', 'kuyruk', 'imlec']) r.result.createObjectStore(ad); };
    const db = await bekle(r);
    // Başka sekme kopyayı silerse bu sekme engel olmasın.
    db.onversionchange = () => db.close();
    return new DiskYerel(db);
  }

  private yaz(f: (d: (ad: 'sunucu' | 'kuyruk' | 'imlec') => IDBObjectStore) => void): Promise<void> {
    const t = this.db.transaction(['sunucu', 'kuyruk', 'imlec'], 'readwrite', { durability: 'strict' });
    f((ad) => t.objectStore(ad));
    return new Promise((ok, hata) => { t.oncomplete = () => ok(); t.onerror = t.onabort = () => hata(t.error); });
  }
  async yukle(): Promise<YerelHal> {
    const t = this.db.transaction(['sunucu', 'kuyruk', 'imlec']);
    const [sunucu, kuyruk, no, deger] = await Promise.all([
      bekle<SunucuKaydi[]>(t.objectStore('sunucu').getAll()), bekle<Is[]>(t.objectStore('kuyruk').getAll()),
      bekle(t.objectStore('imlec').getAllKeys()), bekle<number[]>(t.objectStore('imlec').getAll()),
    ]);
    return { sunucu, kuyruk, imlec: Object.fromEntries(no.map((k, i) => [k, deger[i]])) };
  }
  isYaz(l: Is[]) { return this.yaz((d) => l.forEach((x) => d('kuyruk').put(x, x.no))); }
  isSil(no: string) { return this.yaz((d) => d('kuyruk').delete(no)); }
  gitti(no: string, l: SunucuKaydi[], silinen: string[]) { return this.yaz((d) => { d('kuyruk').delete(no); this.sunucuYaz(d('sunucu'), l, silinen); }); }
  geldi(l: SunucuKaydi[], silinen: string[], imlec: Imlec) {
    return this.yaz((d) => { this.sunucuYaz(d('sunucu'), l, silinen); for (const [k, v] of Object.entries(imlec)) d('imlec').put(v, k); });
  }
  private sunucuYaz(d: IDBObjectStore, l: SunucuKaydi[], silinen: string[]) {
    l.forEach((r) => d.put(r, anahtar(r.tur, r.id)));
    silinen.forEach((a) => d.delete(a));
  }
  async sil() {
    const ad = this.db.name;
    this.db.close();
    await bekle(indexedDB.deleteDatabase(ad));
  }
}
