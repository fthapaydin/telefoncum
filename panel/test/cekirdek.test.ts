import { readFileSync } from 'node:fs';
import { describe, expect, test } from 'vitest';
import { katalogOku } from '../araclar/katalog.mjs';
import * as b from '../src/cekirdek/bicim';
import * as d from '../src/cekirdek/denetim';
import { borcHesapla, kalanBorc, kar, siradakiVade } from '../src/cekirdek/hesap';
import * as kat from '../src/cekirdek/katalog';
import katalogJson from '../src/cekirdek/katalog.json';
import { stokta, type Cihaz, type Hareket, type Satis } from '../src/cekirdek/kayitlar';

const ornekler = JSON.parse(readFileSync(new URL('../../specs/ornekler/kar_ornekleri.json', import.meta.url), 'utf8'));
const t0 = new Date(2026, 11, 1).getTime();
const gun = 86400000;

describe('S-6 telefondaki uygulamayla aynı kâr örnekleri', () => {
  for (const o of ornekler.ornekler) {
    test(o.ad, () => {
      const satis: Satis = { id: 's', fiyat: o.satis, pesin: o.pesin, takas: o.takas, odeme: 'nakit', tarih: t0 };
      const c: Cihaz = {
        id: 'c', model: 'Deneme', alis: o.alis, alisTarih: t0, aciklama: '', saticiAd: '', saticiTel: '', tutanak: false,
        masraflar: o.masraflar.map((tutar: number, i: number) => ({ id: `${i}`, ad: 'm', tutar, tarih: t0 })),
        satis: o.iade ? undefined : satis, iadeler: o.iade ? [{ ...satis, iadeTarih: t0 }] : [],
      };
      expect(kar(c)).toBe(o.beklenen.kar);
      expect(c.satis ? borcHesapla(c.satis) : 0).toBe(o.beklenen.borc);
      expect(stokta(c) ? 'stokta' : 'satildi').toBe(o.beklenen.durum);
    });
  }
});

test('A-1 IMEI denetimi', () => {
  for (const s of ornekler.imei.gecerli) expect(d.imeiHatasi(s)).toBeNull();
  for (const s of [...ornekler.imei.gecersiz, '0'.repeat(15)]) expect(d.imeiHatasi(s)).not.toBeNull();
  expect(d.barkoddanImei('8690000000005')).toBeNull();
  expect(d.barkoddanImei('IMEI1:490154203237518;SN:F2L')).toBe('490154203237518');
  expect(d.barkoddanImei('1490154203237518')).toBeNull();
});

test('para yazımı ve okunması kuruş kaybetmez', () => {
  expect(b.para(1250000)).toBe('12.500 ₺');
  expect(b.para(1250050)).toBe('12.500,50 ₺');
  expect(b.para(5)).toBe('0,05 ₺');
  expect(b.paraIsaretli(-150000)).toBe('−1.500 ₺');
  expect(b.paraIsaretli(300000)).toBe('+3.000 ₺');
  expect(b.paraIsaretli(0)).toBe('0 ₺');
  for (const k of [100, 199990, 10005, 1250050, 99999999, 100000000]) expect(b.paraCoz(b.paraYalin(k))).toBe(k);
  expect(b.paraCoz('12,5')).toBe(1250);
  for (const s of ['', '12,505', '-5', 'abc']) expect(b.paraCoz(s)).toBeNull();
});

test('para kutusu yazarken nokta koyar, imleci bozmaz', () => {
  const y = (e: string, n: string, i = n.length) => b.paraYazarken(e, n, i);
  expect(y('1.250', '1.2500').yazi).toBe('12.500');
  expect(y('12.500', '12.500.').yazi).toBe('12.500,');
  expect(y('12,50', '12,505').yazi).toBe('12,50');
  expect(y('', '007').yazi).toBe('7');
  expect(y('9.999.999', '9.999.9999').yazi).toBe('9.999.999');
  expect(y('1.250', '19.250', 2)).toEqual({ yazi: '19.250', imlec: 2 });
});

