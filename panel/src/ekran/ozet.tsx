import { useState } from 'react';
import { ChevronLeft, ChevronRight, Download, Printer } from 'lucide-react';
import { git, useOrtam } from '../baglam';
import { aylar, gunBasi, gunFarki, para, paraIsaretli, tarihYaz } from '../cekirdek/bicim';
import { kar, masrafToplam, type AyOzeti } from '../cekirdek/hesap';
import { baslik, kimlikOf, odemeler, type Cihaz } from '../cekirdek/kayitlar';
import { cihazTablosu, csvYaz, indir } from '../veri/aktar';
import { Bolum, Bos, Kar, MusteriGorunumu, Satir, Secim } from './parcalar';
import { yazdir } from './yazdir';

export function Ozet() {
  const { d, gizli, ornek } = useOrtam();
  const [geri, setGeri] = useState(0);
  const [liste, setListe] = useState<'satis' | 'alis'>('satis');
  if (gizli) return <MusteriGorunumu />;
  const simdi = d.saat();
  const b = new Date(simdi);
  const ay = new Date(b.getFullYear(), b.getMonth() - geri);
  const o = d.ozet(ay);
  const ayAdi = `${aylar[ay.getMonth()]}${ay.getFullYear() === b.getFullYear() ? '' : ` ${ay.getFullYear()}`}`;
  const kayitlar = liste === 'satis' ? o.satislar : o.alislar;
  const alacaklar = d.alacaklar;
  const geciken = alacaklar.filter((a) => a.vade !== null && a.vade < gunBasi(simdi));
  const bekleyen = d.stok.filter((c) => d.bekliyor(c)).length;
  const fiyatsiz = d.stok.filter((c) => c.etiket === undefined).length;

  return (
    <div className="sayfa ozet">
      <section className={`ay${o.netKar < 0 ? ' zararda' : ''}`} aria-label={`${ayAdi} özeti`}>
        <div className="ay-ad">
          <button className="simge" aria-label="Önceki ay" onClick={() => setGeri(geri + 1)}><ChevronLeft size={20} /></button>
          <span>{ayAdi} net kâr</span>
          {geri > 0 && <button className="simge" aria-label="Sonraki ay" onClick={() => setGeri(geri - 1)}><ChevronRight size={20} /></button>}
        </div>
        <strong>{paraIsaretli(o.netKar)}</strong>
        <dl>
          <div><dt>Satış</dt><dd>{para(o.satisToplam)}</dd></div>
          <div><dt>Alış fiyatları</dt><dd>− {para(o.satilanAlis)}</dd></div>
          <div><dt>Masraf</dt><dd>− {para(o.masraf)}</dd></div>
        </dl>
      </section>
      <div className="ozet-iki">
        <Bolum baslik={`${ayAdi} kayıtları`} sag={kayitlar.length > 0 && (
          <span className="arac-sag">
            <button className="ikinci" onClick={() => yazdir(<AyDokumu o={o} ad={ayAdi} dukkan={d.dukkan!.ad} ornek={ornek} />, 'size: A4; margin: 15mm')}><Printer size={16} /> Yazdır</button>
            <button className="ikinci" onClick={() => indir(`${liste === 'satis' ? 'satislar' : 'alislar'}-${ay.getFullYear()}-${String(ay.getMonth() + 1).padStart(2, '0')}.csv`, csvYaz(cihazTablosu(kayitlar)))}><Download size={16} /> Excel</button>
          </span>
        )}>
          <div className="ic dar"><Secim ad="Kayıt türü" secenekler={{ satis: `${o.satislar.length} satış`, alis: `${o.alislar.length} alış` }} secili={liste} sec={(l) => l && setListe(l)} /></div>
          {!kayitlar.length && <Bos yazi={liste === 'satis' ? 'Bu ay satış yok.' : 'Bu ay alış yok.'} />}
          {kayitlar.map((c) => liste === 'satis'
            ? <Satir key={c.id} ad={baslik(c)} alt={`${tarihYaz(c.satis!.tarih, simdi)} · ${para(c.satis!.fiyat)}`} tikla={() => git(`stok/${c.id}/satilan`)}><Kar kurus={kar(c)} /></Satir>
            : <Satir key={c.id} ad={baslik(c)} alt={`${tarihYaz(c.alisTarih, simdi)}${c.takasSatisId ? ' · takasla geldi' : ''}`} tikla={() => git(`stok/${c.id}${c.satis ? '/satilan' : ''}`)}>{para(c.alis)}</Satir>)}
        </Bolum>
        <div>
          <Bolum baslik="Bugün">
            <Satir ad="Stoktaki para" alt={`${d.stok.length} cihaz, masraflarla`} tikla={() => git('stok')}><b className="buyukce">{para(d.stoktakiPara)}</b></Satir>
            <Satir ad="Alacak" alt={`${alacaklar.length} kişi`} tikla={() => git('veresiye')}><b className="buyukce">{para(alacaklar.reduce((a, x) => a + x.kalan, 0))}</b></Satir>
          </Bolum>
          {geciken.length + bekleyen + fiyatsiz > 0 && (
            <Bolum baslik="Bakılacaklar">
              {geciken.slice(0, 5).map((a) => <Satir key={a.kisi.id} ad={a.kisi.ad} alt={`Ödeme günü ${gunFarki(a.vade!, simdi)} gün geçti`} tikla={() => git(`veresiye/${a.kisi.id}`)}><b className="zarar">{para(a.kalan)}</b></Satir>)}
              {bekleyen > 0 && <Satir ad="30 günden uzun bekleyen" tikla={() => git('stok//bekleyen')}>{bekleyen} cihaz</Satir>}
              {fiyatsiz > 0 && <Satir ad="Fiyatı yazılmamış" tikla={() => git('stok//fiyatsiz')}>{fiyatsiz} cihaz</Satir>}
            </Bolum>
          )}
        </div>
      </div>
    </div>
  );
}

const satirlar = (l: Cihaz[]) => l.map((c) => (
  <tr key={c.id}>
    <td>{tarihYaz(c.satis!.tarih)}</td><td>{baslik(c)}<br /><small>{kimlikOf(c)}</small></td><td>{odemeler[c.satis!.odeme]}</td>
    <td>{para(c.alis)}</td><td>{para(masrafToplam(c))}</td><td>{para(c.satis!.fiyat)}</td><td>{paraIsaretli(kar(c))}</td>
  </tr>
));

function AyDokumu({ o, ad, dukkan, ornek }: { o: AyOzeti; ad: string; dukkan: string; ornek: boolean }) {
  return (
    <article className="belge dokum">
      <header><strong>{dukkan}</strong>{ornek && <span className="damga">ÖRNEK</span>}</header>
      <h1>{ad} satışları</h1>
      <table>
        <thead><tr>{['Tarih', 'Cihaz', 'Ödeme', 'Alış', 'Masraf', 'Satış', 'Kâr'].map((x) => <th key={x}>{x}</th>)}</tr></thead>
        <tbody>{satirlar(o.satislar)}</tbody>
        <tfoot><tr><td colSpan={3}>{o.satislar.length} satış</td><td>{para(o.satilanAlis)}</td><td>{para(o.masraf)}</td><td>{para(o.satisToplam)}</td><td>{paraIsaretli(o.netKar)}</td></tr></tfoot>
      </table>
      <p>Bu ay {o.alislar.length} cihaz alındı, {para(o.alisToplam)} ödendi. Vergi hesabı içermez.</p>
    </article>
  );
}
