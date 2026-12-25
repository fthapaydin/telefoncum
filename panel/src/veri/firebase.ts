// Firebase yalnızca girişte yüklenir; örnek dükkân onsuz açılır.
import { initializeApp } from 'firebase/app';
import {
  browserLocalPersistence, browserSessionPersistence, connectAuthEmulator, GoogleAuthProvider, initializeAuth, browserPopupRedirectResolver,
  onAuthStateChanged, setPersistence, signInWithCredential, signInWithPopup, signOut, type User,
} from 'firebase/auth';
import { connectFirestoreEmulator, initializeFirestore, memoryLocalCache } from 'firebase/firestore';

/** Öykünücüyle deneme: npm run dev:oykunucu. Yayımlanan pakette bu yol yoktur. */
const OYKUNUCU = import.meta.env.DEV && import.meta.env.MODE === 'oykunucu';

// Bu anahtar gizli değildir; koruyan şey firestore.rules (specs/03).
const app = initializeApp(OYKUNUCU ? { projectId: 'demo-telefoncum', apiKey: 'demo' } : {
  projectId: 'telraf-test',
  appId: '1:227366809282:web:70142a78f03ab8e00ad55b',
  apiKey: 'AIzaSyDs3PkXmFZYan-1o_e06RsULVtdQGQqqts',
  authDomain: 'telraf-test.firebaseapp.com',
  messagingSenderId: '227366809282',
});
const auth = initializeAuth(app, { persistence: [browserLocalPersistence, browserSessionPersistence], popupRedirectResolver: browserPopupRedirectResolver });
auth.languageCode = 'tr';
// Kalıcı kopyayı EsitDepo tutar; Firestore'unki ikinci bir kopya olurdu.
export const db = initializeFirestore(app, { localCache: memoryLocalCache() });
if (OYKUNUCU) {
  connectAuthEmulator(auth, 'http://127.0.0.1:9099', { disableWarnings: true });
  connectFirestoreEmulator(db, '127.0.0.1', 8181);
}

export const oturum = () => new Promise<User | null>((ok) => { const k = onAuthStateChanged(auth, (u) => { k(); ok(u); }); });
export const cik = () => signOut(auth);

/** @param benim bilgisayar dükkânın mı? Değilse oturum sekmeyle birlikte kapanır (W-8). */
export async function googleIleGir(benim: boolean): Promise<User> {
  await setPersistence(auth, benim ? browserLocalPersistence : browserSessionPersistence);
  if (OYKUNUCU) {
    const kim = new URLSearchParams(location.search).get('kim') ?? 'deneme';
    return (await signInWithCredential(auth, GoogleAuthProvider.credential(JSON.stringify({ sub: kim, email: `${kim}@ornek.test`, email_verified: true })))).user;
  }
  const g = new GoogleAuthProvider();
  g.setCustomParameters({ prompt: 'select_account' });
  return (await signInWithPopup(auth, g)).user;
}

/** Kullanıcıya gösterilecek hata; kendisi vazgeçtiyse null. */
export function girisHatasi(h: unknown): string | null {
  switch ((h as { code?: string }).code) {
    case 'auth/popup-closed-by-user': case 'auth/cancelled-popup-request': case 'auth/user-cancelled': return null;
    case 'auth/popup-blocked': return 'Tarayıcı giriş penceresini engelledi. Adres çubuğundan açılır pencereye izin verip yeniden deneyin.';
    case 'auth/network-request-failed': return 'İnternet yok. Bağlantıyı kontrol edip yeniden deneyin.';
    case 'auth/operation-not-allowed': case 'auth/configuration-not-found': return 'Google ile giriş henüz açılmamış. Destek ile görüşün.';
    default: console.error(h); return 'Giriş yapılamadı. Biraz sonra yeniden deneyin.';
  }
}
