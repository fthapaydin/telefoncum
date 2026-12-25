import { useMemo, useState } from 'react';
import { Download, Tag } from 'lucide-react';
import { git, useOrtam } from '../baglam';
import { gunKodu, para, tarihYaz } from '../cekirdek/bicim';
import { kar, karFiyatla, masrafToplam } from '../cekirdek/hesap';
import { aramaBicimi } from '../cekirdek/katalog';
import { baslik, kimlikOf, odemeler, type Cihaz } from '../cekirdek/kayitlar';
import { cihazTablosu, csvYaz, indir } from '../veri/aktar';
import { CihazKarti } from './cihaz';
import { Bos, Etiket, Kar, Secim } from './parcalar';
import { CihazTablosu, type Sutun } from './tablo';
import { EtiketPenceresi } from './yazdir';

/** Büyük-küçük harf ve Türkçe harf farkı aramayı bozmaz; IMEI'nin bir parçası yeter. */
export function aramayaUyar(c: Cihaz, aranan: string): boolean {
  const metin = aramaBicimi(`${c.model} ${c.hafiza ?? ''} ${c.renk ?? ''} ${kimlikOf(c)}`);
  return aramaBicimi(aranan).split(' ').filter(Boolean).every((p) => metin.includes(p));
}

type Suzgec = 'tumu' | 'bekleyen' | 'fiyatsiz' | 'satilan';

const cihazSutunu: Sutun = {
  ad: 'Cihaz', sira: baslik,
  goster: (c) => <><b>{baslik(c)}</b><small>{[c.renk, c.pil !== undefined && `Pil %${c.pil}`].filter(Boolean).join(' · ')}</small></>,
};

export function Stok({ id, suzgec: s0, ara, aramaTemizle }: { id?: string; suzgec?: string; ara: string; aramaTemizle: () => void }) {
  const { d, gizli } = useOrtam();
  const [etiket, setEtiket] = useState(false);
  // Bekleme süresi ve satılanlar müşteriye pazarlık kozu verir.
  const suzgec: Suzgec = gizli ? 'tumu' : (['bekleyen', 'fiyatsiz', 'satilan'] as const).find((x) => x === s0) ?? 'tumu';
  const adres = (i?: string) => `stok/${i ?? ''}${suzgec === 'tumu' ? '' : `/${suzgec}`}`;
  const simdi = d.saat();
  const stok = d.stok;

  const hepsi = suzgec === 'bekleyen' ? stok.filter((c) => d.bekliyor(c)).reverse()
    : suzgec === 'fiyatsiz' ? stok.filter((c) => c.etiket === undefined)
    : suzgec === 'satilan' ? d.cihazlar.filter((c) => c.satis && c.silindi === undefined).sort((a, b) => b.satis!.tarih - a.satis!.tarih)
    : stok;
  const liste = ara.trim() ? hepsi.filter((c) => aramayaUyar(c, ara)) : hepsi;

  const sutunlar = useMemo<Sutun[]>(() => {
    const imei: Sutun = { ad: 'IMEI', az: true, sira: kimlikOf, goster: (c) => <span className="numara">{kimlikOf(c)}</span> };
    if (gizli) return [cihazSutunu, imei, { ad: 'Fiyat', sayi: true, sira: (c) => c.etiket, goster: (c) => <Etiket kurus={c.etiket} /> }];
    const alis: Sutun = { ad: 'Alış', sayi: true, az: true, sira: (c) => c.alis, goster: (c) => <>{para(c.alis)}{c.masraflar.length > 0 && <small>+{para(masrafToplam(c))} masraf</small>}</> };
    if (suzgec === 'satilan') {
      return [
        cihazSutunu, imei,
        { ad: 'Satıldı', sira: (c) => c.satis?.tarih, goster: (c) => <>{tarihYaz(c.satis!.tarih, simdi)}<small>{odemeler[c.satis!.odeme]}</small></> },
        alis,
        { ad: 'Satış', sayi: true, sira: (c) => c.satis?.fiyat, goster: (c) => para(c.satis!.fiyat) },
        { ad: 'Kâr', sayi: true, sira: kar, goster: (c) => <Kar kurus={kar(c)} /> },
      ];
    }
    return [
      cihazSutunu, imei,
      {
        ad: 'Stokta', sayi: true, sira: (c) => -c.alisTarih,
        goster: (c) => { const g = d.stokGunu(c); return <span className={d.bekliyor(c) ? 'bekleyen' : ''}>{g === 0 ? 'bugün' : `${g} gün`}</span>; },
      },
      alis,
      { ad: 'Etiket', sayi: true, sira: (c) => c.etiket, goster: (c) => <Etiket kurus={c.etiket} /> },
      { ad: 'Kâr', sayi: true, az: true, sira: (c) => (c.etiket === undefined ? undefined : karFiyatla(c, c.etiket)), goster: (c) => c.etiket === undefined ? <span className="ikincil">yok</span> : <Kar kurus={karFiyatla(c, c.etiket)} /> },
    ];
  }, [gizli, suzgec, d, simdi]);

  return (
    <div className={`liste-sayfa${id ? ' secimli' : ''}`} onKeyDown={(e) => { if (e.key === 'Escape' && id && !e.defaultPrevented) git(adres()); }}>
      <div className="liste">
        <div className="arac">
          {gizli ? <h1>Telefonlar</h1> : (
            <Secim
              ad="Liste" secili={suzgec} sec={(s) => s && git(`stok/${s === 'tumu' ? '' : `/${s}`}`)}
              secenekler={{ tumu: `Stokta ${stok.length}`, bekleyen: `30+ gün ${stok.filter((c) => d.bekliyor(c)).length}`, fiyatsiz: 'Fiyatsız', satilan: 'Satılan' }}
            />
          )}
          {!gizli && liste.length > 0 && (
            <div className="arac-sag">
              {suzgec !== 'satilan' && <button className="ikinci" title="Listedeki cihazların etiketini yazdır" onClick={() => setEtiket(true)}><Tag size={16} /> Etiketler</button>}
              <button className="ikinci" title="Listeyi Excel için indir" onClick={() => indir(`${suzgec === 'satilan' ? 'satilanlar' : 'stok'}-${gunKodu(simdi)}.csv`, csvYaz(cihazTablosu(liste)))}><Download size={16} /> Excel</button>
            </div>
          )}
        </div>
        <CihazTablosu
          ad="Cihazlar" liste={liste} sutunlar={sutunlar} secili={id} sec={(i) => git(adres(i))}
          bos={ara.trim() ? (
            <Bos yazi={`"${ara.trim()}" bulunamadı.`}><button className="ikinci" onClick={aramaTemizle}>Aramayı temizle</button></Bos>
          ) : suzgec === 'tumu' ? (
            <Bos yazi="Stokta telefon yok."><button className="ikinci" onClick={() => git('alis')}>Alış ekle</button><button className="ikinci" onClick={() => git('aktar')}>Excel'den al</button></Bos>
          ) : <Bos yazi={{ bekleyen: '30 günden uzun bekleyen telefon yok.', fiyatsiz: 'Bütün telefonların fiyatı yazılı.', satilan: 'Henüz satış yok.' }[suzgec]} />}
        />
      </div>
      {id && <aside aria-label="Seçilen cihaz"><CihazKarti key={id} id={id} kapat={() => git(adres())} /></aside>}
      {etiket && <EtiketPenceresi cihazlar={liste} kapat={() => setEtiket(false)} />}
    </div>
  );
}
