import { StrictMode } from 'react';
import { createRoot } from 'react-dom/client';
import '@fontsource/ibm-plex-sans/latin-400.css';
import '@fontsource/ibm-plex-sans/latin-ext-400.css';
import '@fontsource/ibm-plex-sans/latin-500.css';
import '@fontsource/ibm-plex-sans/latin-ext-500.css';
import '@fontsource/ibm-plex-sans/latin-600.css';
import '@fontsource/ibm-plex-sans/latin-ext-600.css';
import '@fontsource/ibm-plex-sans/latin-700.css';
import '@fontsource/ibm-plex-sans/latin-ext-700.css';
import './stil.css';
import { App } from './App';
import { OrtamSaglayici } from './baglam';
import { MARKA } from './marka';
import { YerelDepo } from './veri/depo';
import { Defter } from './veri/defter';
import { ornekDoldur } from './veri/ornek';

document.title = `${MARKA} paneli`;
const kok = createRoot(document.getElementById('kok')!);

async function ac() {
  // Firebase girişi yazılana kadar panel yalnızca örnek dükkânla açılır.
  const d = new Defter(new YerelDepo('ornek_dukkan', localStorage));
  await d.yukle();
  // Yarım dolmuş örnek baştan doldurulur.
  if (localStorage.getItem('ornek_dolu') !== '1' || !d.dukkan) {
    await d.bosalt();
    await ornekDoldur(d);
    localStorage.setItem('ornek_dolu', '1');
  }
  kok.render(<StrictMode><OrtamSaglayici d={d} ornek><App /></OrtamSaglayici></StrictMode>);
}

ac().catch((h: unknown) => {
  console.error(h);
  kok.render(
    <div className="bos"><p>Panel açılamadı. Tarayıcı bu site için veri saklamaya izin vermiyor olabilir.</p><button className="ikinci" onClick={() => location.reload()}>Yeniden dene</button></div>,
  );
});
