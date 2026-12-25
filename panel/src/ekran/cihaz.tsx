import { useRef, useState, type FormEvent } from 'react';
import { ArrowLeft, Pencil, Plus, Printer, Tag, Trash2, X } from 'lucide-react';
import { git, useOrtam } from '../baglam';
import { para, paraCoz, paraYalin, saatYaz, tarihYaz, telefonYaz } from '../cekirdek/bicim';
import { adHatasi, istegeBagliTutar, pilHatasi, rakamlar, Sinir, telefonHatasi, tutarHatasi } from '../cekirdek/denetim';
import { borcHesapla, kar, karFiyatla, maliyet } from '../cekirdek/hesap';
import { hafizasiOlur } from '../cekirdek/katalog';
import { baslik, kimlikOf, odemeler, sorgular, stokta, type Cihaz } from '../cekirdek/kayitlar';
import { CihazSec } from './cihazSec';
import { enterSonraki, ilkHataya } from './form';
import { Alan, Bolum, Bos, Etiket, Kar, MetinAlani, Onay, ParaAlani, Pencere, Satir, Secim } from './parcalar';
import { BelgePenceresi, EtiketPenceresi } from './yazdir';

type Acik = 'fiyat' | 'masraf' | 'duzelt' | 'belge' | 'etiket' | 'iade' | null;

/** Seçilen cihazın bütün bilgileri; stok ve satış listelerinin sağında durur. */
export function CihazKarti({ id, kapat }: { id: string; kapat: () => void }) {
  const { d, gizli, dene, bildir } = useOrtam();
  const [acik, setAcik] = useState<Acik>(null);
  const c = d.cihaz(id);
  if (!c || c.silindi !== undefined) return <Bos yazi="Bu kayıt silinmiş."><button className="ikinci" onClick={kapat}>Kapat</button></Bos>;
  const gecmis = d.gecmisi(kimlikOf(c), c.id);
  const kapa = () => setAcik(null);

  const sil = async () => {
    if (!(await dene(() => d.sil(c.id)))) return;
    kapat();
    bildir(`${baslik(c)} silindi. 30 gün çöp kutusunda durur.`, { ad: 'Geri al', is: () => void dene(() => d.geriAl(c.id)) });
  };

  return (
    <div className="kart" key={c.id}>
      <header className="kart-tepe">
        <button className="simge" aria-label="Listeye dön" title="Listeye dön (Esc)" onClick={kapat}><ArrowLeft className="geri" size={20} /><X className="carpi" size={20} /></button>
        <div className="kart-dugmeler">
          <button className="simge" title="Etiket yazdır" aria-label="Etiket yazdır" onClick={() => setAcik('etiket')}><Tag size={18} /></button>
          {!gizli && (
            <>
              <button className="simge" title="Alım tutanağı yazdır" aria-label="Alım tutanağı yazdır" onClick={() => setAcik('belge')}><Printer size={18} /></button>
              <button className="simge" title="Bilgileri düzelt" aria-label="Bilgileri düzelt" onClick={() => setAcik('duzelt')}><Pencil size={18} /></button>
              {stokta(c) && <button className="simge" title="Kaydı sil" aria-label="Kaydı sil" onClick={() => void sil()}><Trash2 size={18} /></button>}
            </>
          )}
        </div>
      </header>

      <div className="kart-govde">
        <h1>{baslik(c)}</h1>
        <p className="ikincil">
          {[c.renk, c.pil !== undefined && `Pil sağlığı %${c.pil}`, stokta(c) && !gizli && (d.stokGunu(c) === 0 ? 'bugün alındı' : `${d.stokGunu(c)} gündür stokta`)].filter(Boolean).join(' · ')}
        </p>
        <div className="kart-fiyat">
          {c.satis ? <strong>Satıldı · {tarihYaz(c.satis.tarih, d.saat())}</strong> : (
            <>
              <Etiket kurus={c.etiket} buyuk />
              {!gizli && <button className="yazi" onClick={() => setAcik('fiyat')}>{c.etiket === undefined ? 'Fiyat yaz' : 'Değiştir'}</button>}
            </>
          )}
        </div>
        {stokta(c) && <button className="ana tam" onClick={() => git(`sat/${c.id}`)}>Sat</button>}

        {!gizli && <Hesap c={c} masraf={() => setAcik('masraf')} />}
        {!gizli && c.satis && <SatisBilgisi c={c} iade={() => setAcik('iade')} />}

        <Bolum baslik="Bilgiler">
          <Satir ad={c.imei ? 'IMEI' : 'Seri no'}><span className="numara">{kimlikOf(c)}</span></Satir>
          {!gizli && (
            <>
              {c.sorgu && <Satir ad="IMEI sorgusu">{sorgular[c.sorgu]}</Satir>}
              <Satir ad="Alış tarihi">{tarihYaz(c.alisTarih)} {saatYaz(c.alisTarih)}</Satir>
              {c.saticiAd && <Satir ad={c.takasSatisId ? 'Takas eden' : 'Satan kişi'} alt={telefonYaz(c.saticiTel)}>{c.saticiAd}</Satir>}
              {c.tutanak && <Satir ad="Alım tutanağı" alt="İmza yalnızca telefonda durur">Telefonda imzalı</Satir>}
              {c.aciklama && <p className="not">{c.aciklama}</p>}
            </>
          )}
        </Bolum>

        {!gizli && gecmis.length + c.iadeler.length > 0 && (
          <Bolum baslik="Geçmişi">
            {[...c.iadeler].reverse().map((s) => (
              <Satir key={s.id} ad="İade edildi" alt={`${tarihYaz(s.tarih)} satıldı, ${tarihYaz(s.iadeTarih!)} geri geldi`}>{para(s.fiyat)}</Satir>
            ))}
            {gecmis.map((g) => (
              <Satir key={g.id} ad={`${tarihYaz(g.alisTarih)} alındı`} alt={g.satis && `${tarihYaz(g.satis.tarih)} satıldı`} tikla={() => git(`stok/${g.id}`)}><Kar kurus={kar(g)} /></Satir>
            ))}
          </Bolum>
        )}
      </div>

      {acik === 'fiyat' && <TutarPenceresi baslik="Etiket fiyatı" ilk={c.etiket} kapat={kapa} kaydet={(t) => d.cihazDuzelt(c.id, { etiket: t })} />}
      {acik === 'masraf' && <MasrafPenceresi c={c} kapat={kapa} />}
      {acik === 'duzelt' && <DuzeltPenceresi c={c} kapat={kapa} />}
      {acik === 'belge' && <BelgePenceresi c={c} kapat={kapa} />}
      {acik === 'etiket' && <EtiketPenceresi cihazlar={[c]} kapat={kapa} />}
      {acik === 'iade' && <IadeOnayi c={c} kapat={kapa} />}
    </div>
  );
}

