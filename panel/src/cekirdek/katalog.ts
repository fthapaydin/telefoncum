// Cihaz listesi. Veri lib/core/katalog.dart dosyasından üretilir: npm run katalog
import ham from './katalog.json';

export const turler = ['Telefon', 'Tablet', 'Saat', 'Kulaklık'] as const;
export interface Model { marka: string; ad: string; tur: number; hafizalar?: string[]; renkler?: string[] }

export const markalar = ham.markalar.map((m) => m.ad);
export const katalog: Model[] = [
  ...ham.iphone.map((i) => ({ marka: 'Apple', tur: 0, ...i })),
  ...ham.markalar.flatMap((m) => m.turler.flatMap((l, tur) => l.map((ad) => ({ marka: m.ad, ad, tur })))),
];

const es: Record<string, string> = { İ: 'i', I: 'i', ı: 'i', ş: 's', Ş: 's', ğ: 'g', Ğ: 'g', ü: 'u', Ü: 'u', ö: 'o', Ö: 'o', ç: 'c', Ç: 'c' };
/** Büyük-küçük harf ve Türkçe harf farkı aramayı bozmaz. */
export const aramaBicimi = (s: string) => s.replace(/[İIışŞğĞüÜöÖçÇ]/g, (c) => es[c]!).toLowerCase();
const anahtar = (s: string) => aramaBicimi(s).replaceAll(' ', '');

const adla = new Map(katalog.map((m) => [anahtar(m.ad), m]));
const aranan = katalog.map((m) => {
  const metin = aramaBicimi(`${m.marka} ${m.ad}`);
  return { m, metin, bitisik: metin.replaceAll(' ', ''), ad: anahtar(m.ad) };
});

export const katalogda = (ad: string) => adla.get(anahtar(ad));
export const hafizasiOlur = (model: string) => (katalogda(model)?.tur ?? 0) < 2;
/** Üreticisinden doğrulanan modelde yalnızca gerçek seçenekler çıkar. */
export const hafizalari = (model: string) => katalogda(model)?.hafizalar ?? ham.hafizalar;
export const renkleri = (model: string) => katalogda(model)?.renkler ?? ham.renkler;

/** "s23ultra", "S23 ultra" ve "samsung s23" aynı telefonu bulur; birebir olan önce gelir. */
export function modelAra(s: string): Model[] {
  const parcalar = aramaBicimi(s).split(' ').filter(Boolean);
  if (!parcalar.length) return [];
  const bitisik = parcalar.join('');
  const l = aranan.filter((a) => parcalar.every((p) => a.metin.includes(p)) || a.bitisik.includes(bitisik));
  const yakin = (a: (typeof l)[number]) => (a.ad.endsWith(bitisik) ? 0 : 1);
  return l.sort((a, b) => yakin(a) - yakin(b)).map((a) => a.m);
}
