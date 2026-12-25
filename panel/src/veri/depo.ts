import type { Kayit } from '../cekirdek/kayitlar';

/**
 * Kayıtların durduğu yer. Bir `yaz` çağrısı ya hep ya hiçtir. Firebase
 * bağlanınca bu arayüzün Firestore hâli yazılır, ekranlar değişmez.
 */
export interface Depo {
  yukle(): Promise<Kayit[]>;
  yaz(kayitlar: Kayit[]): Promise<Kayit[] | void>;
  cihazSil(idler: string[]): Promise<void>;
  bosalt(): Promise<void>;
}

const anahtar = (k: Kayit) => (k.tur === 'dukkan' ? 'dukkan' : `${k.tur}/${k.veri.id}`);

export class BellekDepo implements Depo {
  protected m = new Map<string, Kayit>();
  async yukle() { return [...this.m.values()]; }
  async yaz(l: Kayit[]) {
    const yeni = new Map(this.m);
    for (const k of l) yeni.set(anahtar(k), k);
    this.sakla(yeni);
    this.m = yeni;
  }
  async cihazSil(idler: string[]) {
    const yeni = new Map(this.m);
    for (const id of idler) yeni.delete(`cihaz/${id}`);
    this.sakla(yeni);
    this.m = yeni;
  }
  async bosalt() { this.sakla(new Map()); this.m = new Map(); }
  protected sakla(_: Map<string, Kayit>) {}
}

/** Örnek dükkân: sayfa yenilenince değişiklikler durur. Gerçek kayıt buraya yazılmaz. */
export class YerelDepo extends BellekDepo {
  constructor(private ad: string, private yer: Storage) {
    super();
    try {
      const l = JSON.parse(yer.getItem(ad) ?? '[]') as Kayit[];
      this.m = new Map(l.map((k) => [anahtar(k), k]));
    } catch {
      // Eski sürümden kalan okunamayan örnek; baştan dolar.
    }
  }
  protected override sakla(m: Map<string, Kayit>) {
    this.yer.setItem(this.ad, JSON.stringify([...m.values()]));
  }
}
