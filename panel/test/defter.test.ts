import { expect, test } from 'vitest';
import { BellekDepo, type Depo } from '../src/veri/depo';
import { bosAlis, Defter, yeniId, type SatisGirdi } from '../src/veri/defter';
import { ornekDoldur, ornekImei } from '../src/veri/ornek';
import { kar, maliyet } from '../src/cekirdek/hesap';
import { stokta, type Cihaz } from '../src/cekirdek/kayitlar';

const bugun = new Date(2026, 11, 25, 15).getTime();
const gun = 86400000;
const ac = async (depo: Depo = new BellekDepo(), saat = bugun) => {
  const d = new Defter(depo, () => saat);
  await d.yukle();
  return d;
};
const taslak = (no: number, alis = '10.000') => ({ ...bosAlis(), kimlik: ornekImei(no), model: 'iPhone 11', alis });
const nakit = (f: number): SatisGirdi => ({ fiyat: f, pesin: f, odeme: 'nakit' });

test('H-2 örnek dükkân telefondakiyle aynı sayıları verir', async () => {
  const d = await ac();
  await ornekDoldur(d);
  expect(d.saat()).toBe(bugun);
  // 25 Aralık'ta telefonda ve Flutter web denemesinde görülen sayılar.
  const o = d.ozet(new Date(bugun));
  expect(o.netKar).toBe(1725000);
  expect([o.satislar.length, o.alislar.length]).toEqual([5, 7]);
  expect(d.stoktakiPara).toBe(11700000);
  expect(d.stok.length).toBe(8);
  expect(d.stok.filter((c) => d.bekliyor(c)).length).toBe(2);
  expect(d.alacaklar.map((a) => [a.kisi.ad, a.kalan])).toEqual([['Hasan Demir', 775000], ['Zeynep Arı', 990000]]);
  expect(o.netKar).toBe(o.satisToplam - o.satilanAlis - o.masraf);
});

test('örnek dükkân ayın ilk gününde de dolar', async () => {
  const d = await ac(new BellekDepo(), new Date(2027, 0, 1, 0, 5).getTime());
  await ornekDoldur(d);
  expect(d.ozet(new Date(2027, 0)).satislar.length).toBe(5);
});

test('alış, masraf, satış; yeniden açınca aynı', async () => {
  const depo = new BellekDepo();
  const d = await ac(depo);
  const c = await d.alisYap(taslak(1));
  await d.masrafEkle(c.id, 'Ekran', 120000);
  await d.sat(c.id, nakit(1300000));
  expect(kar((await ac(depo)).cihaz(c.id)!)).toBe(180000);
});

test('A-2 stoktaki ikinci kez alınmaz, aynı anda iki kaydet tek kayıt açar', async () => {
  const d = await ac();
  const [a, b] = await Promise.allSettled([d.alisYap(taslak(1)), d.alisYap(taslak(1))]);
  expect([a.status, b.status]).toEqual(['fulfilled', 'rejected']);
  const c = d.stok[0]!;
  await expect(d.alisYap(taslak(1))).rejects.toMatchObject({ cihazId: c.id });
  await d.sat(c.id, nakit(1200000));
  const yeni = await d.alisYap(taslak(1, '9.000'));
  expect(d.gecmisi(yeni.imei!, yeni.id).map((x) => x.id)).toEqual([c.id]);
  await expect(d.iade(c.id)).rejects.toThrow('yeniden alınmış');
});

test('G-9 satılan telefon yeniden satılmaz', async () => {
  const d = await ac();
  const c = await d.alisYap(taslak(1));
  const [, iki] = await Promise.allSettled([d.sat(c.id, nakit(1200000)), d.sat(c.id, nakit(1300000))]);
  expect(iki.status).toBe('rejected');
  expect(d.cihaz(c.id)!.satis!.fiyat).toBe(1200000);
});

