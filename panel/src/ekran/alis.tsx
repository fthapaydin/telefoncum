import { useEffect, useRef, useState, type FormEvent } from 'react';
import { Check, ExternalLink } from 'lucide-react';
import { git, useOrtam } from '../baglam';
import { barkoddanImei, rakamlar, Sinir } from '../cekirdek/denetim';
import { hafizasiOlur } from '../cekirdek/katalog';
import { baslik, sorgular, type Sorgu } from '../cekirdek/kayitlar';
import { alisHatalari, bosAlis, type AlisGirdi } from '../veri/defter';
import { CihazSec } from './cihazSec';
import { enterSonraki, ilkHataya } from './form';
import { Alan, Bolum, MetinAlani, ParaAlani, Secim } from './parcalar';

/** Tek sayfalık alış. `t` üst bileşende durur: başka sekmeye geçince yazılanlar kaybolmaz (A-8). */
export function Alis({ t, setT }: { t: AlisGirdi; setT: (f: (t: AlisGirdi) => AlisGirdi) => void }) {
  const { d, dene, bildir } = useOrtam();
  const [denendi, setDenendi] = useState(false);
  const [mesgul, setMesgul] = useState(false);
  const f = useRef<HTMLFormElement>(null);
  const hepsi = alisHatalari(t, d.saat());
  const h = denendi ? hepsi : {};
  const y = <K extends keyof AlisGirdi>(k: K) => (v: AlisGirdi[K]) => setT((x) => ({ ...x, [k]: v }));
  const stoktaki = d.stoktaki(t.kimlik);
  const gecerli = !hepsi.kimlik;
  const eski = gecerli && !stoktaki ? d.gecmisi(t.kimlik)[0] : undefined;

  // IMEI okutularak gelindiyse sıradaki kutuya geçilir.
  useEffect(() => {
    f.current!.querySelectorAll<HTMLInputElement>('input:not([type=radio])')[t.kimlik ? 1 : 0]?.focus();
  }, []);

  const kaydet = async (e: FormEvent) => {
    e.preventDefault();
    setDenendi(true);
    if (stoktaki || Object.keys(hepsi).length) return void ilkHataya(f.current);
    setMesgul(true);
    const c = { ...t, hafiza: hafizasiOlur(t.model) ? t.hafiza : '' };
    let id = '';
    const tamam = await dene(async () => { id = (await d.alisYap(c)).id; });
    setMesgul(false);
    if (!tamam) return;
    setT(() => bosAlis());
    bildir('Alış kaydedildi.', { ad: 'Yeni alış', is: () => git('alis') });
    git(`stok/${id}`);
  };

  return (
    <div className="sayfa">
      <h1>Alış</h1>
      <form ref={f} className="alis" onSubmit={(e) => void kaydet(e)} onKeyDown={enterSonraki} noValidate>
        <Bolum baslik="Cihaz">
          <div className="ic">
            <Alan
              ad={t.seriIle ? 'Seri no' : 'IMEI'} deger={t.kimlik} maxLength={t.seriIle ? Sinir.seriEnCok : 60} inputMode={t.seriIle ? 'text' : 'numeric'}
              placeholder={t.seriIle ? '' : 'Okutun veya yazın'} className="numara"
              degis={(s) => setT((x) => ({ ...x, sorgu: undefined, kimlik: x.seriIle ? s.trim().toUpperCase() : barkoddanImei(s) ?? rakamlar(s).slice(0, 15) }))}
              hata={stoktaki ? `Bu telefon stokta kayıtlı: ${baslik(stoktaki)}.` : h.kimlik ?? (!t.seriIle && t.kimlik.length === 15 ? hepsi.kimlik : null)}
              sag={gecerli && !stoktaki ? <Check size={20} className="dogru" aria-label="Numara doğru" /> : undefined}
            />
            <div className="yan">
              {stoktaki && <button type="button" className="yazi" onClick={() => git(`stok/${stoktaki.id}`)}>Kaydı aç</button>}
              <button type="button" className="yazi" onClick={() => setT((x) => ({ ...x, seriIle: !x.seriIle, kimlik: '', sorgu: undefined }))}>
                {t.seriIle ? 'IMEI ile kaydet' : 'Tablet, saat, kulaklık: seri no ile'}
              </button>
              {gecerli && !t.seriIle && !stoktaki && (
                <a className="yazi" href="https://www.turkiye.gov.tr/imei-sorgulama" target="_blank" rel="noreferrer" onClick={() => void navigator.clipboard?.writeText(t.kimlik).then(() => bildir('IMEI kopyalandı. Açılan sayfaya yapıştırın.'), () => {})}>
                  e-Devlet'te sorgula <ExternalLink size={14} />
                </a>
              )}
            </div>
            {eski && <p className="kucuk">Bu telefonu daha önce sattınız. Geri alım olarak kaydedilir. <button type="button" className="yazi" onClick={() => git(`stok/${eski.id}`)}>Eski kaydı aç</button></p>}
            {gecerli && !t.seriIle && !stoktaki && <Secim<Sorgu> ad="Sorgu sonucu (isterseniz)" birakilir secenekler={sorgular} secili={t.sorgu ?? ''} sec={(s) => y('sorgu')(s || undefined)} />}
            <CihazSec deger={t} degis={(x) => setT((e) => ({ ...e, ...x }))} hatalar={h} />
          </div>
        </Bolum>
        <div>
          <Bolum baslik="Fiyat">
            <div className="ic iki">
              <ParaAlani ad="Alış fiyatı" deger={t.alis} degis={y('alis')} hata={h.alis} className="buyuk-kutu" />
              <ParaAlani ad="Etiket fiyatı (isterseniz)" deger={t.etiket} degis={y('etiket')} hata={h.etiket} className="buyuk-kutu" />
            </div>
          </Bolum>
          <Bolum baslik="Satan kişi">
            <div className="ic iki">
              <Alan ad="Adı soyadı" deger={t.saticiAd} degis={y('saticiAd')} hata={h.saticiAd} maxLength={Sinir.adEnCok} />
              <Alan ad="Telefonu" deger={t.saticiTel} degis={y('saticiTel')} hata={h.saticiTel} inputMode="tel" maxLength={20} />
            </div>
          </Bolum>
          <Bolum baslik="Diğer">
            <div className="ic">
              <Alan ad="Pil sağlığı (%)" deger={t.pil} degis={(s) => y('pil')(rakamlar(s).slice(0, 3))} hata={h.pil} inputMode="numeric" />
              <MetinAlani ad="Not" deger={t.aciklama} degis={(s) => y('aciklama')(s.slice(0, Sinir.notEnCok))} hata={h.aciklama} />
            </div>
          </Bolum>
          <div className="form-alt">
            <button className="ana" disabled={mesgul}>Alışı kaydet</button>
            <button type="button" className="yazi" onClick={() => { setT(() => bosAlis()); setDenendi(false); }}>Formu temizle</button>
            <span className="kucuk">Enter sonraki kutu, Ctrl+Enter kaydet. Tutanağı kayıttan sonra yazdırabilirsiniz.</span>
          </div>
        </div>
      </form>
    </div>
  );
}