function Hesap({ c, masraf }: { c: Cihaz; masraf: () => void }) {
  const { d, dene, bildir } = useOrtam();
  const fiyat = c.satis?.fiyat ?? c.etiket;
  return (
    <Bolum baslik="Hesap" sag={<button className="yazi" onClick={masraf}><Plus size={16} /> Masraf ekle</button>}>
      <Satir ad="Alış" alt={c.takasSatisId && 'Takas bedeli'}>{para(c.alis)}</Satir>
      {c.masraflar.map((m) => (
        <Satir key={m.id} ad={m.ad} alt={tarihYaz(m.tarih, d.saat())}>
          {para(m.tutar)}
          <button
            className="simge kucuk-simge" aria-label={`${m.ad} masrafını sil`} title="Sil"
            onClick={() => void dene(() => d.masrafSil(c.id, m.id)).then((t) => {
              if (t) bildir(`${m.ad} masrafı silindi.`, { ad: 'Geri al', is: () => void dene(() => d.masrafEkle(c.id, m.ad, m.tutar)) });
            })}
          ><X size={16} /></button>
        </Satir>
      ))}
      <Satir ad={c.satis ? 'Kâr' : fiyat === undefined ? 'Bağlanan para' : 'Etiketten satılırsa kâr'}>
        {fiyat === undefined ? <b className="buyukce">{para(maliyet(c))}</b> : <Kar kurus={karFiyatla(c, fiyat)} className="buyukce" />}
      </Satir>
    </Bolum>
  );
}

