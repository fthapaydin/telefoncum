// Eşitleme senaryoları (specs/05, bölüm 2). Hem sahte sunucuyla hem Firestore
// öykünücüsüyle aynen çalışır.
import { expect, test } from 'vitest';
import { bosAlis, Defter } from '../src/veri/defter';
import { EsitDepo, type Sunucu } from '../src/veri/esitle';
import { ornekImei } from '../src/veri/ornek';
import { BellekYerel } from '../src/veri/yerel';

export interface Baglanti { sunucu: Sunucu; ag: (acik: boolean) => Promise<void> }
const taslak = (no: number, alis = '10.000') => ({ ...bosAlis(), kimlik: ornekImei(no), model: 'iPhone 11', alis });
const nakit = (f: number) => ({ fiyat: f, pesin: f, odeme: 'nakit' as const });

export async function cihazAc(b: Baglanti, yerel = new BellekYerel(), saat: () => number = Date.now) {
  const depo = new EsitDepo(yerel, b.sunucu, saat);
  const d = new Defter(depo, saat);
  depo.degisti = d.disaridan;
  await d.yukle();
  depo.basla();
  return { d, depo, yerel, ag: b.ag };
}
export const olana = async (f: () => void) => {
  const son = Date.now() + 12000;
  for (;;) {
    try { return f(); } catch (h) { if (Date.now() > son) throw h; await new Promise((r) => setTimeout(r, 25)); }
  }
};
const bitti = (x: { depo: EsitDepo }) => olana(() => expect([x.depo.durum.bekleyen, x.depo.durum.hazir]).toEqual([0, true]));
const ozet = (d: Defter) => d.cihazlar.map((c) => JSON.stringify(Object.entries(c).sort())).sort();

