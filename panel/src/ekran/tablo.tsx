import { useEffect, useMemo, useRef, useState, type KeyboardEvent, type ReactNode } from 'react';
import { ArrowDown, ArrowUp } from 'lucide-react';
import type { Cihaz } from '../cekirdek/kayitlar';

export interface Sutun {
  ad: string;
  goster: (c: Cihaz) => ReactNode;
  /** Sıralama değeri; boş olan her iki yönde de sonda kalır. */
  sira: (c: Cihaz) => number | string | undefined;
  sayi?: boolean;
  /** Dar alanda ilk gizlenecek sütunlar. */
  az?: boolean;
}

const YUK = 52;
const karsilastir = new Intl.Collator('tr', { numeric: true }).compare;

/** Sıralanan, yalnızca görünen satırlarını çizen tablo; 5.000 cihazda da akar (W-3). */
export function CihazTablosu({ ad, liste, sutunlar, secili, sec, bos }: {
  ad: string; liste: Cihaz[]; sutunlar: Sutun[]; secili?: string; sec: (id: string) => void; bos: ReactNode;
}) {
  const [s, setS] = useState<{ i: number; ters: boolean } | null>(null);
  const kap = useRef<HTMLDivElement>(null);
  const [gor, setGor] = useState({ ust: 0, boy: 800 });

  const l = useMemo(() => {
    const k = s && sutunlar[s.i];
    if (!k) return liste;
    const yon = s.ters ? -1 : 1;
    return liste.map((c) => [k.sira(c), c] as const).sort(([a], [b]) => {
      if (a === undefined || b === undefined) return a === b ? 0 : a === undefined ? 1 : -1;
      return yon * (typeof a === 'number' && typeof b === 'number' ? a - b : karsilastir(String(a), String(b)));
    }).map(([, c]) => c);
  }, [liste, s, sutunlar]);

  useEffect(() => {
    const el = kap.current!;
    const g = new ResizeObserver(() => setGor((x) => ({ ...x, boy: el.clientHeight })));
    g.observe(el);
    return () => g.disconnect();
  }, []);

  // Liste değişince (süzgeç, arama) baştan başlar.
  const imza = `${l.length}/${l[0]?.id}`;
  useEffect(() => { kap.current!.scrollTop = 0; }, [imza]);

  const goster = (i: number) => {
    const el = kap.current!;
    const ust = i * YUK;
    if (ust < el.scrollTop) el.scrollTop = ust;
    else if (ust + YUK * 2 > el.scrollTop + el.clientHeight) el.scrollTop = ust + YUK * 2 - el.clientHeight;
  };
  const tus = (e: KeyboardEvent) => {
    const adim = { ArrowDown: 1, ArrowUp: -1, PageDown: 10, PageUp: -10 }[e.key];
    if (!adim || !l.length) return;
    e.preventDefault();
    const simdi = l.findIndex((c) => c.id === secili);
    const i = Math.max(0, Math.min(l.length - 1, simdi < 0 ? 0 : simdi + adim));
    sec(l[i]!.id);
    goster(i);
  };

  const ilk = Math.max(0, Math.floor(gor.ust / YUK) - 6);
  const son = Math.min(l.length, Math.ceil((gor.ust + gor.boy) / YUK) + 6);
  return (
    <div className="tablo" ref={kap} tabIndex={0} role="region" aria-label={ad} onKeyDown={tus} onScroll={(e) => setGor({ ust: e.currentTarget.scrollTop, boy: e.currentTarget.clientHeight })}>
      <table aria-rowcount={l.length + 1}>
        <thead><tr>
          {sutunlar.map((k, i) => (
            <th key={k.ad} className={`${k.sayi ? 'sayi' : ''}${k.az ? ' az' : ''}`} aria-sort={s?.i === i ? (s.ters ? 'descending' : 'ascending') : undefined}>
              <button onClick={() => setS(s?.i !== i ? { i, ters: !!k.sayi } : s.ters === !!k.sayi ? { i, ters: !k.sayi } : null)}>
                {k.ad}{s?.i === i && (s.ters ? <ArrowDown size={14} aria-hidden /> : <ArrowUp size={14} aria-hidden />)}
              </button>
            </th>
          ))}
        </tr></thead>
        <tbody>
          {ilk > 0 && <tr aria-hidden style={{ height: ilk * YUK }}><td /></tr>}
          {l.slice(ilk, son).map((c, n) => (
            <tr key={c.id} aria-rowindex={ilk + n + 2} aria-selected={c.id === secili} style={{ height: YUK }} onClick={() => sec(c.id)}>
              {sutunlar.map((k) => <td key={k.ad} className={`${k.sayi ? 'sayi' : ''}${k.az ? ' az' : ''}`}>{k.goster(c)}</td>)}
            </tr>
          ))}
          {son < l.length && <tr aria-hidden style={{ height: (l.length - son) * YUK }}><td /></tr>}
        </tbody>
      </table>
      {!l.length && bos}
    </div>
  );
}