function SatisBilgisi({ c, iade }: { c: Cihaz; iade: () => void }) {
  const { d } = useOrtam();
  const s = c.satis!;
  const takas = d.cihaz(s.takasCihazId);
  const kisi = d.kisi(s.kisiId);
  const borc = borcHesapla(s);
  return (
    <Bolum baslik="Satış" sag={<button className="yazi" onClick={iade}>İade al</button>}>
      <Satir ad="Satış fiyatı">{para(s.fiyat)}</Satir>
      {s.takas > 0 && <Satir ad="Takas" alt={takas && baslik(takas)} tikla={takas && takas.silindi === undefined ? () => git(`stok/${takas.id}`) : undefined}>{para(s.takas)}</Satir>}
      {s.pesin > 0 && <Satir ad="Alınan" alt={odemeler[s.odeme]}>{para(s.pesin)}</Satir>}
      {borc > 0 && <Satir ad="Veresiye">{para(borc)}</Satir>}
      {kisi && <Satir ad="Müşteri" alt={telefonYaz(kisi.telefon)} tikla={d.hareketleri(kisi.id).length ? () => git(`veresiye/${kisi.id}`) : undefined}>{kisi.ad}</Satir>}
    </Bolum>
  );
}

function IadeOnayi({ c, kapat }: { c: Cihaz; kapat: () => void }) {
  const { d, dene } = useOrtam();
  const [o] = useState(() => d.iadeOnizle(c.id));
  return (
    <Onay
      baslik="İade alınsın mı?" dugme="İade al" kapat={kapat} evet={() => void dene(() => d.iade(c.id), 'İade alındı. Telefon stokta.')}
      yazi={<>
        <p>Telefon stoğa döner, bu satışın kârı silinir.</p>
        {o.geriVerilecek > 0 && <p>Müşteriye <b>{para(o.geriVerilecek)}</b> geri verin.</p>}
        {o.kapananBorc > 0 && <p>Kalan <b>{para(o.kapananBorc)}</b> borcu kapanır.</p>}
        {o.takasCihaz && <p>Takasta aldığınız {baslik(o.takasCihaz)} stokta kalır. Müşteriye verirseniz o kaydı silin; geri vermezseniz {para(c.satis!.takas)} ödeyin.</p>}
      </>}
    />
  );
}

export function TutarPenceresi({ baslik: b, ilk, enCok, kapat, kaydet }: {
  baslik: string; ilk?: number; enCok?: number; kapat: () => void; kaydet: (t: number) => Promise<unknown>;
}) {
  const { dene } = useOrtam();
  const [s, setS] = useState(ilk === undefined ? '' : paraYalin(ilk));
  const [denendi, setDenendi] = useState(false);
  const t = paraCoz(s);
  const hata = tutarHatasi(t, b) ?? (enCok !== undefined && t! > enCok ? `Kalan borç ${para(enCok)}. Daha fazlası yazılamaz.` : null);
  return (
    <Pencere baslik={b} kapat={kapat}>
      <form onSubmit={(e) => { e.preventDefault(); setDenendi(true); if (!hata) void dene(() => kaydet(t!)).then((o) => o && kapat()); }}>
        <ParaAlani ad={b} deger={s} degis={setS} hata={denendi ? hata : null} autoFocus className="buyuk-kutu" />
        {enCok !== undefined && <button type="button" className="yazi" onClick={() => setS(paraYalin(enCok))}>Hepsi: {para(enCok)}</button>}
        <footer><button className="ana">Kaydet</button></footer>
      </form>
    </Pencere>
  );
}

const masrafAdlari = ['Ekran', 'Batarya', 'Arka cam', 'Kargo', 'Komisyon', 'Kutu'];
function MasrafPenceresi({ c, kapat }: { c: Cihaz; kapat: () => void }) {
  const { d, dene } = useOrtam();
  const [ad, setAd] = useState('');
  const [s, setS] = useState('');
  const [denendi, setDenendi] = useState(false);
  const f = useRef<HTMLFormElement>(null);
  const adH = ad.trim() ? null : 'Masrafı seçin veya yazın.';
  const tH = tutarHatasi(paraCoz(s));
  return (
    <Pencere baslik="Masraf ekle" kapat={kapat}>
      <form ref={f} onKeyDown={enterSonraki} onSubmit={(e) => { e.preventDefault(); setDenendi(true); if (adH || tH) return void ilkHataya(f.current); void dene(() => d.masrafEkle(c.id, ad, paraCoz(s))).then((o) => o && kapat()); }}>
        <Secim ad="Hazır adlar" secenekler={masrafAdlari} secili={masrafAdlari.includes(ad) ? ad : ''} sec={setAd} />
        <Alan ad="Masraf" deger={ad} degis={setAd} hata={denendi ? adH : null} maxLength={Sinir.masrafAdEnCok} autoFocus />
        <ParaAlani ad="Tutar" deger={s} degis={setS} hata={denendi ? tH : null} />
        <footer><button className="ana">Kaydet</button></footer>
      </form>
    </Pencere>
  );
}

