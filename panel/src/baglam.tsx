import { createContext, useCallback, useContext, useEffect, useState, useSyncExternalStore, type ReactNode } from 'react';
import { bosAlis, IslemHatasi, type AlisGirdi, type Defter } from './veri/defter';
import type { EsitDepo } from './veri/esitle';

interface Ortam {
  d: Defter;
  /** H-5: açıkken alış, masraf, kâr, veresiye ve bekleme süresi hiçbir ekranda yazmaz. */
  gizli: boolean;
  gizle: (v: boolean) => void;
  ornek: boolean;
  /** Gerçek dükkânda dolu. */
  esit?: EsitDepo;
  cikis: () => Promise<void>;
  /** Yarım kalan alış; başka sayfaya geçince kaybolmaz. */
  taslak: AlisGirdi;
  setTaslak: (f: (t: AlisGirdi) => AlisGirdi) => void;
  bildir: (yazi: string, dugme?: { ad: string; is: () => void }) => void;
  /** İşlemi yapar; olmazsa nedenini gösterir ve false döner. */
  dene: (is: () => Promise<unknown>, tamam?: string) => Promise<boolean>;
}
const Baglam = createContext<Ortam>(null!);

export function useOrtam() {
  const o = useContext(Baglam);
  useSyncExternalStore(o.d.abone, () => o.d.surum);
  return o;
}

const GIZLI = 'musteri_yanimda';

export function OrtamSaglayici({ d, ornek, esit, cikis, children }: { d: Defter; ornek: boolean; esit?: EsitDepo; cikis: () => Promise<void>; children: ReactNode }) {
  const [taslak, setTaslak] = useState(bosAlis);
  const [gizli, setGizli] = useState(() => localStorage.getItem(GIZLI) === '1');
  const [b, setB] = useState<{ yazi: string; dugme?: { ad: string; is: () => void }; no: number } | null>(null);
  const bildir = useCallback<Ortam['bildir']>((yazi, dugme) => setB({ yazi, dugme, no: Date.now() }), []);
  useEffect(() => {
    if (!b) return;
    const z = setTimeout(() => setB(null), b.dugme ? 7000 : 4000);
    return () => clearTimeout(z);
  }, [b]);
  const gizle = (v: boolean) => {
    localStorage.setItem(GIZLI, v ? '1' : '0');
    setGizli(v);
    setB(null);
  };
  const dene: Ortam['dene'] = async (is, tamam) => {
    try {
      await is();
      if (tamam) bildir(tamam);
      return true;
    } catch (h) {
      if (!(h instanceof IslemHatasi)) throw h;
      bildir(h.message, h.cihazId ? { ad: 'Kaydı aç', is: () => git(`stok/${h.cihazId}`) } : undefined);
      return false;
    }
  };
  return (
    <Baglam value={{ d, gizli, gizle, ornek, esit, cikis, taslak, setTaslak, bildir, dene }}>
      {children}
      <div className="bildirim" role="status" aria-live="polite">
        {b && (
          <div key={b.no}>
            <span>{b.yazi}</span>
            {b.dugme && <button onClick={() => { b.dugme!.is(); setB(null); }}>{b.dugme.ad}</button>}
          </div>
        )}
      </div>
    </Baglam>
  );
}

// ---- adres: #stok/ID. Geri tuşu ve sayfa yenileme çalışsın diye adres çubuğunda durur. ----

export const git = (yol: string) => { location.hash = `/${yol}`; };
const dinle = (f: () => void) => { addEventListener('hashchange', f); return () => removeEventListener('hashchange', f); };
export function useYol(): string[] {
  const h = useSyncExternalStore(dinle, () => location.hash);
  return h.replace(/^#\/?/, '').split('/').map(decodeURIComponent);
}
