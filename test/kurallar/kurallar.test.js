import { readFileSync } from 'node:fs';
import { after, before, beforeEach, test } from 'node:test';
import {
  assertFails, assertSucceeds, initializeTestEnvironment,
} from '@firebase/rules-unit-testing';
import {
  collection, collectionGroup, deleteDoc, doc, getDoc, getDocs,
  serverTimestamp, setDoc, setLogLevel, updateDoc, writeBatch,
} from 'firebase/firestore';

setLogLevel('error');
let env;
before(async () => {
  env = await initializeTestEnvironment({
    projectId: 'demo-telefoncum',
    firestore: {
      host: '127.0.0.1', port: 8181,
      rules: readFileSync(new URL('../../firestore.rules', import.meta.url), 'utf8'),
    },
  });
});
after(() => env.cleanup());
beforeEach(async () => {
  await env.clearFirestore();
  await kurallarsiz((db) => setDoc(doc(db, 'dukkanlar/ali'), { ad: 'Yıldız', telefon: '+905550000000' }));
});

const ali = () => env.authenticatedContext('ali').firestore();
const veli = () => env.authenticatedContext('veli').firestore();
const girissiz = () => env.unauthenticatedContext().firestore();
const no = (n) => `kayit${String(n).padStart(15, '0')}`;
const g = () => ({ guncellendi: serverTimestamp() });

const cihaz = (id, ek = {}) => ({
  id, imei: '490154203237518', model: 'iPhone 13', alis: 1950000, alisTarih: Date.now(),
  aciklama: '', saticiAd: '', saticiTel: '', tutanak: false, masraflar: [], iadeler: [], ...g(), ...ek,
});
const satis = (id, ek = {}) => ({
  id, fiyat: 2490000, pesin: 2490000, takas: 0, odeme: 'nakit', tarih: Date.now(), ...ek,
});
const kisi = (id, ek = {}) => ({ id, ad: 'Ali Can', telefon: '+905550000001', ...g(), ...ek });
const hareket = (id, kisiId, ek = {}) => ({
  id, kisiId, tip: 'borc', tutar: 100000, tarih: Date.now(), ...g(), ...ek,
});

/** Belgeyi ve sayacını aynı toplu yazmada ekler. */
function ekle(db, tur, id, veri, n = 1, uid = 'ali') {
  const b = writeBatch(db);
  b.set(doc(db, `dukkanlar/${uid}/${tur}/${id}`), veri);
  b.set(doc(db, `dukkanlar/${uid}/sayac/${tur}`), { n, son: id });
  return b.commit();
}
function kurallarsiz(f) { return env.withSecurityRulesDisabled((c) => f(c.firestore())); }

test('sahibi dükkânını kurar, cihaz, kişi ve hareket ekler', async () => {
  const db = ali();
  await assertSucceeds(setDoc(doc(db, 'dukkanlar/ali'), { ad: 'Yıldız', telefon: '+905550000000', adres: '', ...g() }));
  await assertSucceeds(ekle(db, 'cihazlar', no(1), cihaz(no(1))));
  await assertSucceeds(ekle(db, 'cihazlar', no(2), cihaz(no(2)), 2));
  await assertSucceeds(ekle(db, 'kisiler', no(3), kisi(no(3))));
  await assertSucceeds(ekle(db, 'hareketler', no(4), hareket(no(4), no(3))));
  await assertSucceeds(getDocs(collection(db, 'dukkanlar/ali/cihazlar')));
});

