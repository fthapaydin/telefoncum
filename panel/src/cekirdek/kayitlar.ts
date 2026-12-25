// Kayıt türleri. Alan adları telefondaki uygulamanın yazdığı JSON ile aynıdır
// (lib/domain/kayitlar.dart). Tarihler milisaniye, para kuruştur.

export interface Dukkan { ad: string; telefon: string; adres: string }
export interface Masraf { id: string; ad: string; tutar: number; tarih: number }

export const odemeler = { nakit: 'Nakit', kart: 'Kart', havale: 'Havale' } as const;
export type Odeme = keyof typeof odemeler;
export const sorgular = { kayitli: 'Kayıtlı çıktı', sorunlu: 'Sorun çıktı' } as const;
export type Sorgu = keyof typeof sorgular;

export interface Satis {
  id: string;
  /** Takas ve veresiye dahil toplam satış bedeli. */
  fiyat: number;
  /** Satış anında elden alınan. */
  pesin: number;
  takas: number;
  odeme: Odeme;
  tarih: number;
  takasCihazId?: string;
  kisiId?: string;
  iadeTarih?: number;
}

export interface Cihaz {
  id: string;
  imei?: string;
  seri?: string;
  model: string;
  hafiza?: string;
  renk?: string;
  pil?: number;
  aciklama: string;
  alis: number;
  alisTarih: number;
  saticiAd: string;
  saticiTel: string;
  /** Satıcı telefonda imzaladı mı? İmzanın kendisi buraya hiç gelmez (G-10). */
  tutanak: boolean;
  takasSatisId?: string;
  masraflar: Masraf[];
  etiket?: number;
  sorgu?: Sorgu;
  satis?: Satis;
  iadeler: Satis[];
  silindi?: number;
}

export interface Kisi { id: string; ad: string; telefon: string }
export type HareketTipi = 'borc' | 'tahsilat' | 'borcTersi' | 'tahsilatTersi';

/** Veresiye satırı. Yazıldıktan sonra değişmez (V-3). */
export interface Hareket {
  id: string;
  kisiId: string;
  tip: HareketTipi;
  /** Her zaman artı; yönünü `etki` söyler. */
  tutar: number;
  tarih: number;
  vade?: number;
  cihazId?: string;
  tersi?: string;
}

export type Kayit =
  | { tur: 'dukkan'; veri: Dukkan }
  | { tur: 'cihaz'; veri: Cihaz }
  | { tur: 'kisi'; veri: Kisi }
  | { tur: 'hareket'; veri: Hareket };

export const stokta = (c: Cihaz) => !c.satis && c.silindi === undefined;
export const kimlikOf = (c: Cihaz) => c.imei ?? c.seri ?? '';
/** Hafıza bölünmez boşlukla yazılır; "256" ile "GB" ayrı satıra düşmez. */
export const baslik = (c: Pick<Cihaz, 'model' | 'hafiza'>) =>
  c.hafiza ? `${c.model} ${c.hafiza.replaceAll(' ', '\u00A0')}` : c.model;