/** @param baglan aynı dükkâna bağlanan yeni bir cihaz */
export function senaryolar(baglan: () => Promise<Baglanti>) {
  const kur = async () => {
    const a = await cihazAc(await baglan());
    await olana(() => expect(a.depo.durum.hazir).toBe(true));
    await a.d.dukkanKaydet({ ad: 'Deneme Dükkânı', telefon: '05550000000', adres: '' });
    await bitti(a);
    const b = await cihazAc(await baglan());
    await olana(() => expect(b.d.dukkan?.ad).toBe('Deneme Dükkânı'));
    return { a, b };
  };

  test('W-1 birinde girilen alış, satış ve veresiye diğerinde görünür', async () => {
    const { a, b } = await kur();
    const c = await a.d.alisYap(taslak(1));
    await olana(() => expect(b.d.cihaz(c.id)?.alis).toBe(1000000));
    await b.d.sat(c.id, { fiyat: 1500000, pesin: 500000, odeme: 'nakit', kisiAd: 'Ali Can', takas: { kimlik: ornekImei(2), model: 'Galaxy S21', tutar: 300000 } });
    await olana(() => expect([a.d.cihaz(c.id)?.satis?.fiyat, a.d.stok.length, a.d.alacaklar[0]?.kalan]).toEqual([1500000, 1, 700000]));
    await a.d.tahsilat(a.d.kisiler[0]!.id, 200000);
    await olana(() => expect(b.d.alacaklar[0]?.kalan).toBe(500000));
    await bitti(a); await bitti(b);
    expect(ozet(a.d)).toEqual(ozet(b.d));
    a.depo.durdur(); b.depo.durdur();
  });

  test('H-3 internetsiz 20 kayıt, uygulama kapanıp açılır, hepsi bir kez gider', async () => {
    const { a, b } = await kur();
    await a.ag(false);
    for (let i = 1; i <= 20; i++) await a.d.alisYap(taslak(i));
    await a.d.sat(a.d.stok[0]!.id, nakit(1200000));
    expect(a.depo.durum.bekleyen).toBe(21);
    a.depo.durdur();
    // Aynı bilgisayarda yeniden açılır; bu kez internet var.
    const a2 = await cihazAc(await baglan(), a.yerel);
    expect([a2.d.cihazlar.length, a2.d.stok.length]).toEqual([20, 19]);
    await bitti(a2);
    await olana(() => expect([b.d.cihazlar.length, b.d.stok.length]).toEqual([20, 19]));
    expect(ozet(a2.d)).toEqual(ozet(b.d));
    a2.depo.durdur(); b.depo.durdur();
  });

  test('G-9, H-4 iki cihaz internetsiz aynı telefonu satar: biri kalır, diğeri nedeniyle listede durur', async () => {
    const { a, b } = await kur();
    const c = await a.d.alisYap(taslak(1));
    await olana(() => expect(b.d.cihaz(c.id)).toBeTruthy());
    await a.ag(false);
    await a.d.sat(c.id, { fiyat: 1500000, pesin: 0, odeme: 'nakit', kisiAd: 'Geç Kalan' });
    await b.d.sat(c.id, nakit(1300000));
    await bitti(b);
    await a.ag(true);
    await a.depo.gonder();
    await olana(() => expect(a.depo.durum.reddedilen.map((i) => i.red)).toEqual(['Bu telefon başka bir cihazdan satılmış.']));
    // Reddedilen satışın borcu ve müşterisi de ortada kalmaz.
    await olana(() => expect([a.d.cihaz(c.id)?.satis?.fiyat, a.d.alacaklar.length, a.d.kisiler.length]).toEqual([1300000, 0, 0]));
    // Listede kalır, uygulama yeniden açılınca da durur.
    a.depo.durdur();
    const a2 = await cihazAc(await baglan(), a.yerel);
    expect(a2.depo.durum.reddedilen.length).toBe(1);
    await a2.depo.redSil(a2.depo.durum.reddedilen[0]!.no);
    expect(a2.depo.durum.reddedilen.length).toBe(0);
    a2.depo.durdur(); b.depo.durdur();
  });

  test('V-3 iki cihazdan aynı kişiye tahsilat ve aynı cihaza masraf: hepsi durur', async () => {
    const { a, b } = await kur();
    const c = await a.d.alisYap(taslak(1));
    await a.d.sat(c.id, { fiyat: 1500000, pesin: 0, odeme: 'nakit', kisiAd: 'Ali Can' });
    const c2 = await a.d.alisYap(taslak(2));
    await olana(() => expect([b.d.alacaklar.length, !!b.d.cihaz(c2.id)]).toEqual([1, true]));
    const k = b.d.kisiler[0]!.id;
    await a.ag(false); await b.ag(false);
    await a.d.tahsilat(k, 100000); await b.d.tahsilat(k, 200000);
    await a.d.masrafEkle(c2.id, 'Ekran', 50000); await b.d.masrafEkle(c2.id, 'Kargo', 10000);
    await a.d.cihazDuzelt(c2.id, { etiket: 1900000 }); await b.d.cihazDuzelt(c2.id, { renk: 'Mavi' });
    await a.ag(true); await b.ag(true);
    void a.depo.gonder(); void b.depo.gonder();
    await bitti(a); await bitti(b);
    for (const x of [a, b]) {
      await olana(() => {
        expect(x.d.kalan(k)).toBe(1200000);
        expect(x.d.cihaz(c2.id)!.masraflar.map((m) => m.ad).sort()).toEqual(['Ekran', 'Kargo']);
        expect(x.d.cihaz(c2.id)).toMatchObject({ etiket: 1900000, renk: 'Mavi' });
      });
    }
    a.depo.durdur(); b.depo.durdur();
  });

  test('W-5 toplu alış tek tek gider, iade ve silme diğer cihaza geçer', async () => {
    const { a, b } = await kur();
    await b.d.topluAl([1, 2, 3, 4, 5].map((n) => taslak(n)));
    await bitti(b);
    await olana(() => expect(a.d.stok.length).toBe(5));
    const [x, y] = a.d.stok;
    await a.d.sat(x!.id, nakit(1200000));
    await a.d.iade(x!.id);
    await a.d.sil(y!.id);
    await bitti(a);
    await olana(() => expect([b.d.stok.length, b.d.cop.length, b.d.cihaz(x!.id)?.iadeler.length]).toEqual([4, 1, 1]));
    a.depo.durdur(); b.depo.durdur();
  });
}