test('G-1 başka hesap ve girişsiz kimse okuyamaz, yazamaz, listeleyemez', async () => {
  await kurallarsiz(async (db) => {
    await setDoc(doc(db, 'dukkanlar/ali'), { ad: 'Yıldız', telefon: '+905550000000' });
    await setDoc(doc(db, `dukkanlar/ali/cihazlar/${no(1)}`), cihaz(no(1)));
    await setDoc(doc(db, `dukkanlar/ali/kisiler/${no(1)}`), kisi(no(1)));
    await setDoc(doc(db, `dukkanlar/ali/hareketler/${no(1)}`), hareket(no(1), no(1)));
    await setDoc(doc(db, 'dukkanlar/ali/sayac/cihazlar'), { n: 1, son: no(1) });
  });
  for (const db of [veli(), girissiz()]) {
    await assertFails(getDoc(doc(db, 'dukkanlar/ali')));
    await assertFails(getDocs(collection(db, 'dukkanlar')));
    await assertFails(setDoc(doc(db, 'dukkanlar/ali'), { ad: 'Ele geçti', telefon: '+905550000000', ...g() }));
    await assertFails(deleteDoc(doc(db, 'dukkanlar/ali')));
    for (const tur of ['cihazlar', 'kisiler', 'hareketler']) {
      await assertFails(getDoc(doc(db, `dukkanlar/ali/${tur}/${no(1)}`)));
      await assertFails(getDocs(collection(db, `dukkanlar/ali/${tur}`)));
      await assertFails(getDocs(collectionGroup(db, tur)));
      await assertFails(updateDoc(doc(db, `dukkanlar/ali/${tur}/${no(1)}`), g()));
      await assertFails(deleteDoc(doc(db, `dukkanlar/ali/${tur}/${no(1)}`)));
    }
    await assertFails(getDoc(doc(db, 'dukkanlar/ali/sayac/cihazlar')));
    await assertFails(ekle(db, 'cihazlar', no(9), cihaz(no(9)), 2));
  }
});

test('G-2 tanımsız koleksiyon kapalı', async () => {
  const db = ali();
  await assertFails(getDoc(doc(db, 'vitrin/yildiz')));
  await assertFails(setDoc(doc(db, 'baska/x'), { a: 1 }));
  await assertFails(setDoc(doc(db, 'dukkanlar/ali/baska/x'), { a: 1 }));
});

test('G-3 cihaz alanları sunucuda da denetlenir', async () => {
  const db = ali();
  const kotu = {
    'fazla alan': { baska: 1 },
    'G-10 kimlik no': { kimlikNo: '10000000146' },
    'G-10 imza': { imza: 'AAAA' },
    'kısa IMEI': { imei: '49015420323751' },
    'harfli IMEI': { imei: '49015420323751A' },
    'hem IMEI hem seri': { seri: 'ABCD1234' },
    'kısa model': { model: 'x' },
    'uzun model': { model: 'x'.repeat(61) },
    'kuruşun altı': { alis: 99 },
    'sınır üstü fiyat': { alis: 100000001 },
    'ondalıklı fiyat': { alis: 1950000.5 },
    'yazı fiyat': { alis: '1950000' },
    'pil 0': { pil: 0 },
    'pil 101': { pil: 101 },
    'uzun not': { aciklama: 'x'.repeat(501) },
    'bozuk telefon': { saticiTel: '0555' },
    'ileri tarih': { alisTarih: Date.now() + 2 * 86400000 },
    'eski tarih': { alisTarih: Date.now() - 6 * 366 * 86400000 },
    '31 masraf': { masraflar: Array(31).fill({ id: 'a', ad: 'b', tutar: 100, tarih: 1 }) },
    'bilinmeyen sorgu': { sorgu: 'temiz' },
    'başka id': { id: no(8) },
    'telefonun kendi saati': { guncellendi: new Date() },
    'satılmış doğan cihaz': { satis: satis(no(5)) },
  };
  for (const [ad, ek] of Object.entries(kotu)) {
    await assertFails(ekle(db, 'cihazlar', no(1), cihaz(no(1), ek))).catch((e) => {
      throw new Error(`${ad}: ${e.message}`);
    });
  }
  const { imei, ...serili } = cihaz(no(1), { seri: 'RFAW6000001', pil: 100, sorgu: 'kayitli', etiket: 100 });
  await assertSucceeds(ekle(db, 'cihazlar', no(1), serili));
  await assertFails(ekle(db, 'cihazlar', 'kisa', cihaz('kisa'), 2));
});