test('telefon, kimlik no, yazı ve sınırlar telefondakiyle aynı', () => {
  for (const s of ['0555 111 22 33', '5551112233', '+90 555 111 22 33', '00905551112233']) expect(d.telefonDuzelt(s)).toBe('+905551112233');
  expect(d.telefonDuzelt('0155 111 22 33')).toBeNull();
  expect(b.telefonYaz('+905551112233')).toBe('0555 111 22 33');
  expect(d.kimlikNoGecerli('10000000146')).toBe(true);
  expect(d.kimlikNoGecerli('10000000147')).toBe(false);
  expect(d.kimlikNoGecerli('01234567890')).toBe(false);
  expect(d.temizle(' Ali\u200B\n  Veli\u202E ')).toBe('Ali Veli');
  expect(d.temizleCokSatir('bir\r\niki\u0007')).toBe('bir\niki');
  expect([99, 100, 100000000, 100000001].map((k) => d.tutarHatasi(k) === null)).toEqual([false, true, true, false]);
  const s = new Date(2026, 11, 25, 12).getTime();
  expect(d.tarihHatasi(s + 23 * 3600_000, s)).toBeNull();
  expect(d.tarihHatasi(s + 25 * 3600_000, s)).not.toBeNull();
  expect(d.tarihHatasi(new Date(2021, 11, 25).getTime(), s)).toBeNull();
  expect(d.tarihHatasi(new Date(2021, 11, 24).getTime(), s)).not.toBeNull();
});

test('logo tasarim/logo.svg ile aynı', () => {
  const oku = (y: string) => readFileSync(new URL(y, import.meta.url), 'utf8');
  expect(oku('../public/logo.svg')).toBe(oku('../../tasarim/logo.svg'));
});

test('sınırlar lib/core/kurallar/sinirlar.dart ile aynı', () => {
  const dart = readFileSync(new URL('../../lib/core/kurallar/sinirlar.dart', import.meta.url), 'utf8');
  for (const [, ad, n] of dart.matchAll(/static const (\w+) = (\d+);/g)) {
    if (ad === 'foto') continue; // Panelde fotoğraf yok.
    expect(d.Sinir[ad as keyof typeof d.Sinir], ad).toBe(Number(n));
  }
});

const h = (tip: Hareket['tip'], tutar: number, g = 0, vade?: number): Hareket => ({ id: `${tip}${g}`, kisiId: 'k', tip, tutar, tarih: t0 + g * gun, vade });
test('V-1, V-3 ters kayıt borcu geri getirir, ödeme önce eski borcu kapatır', () => {
  expect(kalanBorc([h('borc', 1000000), h('tahsilat', 400000, 1), h('tahsilatTersi', 400000, 2), h('tahsilat', 40000, 3)])).toBe(960000);
  const l = [h('borc', 500000, 0, 10), h('borc', 700000, 5, 20), h('tahsilat', 400000, 6)];
  expect(siradakiVade(l)).toBe(10);
  expect(siradakiVade([...l, h('tahsilat', 100000, 7)])).toBe(20);
  expect(siradakiVade([...l, h('tahsilat', 800000, 7)])).toBeNull();
  expect(b.gunFarki(new Date(2026, 2, 28, 23).getTime(), new Date(2026, 2, 29, 1).getTime())).toBe(1);
});

test('A-9 cihaz listesi telefondakiyle aynı (değilse: npm run katalog)', () => {
  expect(katalogJson).toEqual(katalogOku());
  expect(kat.katalog.length).toBeGreaterThan(1000);
  expect(new Set(kat.katalog.map((m) => kat.aramaBicimi(m.ad))).size).toBe(kat.katalog.length);
  const ilk = (s: string) => kat.modelAra(s)[0]?.ad;
  expect(ilk('iphone 13')).toBe('iPhone 13');
  expect(ilk('IPHONE13')).toBe('iPhone 13');
  expect(ilk('13 pro max')).toBe('iPhone 13 Pro Max');
  expect(ilk('s23ultra')).toBe('Galaxy S23 Ultra');
  expect(ilk('samsung a54')).toBe('Galaxy A54');
  expect(kat.modelAra(' ')).toEqual([]);
  expect(kat.hafizalari('iPhone 18 Pro')).toEqual(['256 GB', '512 GB', '1 TB', '2 TB']);
  expect(kat.hafizasiOlur('Galaxy Watch6')).toBe(false);
  expect(kat.hafizasiOlur('Eski Telefon')).toBe(true);
});
