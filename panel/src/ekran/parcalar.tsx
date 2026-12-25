import { useEffect, useId, useLayoutEffect, useRef, type InputHTMLAttributes, type ReactNode } from 'react';
import { ChevronRight, X } from 'lucide-react';
import { para, paraIsaretli, paraYazarken } from '../cekirdek/bicim';
import { useOrtam } from '../baglam';

interface AlanProps extends Omit<InputHTMLAttributes<HTMLInputElement>, 'onChange'> {
  ad: string;
  deger: string;
  degis: (s: string) => void;
  hata?: string | null;
  yardim?: string;
  sag?: ReactNode;
}

/** Bütün yazı kutuları. Adı kutunun üstünde, hatası altında durur. */
export function Alan({ ad, deger, degis, hata, yardim, sag, ...kalan }: AlanProps) {
  const id = useId();
  return (
    <div className={`alan${hata ? ' hatali' : ''}`}>
      <label htmlFor={id}>{ad}</label>
      <div className="kutu">
        <input
          id={id} value={deger} onChange={(e) => degis(e.target.value)} autoComplete="off" spellCheck={false}
          aria-invalid={!!hata} aria-describedby={hata || yardim ? `${id}n` : undefined} {...kalan}
        />
        {sag}
      </div>
      {(hata || yardim) && <p id={`${id}n`} className={hata ? 'hata' : 'kucuk'}>{hata || yardim}</p>}
    </div>
  );
}

/** Yazarken binlik nokta koyar: 12500 → 12.500 */
export function ParaAlani({ deger, degis, ...kalan }: Omit<AlanProps, 'sag'>) {
  const imlec = useRef<{ el: HTMLInputElement; yer: number } | null>(null);
  useLayoutEffect(() => {
    const i = imlec.current;
    imlec.current = null;
    if (i && document.activeElement === i.el) i.el.setSelectionRange(i.yer, i.yer);
  });
  return (
    <Alan
      {...kalan} deger={deger} inputMode="decimal" sag={<span className="birim">₺</span>}
      degis={() => {}}
      onInput={(e) => {
        const el = e.currentTarget;
        const s = paraYazarken(deger, el.value, el.selectionStart ?? el.value.length);
        imlec.current = { el, yer: s.imlec };
        degis(s.yazi);
        // Yazı değişmediyse React kutuyu yenilemez, tarayıcının yazdığı geri alınır.
        if (s.yazi === deger) { el.value = deger; el.setSelectionRange(s.imlec, s.imlec); }
      }}
    />
  );
}

export function MetinAlani({ ad, deger, degis, hata }: Pick<AlanProps, 'ad' | 'deger' | 'degis' | 'hata'>) {
  const id = useId();
  return (
    <div className={`alan${hata ? ' hatali' : ''}`}>
      <label htmlFor={id}>{ad}</label>
      <textarea id={id} rows={2} value={deger} onChange={(e) => degis(e.target.value)} />
      {hata && <p className="hata">{hata}</p>}
    </div>
  );
}

/** Tek seçimli düğme sırası. Klavyede ok tuşlarıyla gezilir. */
export function Secim<T extends string>({ ad, secenekler, secili, sec, birakilir = false }: {
  ad: string; secenekler: Record<T, string> | T[]; secili: T | ''; sec: (t: T | '') => void; birakilir?: boolean;
}) {
  const grup = useId();
  const l = (Array.isArray(secenekler) ? secenekler.map((s) => [s, s]) : Object.entries(secenekler)) as [T, string][];
  return (
    <fieldset className="secim">
      <legend>{ad}</legend>
      {l.map(([k, y]) => (
        <label key={k} className={k === secili ? 'secili' : ''}>
          <input
            type="radio" name={grup} checked={k === secili} onChange={() => sec(k)}
            onClick={() => { if (birakilir && k === secili) sec(''); }}
          />
          {y}
        </label>
      ))}
    </fieldset>
  );
}