test('G-7 sayaç artmadan veya yanlış artarak kayıt eklenmez', async () => {
  const db = ali();
  const yol = (id) => doc(db, `dukkanlar/ali/cihazlar/${id}`);
  const s = doc(db, 'dukkanlar/ali/sayac/cihazlar');
  await assertFails(setDoc(yol(no(1)), cihaz(no(1))));
  await assertFails(setDoc(s, { n: 1, son: no(1) }));
  await assertFails(ekle(db, 'cihazlar', no(1), cihaz(no(1)), 2));
  await assertFails(ekle(db, 'cihazlar', no(1), cihaz(no(1)), 0));
  await assertSucceeds(ekle(db, 'cihazlar', no(1), cihaz(no(1))));
  await assertFails(ekle(db, 'cihazlar', no(2), cihaz(no(2)), 1));
  await assertFails(ekle(db, 'cihazlar', no(2), cihaz(no(2)), 3));

  // Bir artışla iki kayıt.
  const b = writeBatch(db);
  b.set(yol(no(2)), cihaz(no(2)));
  b.set(yol(no(3)), cihaz(no(3)));
  b.set(s, { n: 2, son: no(2) });
  await assertFails(b.commit());

  // Sayacı sıfırlayıp yeniden başlama.
  await assertFails(deleteDoc(s));
  await assertFails(setDoc(s, { n: 0, son: no(1) }));
  // Var olan kaydı yeniden yazarak sayacı ilerletme.
  const b2 = writeBatch(db);
  b2.set(yol(no(1)), cihaz(no(1)));
  b2.set(s, { n: 2, son: no(1) });
  await assertFails(b2.commit());
});

test('G-7 sınır: 5.000 cihaz, 2.000 kişi, 20.000 hareket', async () => {
  await kurallarsiz(async (db) => {
    await setDoc(doc(db, `dukkanlar/ali/kisiler/${no(1)}`), kisi(no(1)));
    for (const [tur, n] of [['cihazlar', 4999], ['kisiler', 1999], ['hareketler', 19999]]) {
      await setDoc(doc(db, `dukkanlar/ali/sayac/${tur}`), { n, son: no(1) });
    }
  });
  const db = ali();
  for (const [tur, n, veri] of [
    ['cihazlar', 5000, cihaz], ['kisiler', 2000, kisi],
    ['hareketler', 20000, (id) => hareket(id, no(1))],
  ]) {
    await assertSucceeds(ekle(db, tur, no(50), veri(no(50)), n));
    await assertFails(ekle(db, tur, no(51), veri(no(51)), n + 1));
  }
});

test('G-9 satılan cihaz ikinci kez satılmaz, iade iz bırakır', async () => {
  const db = ali();
  const y = doc(db, `dukkanlar/ali/cihazlar/${no(1)}`);
  await ekle(db, 'cihazlar', no(1), cihaz(no(1)));
  await assertFails(updateDoc(y, { satis: satis(no(2), { pesin: 2490001 }), ...g() }));
  await assertFails(updateDoc(y, { satis: satis(no(2), { fazla: 1 }), ...g() }));
  await assertSucceeds(updateDoc(y, { satis: satis(no(2)), ...g() }));
  await assertFails(updateDoc(y, { satis: satis(no(3), { fiyat: 2600000 }), ...g() }));
  await assertFails(updateDoc(y, { satis: satis(no(2), { fiyat: 100 , pesin: 0 }), ...g() }));

  const { satis: s } = (await getDoc(y)).data();
  const iadeli = cihaz(no(1), { alisTarih: (await getDoc(y)).data().alisTarih });
  await assertFails(setDoc(y, iadeli)); // iz bırakmadan
  await assertFails(setDoc(y, { ...iadeli, iadeler: [{ ...s, id: no(7) }] }));
  await assertSucceeds(setDoc(y, { ...iadeli, iadeler: [{ ...s, iadeTarih: Date.now() }] }));
  await assertSucceeds(updateDoc(y, { satis: satis(no(3)), ...g() }));
});

