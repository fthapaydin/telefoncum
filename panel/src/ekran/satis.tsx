import { useRef, useState, type FormEvent } from 'react';
import { X } from 'lucide-react';
import { git, useOrtam } from '../baglam';
import { gunKodu, para, paraCoz, paraYalin, telefonYaz } from '../cekirdek/bicim';
import { adHatasi, barkoddanImei, kimlikHatasi, rakamlar, Sinir, telefonHatasi, tutarHatasi } from '../cekirdek/denetim';
import { karFiyatla, masrafToplam } from '../cekirdek/hesap';
import { hafizasiOlur } from '../cekirdek/katalog';
import { baslik, kimlikOf, odemeler, stokta, type Cihaz, type Kisi, type Odeme } from '../cekirdek/kayitlar';
import { CihazSec } from './cihazSec';
import { enterSonraki, ilkHataya } from './form';
import { Alan, Anahtar, Bolum, Bos, Etiket, Kar, ParaAlani, Satir, Secim } from './parcalar';

export function SatisSayfasi({ id }: { id: string }) {
  const { d } = useOrtam();
  const c = d.cihaz(id);
  if (!c || !stokta(c)) {
    return <Bos yazi={c?.satis ? 'Bu telefon satılmış.' : 'Bu telefon stokta değil.'}><button className="ikinci" onClick={() => git(c?.satis ? `stok/${id}` : 'stok')}>{c?.satis ? 'Kaydı aç' : 'Stoğa dön'}</button></Bos>;
  }
  return <Form key={id} c={c} />;
}