export function Anahtar({ ad, alt, acik, degis }: { ad: string; alt?: string; acik: boolean; degis: (v: boolean) => void }) {
  return (
    <label className="anahtar">
      <span>{ad}{alt && <small>{alt}</small>}</span>
      <input type="checkbox" role="switch" checked={acik} onChange={(e) => degis(e.target.checked)} />
    </label>
  );
}

/** Sarı fiyat etiketi; telefondaki, vitrindeki ve yazdırılandakiyle aynı biçim. */
export function Etiket({ kurus, buyuk = false }: { kurus?: number; buyuk?: boolean }) {
  return kurus === undefined
    ? <span className="fiyat-yok">Fiyat yok</span>
    : <span className={`etiket${buyuk ? ' buyuk' : ''}`}>{para(kurus)}</span>;
}

/** Kâr ve zarar: işaret ve renk birlikte. */
export const Kar = ({ kurus, className = '' }: { kurus: number; className?: string }) => (
  <span className={`kar ${kurus < 0 ? 'zarar' : ''} ${className}`}>{paraIsaretli(kurus)}</span>
);

export function Satir({ ad, alt, children, tikla }: { ad: ReactNode; alt?: ReactNode; children?: ReactNode; tikla?: () => void }) {
  const ic = (
    <>
      <span className="satir-ad">{ad}{alt && <small>{alt}</small>}</span>
      <span className="satir-deger">{children}</span>
      {tikla && <ChevronRight size={18} aria-hidden />}
    </>
  );
  return tikla ? <button type="button" className="satir" onClick={tikla}>{ic}</button> : <div className="satir">{ic}</div>;
}

export function Bolum({ baslik, sag, children }: { baslik?: string; sag?: ReactNode; children: ReactNode }) {
  return (
    <section className="bolum">
      {baslik && <header><h2>{baslik}</h2>{sag}</header>}
      <div>{children}</div>
    </section>
  );
}

export const Bos = ({ yazi, children }: { yazi: string; children?: ReactNode }) => <div className="bos"><p>{yazi}</p>{children}</div>;

/** H-5 açıkken gizli bilgi olan sayfanın yerine gelir; müşteri de okuyabileceği için nedenini yazmaz. */
export function MusteriGorunumu() {
  const { gizle } = useOrtam();
  return <Bos yazi="Müşteri görünümü açık."><button className="ikinci" onClick={() => gizle(false)}>Kapat</button></Bos>;
}

export function Pencere({ baslik, kapat, genis, children }: { baslik: string; kapat: () => void; genis?: boolean; children: ReactNode }) {
  const r = useRef<HTMLDialogElement>(null);
  const id = useId();
  useEffect(() => {
    const d = r.current!;
    if (!d.open) d.showModal();
    return () => d.close();
  }, []);
  return (
    <dialog
      ref={r} className={genis ? 'genis' : ''} aria-labelledby={id}
      onCancel={(e) => { e.preventDefault(); kapat(); }}
      onMouseDown={(e) => { if (e.target === r.current) kapat(); }}
    >
      <div className="pencere">
        <header><h2 id={id}>{baslik}</h2><button type="button" className="simge" aria-label="Kapat" onClick={kapat}><X size={20} /></button></header>
        {children}
      </div>
    </dialog>
  );
}

export function Onay({ baslik, yazi, dugme, tehlikeli, evet, kapat }: {
  baslik: string; yazi: ReactNode; dugme: string; tehlikeli?: boolean; evet: () => void; kapat: () => void;
}) {
  return (
    <Pencere baslik={baslik} kapat={kapat}>
      <div className="onay">{yazi}</div>
      <footer>
        <button type="button" className="ikinci" onClick={kapat}>Vazgeç</button>
        <button type="button" autoFocus className={tehlikeli ? 'ana tehlikeli' : 'ana'} onClick={() => { kapat(); evet(); }}>{dugme}</button>
      </footer>
    </Pencere>
  );
}
