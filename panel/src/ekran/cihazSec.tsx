import { useId, useRef, useState } from 'react';
import { List } from 'lucide-react';
import { useOrtam } from '../baglam';
import { Sinir } from '../cekirdek/denetim';
import { aramaBicimi, hafizalari, hafizasiOlur, katalog, katalogda, markalar, modelAra, renkleri, turler } from '../cekirdek/katalog';
import { Alan, Pencere, Secim } from './parcalar';

/** Model yazılırken öneri çıkar; ok tuşları ve Enter ile seçilir (A-9, W-4). */
export function ModelAlani({ ad = 'Model', deger, degis, hata }: { ad?: string; deger: string; degis: (s: string) => void; hata?: string | null }) {
  const { d } = useOrtam();
  const [acik, setAcik] = useState(false);
  const [i, setI] = useState(-1);
  const [liste, setListe] = useState(false);
  const id = useId();
  const kap = useRef<HTMLDivElement>(null);
  const oneri = !acik ? [] : deger.trim() ? modelAra(deger).map((m) => m.ad).filter((a) => a !== deger).slice(0, 8) : d.sonModeller.slice(0, 8);
  const sec = (s: string) => { degis(s); setAcik(false); setI(-1); };
  return (
    <div className="model" ref={kap} onBlur={(e) => { if (!kap.current!.contains(e.relatedTarget)) setAcik(false); }}>
      <Alan
        ad={ad} deger={deger} hata={hata} maxLength={Sinir.adEnCok} placeholder="Yazın veya listeden seçin"
        role="combobox" aria-expanded={oneri.length > 0} aria-controls={id} aria-activedescendant={i >= 0 ? `${id}-${i}` : undefined}
        degis={(s) => { degis(s); setAcik(true); setI(-1); }}
        onFocus={() => setAcik(true)}
        onKeyDown={(e) => {
          if (e.key === 'ArrowDown' && oneri.length) { e.preventDefault(); setI((i + 1) % oneri.length); }
          else if (e.key === 'ArrowUp' && oneri.length) { e.preventDefault(); setI((i <= 0 ? oneri.length : i) - 1); }
          else if (e.key === 'Enter' && i >= 0) { e.preventDefault(); sec(oneri[i]!); }
          else if (e.key === 'Escape' && acik) { e.stopPropagation(); setAcik(false); }
        }}
        sag={<button type="button" className="simge" title="Marka ve model listesi" aria-label="Marka ve model listesi" onClick={() => setListe(true)}><List size={20} /></button>}
      />
      {oneri.length > 0 && (
        <ul id={id} role="listbox" className="oneri">
          {!deger.trim() && <li className="kucuk" role="presentation">Son aldıklarınız</li>}
          {oneri.map((o, n) => (
            <li key={o} id={`${id}-${n}`} role="option" aria-selected={n === i} onMouseDown={(e) => { e.preventDefault(); sec(o); }}>{o}</li>
          ))}
        </ul>
      )}
      {liste && <MarkaListesi kapat={() => setListe(false)} sec={(s) => { sec(s); setListe(false); }} />}
    </div>
  );
}

function MarkaListesi({ kapat, sec }: { kapat: () => void; sec: (s: string) => void }) {
  const [ara, setAra] = useState('');
  const [tur, setTur] = useState<(typeof turler)[number]>('Telefon');
  const [marka, setMarka] = useState('Apple');
  const t = turler.indexOf(tur);
  const olan = markalar.filter((m) => katalog.some((k) => k.marka === m && k.tur === t));
  const m = olan.includes(marka) ? marka : olan[0]!;
  const l = ara.trim() ? modelAra(ara) : katalog.filter((k) => k.marka === m && k.tur === t);
  const ayni = l.some((k) => aramaBicimi(k.ad) === aramaBicimi(ara.trim()));
  return (
    <Pencere baslik="Cihaz seçin" kapat={kapat} genis>
      <Alan ad="Ara" deger={ara} degis={setAra} autoFocus placeholder="s23 ultra, iphone 13…" />
      {!ara.trim() && <Secim ad="Tür" secenekler={[...turler]} secili={tur} sec={(x) => x && setTur(x)} />}
      <div className="marka-liste">
        {!ara.trim() && (
          <ul aria-label="Markalar">
            {olan.map((x) => <li key={x}><button type="button" aria-pressed={x === m} onClick={() => setMarka(x)}>{x}</button></li>)}
          </ul>
        )}
        <ul aria-label="Modeller">
          {l.map((k) => <li key={k.ad}><button type="button" onClick={() => sec(k.ad)}>{k.ad}{!!ara.trim() && k.tur > 0 && <small>{turler[k.tur]}</small>}</button></li>)}
          {ara.trim().length >= 2 && !ayni && (
            <li><button type="button" className="elle" onClick={() => sec(ara.trim().slice(0, Sinir.adEnCok))}>"{ara.trim()}" olarak yaz</button></li>
          )}
        </ul>
      </div>
    </Pencere>
  );
}

/** Hazır seçenekler, olmazsa "Başka" ile elle. */
function OzellikSec({ ad, secenekler, deger, degis, enCok, hata }: { ad: string; secenekler: string[]; deger: string; degis: (s: string) => void; enCok: number; hata?: string }) {
  const [elleAcik, setElle] = useState(false);
  const elle = elleAcik || (!!deger && !secenekler.includes(deger));
  return (
    <>
      <Secim
        ad={ad} birakilir secenekler={[...secenekler, 'Başka']} secili={elle ? 'Başka' : deger}
        sec={(s) => { setElle(s === 'Başka'); degis(s === 'Başka' ? '' : s); }}
      />
      {elle && <Alan ad={`${ad} (elle)`} deger={deger} hata={hata} maxLength={enCok} autoFocus={elleAcik} degis={(s) => { setElle(true); degis(s); }} />}
    </>
  );
}

export interface CihazBilgisi { model: string; hafiza: string; renk: string }

/** Model, hafıza ve renk birlikte; alış, takas ve düzeltmede aynıdır. */
export function CihazSec({ deger, degis, hatalar, ad }: {
  ad?: string; deger: CihazBilgisi; degis: (d: CihazBilgisi) => void; hatalar: { model?: string; hafiza?: string; renk?: string };
}) {
  const { model, hafiza, renk } = deger;
  const modelDegis = (m: string) => {
    // Önceki modelin hafızası veya rengi yeni modelde yoksa silinir.
    const belli = katalogda(m) !== undefined;
    degis({
      model: m,
      hafiza: belli && !(hafizasiOlur(m) && hafizalari(m).includes(hafiza)) ? '' : hafiza,
      renk: belli && !renkleri(m).includes(renk) ? '' : renk,
    });
  };
  return (
    <>
      <ModelAlani ad={ad} deger={model} degis={modelDegis} hata={hatalar.model} />
      {model.trim().length >= Sinir.adEnAz && (
        <>
          {hafizasiOlur(model) && <OzellikSec key={`h${katalogda(model)?.ad}`} ad="Hafıza" secenekler={hafizalari(model)} deger={hafiza} enCok={Sinir.hafizaEnCok} hata={hatalar.hafiza} degis={(h) => degis({ ...deger, hafiza: h })} />}
          <OzellikSec key={`r${katalogda(model)?.ad}`} ad="Renk" secenekler={renkleri(model)} deger={renk} enCok={Sinir.renkEnCok} hata={hatalar.renk} degis={(r) => degis({ ...deger, renk: r })} />
        </>
      )}
    </>
  );
}
