import { useState } from 'react';
import { FileSpreadsheet } from 'lucide-react';
import { git, useOrtam } from '../baglam';
import { gunFarki, gunKodu, telefonYaz } from '../cekirdek/bicim';
import { adHatasi, Sinir, telefonHatasi } from '../cekirdek/denetim';
import { baslik, kimlikOf, type Dukkan } from '../cekirdek/kayitlar';
import { cihazTablosu, csvYaz, indir } from '../veri/aktar';
import { ornekDoldur } from '../veri/ornek';
import { Alan, Bolum, Bos, MusteriGorunumu, Onay, Satir } from './parcalar';

/** Kayıtlar baştan dolarken dükkân bilgisi kısa süre yoktur; form yeni bilgiyle kurulur. */
export function Dukkanim() {
  const { d } = useOrtam();
  return d.dukkan ? <Icerik x={d.dukkan} /> : <p className="aciliyor">Kayıtlar hazırlanıyor…</p>;
}

function Icerik({ x }: { x: Dukkan }) {
  const { d, gizli, dene, ornek, esit, cikis } = useOrtam();
  const [cikiyor, setCikiyor] = useState(false);
  const [g, setG] = useState({ ad: x.ad, telefon: telefonYaz(x.telefon), adres: x.adres });
  const [denendi, setDenendi] = useState(false);
  const [onay, setOnay] = useState<'doldur' | 'bosalt' | null>(null);
  if (gizli) return <MusteriGorunumu />;
  const adH = adHatasi(g.ad, 'Dükkân adı');
  const telH = telefonHatasi(g.telefon, true);
  const y = (k: keyof typeof g) => (s: string) => setG((e) => ({ ...e, [k]: s }));
  return (
    <div className="sayfa orta">
      <h1>Dükkânım</h1>
      <Bolum baslik="Dükkân bilgisi">
        <form className="ic" noValidate onSubmit={(e) => { e.preventDefault(); setDenendi(true); if (!adH && !telH) void dene(() => d.dukkanKaydet(g), 'Dükkân bilgisi kaydedildi.'); }}>
          <div className="iki">
            <Alan ad="Dükkân adı" deger={g.ad} degis={y('ad')} hata={denendi ? adH : null} maxLength={Sinir.adEnCok} />
            <Alan ad="Telefon" deger={g.telefon} degis={y('telefon')} hata={denendi ? telH : null} inputMode="tel" maxLength={20} />
          </div>
          <Alan ad="Adres (tutanakta yazar)" deger={g.adres} degis={y('adres')} maxLength={Sinir.adresEnCok} />
          <div className="form-alt"><button className="ana">Kaydet</button></div>
        </form>
      </Bolum>
      <Bolum baslik="Kayıtlar">
        <Satir ad="Excel'den cihaz al" alt="Eski listenizi tek seferde stoğa ekleyin" tikla={() => git('aktar')}><FileSpreadsheet size={18} /></Satir>
        <Satir ad="Bütün cihazları Excel olarak indir" alt={`${d.cihazlar.filter((c) => c.silindi === undefined).length} kayıt`} tikla={() => indir(`cihazlar-${gunKodu(d.saat())}.csv`, csvYaz(cihazTablosu(d.cihazlar.filter((c) => c.silindi === undefined))))} />
      </Bolum>
      <Bolum baslik="Çöp kutusu">
        {d.cop.length ? d.cop.map((c) => (
          <Satir key={c.id} ad={baslik(c)} alt={`${kimlikOf(c)} · ${Sinir.copGun - gunFarki(c.silindi!, d.saat())} gün sonra kalıcı silinir`}>
            <button className="yazi" onClick={() => void dene(() => d.geriAl(c.id), 'Kayıt geri alındı.')}>Geri al</button>
          </Satir>
        )) : <Bos yazi="Çöp kutusu boş. Silinen kayıt 30 gün burada durur." />}
      </Bolum>
      {esit && (
        <Bolum baslik="Oturum">
          <Satir ad="Çıkış yap" alt="Bu bilgisayardaki kopya silinir; kayıtlarınız hesabınızda durur" tikla={() => setCikiyor(true)} />
        </Bolum>
      )}
      {cikiyor && esit && (
        <Onay
          baslik="Çıkış yapılsın mı?" dugme="Çıkış yap" tehlikeli={esit.durum.bekleyen + esit.durum.reddedilen.length > 0} kapat={() => setCikiyor(false)} evet={() => void cikis()}
          yazi={esit.durum.bekleyen + esit.durum.reddedilen.length > 0
            ? <p><b>{esit.durum.bekleyen + esit.durum.reddedilen.length} kayıt henüz gönderilmedi.</b> Şimdi çıkarsanız bu kayıtlar silinir, geri gelmez. Önce internete bağlanıp gönderilmesini bekleyin.</p>
            : <p>Bütün kayıtlar hesabınıza gönderildi. Yeniden girince hepsi gelir.</p>}
        />
      )}
      {ornek && (
        <Bolum baslik="Kendi dükkânınız">
          <Satir ad="Google ile gir" alt="Örnek dükkândaki kayıtlar kendi dükkânınıza geçmez" tikla={() => void cikis()} />
        </Bolum>
      )}
      {ornek && (
        <Bolum baslik="Örnek dükkân">
          <div className="ic">
            <p>Kayıtlar uydurmadır ve bu tarayıcıdan çıkmaz. İstediğinizi ekleyip silebilirsiniz.</p>
            <div className="yanyana">
              <button className="ikinci" onClick={() => setOnay('doldur')}>Baştan doldur</button>
              <button className="ikinci" onClick={() => setOnay('bosalt')}>Boş dükkânla dene</button>
            </div>
          </div>
        </Bolum>
      )}
      {onay && (
        <Onay
          baslik={onay === 'doldur' ? 'Örnek dükkân baştan dolsun mu?' : 'Boş dükkânla denensin mi?'} dugme={onay === 'doldur' ? 'Baştan doldur' : 'Kayıtları boşalt'} kapat={() => setOnay(null)}
          yazi={<p>{onay === 'doldur' ? 'Örnekte yaptığınız değişiklikler silinir, geri gelmez.' : 'Bütün örnek kayıtlar silinir. Sonra "Baştan doldur" ile geri getirebilirsiniz.'}</p>}
          evet={() => void dene(async () => { await d.bosalt(); if (onay === 'doldur') await ornekDoldur(d); else await d.dukkanKaydet(x); })}
        />
      )}
    </div>
  );
}
