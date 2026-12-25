import { useEffect, useRef, useState, type ReactNode } from 'react';
import { flushSync } from 'react-dom';
import { createRoot } from 'react-dom/client';
import JsBarcode from 'jsbarcode';
import { useOrtam } from '../baglam';
import { para, saatYaz, tarihYaz, telefonYaz } from '../cekirdek/bicim';
import { kimlikNoGecerli, rakamlar } from '../cekirdek/denetim';
import { baslik, kimlikOf, type Cihaz, type Dukkan } from '../cekirdek/kayitlar';
import { Alan, Anahtar, Pencere, Secim } from './parcalar';

/** Sayfayı gizleyip yalnızca verilen içeriği yazdırır (W-6). Bitince içerik silinir. */
export function yazdir(icerik: ReactNode, sayfa: string) {
  const kap = document.createElement('div');
  kap.id = 'baski';
  const stil = document.createElement('style');
  stil.textContent = `@page { ${sayfa} }`;
  document.body.append(kap);
  document.head.append(stil);
  const kok = createRoot(kap);
  flushSync(() => kok.render(icerik));
  const topla = () => { removeEventListener('afterprint', topla); kok.unmount(); kap.remove(); stil.remove(); };
  addEventListener('afterprint', topla);
  // Barkod ve yazı tipi çizildikten sonra pencere açılsın.
  void document.fonts.ready.then(() => setTimeout(() => window.print(), 50));
}

const Bilgi = ({ ad, deger }: { ad: string; deger?: string }) => <tr><th>{ad}</th><td>{deger || ' '}</td></tr>;

export function AlimBelgesi({ c, dukkan, ornek, kimlikNo, adres }: { c: Cihaz; dukkan: Dukkan; ornek: boolean; kimlikNo: string; adres: string }) {
  return (
    <article className="belge">
      <header>
        <div><strong>{dukkan.ad}</strong><br />{telefonYaz(dukkan.telefon)}{dukkan.adres && <><br />{dukkan.adres}</>}</div>
        {ornek && <span className="damga">ÖRNEK</span>}
      </header>
      <h1>İkinci el cihaz alım tutanağı</h1>
      <h2>Cihaz</h2>
      <table><tbody>
        <Bilgi ad="Model" deger={baslik(c)} />
        <Bilgi ad={c.imei ? 'IMEI' : 'Seri no'} deger={kimlikOf(c)} />
        {c.renk && <Bilgi ad="Renk" deger={c.renk} />}
      </tbody></table>
      <h2>Satan kişi</h2>
      <table><tbody>
        <Bilgi ad="Adı soyadı" deger={c.saticiAd} />
        <Bilgi ad="T.C. kimlik no" deger={kimlikNo} />
        <Bilgi ad="Telefonu" deger={telefonYaz(c.saticiTel)} />
        <Bilgi ad="Adresi" deger={adres} />
      </tbody></table>
      <h2>Alım</h2>
      <table><tbody>
        <Bilgi ad="Bedel" deger={para(c.alis)} />
        <Bilgi ad="Tarih" deger={`${tarihYaz(c.alisTarih)} ${saatYaz(c.alisTarih)}`} />
      </tbody></table>
      <p>
        Yukarıda bilgileri yazılı cihazı belirtilen bedelle {dukkan.ad} işletmesine sattım ve bedelini aldım.
        Cihazın bana ait olduğunu, üzerinde başkasının hakkı bulunmadığını beyan ederim.
      </p>
      <footer><div>Satan<i /><strong>{c.saticiAd || ' '}</strong></div><div>Alan<i /><strong>{dukkan.ad}</strong></div></footer>
    </article>
  );
}

/** Kimlik no ve adres yalnızca kâğıda yazılır; pencere kapanınca unutulur (G-10). */
export function BelgePenceresi({ c, kapat }: { c: Cihaz; kapat: () => void }) {
  const { d, ornek } = useOrtam();
  const [no, setNo] = useState('');
  const [adres, setAdres] = useState('');
  const hata = no && !kimlikNoGecerli(no) ? 'Kimlik no hatalı. 11 rakamı kontrol edin.' : null;
  return (
    <Pencere baslik="Alım tutanağı yazdır" kapat={kapat}>
      <form onSubmit={(e) => { e.preventDefault(); if (!hata) { yazdir(<AlimBelgesi c={c} dukkan={d.dukkan!} ornek={ornek} kimlikNo={no} adres={adres.trim()} />, 'size: A4; margin: 18mm'); kapat(); } }}>
        <p className="kucuk">Buraya yazdıklarınız yalnızca kâğıda basılır, kaydedilmez. Boş bırakırsanız kalemle doldurulur.</p>
        <Alan ad="T.C. kimlik no" deger={no} degis={(s) => setNo(rakamlar(s).slice(0, 11))} hata={no.length === 11 ? hata : null} inputMode="numeric" autoFocus />
        <Alan ad="Adresi" deger={adres} degis={setAdres} maxLength={160} />
        {c.tutanak && <p className="kucuk">Bu cihazın telefonda imzalanmış tutanağı var. İmza yalnızca o telefonda durur, buradan yazdırılamaz.</p>}
        <footer><button className="ana" disabled={!!hata}>A4 yazdır</button></footer>
      </form>
    </Pencere>
  );
}

function Barkod({ no }: { no: string }) {
  const r = useRef<SVGSVGElement>(null);
  useEffect(() => { JsBarcode(r.current, no, { format: 'CODE128', width: 2, height: 40, margin: 0, fontSize: 18, textMargin: 1 }); }, [no]);
  return <svg ref={r} />;
}

const boylar = { '50x30': '50 × 30 mm', '40x30': '40 × 30 mm', '60x40': '60 × 40 mm' };

export function CihazEtiketi({ c, boy, fiyat }: { c: Cihaz; boy: string; fiyat: boolean }) {
  const [en, yuk] = boy.split('x');
  return (
    <div className="cihaz-etiketi" style={{ width: `${en}mm`, height: `${yuk}mm` }}>
      <strong>{baslik(c)}</strong>
      <span>{[c.renk, c.pil && `Pil %${c.pil}`].filter(Boolean).join(' · ')}</span>
      {fiyat && c.etiket !== undefined && <b>{para(c.etiket)}</b>}
      <Barkod no={kimlikOf(c)} />
    </div>
  );
}

export function EtiketPenceresi({ cihazlar, kapat }: { cihazlar: Cihaz[]; kapat: () => void }) {
  const [boy, setBoy] = useState<keyof typeof boylar>('50x30');
  const [fiyat, setFiyat] = useState(true);
  const c = cihazlar[0]!;
  const [en, yuk] = boy.split('x');
  return (
    <Pencere baslik={cihazlar.length === 1 ? 'Etiket yazdır' : `${cihazlar.length} etiket yazdır`} kapat={kapat}>
      <div className="etiket-onizle"><CihazEtiketi c={c} boy={boy} fiyat={fiyat} /></div>
      <Secim ad="Etiket boyu" secenekler={boylar} secili={boy} sec={(b) => b && setBoy(b)} />
      <Anahtar ad="Fiyat da yazsın" acik={fiyat} degis={setFiyat} />
      <footer>
        <button className="ana" autoFocus onClick={() => { yazdir(<>{cihazlar.map((x) => <CihazEtiketi key={x.id} c={x} boy={boy} fiyat={fiyat} />)}</>, `size: ${en}mm ${yuk}mm; margin: 0`); kapat(); }}>
          Yazdır
        </button>
      </footer>
    </Pencere>
  );
}
