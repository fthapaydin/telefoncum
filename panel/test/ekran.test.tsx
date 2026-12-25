// @vitest-environment jsdom
import { act, cleanup, fireEvent, render, screen, within } from '@testing-library/react';
import userEvent from '@testing-library/user-event';
import { afterEach, beforeEach, expect, test, vi } from 'vitest';
import { App } from '../src/App';
import { OrtamSaglayici } from '../src/baglam';
import { para, paraIsaretli } from '../src/cekirdek/bicim';
import { kar, karFiyatla, maliyet } from '../src/cekirdek/hesap';
import { stokta } from '../src/cekirdek/kayitlar';
import { BellekDepo } from '../src/veri/depo';
import { Defter } from '../src/veri/defter';
import { ornekDoldur, ornekImei } from '../src/veri/ornek';

const bugun = new Date(2026, 11, 25, 15).getTime();

beforeEach(() => {
  localStorage.clear();
  location.hash = '';
  vi.stubGlobal('ResizeObserver', class { observe() {} disconnect() {} });
  // jsdom pencereyi (dialog) bilmez.
  HTMLDialogElement.prototype.showModal = function () { this.open = true; };
  HTMLDialogElement.prototype.close = function () { this.open = false; };
});
afterEach(cleanup);

async function baslat(dolu = true) {
  const d = new Defter(new BellekDepo(), () => bugun);
  if (dolu) await ornekDoldur(d);
  else await d.dukkanKaydet({ ad: 'Boş Dükkân', telefon: '05550000000', adres: '' });
  render(<OrtamSaglayici d={d} ornek cikis={async () => {}}><App /></OrtamSaglayici>);
  return { d, u: userEvent.setup() };
}
const git = async (yol: string) => { await act(async () => { location.hash = yol; dispatchEvent(new HashChangeEvent('hashchange')); }); };

test('W-4 okuyucuyla alış, klavyeyle kayıt, aynı barkodla açma, satış ve tahsilat', async () => {
  const { d, u } = await baslat(false);
  const imei = ornekImei(700);
  // Hiçbir kutuda değilken okutulur.
  document.body.focus();
  await u.keyboard(`${imei}{Enter}`);
  expect(location.hash).toBe('#/alis');
  expect(screen.getByLabelText<HTMLInputElement>('IMEI').value).toBe(imei);
  expect(document.activeElement).toBe(screen.getByLabelText('Model'));
  await u.keyboard('iphone 13{ArrowDown}{Enter}');
  await u.click(screen.getByLabelText('256 GB'));
  await u.click(screen.getByLabelText('Pembe'));
  await u.type(screen.getByLabelText('Alış fiyatı'), '20000{Enter}');
  expect(document.activeElement).toBe(screen.getByLabelText(/^Etiket fiyatı/));
  await u.keyboard('27000{Control>}{Enter}{/Control}');
  const c = d.stok[0]!;
  expect(c).toMatchObject({ imei, model: 'iPhone 13', hafiza: '256 GB', renk: 'Pembe', alis: 2000000, etiket: 2700000 });

  await git('#/ozet');
  await u.keyboard(`{F2}${imei}{Enter}`);
  expect(location.hash).toBe(`#/stok/${c.id}`);
  await u.click(screen.getByRole('button', { name: 'Sat' }));
  await u.click(screen.getByRole('switch', { name: 'Veresiye' }));
  await u.click(screen.getByRole('button', { name: 'Satışı kaydet' }));
  expect(screen.getByText('Müşterinin adı yazın.')).toBeTruthy();
  await u.type(screen.getByLabelText('Şimdi alınan'), '10000');
  await u.type(screen.getByLabelText('Müşterinin adı'), 'Ali Can');
  await u.click(screen.getByRole('button', { name: 'Satışı kaydet' }));
  expect([kar(d.cihaz(c.id)!), d.alacaklar[0]!.kalan]).toEqual([700000, 1700000]);

  await git(`#/veresiye/${d.kisiler[0]!.id}`);
  await u.click(screen.getByRole('button', { name: 'Tahsilat gir' }));
  await u.type(screen.getByLabelText('Alınan para', { selector: 'input' }), '18000{Enter}');
  expect(screen.getByText(/Kalan borç 17.000 ₺/)).toBeTruthy();
  await u.clear(screen.getByLabelText('Alınan para', { selector: 'input' }));
  await u.type(screen.getByLabelText('Alınan para', { selector: 'input' }), '5000{Enter}');
  expect(d.alacaklar[0]!.kalan).toBe(1200000);
});

test('H-5, W-9 müşteri yanımda: alış, kâr, borç ve bekleme süresi hiçbir ekranda yazmaz', async () => {
  const { d, u } = await baslat();
  await u.click(screen.getByRole('button', { name: /Müşteri yanımda/ }));
  expect(localStorage.getItem('musteri_yanimda')).toBe('1');
  const yasak = new Set([
    para(d.stoktakiPara), paraIsaretli(d.ozet(new Date(bugun)).netKar),
    ...d.alacaklar.flatMap((a) => [para(a.kalan), a.kisi.ad]),
    ...d.cihazlar.flatMap((c) => [para(c.alis), para(maliyet(c)), ...(c.etiket ? [paraIsaretli(karFiyatla(c, c.etiket))] : [])]),
  ]);
  const denetle = (yer: string) => {
    const y = document.querySelector('main')!.textContent!;
    for (const s of yasak) expect(y.includes(s), `${yer}: ${s}`).toBe(false);
    expect(y, yer).not.toMatch(/gündür|bekleyen|\d+ gün/);
  };
  for (const s of ['ozet', 'stok', 'stok//satilan', 'stok//bekleyen', 'veresiye', `veresiye/${d.kisiler[0]!.id}`, 'dukkanim', 'aktar', 'alis']) {
    await git(`#/${s}`);
    denetle(s);
  }
  for (const c of d.cihazlar) {
    await git(`#/stok/${c.id}`);
    denetle(`kart ${c.model}`);
    if (stokta(c)) { await git(`#/sat/${c.id}`); denetle(`satış ${c.model}`); }
  }
  // Satılmış cihaz okutulunca kaydı müşteriye açılmaz.
  const satilan = d.cihazlar.find((c) => c.satis)!;
  await git('#/stok');
  await u.keyboard(`{F2}${satilan.imei}{Enter}`);
  expect(location.hash).toBe('#/stok');
});

