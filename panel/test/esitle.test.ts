import { readFileSync } from 'node:fs';
import { beforeEach, describe, expect, test } from 'vitest';
import { birlestir, Catisma, type Veri } from '../src/veri/birlestir';
import { KotaDoldu, Red, type Gelen, type Sunucu } from '../src/veri/esitle';
import { bosAlis } from '../src/veri/defter';
import { ornekImei } from '../src/veri/ornek';
import { anahtar, type Is, type SunucuKaydi } from '../src/veri/yerel';
import { cihazAc, olana, senaryolar, type Baglanti } from './senaryolar';

const { ornekler } = JSON.parse(readFileSync(new URL('../../specs/ornekler/birlestirme.json', import.meta.url), 'utf8'));
describe('birleştirme örnekleri (telefonla ortak)', () => {
  for (const o of ornekler) {
    test(o.ad, () => {
      const f = () => birlestir(o.eski, o.yeni, o.sunucu);
      if (o.hata) expect(f).toThrow(new Catisma(o.hata));
      else expect(f()).toEqual(o.beklenen);
    });
  }
});

/** Bellekte, tek işlemlik sahte sunucu. */
class SahteBulut {
  kayit = new Map<string, SunucuKaydi & { an: number }>();
  an = 1000;
  bagli = new Set<(l: SunucuKaydi[], silinen: string[]) => void>();
  yazma = 0;
  /** Sıradaki gönderimde olacak şey. */
  aksilik: 'cevapKaybi' | Error | null = null;
}
let bulut: SahteBulut;
beforeEach(() => { bulut = new SahteBulut(); });

async function baglan(): Promise<Baglanti> {
  const b = bulut;
  let acik = true;
  let baglantiya: ((v: boolean) => void) | undefined;
  const kacan: [SunucuKaydi[], string[]][] = [];
  let ver: ((l: SunucuKaydi[], s: string[]) => void) | undefined;
  const sunucu: Sunucu = {
    async gonder(is: Is) {
      await new Promise((r) => setTimeout(r, 1));
      if (!acik) throw new Error('internet yok');
      const ak = b.aksilik;
      b.aksilik = null;
      if (ak instanceof Error) throw ak;
      const kayitlar: SunucuKaydi[] = [], silinen: string[] = [];
      for (const k of is.kalemler) {
        const a = anahtar(k.tur, k.id);
        if (!k.yeni) silinen.push(a);
        else kayitlar.push({ tur: k.tur, id: k.id, veri: birlestir(k.eski, k.yeni, (b.kayit.get(a)?.veri as Veri) ?? null) });
      }
      b.an++; b.yazma++;
      kayitlar.forEach((r) => b.kayit.set(anahtar(r.tur, r.id), { ...r, an: b.an }));
      silinen.forEach((a) => b.kayit.delete(a));
      b.bagli.forEach((f) => f(kayitlar, silinen));
      if (ak) throw new Error('cevap gelmedi');
      return { kayitlar, silinen };
    },
    dinle(imlec, geldi, baglanti, ilk) {
      baglantiya = baglanti;
      const g = (l: SunucuKaydi[], s: string[]): Gelen => ({ kayitlar: l, silinen: s, imlec: { cihaz: b.an, kisi: b.an, hareket: b.an } });
      ver = (l, s) => { if (acik) geldi(g(l, s)); else kacan.push([l, s]); };
      b.bagli.add(ver);
      queueMicrotask(() => {
        const l = [...b.kayit.values()].filter((r) => r.an > ((r.tur === 'dukkan' ? 0 : imlec[r.tur]) ?? 0));
        if (l.length) geldi(g(l, []));
        ilk(); baglanti(true);
      });
      return () => { b.bagli.delete(ver!); };
    },
  };
  return { sunucu, ag: async (v) => { acik = v; if (v) for (const [l, s] of kacan.splice(0)) ver!(l, s); baglantiya?.(v); } };
}
describe('sahte sunucuyla', () => senaryolar(baglan));

const taslak = (no: number) => ({ ...bosAlis(), kimlik: ornekImei(no), model: 'iPhone 11', alis: '10.000' });
const ac = async () => {
  const x = await cihazAc(await baglan());
  await x.d.dukkanKaydet({ ad: 'Deneme', telefon: '05550000000', adres: '' });
  await olana(() => expect(x.depo.durum).toMatchObject({ bekleyen: 0, bagli: true }));
  return x;
};

test('sunucu yazdı ama cevap gelmedi: yeniden gidince ikinci kayıt açılmaz', async () => {
  const x = await ac();
  bulut.aksilik = 'cevapKaybi';
  const c = await x.d.alisYap(taslak(1));
  await olana(() => expect(bulut.kayit.has(`cihaz/${c.id}`)).toBe(true));
  await x.depo.gonder();
  await x.d.masrafEkle(c.id, 'Ekran', 5000);
  await x.depo.gonder();
  await olana(() => expect(x.depo.durum.bekleyen).toBe(0));
  expect([...bulut.kayit.keys()].filter((k) => k.startsWith('cihaz/')).length).toBe(1);
  expect((bulut.kayit.get(`cihaz/${c.id}`)!.veri.masraflar as unknown[]).length).toBe(1);
  x.depo.durdur();
});

test('H-4 reddedilen alış ekrandan düşer ama listede durur, sonrakiler gider', async () => {
  const x = await ac();
  await x.ag(false);
  await x.d.alisYap(taslak(1));
  const iki = await x.d.alisYap(taslak(2));
  bulut.aksilik = new Red('Kabul edilmedi.');
  await x.ag(true);
  await olana(() => expect(x.depo.durum).toMatchObject({ bekleyen: 0, reddedilen: [{ red: 'Kabul edilmedi.' }] }));
  expect(x.d.cihazlar.map((c) => c.id)).toEqual([iki.id]);
  // Aynı telefon doğru bilgiyle yeniden girilebilir.
  await x.d.alisYap(taslak(1));
  await olana(() => expect(x.depo.durum.bekleyen).toBe(0));
  expect(x.d.stok.length).toBe(2);
  x.depo.durdur();
});

test('kota dolunca uygulama çalışır, kayıt bekler, sonra gider', async () => {
  const x = await ac();
  bulut.aksilik = new KotaDoldu();
  await x.d.alisYap(taslak(1));
  await olana(() => expect(x.depo.durum).toMatchObject({ bekleyen: 1, sorun: 'kota' }));
  expect(x.d.stok.length).toBe(1);
  await x.depo.gonder();
  expect(x.depo.durum).toMatchObject({ bekleyen: 0, sorun: null });
  x.depo.durdur();
});

test('gönderilirken yapılan yeni değişiklik kaybolmaz', async () => {
  const x = await ac();
  const c = await x.d.alisYap(taslak(1));
  await Promise.all([x.d.cihazDuzelt(c.id, { etiket: 1500000 }), x.d.masrafEkle(c.id, 'Ekran', 5000), x.d.cihazDuzelt(c.id, { renk: 'Mavi' })]);
  await olana(() => expect(x.depo.durum.bekleyen).toBe(0));
  for (const v of [x.d.cihaz(c.id), bulut.kayit.get(`cihaz/${c.id}`)!.veri]) expect(v).toMatchObject({ etiket: 1500000, renk: 'Mavi', masraflar: [{ ad: 'Ekran' }] });
  x.depo.durdur();
});
