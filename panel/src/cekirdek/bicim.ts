// Para ve tarih yazımı. Para her yerde kuruş cinsinden tam sayıdır.
// Karşılığı: lib/core/bicim.dart

const binlik = (n: number) => String(n).replace(/\B(?=(\d{3})+(?!\d))/g, '.');

/** Para birimi olmadan, yazı kutusu için. */
export function paraYalin(kurus: number): string {
  const k = kurus % 100;
  return binlik(Math.trunc(kurus / 100)) + (k === 0 ? '' : `,${String(k).padStart(2, '0')}`);
}

/** `1250000` → `12.500 ₺` */
export const para = (kurus: number) => `${kurus < 0 ? '−' : ''}${paraYalin(Math.abs(kurus))} ₺`;

/** Kâr ve zararda işaret her zaman yazılır: renk tek başına anlatmaz. */
export const paraIsaretli = (kurus: number) => (kurus > 0 ? `+${para(kurus)}` : para(kurus));

/** Yazı kutusundaki tutarı kuruşa çevirir. Ondalıklı sayı hiç kullanılmaz. */
export function paraCoz(s: string): number | null {
  const m = /^([0-9]{1,9})(?:,([0-9]{0,2}))?$/.exec(s.replace(/[\s₺.]/g, ''));
  return m ? Number(m[1]) * 100 + Number((m[2] ?? '').padEnd(2, '0')) : null;
}

/** Yazarken binlik nokta koyar ve imleci sağındaki rakam sayısına göre yerleştirir. */
export function paraYazarken(eski: string, yeni: string, imlec: number): { yazi: string; imlec: number } {
  let ham = yeni;
  // Ondalık için nokta tuşuna basıldıysa virgül sayılır.
  if (yeni.length === eski.length + 1 && imlec === ham.length && ham.endsWith('.')) ham = `${ham.slice(0, -1)},`;
  ham = ham.replace(/[^0-9,]/g, '');
  const v = ham.indexOf(',');
  let tam = (v < 0 ? ham : ham.slice(0, v)).replace(/^0+(?=[0-9])/, '');
  if (tam.length > 7) return { yazi: eski, imlec: Math.min(imlec, eski.length) };
  const kesir = v < 0 ? null : ham.slice(v + 1).replaceAll(',', '').slice(0, 2);
  if (!tam && kesir !== null) tam = '0';
  const yazi = tam ? binlik(Number(tam)) + (kesir === null ? '' : `,${kesir}`) : '';
  const sagda = yeni.slice(imlec).replace(/[^0-9,]/g, '').length;
  let yer = yazi.length;
  for (let n = 0; yer > 0 && n < sagda; ) if (yazi[--yer] !== '.') n++;
  // Noktanın solunda dur; yoksa silme tuşu noktayı siler, rakam kalır.
  if (yer > 0 && yer < yazi.length && yazi[yer - 1] === '.') yer--;
  return { yazi, imlec: yer };
}

export const aylar = ['Ocak', 'Şubat', 'Mart', 'Nisan', 'Mayıs', 'Haziran', 'Temmuz', 'Ağustos', 'Eylül', 'Ekim', 'Kasım', 'Aralık'];

const gunNo = (t: number) => {
  const d = new Date(t);
  return Date.UTC(d.getFullYear(), d.getMonth(), d.getDate()) / 86400000;
};

/** Takvim günü farkı; yaz saati geçişinden etkilenmez. */
export const gunFarki = (eski: number, yeni: number) => gunNo(yeni) - gunNo(eski);

export const gunBasi = (t: number) => {
  const d = new Date(t);
  return new Date(d.getFullYear(), d.getMonth(), d.getDate()).getTime();
};

export function tarihYaz(t: number, simdi?: number): string {
  const d = new Date(t);
  const yil = simdi !== undefined && new Date(simdi).getFullYear() === d.getFullYear() ? '' : ` ${d.getFullYear()}`;
  return `${d.getDate()} ${aylar[d.getMonth()]}${yil}`;
}

export function saatYaz(t: number): string {
  const d = new Date(t);
  return `${String(d.getHours()).padStart(2, '0')}:${String(d.getMinutes()).padStart(2, '0')}`;
}

/** `2026-12-25`: tarih kutusu ve tablo çıktısı için, yerel saatle. */
export function gunKodu(t: number): string {
  const d = new Date(t);
  return `${d.getFullYear()}-${String(d.getMonth() + 1).padStart(2, '0')}-${String(d.getDate()).padStart(2, '0')}`;
}

/** `+905551112233` → `0555 111 22 33` */
export function telefonYaz(s: string): string {
  const m = /^\+90(\d{3})(\d{3})(\d{2})(\d{2})$/.exec(s);
  return m ? `0${m[1]} ${m[2]} ${m[3]} ${m[4]}` : s;
}

export function vadeYazisi(vade: number | null, simdi: number): string {
  if (vade === null) return 'Ödeme günü yok';
  const g = gunFarki(simdi, vade);
  if (g < 0) return `Ödeme günü ${-g} gün geçti`;
  if (g === 0) return 'Bugün ödeyecek';
  if (g === 1) return 'Yarın ödeyecek';
  return g < 30 ? `${g} gün sonra ödeyecek` : `${tarihYaz(vade, simdi)} ödeyecek`;
}
