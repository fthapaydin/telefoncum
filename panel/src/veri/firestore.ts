import {
  collection, doc, onSnapshot, orderBy, query, runTransaction, serverTimestamp, Timestamp, where,
  type DocumentData, type Firestore, type FirestoreError,
} from 'firebase/firestore';
import { ayniVeri, birlestir, Catisma, type Veri } from './birlestir';
import { KotaDoldu, OturumBitti, Red, type Sunucu } from './esitle';
import { anahtar, type Imlec, type Is, type SunucuKaydi, type Tur } from './yerel';

const koleksiyon = { cihaz: 'cihazlar', kisi: 'kisiler', hareket: 'hareketler' } as const;
type Coklu = keyof typeof koleksiyon;
const sinirlar: Record<Coklu, [number, string]> = {
  cihaz: [5000, 'Cihaz sınırı doldu (5.000).'], kisi: [2000, 'Kişi sınırı doldu (2.000).'], hareket: [20000, 'Veresiye hareketi sınırı doldu (20.000).'],
};
/** Sunucu saati yazma sırasıyla birebir gitmez; son iki dakika yeniden istenir. */
const PAY = 120_000;

const soy = (d: DocumentData): Veri => { const { guncellendi: _, ...v } = d; return v; };

export class FirestoreSunucu implements Sunucu {
  constructor(private db: Firestore, private uid: string) {}

  private belge(tur: Tur, id: string) {
    const kok = doc(this.db, 'dukkanlar', this.uid);
    return tur === 'dukkan' ? kok : doc(kok, koleksiyon[tur], id);
  }

  /**
   * İki cihaz aynı anda yazınca kurallar eski sayaca bakıp "izin yok" der;
   * güncel hâl okununca geçer. Ancak üst üste reddedilen iş gerçekten yanlıştır.
   */
  async gonder(is: Is) {
    for (let deneme = 1; ; deneme++) {
      try {
        return await this.dene(is);
      } catch (h) {
        const son = cevir(h, is);
        if (!(son instanceof Red) || deneme === 5) throw son;
        await new Promise((r) => setTimeout(r, deneme * 150 + Math.random() * 300));
      }
    }
  }

  private dene(is: Is) {
    return runTransaction(this.db, async (t) => {
      const kalemler = await Promise.all(is.kalemler.map(async (k) => ({ k, s: await t.get(this.belge(k.tur, k.id)) })));
      const yeniTurler = [...new Set(kalemler.filter(({ k, s }) => !s.exists() && k.yeni && !k.eski && k.tur !== 'dukkan').map(({ k }) => k.tur as Coklu))];
      const sayaclar = new Map(await Promise.all(yeniTurler.map(async (tur) => {
        const ref = doc(this.db, 'dukkanlar', this.uid, 'sayac', koleksiyon[tur]);
        return [tur, { ref, n: ((await t.get(ref)).data()?.n as number | undefined) ?? 0 }] as [Coklu, { ref: typeof ref; n: number }];
      })));
      const kayitlar: SunucuKaydi[] = [];
      const silinen: string[] = [];
      for (const { k, s } of kalemler) {
        const ref = this.belge(k.tur, k.id);
        if (!k.yeni) {
          silinen.push(anahtar(k.tur, k.id));
          if (s.exists()) t.delete(ref);
          continue;
        }
        const once = s.exists() ? soy(s.data()) : null;
        const son = birlestir(k.eski, k.yeni, once);
        kayitlar.push({ tur: k.tur, id: k.id, veri: son });
        if (once && ayniVeri(once, son)) continue;
        t.set(ref, { ...son, guncellendi: serverTimestamp() });
        if (!once && k.tur !== 'dukkan') {
          const y = sayaclar.get(k.tur)!;
          const [enCok, dolu] = sinirlar[k.tur];
          if (y.n >= enCok) throw new Catisma(dolu);
          t.set(y.ref, { n: ++y.n, son: k.id });
        }
      }
      return { kayitlar, silinen };
    });
  }

  dinle(imlec: Imlec, geldi: Parameters<Sunucu['dinle']>[1], baglanti: (v: boolean) => void, ilk: () => void, hata: (h: Error) => void) {
    const alinan = new Set<Tur>();
    const alindi = (tur: Tur, onbellek: boolean) => {
      if (onbellek || alinan.has(tur)) return;
      alinan.add(tur);
      // Hazır demeden önce o anda gelenler işlenmiş olsun.
      if (alinan.size === 4) queueMicrotask(ilk);
    };
    const h = (e: FirestoreError) => hata(cevir(e));
    const kok = this.belge('dukkan', 'dukkan');
    const kapatlar = [
      onSnapshot(kok, { includeMetadataChanges: true }, (s) => {
        if (s.exists() && !s.metadata.hasPendingWrites) geldi({ kayitlar: [{ tur: 'dukkan', id: 'dukkan', veri: soy(s.data()) }], silinen: [], imlec: {} });
        alindi('dukkan', s.metadata.fromCache);
        baglanti(!s.metadata.fromCache);
      }, h),
      ...(Object.keys(koleksiyon) as Coklu[]).map((tur) =>
        onSnapshot(
          query(collection(kok, koleksiyon[tur]), where('guncellendi', '>', Timestamp.fromMillis(Math.max(0, (imlec[tur] ?? 0) - PAY))), orderBy('guncellendi')),
          { includeMetadataChanges: true },
          (s) => {
            const kayitlar: SunucuKaydi[] = [];
            const silinen: string[] = [];
            let son = 0;
            for (const d of s.docChanges()) {
              if (d.type === 'removed') { silinen.push(anahtar(tur, d.doc.id)); continue; }
              const v = d.doc.data();
              kayitlar.push({ tur, id: d.doc.id, veri: soy(v) });
              son = Math.max(son, (v.guncellendi as Timestamp | null)?.toMillis() ?? 0);
            }
            if (kayitlar.length + silinen.length) geldi({ kayitlar, silinen, imlec: son ? { [tur]: son } : {} });
            alindi(tur, s.metadata.fromCache);
          }, h),
      ),
    ];
    return () => kapatlar.forEach((k) => k());
  }
}

function cevir(h: unknown, is?: Is): Error {
  if (h instanceof Catisma) return h;
  const kod = (h as FirestoreError).code;
  if (kod === 'unauthenticated') return new OturumBitti();
  if (kod === 'resource-exhausted') return new KotaDoldu();
  if (kod === 'permission-denied' || kod === 'invalid-argument') {
    const gun = 86400000;
    const ileri = is?.kalemler.some(({ yeni }) => [yeni?.tarih, yeni?.alisTarih, (yeni?.satis as Veri | undefined)?.tarih].some((t) => typeof t === 'number' && t > Date.now() + gun));
    return new Red(ileri ? 'Kaydın tarihi ileride. Cihazın saatini düzeltip yeniden girin.' : 'Sunucu bu kaydı kabul etmedi. Bilgileri kontrol edip yeniden girin.');
  }
  return h as Error;
}