function DuzeltPenceresi({ c, kapat }: { c: Cihaz; kapat: () => void }) {
  const { d, dene } = useOrtam();
  const f = useRef<HTMLFormElement>(null);
  const [denendi, setDenendi] = useState(false);
  const [g, setG] = useState({
    model: c.model, hafiza: c.hafiza ?? '', renk: c.renk ?? '', pil: c.pil === undefined ? '' : String(c.pil), alis: paraYalin(c.alis),
    etiket: c.etiket === undefined ? '' : paraYalin(c.etiket), saticiAd: c.saticiAd, saticiTel: telefonYaz(c.saticiTel), aciklama: c.aciklama,
  });
  const y = (k: keyof typeof g) => (s: string) => setG((x) => ({ ...x, [k]: s }));
  const h: Partial<Record<keyof typeof g, string | null>> = {
    model: adHatasi(g.model, 'Model'), pil: pilHatasi(g.pil), alis: tutarHatasi(paraCoz(g.alis), 'Alış fiyatı'), etiket: istegeBagliTutar(g.etiket, 'Etiket fiyatı'),
    saticiAd: g.saticiAd.trim() ? adHatasi(g.saticiAd) : null, saticiTel: telefonHatasi(g.saticiTel),
  };
  const g1 = (k: keyof typeof g) => (denendi ? h[k] : null);
  const kaydet = async (e: FormEvent) => {
    e.preventDefault();
    setDenendi(true);
    if (Object.values(h).some(Boolean)) return void ilkHataya(f.current);
    const tamam = await dene(() => d.cihazDuzelt(c.id, {
      model: g.model, hafiza: hafizasiOlur(g.model) ? g.hafiza : undefined, renk: g.renk, pil: g.pil ? Number(g.pil) : undefined,
      alis: paraCoz(g.alis)!, etiket: paraCoz(g.etiket) ?? undefined, saticiAd: g.saticiAd, saticiTel: g.saticiTel, aciklama: g.aciklama,
    }), 'Bilgiler düzeltildi.');
    if (tamam) kapat();
  };
  return (
    <Pencere baslik="Bilgileri düzelt" kapat={kapat}>
      <form ref={f} onSubmit={(e) => void kaydet(e)} onKeyDown={enterSonraki}>
        <CihazSec deger={g} degis={(x) => setG((e) => ({ ...e, ...x }))} hatalar={{ model: g1('model') ?? undefined }} />
        <div className="iki">
          <Alan ad="Pil sağlığı (%)" deger={g.pil} degis={(s) => y('pil')(rakamlar(s).slice(0, 3))} hata={g1('pil')} inputMode="numeric" />
          <ParaAlani ad="Etiket fiyatı" deger={g.etiket} degis={y('etiket')} hata={g1('etiket')} />
        </div>
        {c.tutanak ? <p className="kucuk">Alış fiyatı ve satan kişi imzalı tutanakta yazdığı için değiştirilemez.</p> : (
          <>
            <ParaAlani ad="Alış fiyatı" deger={g.alis} degis={y('alis')} hata={g1('alis')} />
            <div className="iki">
              <Alan ad="Satan kişi" deger={g.saticiAd} degis={y('saticiAd')} hata={g1('saticiAd')} maxLength={Sinir.adEnCok} />
              <Alan ad="Telefonu" deger={g.saticiTel} degis={y('saticiTel')} hata={g1('saticiTel')} inputMode="tel" maxLength={20} />
            </div>
          </>
        )}
        <MetinAlani ad="Not" deger={g.aciklama} degis={(s) => y('aciklama')(s.slice(0, Sinir.notEnCok))} />
        <footer><button className="ana">Kaydet</button></footer>
      </form>
    </Pencere>
  );
}
