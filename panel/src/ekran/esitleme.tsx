import { useState, useSyncExternalStore } from 'react';
import { Cloud, CloudAlert, CloudOff, CloudUpload } from 'lucide-react';
import { git, useOrtam } from '../baglam';
import { para, paraYalin, saatYaz, tarihYaz, telefonYaz } from '../cekirdek/bicim';
import { baslik, type Cihaz, type Hareket } from '../cekirdek/kayitlar';
import { bosAlis } from '../veri/defter';
import type { Durum, EsitDepo } from '../veri/esitle';
import type { Is } from '../veri/yerel';
import { Bolum, Pencere } from './parcalar';

export const useDurum = (e: EsitDepo): Durum => useSyncExternalStore(e.abone, () => e.durum);

/** Reddedilen işi telefoncunun diliyle anlatır (H-4). */
export function isAnlat(is: Is): { ad: string; alis?: Cihaz; cihazId?: string } {
  const c = is.kalemler.find((k) => k.tur === 'cihaz');
  const y = c?.yeni as unknown as Cihaz | null | undefined;
  const e = c?.eski as unknown as Cihaz | null | undefined;
  const h = is.kalemler.find((k) => k.tur === 'hareket')?.yeni as unknown as Hareket | undefined;
  if (y && !e) return { ad: `Alış: ${baslik(y)}, ${para(y.alis)}`, alis: y };
  if (y?.satis && !e?.satis) return { ad: `Satış: ${baslik(y)}, ${para(y.satis.fiyat)}`, cihazId: y.id };
  if (e?.satis && y && !y.satis) return { ad: `İade: ${baslik(y)}`, cihazId: y.id };
  if (y?.silindi && !e?.silindi) return { ad: `Silme: ${baslik(y)}`, cihazId: y.id };
  if (y) return { ad: `Düzeltme: ${baslik(y)}`, cihazId: y.id };
  if (h) return { ad: `${h.tip === 'tahsilat' ? 'Tahsilat' : 'Tahsilat düzeltmesi'}: ${para(h.tutar)}` };
  return { ad: c ? 'Çöp kutusunu boşaltma' : 'Dükkân bilgisi' };
}

/** W-7: kaç kayıt bekliyor, en son ne zaman eşitlendi, kabul edilmeyen var mı? */
export function EsitlemeDugmesi({ e }: { e: EsitDepo }) {
  const { d } = useOrtam();
  const s = useDurum(e);
  const [acik, setAcik] = useState(false);
  const red = s.reddedilen.length;
  const [Simge, yazi] = red ? [CloudAlert, `${red} kayıt gönderilemedi`] as const
    : s.sorun === 'oturum' ? [CloudAlert, 'Yeniden giriş gerekiyor'] as const
    : s.sorun === 'kota' ? [CloudOff, `Yarın gönderilecek: ${s.bekleyen}`] as const
    : s.bagli === false ? [CloudOff, s.bekleyen ? `İnternet yok, ${s.bekleyen} kayıt bekliyor` : 'İnternet yok'] as const
    : s.bekleyen ? [CloudUpload, `${s.bekleyen} kayıt gönderiliyor`] as const
    : [Cloud, 'Eşitlendi'] as const;
  return (
    <>
      <button className={`esit${red || s.sorun ? ' sorunlu' : ''}`} onClick={() => setAcik(true)} aria-label={`Eşitleme: ${yazi}`}><Simge size={18} aria-hidden /> <span>{yazi}</span></button>
      {acik && (
        <Pencere baslik="Eşitleme" kapat={() => setAcik(false)}>
          <p>
            {s.sonEsitleme === null ? 'Bu açılışta henüz eşitlenmedi.' : `Son eşitleme: ${tarihYaz(s.sonEsitleme, d.saat())} ${saatYaz(s.sonEsitleme)}.`}{' '}
            {s.bekleyen > 0 ? `${s.bekleyen} kayıt gönderilmeyi bekliyor; internet gelince kendiliğinden gider.` : red ? '' : 'Bekleyen kayıt yok.'}
          </p>
          {s.sorun === 'kota' && <p>Bugünkü ücretsiz sınır doldu. Çalışmaya devam edebilirsiniz, kayıtlar yarın kendiliğinden gönderilir.</p>}
          {s.sorun === 'oturum' && <p>Oturum kapanmış. Dükkânım sayfasından çıkıp yeniden girmeden önce bekleyen kayıt olup olmadığına bakın.</p>}
          {red > 0 && (
            <Bolum baslik="Gönderilemeyenler">
              {s.reddedilen.map((is) => <Reddedilen key={is.no} is={is} e={e} kapat={() => setAcik(false)} />)}
            </Bolum>
          )}
        </Pencere>
      )}
    </>
  );
}

function Reddedilen({ is, e, kapat }: { is: Is; e: EsitDepo; kapat: () => void }) {
  const { d, setTaslak } = useOrtam();
  const a = isAnlat(is);
  const yeniden = () => {
    const c = a.alis!;
    setTaslak(() => ({
      ...bosAlis(), seriIle: !c.imei, kimlik: c.imei ?? c.seri ?? '', model: c.model, hafiza: c.hafiza ?? '', renk: c.renk ?? '', pil: c.pil ? String(c.pil) : '',
      alis: paraYalin(c.alis), etiket: c.etiket ? paraYalin(c.etiket) : '', saticiAd: c.saticiAd, saticiTel: telefonYaz(c.saticiTel), aciklama: c.aciklama, sorgu: c.sorgu,
    }));
    void e.redSil(is.no);
    kapat();
    git('alis');
  };
  return (
    <div className="red">
      <b>{a.ad}</b>
      <small>{tarihYaz(is.zaman, d.saat())} {saatYaz(is.zaman)}</small>
      <p className="hata">{is.red}</p>
      <div className="yanyana">
        {a.alis && <button className="ikinci" onClick={yeniden}>Düzelt</button>}
        {a.cihazId && d.cihaz(a.cihazId) && <button className="ikinci" onClick={() => { kapat(); git(`stok/${a.cihazId}`); }}>Kaydı aç</button>}
        <button className="yazi" onClick={() => void e.redSil(is.no)}>Gördüm, kaldır</button>
      </div>
    </div>
  );
}
