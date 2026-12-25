import { useState } from 'react';
import { useOrtam } from '../baglam';
import { adHatasi, Sinir, telefonHatasi } from '../cekirdek/denetim';
import { MARKA } from '../marka';
import { Alan } from './parcalar';

const Tepe = ({ children }: { children: React.ReactNode }) => (
  <main className="giris"><div><img src="./logo.svg" alt="" width="64" height="64" />{children}</div></main>
);

export function Giris({ gir, ornek }: { gir: (benim: boolean) => Promise<string | null>; ornek: () => void }) {
  const [benim, setBenim] = useState(false);
  const [hata, setHata] = useState<string | null>(null);
  const [mesgul, setMesgul] = useState(false);
  return (
    <Tepe>
      <h1>{MARKA}</h1>
      <p className="ikincil">Telefonda kullandığınız Google hesabıyla girin, kayıtlarınız burada da açılsın.</p>
      <label className="onayk benim">
        <input type="checkbox" checked={benim} onChange={(e) => setBenim(e.target.checked)} />
        <span>Bu bilgisayar dükkânın<small>Kayıtlar burada da durur, internet yokken açılır. Ortak bilgisayarda işaretlemeyin.</small></span>
      </label>
      <button className="ana tam" disabled={mesgul} onClick={() => { setMesgul(true); setHata(null); void gir(benim).then((h) => { setHata(h); setMesgul(false); }); }}>Google ile gir</button>
      {hata && <p className="hata" role="alert">{hata}</p>}
      <button className="yazi" onClick={ornek}>Girmeden örnek dükkânı gez</button>
    </Tepe>
  );
}

/** H-1: ilk girişte yalnızca dükkân adı ve telefonu sorulur. */
export function DukkanKur({ cikis }: { cikis: () => void }) {
  const { d, dene } = useOrtam();
  const [g, setG] = useState({ ad: '', telefon: '' });
  const [denendi, setDenendi] = useState(false);
  const adH = adHatasi(g.ad, 'Dükkân adı');
  const telH = telefonHatasi(g.telefon, true);
  return (
    <Tepe>
      <h1>Dükkânınızı açalım</h1>
      <form noValidate onSubmit={(e) => { e.preventDefault(); setDenendi(true); if (!adH && !telH) void dene(() => d.dukkanKaydet({ ...g, adres: '' })); }}>
        <Alan ad="Dükkân adı" deger={g.ad} degis={(ad) => setG((x) => ({ ...x, ad }))} hata={denendi ? adH : null} maxLength={Sinir.adEnCok} autoFocus />
        <Alan ad="Dükkân telefonu" deger={g.telefon} degis={(telefon) => setG((x) => ({ ...x, telefon }))} hata={denendi ? telH : null} inputMode="tel" maxLength={20} />
        <button className="ana tam">Başla</button>
      </form>
      <button className="yazi" onClick={cikis}>Başka hesapla gir</button>
    </Tepe>
  );
}

export function Hazirlaniyor({ bagli, cikis }: { bagli: boolean | null; cikis: () => void }) {
  return (
    <Tepe>
      <p role="status">{bagli === false ? 'İnternet bekleniyor. Bu bilgisayarda ilk açılış için internet gerekir.' : 'Kayıtlarınız alınıyor…'}</p>
      <button className="yazi" onClick={cikis}>Vazgeç</button>
    </Tepe>
  );
}
