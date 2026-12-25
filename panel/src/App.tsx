import { Component, useEffect, useRef, useState, type ReactNode } from 'react';
import { BookOpen, ChartColumn, Eye, EyeOff, Plus, Search, Smartphone, Store, X } from 'lucide-react';
import { git, useOrtam, useYol } from './baglam';
import { barkoddanImei } from './cekirdek/denetim';
import { MARKA } from './marka';
import { Aktar } from './ekran/aktar';
import { Alis } from './ekran/alis';
import { Dukkanim } from './ekran/dukkanim';
import { EsitlemeDugmesi } from './ekran/esitleme';
import { Ozet } from './ekran/ozet';
import { SatisSayfasi } from './ekran/satis';
import { aramayaUyar, Stok } from './ekran/stok';
import { Veresiye } from './ekran/veresiye';

const menu = [
  ['ozet', 'Özet', ChartColumn], ['stok', 'Stok', Smartphone], ['veresiye', 'Veresiye', BookOpen], ['dukkanim', 'Dükkânım', Store],
] as const;

export function App() {
  const { d, gizli, gizle, ornek, esit, taslak, setTaslak } = useOrtam();
  const [sayfa = '', a, b] = useYol();
  const [ara, setAra] = useState('');
  const kutu = useRef<HTMLInputElement>(null);

  // W-4: hiçbir kutuda değilken okutulan barkod arama kutusuna düşer. F2 de oraya götürür.
  useEffect(() => {
    const tus = (e: KeyboardEvent) => {
      const h = e.target as HTMLElement;
      const bosta = !h.closest('input, textarea, select, dialog, [contenteditable]');
      if (e.key === 'F2') { e.preventDefault(); if (!document.querySelector('dialog[open]')) kutu.current?.select(); }
      else if (bosta && /^[0-9]$/.test(e.key) && !e.ctrlKey && !e.altKey && !e.metaKey && !document.querySelector('dialog[open]')) kutu.current?.focus();
    };
    addEventListener('keydown', tus);
    return () => removeEventListener('keydown', tus);
  }, []);

  const bul = () => {
    const s = ara.trim();
    if (!s) return;
    const no = barkoddanImei(s) ?? s.toUpperCase();
    // Satılmış cihazın kaydı müşteriye açılmaz.
    const kayit = d.stoktaki(no) ?? (gizli ? undefined : d.gecmisi(no)[0]);
    if (kayit) {
      setAra('');
      git(`stok/${kayit.id}`);
    } else if (barkoddanImei(s) && !gizli) {
      setAra('');
      setTaslak((t) => ({ ...t, seriIle: false, kimlik: no, sorgu: undefined }));
      git('alis');
    } else {
      const l = d.stok.filter((c) => aramayaUyar(c, s));
      if (l.length === 1) git(`stok/${l[0]!.id}`);
      else git('stok');
    }
  };

  const secili = { '': 'ozet', aktar: 'dukkanim', sat: 'stok' }[sayfa] ?? sayfa;
  return (
    <div className="cati">
      <nav aria-label="Ana menü">
        <div className="dukkan"><strong>{d.dukkan?.ad}</strong>{ornek && <span className="damga">ÖRNEK</span>}</div>
        <button className="ana" onClick={() => git('alis')} aria-current={sayfa === 'alis' ? 'page' : undefined}><Plus size={18} /> Alış</button>
        {menu.map(([y, ad, Simge]) => (
          <a key={y} href={`#/${y}`} aria-current={secili === y ? 'page' : undefined}><Simge size={20} aria-hidden /> <span>{ad}</span></a>
        ))}
        <small className="marka"><img src="./logo.svg" alt="" width="24" height="24" /> {MARKA}</small>
      </nav>
      <header className="ust">
        <form role="search" onSubmit={(e) => { e.preventDefault(); bul(); }}>
          <Search size={18} aria-hidden />
          <input
            ref={kutu} value={ara} aria-label="IMEI okutun veya model arayın" placeholder="IMEI okutun veya model arayın" autoComplete="off" spellCheck={false}
            onChange={(e) => { setAra(e.target.value); if (sayfa !== 'stok' && e.target.value && !/^\d+$/.test(e.target.value)) git('stok'); }}
            onKeyDown={(e) => { if (e.key === 'Escape') setAra(''); }}
          />
          {ara ? <button type="button" className="simge" aria-label="Aramayı temizle" onClick={() => { setAra(''); kutu.current?.focus(); }}><X size={18} /></button> : <kbd>F2</kbd>}
        </form>
        {esit && !gizli && <EsitlemeDugmesi e={esit} />}
        <button className={`gizle${gizli ? ' acik' : ''}`} aria-pressed={gizli} onClick={() => gizle(!gizli)} title={gizli ? undefined : 'Alış fiyatı, masraf, kâr, veresiye ve bekleme süresi gizlenir'}>
          {gizli ? <EyeOff size={18} /> : <Eye size={18} />} <span>{gizli ? 'Müşteri görünümü' : 'Müşteri yanımda'}</span>
        </button>
      </header>
      <main>
        <HataSiniri key={sayfa}>
          {sayfa === 'stok' ? <Stok id={a || undefined} suzgec={b} ara={ara} aramaTemizle={() => setAra('')} />
            : sayfa === 'alis' ? <Alis t={taslak} setT={setTaslak} />
            : sayfa === 'sat' && a ? <SatisSayfasi id={a} />
            : sayfa === 'veresiye' ? <Veresiye id={a || undefined} />
            : sayfa === 'dukkanim' ? <Dukkanim />
            : sayfa === 'aktar' ? <Aktar />
            : <Ozet />}
        </HataSiniri>
      </main>
    </div>
  );
}

/** Bir ekran çökerse diğerleri çalışmaya devam eder, kullanıcı boş sayfa görmez. */
class HataSiniri extends Component<{ children: ReactNode }, { hata: boolean }> {
  override state = { hata: false };
  static getDerivedStateFromError() { return { hata: true }; }
  override componentDidCatch(h: unknown) { console.error(h); }
  override render() {
    return this.state.hata
      ? <div className="bos"><p>Bu ekran açılamadı. Kayıtlarınız duruyor.</p><button className="ikinci" onClick={() => location.reload()}>Sayfayı yenile</button></div>
      : this.props.children;
  }
}
