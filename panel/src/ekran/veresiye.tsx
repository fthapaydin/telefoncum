import { useState } from 'react';
import { ArrowLeft, X } from 'lucide-react';
import { git, useOrtam } from '../baglam';
import { gunFarki, para, saatYaz, tarihYaz, telefonYaz, vadeYazisi } from '../cekirdek/bicim';
import { etki, kalanBorc, siradakiVade } from '../cekirdek/hesap';
import { baslik, type Hareket, type Kisi } from '../cekirdek/kayitlar';
import { TutarPenceresi } from './cihaz';
import { Bolum, Bos, MusteriGorunumu, Onay, Pencere, Satir } from './parcalar';

export const hatirlatmaMesaji = (ad: string, dukkan: string, kalan: number, vade: number | null) =>
  `Merhaba ${ad.split(' ')[0]}, ${dukkan} hesabınızda ${para(kalan)} borç görünüyor.${vade === null ? '' : ` Ödeme günü ${tarihYaz(vade)}.`} Bilginize.`;

export function Veresiye({ id }: { id?: string }) {
  const { d, gizli } = useOrtam();
  if (gizli) return <MusteriGorunumu />;
  const l = d.alacaklar;
  const simdi = d.saat();
  const kisi = d.kisi(id);
  return (
    <div className={`liste-sayfa${kisi ? ' secimli' : ''}`}>
      <div className="liste kaydir">
        <div className="arac"><h1>Veresiye</h1><span>Toplam alacak <b className="buyukce">{para(l.reduce((a, x) => a + x.kalan, 0))}</b></span></div>
        {l.length ? (
          <div className="ic-liste">
            {l.map((a) => (
              <div key={a.kisi.id} className={a.kisi.id === id ? 'secili-satir' : ''}>
                <Satir ad={a.kisi.ad} alt={vadeYazisi(a.vade, simdi)} tikla={() => git(`veresiye/${a.kisi.id}`)}>
                  <b className={a.vade !== null && gunFarki(simdi, a.vade) < 0 ? 'zarar' : ''}>{para(a.kalan)}</b>
                </Satir>
              </div>
            ))}
          </div>
        ) : <Bos yazi={'Size borcu olan yok. Satışta "Veresiye"yi açınca kalan borç buraya yazılır.'} />}
      </div>
      {kisi && <aside aria-label="Seçilen kişi"><KisiKarti key={kisi.id} kisi={kisi} /></aside>}
    </div>
  );
}

function KisiKarti({ kisi }: { kisi: Kisi }) {
  const { d, dene, ornek } = useOrtam();
  const [acik, setAcik] = useState<'tahsilat' | 'mesaj' | Hareket | null>(null);
  const l = d.hareketleri(kisi.id);
  const kalan = kalanBorc(l);
  const vade = siradakiVade(l);
  const simdi = d.saat();
  const mesaj = hatirlatmaMesaji(kisi.ad, d.dukkan!.ad, kalan, vade);
  const kapat = () => git('veresiye');
  return (
    <div className="kart">
      <header className="kart-tepe"><button className="simge" aria-label="Listeye dön" onClick={kapat}><ArrowLeft className="geri" size={20} /><X className="carpi" size={20} /></button></header>
      <div className="kart-govde">
        <h1>{kisi.ad}</h1>
        {kisi.telefon && <p className="ikincil">{telefonYaz(kisi.telefon)}</p>}
        <p className="kalan"><small>Kalan borç</small><b>{para(kalan)}</b>{kalan > 0 && <span className={vade !== null && gunFarki(simdi, vade) < 0 ? 'zarar' : 'ikincil'}>{vadeYazisi(vade, simdi)}</span>}</p>
        {kalan > 0 && (
          <div className="yanyana">
            <button className="ana" onClick={() => setAcik('tahsilat')}>Tahsilat gir</button>
            {kisi.telefon && (ornek
              ? <button className="ikinci" onClick={() => setAcik('mesaj')}>WhatsApp'tan hatırlat</button>
              : <a className="ikinci" target="_blank" rel="noreferrer" href={`https://wa.me/${kisi.telefon.slice(1)}?text=${encodeURIComponent(mesaj)}`}>WhatsApp'tan hatırlat</a>)}
          </div>
        )}
        <Bolum baslik="Hareketler">
          {l.map((h) => {
            const c = d.cihaz(h.cihazId);
            const ters = d.terslendi(h);
            const ad = { borc: c ? baslik(c) : 'Borç', tahsilat: 'Tahsilat', borcTersi: 'İade, borç kapandı', tahsilatTersi: 'Yanlış tahsilat düzeltildi' }[h.tip];
            return (
              <Satir
                key={h.id} ad={ad} alt={`${tarihYaz(h.tarih, simdi)} ${saatYaz(h.tarih)}${ters ? ' · geçersiz' : ''}`}
                tikla={h.tip === 'borc' && c ? () => git(`stok/${c.id}`) : h.tip === 'tahsilat' && !ters ? () => setAcik(h) : undefined}
              ><b className={ters ? 'cizili' : ''}>{etki(h) < 0 ? '−' : '+'}{para(h.tutar)}</b></Satir>
            );
          })}
        </Bolum>
      </div>
      {acik === 'tahsilat' && <TutarPenceresi baslik="Alınan para" enCok={kalan} kapat={() => setAcik(null)} kaydet={(t) => d.tahsilat(kisi.id, t)} />}
      {acik === 'mesaj' && (
        <Pencere baslik="Hazır mesaj" kapat={() => setAcik(null)}>
          <p>{mesaj}</p>
          <p className="kucuk">Gerçek dükkânda bu mesaj WhatsApp'ta açılır, siz gönderirsiniz. Örnek dükkânda açılmaz.</p>
        </Pencere>
      )}
      {acik && typeof acik === 'object' && (
        <Onay
          baslik="Bu tahsilat yanlış mı?" dugme="Geçersiz say" kapat={() => setAcik(null)} evet={() => void dene(() => d.tahsilatDuzelt(acik.id))}
          yazi={<p>{para(acik.tutar)} tahsilat geçersiz sayılır ve borca geri eklenir. Satır silinmez, geçersiz olarak durur. Doğrusunu sonra yeniden girebilirsiniz.</p>}
        />
      )}
    </div>
  );
}