function Form({ c }: { c: Cihaz }) {
  const { d, gizli, dene } = useOrtam();
  const f = useRef<HTMLFormElement>(null);
  const [denendi, setDenendi] = useState(false);
  const [mesgul, setMesgul] = useState(false);
  const [fiyat, setFiyat] = useState(c.etiket === undefined ? '' : paraYalin(c.etiket));
  const [odeme, setOdeme] = useState<Odeme>('nakit');
  const [takasVar, setTakasVar] = useState(false);
  const [t, setT] = useState({ kimlik: '', seriIle: false, model: '', hafiza: '', renk: '', bedel: '' });
  const [veresiye, setVeresiye] = useState(false);
  const [v, setV] = useState({ pesin: '', ad: '', tel: '', vade: '' });
  const [kisi, setKisi] = useState<Kisi | null>(null);

  const satis = paraCoz(fiyat);
  const takas = takasVar ? paraCoz(t.bedel) ?? 0 : 0;
  // Takastan sonra elden veya veresiye tamamlanacak tutar.
  const kalan = (satis ?? 0) - takas;
  const alinan = veresiye ? paraCoz(v.pesin) ?? 0 : kalan;
  const borc = kalan - alinan;
  const kimlik = t.kimlik.toUpperCase();

  const hatalar: Record<string, string | null> = {
    fiyat: tutarHatasi(satis, 'Satış fiyatı'),
    ...(takasVar && {
      kimlik: kimlikHatasi(kimlik, t.seriIle) ?? (kimlik === kimlikOf(c) ? 'Sattığınız telefonun numarası.' : d.stoktaki(kimlik) ? 'Bu telefon stokta kayıtlı.' : null),
      model: adHatasi(t.model, 'Model'),
      bedel: tutarHatasi(paraCoz(t.bedel), 'Takas bedeli') ?? (kalan < 0 ? 'Takas bedeli satış fiyatını geçiyor.' : null),
    }),
    ...(veresiye && {
      pesin: borc < 0 ? `En çok ${para(Math.max(0, kalan))} olabilir.` : borc === 0 ? 'Borç kalmıyor. Veresiyeyi kapatın.' : null,
      ad: kisi ? null : adHatasi(v.ad, 'Müşterinin adı'),
      tel: kisi ? null : telefonHatasi(v.tel),
    }),
  };
  const h = (k: string) => (denendi ? hatalar[k] : null);
  const oneri = kisi || v.ad.trim().length < 2 ? [] : d.kisiler.filter((k) => k.ad.toLocaleLowerCase('tr').includes(v.ad.trim().toLocaleLowerCase('tr'))).slice(0, 4);

  const kaydet = async (e: FormEvent) => {
    e.preventDefault();
    setDenendi(true);
    if (Object.values(hatalar).some(Boolean)) return void ilkHataya(f.current);
    setMesgul(true);
    const [y, a, g] = v.vade.split('-').map(Number);
    const tamam = await dene(() => d.sat(c.id, {
      fiyat: satis!, pesin: alinan, odeme,
      takas: takasVar ? { kimlik, seriIle: t.seriIle, model: t.model, hafiza: hafizasiOlur(t.model) ? t.hafiza : '', renk: t.renk, tutar: takas } : undefined,
      ...(veresiye && { kisiId: kisi?.id, kisiAd: kisi?.ad ?? v.ad, kisiTel: kisi?.telefon ?? v.tel, vade: y ? new Date(y, a! - 1, g).getTime() : undefined }),
    }), `${baslik(c)} satıldı.`);
    setMesgul(false);
    if (tamam) git(`stok/${c.id}`);
  };

  return (
    <div className="sayfa">
      <h1>Satış</h1>
      <form ref={f} className="satis" onSubmit={(e) => void kaydet(e)} onKeyDown={enterSonraki} noValidate>
        <div>
          <Bolum>
            <div className="ic">
              <ParaAlani ad="Satış fiyatı" deger={fiyat} degis={setFiyat} hata={h('fiyat')} autoFocus className="buyuk-kutu" onFocus={(e) => e.currentTarget.select()} />
              <Secim ad="Ödeme" secenekler={odemeler} secili={odeme} sec={(o) => o && setOdeme(o)} />
            </div>
          </Bolum>
          <Bolum>
            <Anahtar ad="Takas var" acik={takasVar} degis={setTakasVar} />
            {takasVar && (
              <div className="ic">
                <Alan
                  ad={t.seriIle ? 'Aldığınız cihazın seri no\'su' : 'Aldığınız telefonun IMEI\'si'} deger={t.kimlik} className="numara" inputMode={t.seriIle ? 'text' : 'numeric'} maxLength={t.seriIle ? 20 : 60}
                  degis={(s) => setT((x) => ({ ...x, kimlik: x.seriIle ? s.trim().toUpperCase() : barkoddanImei(s) ?? rakamlar(s).slice(0, 15) }))}
                  hata={t.kimlik.length === 15 && !t.seriIle ? hatalar.kimlik : h('kimlik')}
                />
                <div className="yan"><button type="button" className="yazi" onClick={() => setT((x) => ({ ...x, seriIle: !x.seriIle, kimlik: '' }))}>{t.seriIle ? 'IMEI ile kaydet' : 'Tablet, saat, kulaklık: seri no ile'}</button></div>
                <CihazSec ad="Modeli" deger={t} degis={(x) => setT((e) => ({ ...e, ...x }))} hatalar={{ model: h('model') ?? undefined }} />
                <ParaAlani ad="Takas bedeli" deger={t.bedel} degis={(bedel) => setT((x) => ({ ...x, bedel }))} hata={h('bedel')} yardim="Telefon bu fiyatla stoğa girer." />
              </div>
            )}
            <Anahtar ad="Veresiye" acik={veresiye} degis={setVeresiye} />
            {veresiye && (
              <div className="ic">
                <div className="iki">
                  <ParaAlani ad="Şimdi alınan" deger={v.pesin} degis={(pesin) => setV((x) => ({ ...x, pesin }))} hata={h('pesin')} placeholder="0" />
                  <Alan ad="Ödeme günü (isterseniz)" type="date" deger={v.vade} min={gunKodu(d.saat())} degis={(vade) => setV((x) => ({ ...x, vade }))} />
                </div>
                {kisi ? (
                  <Satir ad={kisi.ad} alt={d.kalan(kisi.id) > 0 ? `Eski borcu ${para(d.kalan(kisi.id))}` : 'Kayıtlı müşteri'}>
                    {telefonYaz(kisi.telefon)}
                    <button type="button" className="simge kucuk-simge" aria-label="Kişiyi değiştir" onClick={() => setKisi(null)}><X size={16} /></button>
                  </Satir>
                ) : (
                  <>
                    <div className="iki">
                      <Alan ad="Müşterinin adı" deger={v.ad} degis={(ad) => setV((x) => ({ ...x, ad }))} hata={h('ad')} maxLength={Sinir.adEnCok} />
                      <Alan ad="Telefonu" deger={v.tel} degis={(tel) => setV((x) => ({ ...x, tel }))} hata={h('tel')} inputMode="tel" maxLength={20} />
                    </div>
                    {oneri.map((k) => <Satir key={k.id} ad={k.ad} alt="Kayıtlı müşteri" tikla={() => setKisi(k)}>{telefonYaz(k.telefon)}</Satir>)}
                  </>
                )}
              </div>
            )}
          </Bolum>
        </div>
        <aside className="ozetkart">
          <h2>{baslik(c)}</h2>
          <p className="ikincil">{[c.renk, c.pil !== undefined && `Pil %${c.pil}`].filter(Boolean).join(' · ')}</p>
          <Etiket kurus={satis ?? undefined} buyuk />
          <dl>
            {!gizli && satis !== null && (
              <div><dt>Kâr<small>alış {para(c.alis)}{masrafToplam(c) > 0 && ` + masraf ${para(masrafToplam(c))}`}</small></dt><dd><Kar kurus={karFiyatla(c, satis)} className="buyukce" /></dd></div>
            )}
            {takasVar && <div><dt>Takas</dt><dd>{para(takas)}</dd></div>}
            {satis !== null && kalan >= 0 && borc >= 0 && <div><dt>{odemeler[odeme]}</dt><dd>{para(alinan)}</dd></div>}
            {veresiye && borc > 0 && <div><dt>Borç</dt><dd>{para(borc)}</dd></div>}
          </dl>
          <button className="ana tam" disabled={mesgul}>Satışı kaydet</button>
          <button type="button" className="yazi" onClick={() => git(`stok/${c.id}`)}>Vazgeç</button>
        </aside>
      </form>
    </div>
  );
}
