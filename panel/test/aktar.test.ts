import { expect, test } from 'vitest';
import { cihazTablosu, csvMetni, csvYaz, metinTablosu, onizle, tutarMetni } from '../src/veri/aktar';
import { BellekDepo } from '../src/veri/depo';
import { bosAlis, Defter } from '../src/veri/defter';
import { ornekImei } from '../src/veri/ornek';

const simdi = new Date(2026, 11, 25, 15).getTime();
const ac = () => new Defter(new BellekDepo(), () => simdi);

test('W-5 Excel\'den kopyalanan tablo okunur, hatalı satır nedeniyle ayrılır', async () => {
  const d = ac();
  await d.alisYap({ ...bosAlis(), kimlik: ornekImei(9), model: 'iPhone 11', alis: '5.000' });
  const s = [
    'IMEI\tMarka\tModel\tHafıza\tRenk\tAlış Fiyatı\tSatış Fiyatı\tTarih\tPil Sağlığı',
    `${ornekImei(1)}\tSamsung\tGalaxy S23\t256\tYeşil\t19.400 TL\t24.500,50\t12.11.2026\t%91`,
    `${ornekImei(2)}\tXiaomi\tMi 99\t128gb\t\t5600\t\t\t`,
    `490154203237519\tApple\tiPhone 12\t\t\t100\t\t\t`,
    `${ornekImei(1)}\tApple\tiPhone 12\t\t\t\t\t31.02.2026\t`,
    `${ornekImei(9)}\tApple\tiPhone 12\t\t\t100\t\t\t`,
    '\t\t\t\t\t\t\t\t',
    'RFAW6000001\tSamsung\tGalaxy Watch6\t\t\t3400\t\t\t',
  ].join('\r\n');
  const o = onizle(metinTablosu(s), d);
  expect(o.satirlar.map((x) => [x.no, x.hatalar])).toEqual([
    [2, []],
    [3, []],
    [4, ['Bu IMEI hatalı. Rakamları kontrol edin.']],
    [5, ['Alış fiyatı yazın.', 'Tarih 25.12.2026 gibi yazılmalı.', '2. satırla aynı numara.']],
    [6, ['Bu IMEI stokta kayıtlı.']],
    [8, []],
  ]);
  const dogru = o.satirlar.filter((x) => !x.hatalar.length);
  expect(await d.topluAl(dogru.map((x) => x.girdi))).toBe(3);
  expect(d.stoktaki(ornekImei(1))).toMatchObject({ model: 'Galaxy S23', hafiza: '256 GB', renk: 'Yeşil', pil: 91, alis: 1940000, etiket: 2450050 });
  expect(new Date(d.stoktaki(ornekImei(1))!.alisTarih).getDate()).toBe(12);
  expect(d.stoktaki(ornekImei(2))).toMatchObject({ model: 'Xiaomi Mi 99', hafiza: '128 GB' });
  expect(d.stoktaki('RFAW6000001')).toMatchObject({ seri: 'RFAW6000001', alis: 340000 });
});

test('W-5 .xlsx hücreleri sayı ve tarih olarak gelir', () => {
  const o = onizle([
    ['imei', 'model', 'alış', 'pil', 'alış tarihi'],
    [Number(ornekImei(1)), 'iPhone 13', 19500.5, 0.87, new Date(Date.UTC(2026, 11, 1))],
    ['3,50000E+14', 'iPhone 13', 100, null, null],
  ], ac());
  expect(o.satirlar[0]!.hatalar).toEqual([]);
  expect(o.satirlar[0]!.girdi).toMatchObject({ kimlik: ornekImei(1), alis: '19.500,50', pil: '87' });
  expect(new Date(o.satirlar[0]!.girdi.tarih!).getDate()).toBe(1);
  expect(o.satirlar[1]!.hatalar[0]).toContain('yuvarlamış');
});

test('W-5 zorunlu sütun yoksa söylenir; hatalı liste hiçbir şey yazmaz', async () => {
  expect(onizle([['Ad', 'Fiyat'], ['x', 1]], ac()).eksik).toEqual(['IMEI', 'Model', 'Alış fiyatı']);
  expect(onizle([], ac()).eksik.length).toBe(3);
  const d = ac();
  const g = (no: number, alis: string) => ({ ...bosAlis(), kimlik: ornekImei(no), model: 'iPhone 11', alis });
  await expect(d.topluAl([g(1, '100'), g(2, '')])).rejects.toThrow('Alış fiyatı');
  await expect(d.topluAl([g(1, '100'), g(1, '100')])).rejects.toThrow('iki kez');
  expect(d.cihazlar.length).toBe(0);
});

test('tutar yazımları', () => {
  for (const [a, b] of [['12.500', '12.500'], ['12.500,50 ₺', '12.500,50'], ['12500.5', '12.500,50'], ['12,500.75', '12.500,75'], [12500, '12.500'], [-5, '-5'], ['', '']] as const) {
    expect(tutarMetni(a), String(a)).toBe(b);
  }
});

test('O-4 verilen tablo geri alınabilir; formül ve ayraç güvenli', async () => {
  const d = ac();
  await d.alisYap({ ...bosAlis(), kimlik: ornekImei(1), model: '=HYPERLINK("x")', hafiza: '128 GB', alis: '12.500,50', aciklama: 'kutu; şarj "yok"\nçizik' });
  const s = csvYaz(cihazTablosu(d.cihazlar));
  expect(s).toContain(`"=""${ornekImei(1)}"""`);
  expect(s).toContain("'=HYPERLINK");
  const o = onizle(metinTablosu(s), ac());
  expect(o.satirlar[0]!.hatalar).toEqual([]);
  expect(o.satirlar[0]!.girdi).toMatchObject({ kimlik: ornekImei(1), alis: '12.500,50', aciklama: 'kutu; şarj "yok"\nçizik' });
  expect(csvMetni(new Uint8Array([0xde, 0x61, 0x72, 0x6a]).buffer)).toBe('Şarj');
});

test('W-5 5.000 satır önizleme ve alma kısa sürer', async () => {
  const d = ac();
  const t = performance.now();
  const o = onizle([['IMEI', 'Model', 'Alış'], ...Array.from({ length: 5000 }, (_, i) => [ornekImei(i + 1), 'iPhone 13', 1000])], d);
  await d.topluAl(o.satirlar.map((x) => x.girdi));
  expect(d.cihazlar.length).toBe(5000);
  expect(performance.now() - t).toBeLessThan(5000);
});
