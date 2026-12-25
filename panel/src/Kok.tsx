import { useEffect, useState, useSyncExternalStore } from 'react';
import { App } from './App';
import { OrtamSaglayici } from './baglam';
import { DukkanKur, Giris, Hazirlaniyor } from './ekran/giris';
import { useDurum } from './ekran/esitleme';
import { Defter } from './veri/defter';
import { YerelDepo } from './veri/depo';
import type { EsitDepo } from './veri/esitle';
import { ornekDoldur } from './veri/ornek';

/** Hangi dükkânın açılacağı; ikisi de yoksa giriş ekranı gelir. */
const MOD = 'acilan'; // 'ornek' | 'benim' (dükkânın bilgisayarı) | 'ortak'

export async function ornekAc(): Promise<Defter> {
  const d = new Defter(new YerelDepo('ornek_dukkan', localStorage));
  await d.yukle();
  // Yarım dolmuş örnek baştan doldurulur.
  if (localStorage.getItem('ornek_dolu') !== '1' || !d.dukkan) {
    await d.bosalt();
    await ornekDoldur(d);
    localStorage.setItem('ornek_dolu', '1');
  }
  return d;
}

type Hal =
  | { ad: 'aciliyor' }
  | { ad: 'giris' }
  | { ad: 'hata' }
  | { ad: 'ornek'; d: Defter }
  | { ad: 'dukkan'; d: Defter; e: EsitDepo; kalici: boolean; kapat: () => Promise<void> };

async function dukkanAc(uid: string, kalici: boolean): Promise<Hal> {
  const [{ db, cik }, { FirestoreSunucu }, { EsitDepo }, { BellekYerel, DiskYerel }] = await Promise.all([
    import('./veri/firebase'), import('./veri/firestore'), import('./veri/esitle'), import('./veri/yerel'),
  ]);
  const yerel = kalici ? await DiskYerel.ac(uid) : new BellekYerel();
  if (kalici) void navigator.storage?.persist?.();
  const e = new EsitDepo(yerel, new FirestoreSunucu(db, uid));
  const d = new Defter(e);
  e.degisti = d.disaridan;
  await d.yukle();
  e.basla();
  return { ad: 'dukkan', d, e, kalici, kapat: async () => { e.durdur(); await yerel.sil(); await cik(); } };
}

/** Sayfa açılırken bir kez çalışır; iki kez çalışsa aynı kopyaya iki eşitleme bağlanırdı. */
let ilk: Promise<Hal> | undefined;
const ilkHal = () => (ilk ??= (async (): Promise<Hal> => {
  const mod = localStorage.getItem(MOD) ?? sessionStorage.getItem(MOD);
  if (mod === 'ornek') return { ad: 'ornek', d: await ornekAc() };
  if (mod) {
    const u = await (await import('./veri/firebase')).oturum();
    if (u) return dukkanAc(u.uid, mod === 'benim');
  }
  return { ad: 'giris' };
})().catch((h: unknown) => { console.error(h); return { ad: 'hata' }; }));

export function Kok() {
  const [hal, setHal] = useState<Hal>({ ad: 'aciliyor' });

  const ornek = async () => {
    localStorage.setItem(MOD, 'ornek');
    setHal({ ad: 'ornek', d: await ornekAc() });
  };

  useEffect(() => { void ilkHal().then(setHal); }, []);

  const gir = async (benim: boolean) => {
    const f = await import('./veri/firebase');
    try {
      const u = await f.googleIleGir(benim);
      localStorage.removeItem(MOD);
      (benim ? localStorage : sessionStorage).setItem(MOD, benim ? 'benim' : 'ortak');
      location.hash = '/ozet';
      setHal(await dukkanAc(u.uid, benim));
      return null;
    } catch (h) {
      return f.girisHatasi(h);
    }
  };
  const cikis = async () => {
    if (hal.ad === 'dukkan') await hal.kapat();
    localStorage.removeItem(MOD);
    sessionStorage.removeItem(MOD);
    location.hash = '';
    setHal({ ad: 'giris' });
  };

  if (hal.ad === 'aciliyor') return <p className="aciliyor">Açılıyor…</p>;
  if (hal.ad === 'giris') return <Giris gir={gir} ornek={() => void ornek()} />;
  if (hal.ad === 'hata') {
    return <div className="bos"><p>Panel açılamadı. Tarayıcı bu site için veri saklamaya izin vermiyor olabilir.</p><button className="ikinci" onClick={() => location.reload()}>Yeniden dene</button></div>;
  }
  if (hal.ad === 'ornek') return <OrtamSaglayici d={hal.d} ornek cikis={cikis}><App /></OrtamSaglayici>;
  return <OrtamSaglayici d={hal.d} ornek={false} esit={hal.e} cikis={cikis}><Dukkan d={hal.d} e={hal.e} kalici={hal.kalici} cikis={() => void cikis()} /></OrtamSaglayici>;
}

function Dukkan({ d, e, kalici, cikis }: { d: Defter; e: EsitDepo; kalici: boolean; cikis: () => void }) {
  const s = useDurum(e);
  useSyncExternalStore(d.abone, () => d.surum);
  const kaybolur = !kalici && s.bekleyen > 0;
  useEffect(() => {
    if (!kaybolur) return;
    // Ortak bilgisayarda kayıt diskte durmaz; gitmeden kapanırsa kaybolur.
    const f = (x: BeforeUnloadEvent) => x.preventDefault();
    addEventListener('beforeunload', f);
    return () => removeEventListener('beforeunload', f);
  }, [kaybolur]);
  if (d.dukkan) return <App />;
  return s.hazir ? <DukkanKur cikis={cikis} /> : <Hazirlaniyor bagli={s.bagli} cikis={cikis} />;
}