test('S-4 takas stoğa bedeliyle, hafıza ve rengiyle girer; yanlışsa hiçbir şey değişmez', async () => {
  const d = await ac();
  const c = await d.alisYap(taslak(1, '20.000'));
  await d.alisYap(taslak(2));
  const takas = (no: number) => ({ fiyat: 2700000, pesin: 1000000, odeme: 'nakit' as const, kisiAd: 'Ali Can', takas: { kimlik: ornekImei(no), model: 'Galaxy S21', hafiza: '128 GB', renk: 'Gri', tutar: 900000 } });
  const once = d.surum;
  await expect(d.sat(c.id, takas(2))).rejects.toThrow('stokta kayıtlı');
  await expect(d.sat(c.id, { fiyat: 100000, pesin: 200000, odeme: 'nakit' })).rejects.toThrow('geçiyor');
  await expect(d.sat(c.id, { fiyat: 200000, pesin: 100000, odeme: 'nakit' })).rejects.toThrow('Müşterinin adı');
  expect([d.surum, d.stok.length, d.kisiler.length]).toEqual([once, 2, 0]);
  const s = await d.sat(c.id, takas(3));
  expect(d.cihaz(s.satis!.takasCihazId)).toMatchObject({ alis: 900000, hafiza: '128 GB', renk: 'Gri', takasSatisId: s.satis!.id });
  expect(d.alacaklar[0]!.kalan).toBe(800000);
});

const veresiye = async () => {
  const d = await ac();
  const c = await d.alisYap(taslak(1));
  await d.sat(c.id, { fiyat: 1500000, pesin: 500000, odeme: 'nakit', kisiAd: 'Ali Can', kisiTel: '05550000001' });
  return { d, c, k: d.kisiler[0]!.id };
};

test('V-2, V-3 fazla tahsilat olmaz, yanlış tahsilat ters kayıtla düzelir', async () => {
  const { d, k } = await veresiye();
  await expect(d.tahsilat(k, 1000001)).rejects.toThrow('10.000 ₺');
  await d.tahsilat(k, 400000);
  const satir = d.hareketleri(k).find((h) => h.tip === 'tahsilat')!;
  await d.tahsilatDuzelt(satir.id);
  expect([d.kalan(k), d.hareketleri(k).length]).toEqual([1000000, 3]);
  await expect(d.tahsilatDuzelt(satir.id)).rejects.toThrow();
  const c2 = await d.alisYap(taslak(2));
  await d.sat(c2.id, { fiyat: 1100000, pesin: 0, odeme: 'nakit', kisiAd: 'Ali C.', kisiTel: '+90 555 000 00 01' });
  expect([d.kisiler.length, d.kalan(k)]).toEqual([1, 2100000]);
});

test('S-5 iade: borç kapanır, alınan para geri verilir, satış izi kalır', async () => {
  const { d, c, k } = await veresiye();
  await d.tahsilat(k, 400000);
  const s = await d.iade(c.id);
  expect([s.kapananBorc, s.geriVerilecek, d.kalan(k)]).toEqual([600000, 900000, 0]);
  const son = d.cihaz(c.id)!;
  expect([stokta(son), kar(son), son.iadeler[0]!.fiyat, d.ozet(new Date(bugun)).netKar]).toEqual([true, 0, 1500000, 0]);
  await d.sat(c.id, nakit(1400000));
  expect(kar(d.cihaz(c.id)!)).toBe(400000);
});

test('S-7 silinen 30 gün geri alınır, sonra kalıcı gider', async () => {
  const depo = new BellekDepo();
  const d = await ac(depo);
  const c = await d.alisYap(taslak(1));
  await d.sil(c.id);
  await d.geriAl(c.id);
  expect(d.stok.length).toBe(1);
  await d.sil(c.id);
  expect((await ac(depo, bugun + 30 * gun)).cop.length).toBe(1);
  expect((await ac(depo, bugun + 31 * gun)).cop.length).toBe(0);
  const d2 = await ac();
  const x = await d2.alisYap(taslak(1));
  await d2.sil(x.id);
  await d2.alisYap(taslak(1));
  await expect(d2.geriAl(x.id)).rejects.toThrow('stokta kayıtlı');
});

