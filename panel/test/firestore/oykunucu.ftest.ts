// Gerçek FirestoreSunucu, gerçek kurallar. Çalıştırma: npm run test:firestore
import { deleteApp, initializeApp, type FirebaseApp } from 'firebase/app';
import { connectFirestoreEmulator, disableNetwork, doc, enableNetwork, getDoc, initializeFirestore, memoryLocalCache, setLogLevel } from 'firebase/firestore';
import { afterEach, beforeEach, describe, expect, test } from 'vitest';
import { bosAlis } from '../../src/veri/defter';
import { FirestoreSunucu } from '../../src/veri/firestore';
import { ornekImei } from '../../src/veri/ornek';
import { cihazAc, olana, senaryolar } from '../senaryolar';

setLogLevel('silent');
let uid = '';
let no = 0;
const acik: FirebaseApp[] = [];
beforeEach(() => { uid = `dukkan${Date.now()}${no++}`; });
afterEach(async () => { await Promise.all(acik.splice(0).map((a) => deleteApp(a))); });

function vt() {
  const app = initializeApp({ projectId: 'demo-telefoncum', apiKey: 'x' }, `a${no++}`);
  acik.push(app);
  const db = initializeFirestore(app, { localCache: memoryLocalCache() });
  connectFirestoreEmulator(db, '127.0.0.1', 8181, { mockUserToken: { sub: uid, user_id: uid } });
  return db;
}
const baglan = async () => {
  const db = vt();
  const s = new FirestoreSunucu(db, uid);
  let acik = true;
  // disableNetwork yalnızca dinlemeyi keser, işlem yine gider; kesinti burada tamamlanır.
  const gonder = s.gonder.bind(s);
  s.gonder = (is) => (acik ? gonder(is) : Promise.reject(new Error('internet yok')));
  return { sunucu: s, ag: async (v: boolean) => { acik = v; await (v ? enableNetwork(db) : disableNetwork(db)); } };
};
describe('Firestore öykünücüsüyle', () => senaryolar(baglan));

test('G-3 sunucunun kabul etmediği kayıt nedeniyle listede kalır, sayaç bozulmaz', async () => {
  let kayma = 0;
  const x = await cihazAc(await baglan(), undefined, () => Date.now() + kayma);
  await olana(() => expect(x.depo.durum.hazir).toBe(true));
  await x.d.dukkanKaydet({ ad: 'Deneme', telefon: '05550000000', adres: '' });
  const t = (n: number) => ({ ...bosAlis(), kimlik: ornekImei(n), model: 'iPhone 11', alis: '10.000' });
  kayma = 3 * 86400000; // Bilgisayarın saati üç gün ileride.
  await x.d.alisYap(t(1));
  await olana(() => expect(x.depo.durum.reddedilen[0]?.red).toContain('tarihi ileride'));
  expect(x.d.cihazlar.length).toBe(0);
  kayma = 0;
  const c = await x.d.alisYap(t(1));
  await olana(() => expect(x.depo.durum.bekleyen).toBe(0));
  const s = await getDoc(doc(vt(), 'dukkanlar', uid, 'sayac', 'cihazlar'));
  expect(s.data()).toEqual({ n: 1, son: c.id });
  x.depo.durdur();
});