test('H-2 örnek dükkân ekrandan boşaltılır ve baştan dolar', async () => {
  const { d, u } = await baslat();
  await git('#/dukkanim');
  for (const [ad, onay, n] of [['Boş dükkânla dene', 'Kayıtları boşalt', 0], ['Baştan doldur', 'Baştan doldur', 13]] as const) {
    await u.click(screen.getByRole('button', { name: ad }));
    await u.click(within(screen.getByRole('dialog')).getByRole('button', { name: onay }));
    await vi.waitFor(() => expect(d.cihazlar.length).toBe(n));
    expect(await screen.findByLabelText<HTMLInputElement>('Dükkân adı')).toHaveProperty('value', 'Yıldız İletişim');
    expect(screen.queryByText(/açılamadı/)).toBeNull();
  }
});

test('W-3 tablo sıralanır, ok tuşuyla gezilir, arama Türkçe harfe takılmaz', async () => {
  const { d, u } = await baslat();
  await git('#/stok');
  const satirlar = () => within(screen.getByRole('table')).getAllByRole('row').slice(1).map((r) => r.querySelector('b')!.textContent);
  expect(satirlar().length).toBe(8);
  await u.click(screen.getByRole('button', { name: 'Etiket' }));
  expect(satirlar()[0]).toContain('iPhone 14 Pro');
  // Fiyatı olmayanlar iki yönde de sonda kalır.
  await u.click(screen.getByRole('button', { name: 'Etiket' }));
  expect(satirlar()[0]).toContain('Galaxy Watch');
  expect(satirlar().slice(-2).every((s) => /iPhone 1[12]/.test(s!))).toBe(true);
  const tablo = screen.getByRole('region', { name: 'Cihazlar' });
  fireEvent.keyDown(tablo, { key: 'ArrowDown' });
  expect(location.hash).toBe(`#/stok/${d.stok.find((c) => c.model === 'Galaxy Watch 6')!.id}`);
  await u.type(screen.getByLabelText('IMEI okutun veya model arayın'), 'GUMUS');
  expect(satirlar()).toEqual(['Galaxy Watch 6']);
});

test('H-4, W-7 gönderilemeyen alış nedeniyle görünür, "Düzelt" formu dolu açar', async () => {
  const { EsitDepo, Red } = await import('../src/veri/esitle');
  const { BellekYerel } = await import('../src/veri/yerel');
  let reddet = false;
  const e = new EsitDepo(new BellekYerel(), {
    async gonder(is) {
      if (reddet && is.kalemler[0]!.tur === 'cihaz') throw new Red('Kaydın tarihi ileride.');
      return { kayitlar: is.kalemler.map((k) => ({ tur: k.tur, id: k.id, veri: k.yeni! })), silinen: [] };
    },
    dinle(_, __, baglanti, ilk) { queueMicrotask(() => { ilk(); baglanti(true); }); return () => {}; },
  }, () => bugun);
  const d = new Defter(e, () => bugun);
  e.degisti = d.disaridan;
  await d.yukle();
  e.basla();
  await d.dukkanKaydet({ ad: 'Deneme', telefon: '05550000000', adres: '' });
  render(<OrtamSaglayici d={d} ornek={false} esit={e} cikis={async () => {}}><App /></OrtamSaglayici>);
  const u = userEvent.setup();
  expect(await screen.findByRole('button', { name: 'Eşitleme: Eşitlendi' })).toBeTruthy();
  reddet = true;
  await act(() => d.alisYap({ seriIle: false, kimlik: ornekImei(5), model: 'iPhone 13', hafiza: '128 GB', renk: '', pil: '', alis: '12.500', etiket: '', saticiAd: '', saticiTel: '', aciklama: '' }));
  await u.click(await screen.findByRole('button', { name: 'Eşitleme: 1 kayıt gönderilemedi' }));
  expect(screen.getByText(/Alış: iPhone 13 128.GB, 12.500 ₺/)).toBeTruthy();
  expect(screen.getByText('Kaydın tarihi ileride.')).toBeTruthy();
  reddet = false;
  await u.click(screen.getByRole('button', { name: 'Düzelt' }));
  expect([screen.getByLabelText<HTMLInputElement>('IMEI').value, screen.getByLabelText<HTMLInputElement>('Alış fiyatı').value]).toEqual([ornekImei(5), '12.500']);
  await u.click(screen.getByRole('button', { name: 'Alışı kaydet' }));
  expect(await screen.findByRole('button', { name: 'Eşitleme: Eşitlendi' })).toBeTruthy();
  expect(d.stok.length).toBe(1);
  // Müşteri kaç kaydın beklediğini görmez.
  await u.click(screen.getByRole('button', { name: /Müşteri yanımda/ }));
  expect(screen.queryByRole('button', { name: /Eşitleme/ })).toBeNull();
});