test('düzeltme: imzalı tutanaktaki fiyat ve satıcı değişmez, alan boşaltılabilir', async () => {
  const depo = new BellekDepo();
  const d = await ac(depo);
  const c = await d.alisYap({ ...taslak(1), renk: 'Mavi', etiket: '12.000' });
  await d.cihazDuzelt(c.id, { alis: 900000, renk: undefined, etiket: undefined });
  expect(d.cihaz(c.id)).toMatchObject({ alis: 900000 });
  expect(d.cihaz(c.id)!.renk).toBeUndefined();
  expect(Object.keys(d.cihaz(c.id)!)).not.toContain('etiket');
  await depo.yaz([{ tur: 'cihaz', veri: { ...d.cihaz(c.id)!, tutanak: true, saticiAd: 'Veli Kaya' } }]);
  await d.yukle();
  await d.cihazDuzelt(c.id, { alis: 100, saticiAd: 'Başkası', model: 'iPhone 12' });
  expect(d.cihaz(c.id)).toMatchObject({ alis: 900000, saticiAd: 'Veli Kaya', model: 'iPhone 12' });
  await expect(d.cihazDuzelt(c.id, { model: 'x' })).rejects.toThrow('Model');
});

test('yazılamayan kayıt ekranda varmış gibi görünmez', async () => {
  const depo = new BellekDepo();
  const d = await ac(depo);
  depo.yaz = async () => { throw new Error('dolu'); };
  await expect(d.alisYap(taslak(1))).rejects.toThrow('yazılamadı');
  expect(d.cihazlar.length).toBe(0);
});

test('kayıtlar Firestore kuralının izin verdiği alanlardan oluşur', async () => {
  const { readFileSync } = await import('node:fs');
  const kural = readFileSync(new URL('../../firestore.rules', import.meta.url), 'utf8');
  const izinli = [...kural.matchAll(/keys\(\)\.hasOnly\(\[([\s\S]*?)\]\)/g)].map((m) => new Set([...m[1]!.matchAll(/'(\w+)'/g)].map((x) => x[1]!)));
  const bul = (...a: string[]) => izinli.find((s) => a.every((x) => s.has(x)))!;
  const depo = new BellekDepo();
  const d = await ac(depo);
  await ornekDoldur(d);
  const tur = { dukkan: bul('adres'), cihaz: bul('masraflar'), kisi: bul('ad', 'telefon', 'id'), hareket: bul('kisiId', 'tip') };
  for (const k of await depo.yukle()) {
    for (const a of Object.keys(k.veri)) expect(tur[k.tur].has(a), `${k.tur}.${a}`).toBe(true);
    if (k.tur === 'cihaz' && k.veri.satis) for (const a of Object.keys(k.veri.satis)) expect(bul('pesin').has(a), `satis.${a}`).toBe(true);
    if (k.tur !== 'dukkan') expect(k.veri.id).toMatch(/^[A-Za-z0-9]{20}$/);
  }
  expect(new Set(Array.from({ length: 1000 }, yeniId)).size).toBe(1000);
});

test('5.000 cihaz bir saniyede açılır, sınırdan fazlası alınmaz', async () => {
  const depo = new BellekDepo();
  await depo.yaz(Array.from({ length: 5000 }, (_, i) => ({
    tur: 'cihaz' as const,
    veri: { id: `c${i}`, imei: ornekImei(i + 1), model: `Model ${i}`, alis: 1000000, alisTarih: bugun, aciklama: '', saticiAd: '', saticiTel: '', tutanak: false, masraflar: [], iadeler: [] } satisfies Cihaz,
  })));
  const t = performance.now();
  const d = await ac(depo);
  expect(d.stok.reduce((a, c) => a + maliyet(c), 0)).toBe(5000 * 1000000);
  expect(performance.now() - t).toBeLessThan(1000);
  await expect(d.alisYap(taslak(6000))).rejects.toThrow('sınırı doldu');
});
