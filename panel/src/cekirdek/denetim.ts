// Alan sınırları ve denetimleri. Karşılığı: lib/core/kurallar/ ve firestore.rules.
// Birini değiştiren üçünü birden değiştirir.
import { paraCoz } from './bicim';

export const Sinir = {
  imei: 15,
  seriEnAz: 4,
  seriEnCok: 20,
  adEnAz: 2,
  adEnCok: 60,
  hafizaEnCok: 20,
  renkEnCok: 30,
  adresEnCok: 160,
  notEnCok: 500,
  masrafAdEnCok: 40,
  masrafSatiri: 30,
  iadeSatiri: 20,
  /** Kuruş. */
  tutarEnAz: 100,
  tutarEnCok: 100_000_000,
  cihaz: 5000,
  kisi: 2000,
  hareket: 20000,
  copGun: 30,
  bekleyenGun: 30,
  gecmisYil: 5,
  ileriSaat: 24,
} as const;

const gorunmez = (s: string) =>
  // eslint-disable-next-line no-control-regex
  s.replace(/[\u0000-\u0009\u000B-\u001F\u007F-\u009F\u200B-\u200F\u202A-\u202E\u2060-\u2069\uFEFF]/g, '');

/** Tek satırlık yazı: satır sonu boşluğa döner, görünmeyen karakterler silinir. */
export const temizle = (s: string) => gorunmez(s.replace(/[\r\n\t]+/g, ' ')).replace(/ {2,}/g, ' ').trim();
export const temizleCokSatir = (s: string) => gorunmez(s.replaceAll('\r\n', '\n')).trim();
export const rakamlar = (s: string) => s.replace(/[^0-9]/g, '');

/** IMEI denetim basamağı (Luhn). */
export function imeiGecerli(s: string): boolean {
  if (!/^[0-9]{15}$/.test(s) || /^0+$/.test(s)) return false;
  let toplam = 0;
  for (let i = 0; i < 15; i++) {
    let r = Number(s[i]);
    if (i % 2 === 1 && (r *= 2) > 9) r -= 9;
    toplam += r;
  }
  return toplam % 10 === 0;
}

/** Okunan barkoddan IMEI çıkarır; geçerli IMEI olmayan her şey yok sayılır. */
export function barkoddanImei(ham: string): string | null {
  for (const [s] of ham.matchAll(/(?<![0-9])[0-9]{15}(?![0-9])/g)) if (imeiGecerli(s)) return s;
  return null;
}

/** Türkiye numarasını `+90XXXXXXXXXX` yapar, geçersizse null döner. */
export function telefonDuzelt(s: string): string | null {
  let r = rakamlar(s);
  if (r.startsWith('0090')) r = r.slice(4);
  if (r.length === 12 && r.startsWith('90')) r = r.slice(2);
  if (r.length === 11 && r.startsWith('0')) r = r.slice(1);
  return /^[2-5][0-9]{9}$/.test(r) ? `+90${r}` : null;
}

export function kimlikNoGecerli(s: string): boolean {
  if (!/^[1-9][0-9]{10}$/.test(s)) return false;
  const r = [...s].map(Number) as number[];
  const t = (...i: number[]) => i.reduce((a, x) => a + r[x]!, 0);
  // Dart'taki % eksi sayıda artı kalan verir, JavaScript'teki vermez.
  const onuncu = (((t(0, 2, 4, 6, 8) * 7 - t(1, 3, 5, 7)) % 10) + 10) % 10;
  return onuncu === r[9] && t(0, 1, 2, 3, 4, 5, 6, 7, 8, 9) % 10 === r[10];
}

// Aşağıdakiler hata metni döndürür; null ise alan doğrudur.

export type Hata = string | null;

export function imeiHatasi(s: string): Hata {
  if (!s) return 'IMEI yazın veya okutun.';
  if (s.length !== Sinir.imei) return `IMEI 15 rakam olmalı. Şu an ${s.length}.`;
  return imeiGecerli(s) ? null : 'Bu IMEI hatalı. Rakamları kontrol edin.';
}

export const seriHatasi = (s: string): Hata =>
  /^[A-Za-z0-9]{4,20}$/.test(s) ? null : 'Seri no 4-20 harf veya rakam olmalı.';

export const kimlikHatasi = (s: string, seriIle: boolean): Hata => (seriIle ? seriHatasi(s) : imeiHatasi(s));

export function adHatasi(s: string, alan = 'Ad'): Hata {
  const n = temizle(s).length;
  if (n < Sinir.adEnAz) return `${alan} yazın.`;
  return n > Sinir.adEnCok ? `${alan} en çok ${Sinir.adEnCok} harf olabilir.` : null;
}

export function tutarHatasi(kurus: number | null, alan = 'Tutar'): Hata {
  if (!kurus) return `${alan} yazın.`;
  if (kurus < Sinir.tutarEnAz) return `${alan} en az 1 ₺ olmalı.`;
  return kurus > Sinir.tutarEnCok ? `${alan} en çok 1.000.000 ₺ olabilir.` : null;
}

/** Boş bırakılabilen tutar kutusu. */
export const istegeBagliTutar = (s: string, alan: string): Hata => (s.trim() ? tutarHatasi(paraCoz(s), alan) : null);

export function telefonHatasi(s: string, zorunlu = false): Hata {
  if (!s.trim()) return zorunlu ? 'Telefon numarası yazın.' : null;
  return telefonDuzelt(s) ? null : 'Numarayı 05XX XXX XX XX gibi yazın.';
}

export const pilHatasi = (s: string): Hata =>
  s === '' || (/^[0-9]{1,3}$/.test(s) && Number(s) >= 1 && Number(s) <= 100) ? null : 'Pil sağlığı 1-100 arası olmalı.';

export function uzunlukHatasi(s: string, alan: string, enCok: number): Hata {
  return temizleCokSatir(s).length > enCok ? `${alan} en çok ${enCok} harf olabilir.` : null;
}

export function tarihHatasi(t: number, simdi: number): Hata {
  if (t > simdi + Sinir.ileriSaat * 3600_000) return 'Tarih ileride olamaz.';
  const d = new Date(simdi);
  return t < new Date(d.getFullYear() - Sinir.gecmisYil, d.getMonth(), d.getDate()).getTime()
    ? `Tarih en çok ${Sinir.gecmisYil} yıl geride olabilir.`
    : null;
}