test('cihazın numarası ve alış tarihi sonradan değişmez; silme önce çöpe', async () => {
  const db = ali();
  const y = doc(db, `dukkanlar/ali/cihazlar/${no(1)}`);
  await ekle(db, 'cihazlar', no(1), cihaz(no(1)));
  await assertSucceeds(updateDoc(y, { model: 'iPhone 13 Pro', etiket: 2500000, ...g() }));
  await assertFails(updateDoc(y, { imei: '356938035643809', ...g() }));
  await assertFails(updateDoc(y, { alisTarih: 1, ...g() }));
  await assertFails(deleteDoc(y));
  await assertSucceeds(updateDoc(y, { silindi: Date.now(), ...g() }));
  await assertSucceeds(deleteDoc(y));
});

test('V-3 veresiye satırı değişmez ve silinmez', async () => {
  await kurallarsiz(async (db) => {
    await setDoc(doc(db, 'dukkanlar/ali'), { ad: 'Yıldız', telefon: '+905550000000' });
    await setDoc(doc(db, `dukkanlar/ali/kisiler/${no(1)}`), kisi(no(1)));
  });
  const db = ali();
  await assertSucceeds(ekle(db, 'hareketler', no(2), hareket(no(2), no(1))));
  const y = doc(db, `dukkanlar/ali/hareketler/${no(2)}`);
  await assertFails(updateDoc(y, { tutar: 100, ...g() }));
  await assertFails(deleteDoc(y));
  await assertFails(ekle(db, 'hareketler', no(3), hareket(no(3), no(9)), 2)); // olmayan kişi
  await assertFails(ekle(db, 'hareketler', no(3), hareket(no(3), no(1), { tutar: -100 }), 2));
  await assertFails(ekle(db, 'hareketler', no(3), hareket(no(3), no(1), { tip: 'sil' }), 2));
});

test('takaslı veresiye satış tek toplu yazmada geçer', async () => {
  const db = ali();
  await ekle(db, 'cihazlar', no(1), cihaz(no(1)));
  const b = writeBatch(db);
  const k = (y) => doc(db, `dukkanlar/ali/${y}`);
  b.update(k(`cihazlar/${no(1)}`), { satis: satis(no(2), { pesin: 1000000, takas: 900000, takasCihazId: no(3), kisiId: no(4) }), ...g() });
  b.set(k(`cihazlar/${no(3)}`), cihaz(no(3), { imei: '356938035643809', takasSatisId: no(2), alis: 900000 }));
  b.set(k('sayac/cihazlar'), { n: 2, son: no(3) });
  b.set(k(`kisiler/${no(4)}`), kisi(no(4)));
  b.set(k('sayac/kisiler'), { n: 1, son: no(4) });
  b.set(k(`hareketler/${no(5)}`), hareket(no(5), no(4), { tutar: 590000, cihazId: no(1) }));
  b.set(k('sayac/hareketler'), { n: 1, son: no(5) });
  await assertSucceeds(b.commit());
});

test('hesap silinirken bütün kayıtlar dükkânla birlikte silinebilir', async () => {
  await kurallarsiz(async (db) => {
    await setDoc(doc(db, 'dukkanlar/ali'), { ad: 'Yıldız', telefon: '+905550000000' });
    await setDoc(doc(db, `dukkanlar/ali/cihazlar/${no(1)}`), cihaz(no(1)));
    await setDoc(doc(db, `dukkanlar/ali/kisiler/${no(1)}`), kisi(no(1)));
    await setDoc(doc(db, `dukkanlar/ali/hareketler/${no(1)}`), hareket(no(1), no(1)));
    await setDoc(doc(db, 'dukkanlar/ali/sayac/cihazlar'), { n: 1, son: no(1) });
  });
  const db = ali();
  await assertSucceeds(deleteDoc(doc(db, 'dukkanlar/ali')));
  for (const y of [`cihazlar/${no(1)}`, `kisiler/${no(1)}`, `hareketler/${no(1)}`]) {
    await assertSucceeds(deleteDoc(doc(db, `dukkanlar/ali/${y}`)));
  }
  // Sayaç kalır ve dükkân yokken yeni kayıt eklenmez: sınır sıfırlanamaz.
  await assertFails(deleteDoc(doc(db, 'dukkanlar/ali/sayac/cihazlar')));
  await assertFails(ekle(db, 'cihazlar', no(2), cihaz(no(2)), 2));
});
