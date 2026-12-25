// Kâr ve borç hesabının paneldeki tek yeri. Sonuç kayda yazılmaz.
// Telefondaki karşılığı lib/domain/hesap.dart; ikisi de aynı dosyadaki
// örneklerden geçer: specs/ornekler/kar_ornekleri.json
import type { Cihaz, Hareket, Satis } from './kayitlar';

const topla = (l: number[]) => l.reduce((a, b) => a + b, 0);

export const masrafToplam = (c: Cihaz) => topla(c.masraflar.map((m) => m.tutar));
/** Cihaza bağlanan para. */
export const maliyet = (c: Cihaz) => c.alis + masrafToplam(c);
export const karFiyatla = (c: Cihaz, fiyat: number) => fiyat - maliyet(c);
/** Satılmadıysa veya iade edildiyse 0. */
export const kar = (c: Cihaz) => (c.satis ? karFiyatla(c, c.satis.fiyat) : 0);
export const borcHesapla = (s: Pick<Satis, 'fiyat' | 'takas' | 'pesin'>) => s.fiyat - s.takas - s.pesin;

export const etki = (h: Hareket) => (h.tip === 'borc' || h.tip === 'tahsilatTersi' ? h.tutar : -h.tutar);
export const kalanBorc = (l: Hareket[]) => topla(l.map(etki));

/** Ödemeler en eski borçtan düşülür; kapanmamış ilk borcun günü döner. */
export function siradakiVade(l: Hareket[]): number | null {
  let odenen = -topla(l.filter((h) => h.tip !== 'borc').map(etki));
  for (const b of l.filter((h) => h.tip === 'borc').sort((a, b) => a.tarih - b.tarih)) {
    if (odenen < b.tutar) return b.vade ?? null;
    odenen -= b.tutar;
  }
  return null;
}

export interface AyOzeti {
  satislar: Cihaz[];
  alislar: Cihaz[];
  netKar: number;
  satisToplam: number;
  /** Satılan cihazların alış fiyatları. */
  satilanAlis: number;
  /** Bu ay satılan cihazlara yapılmış masraf; net kârın içindedir. */
  masraf: number;
  alisToplam: number;
}

/** @param ay o aydan herhangi bir gün */
export function ayOzeti(cihazlar: Iterable<Cihaz>, ay: Date): AyOzeti {
  const ayni = (t: number) => {
    const d = new Date(t);
    return d.getFullYear() === ay.getFullYear() && d.getMonth() === ay.getMonth();
  };
  const l = [...cihazlar].filter((c) => c.silindi === undefined);
  const satislar = l.filter((c) => c.satis && ayni(c.satis.tarih)).sort((a, b) => b.satis!.tarih - a.satis!.tarih);
  const alislar = l.filter((c) => ayni(c.alisTarih)).sort((a, b) => b.alisTarih - a.alisTarih);
  return {
    satislar,
    alislar,
    netKar: topla(satislar.map(kar)),
    satisToplam: topla(satislar.map((c) => c.satis!.fiyat)),
    satilanAlis: topla(satislar.map((c) => c.alis)),
    masraf: topla(satislar.map(masrafToplam)),
    alisToplam: topla(alislar.map((c) => c.alis)),
  };
}
