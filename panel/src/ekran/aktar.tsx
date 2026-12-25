import { useState } from 'react';
import { git, useOrtam } from '../baglam';
import { gunKodu } from '../cekirdek/bicim';
import { csvYaz, dosyaOku, indir, metinTablosu, onizle, type Hucre } from '../veri/aktar';
import { Bolum, Bos, MusteriGorunumu } from './parcalar';

const ENCOK = 5 * 1024 * 1024;
const kalip = [['IMEI', 'Model', 'Hafıza', 'Renk', 'Pil', 'Alış tarihi', 'Alış fiyatı', 'Etiket fiyatı', 'Satan kişi', 'Satan telefonu', 'Not']];

/** W-5: önce önizleme, onaysız hiçbir şey yazılmaz. */
export function Aktar() {
  const { d, gizli, dene } = useOrtam();
  const [tablo, setTablo] = useState<Hucre[][] | null>(null);
  const [hata, setHata] = useState('');
  const [mesgul, setMesgul] = useState(false);
  const [yalnizHatali, setYalniz] = useState(false);
  if (gizli) return <MusteriGorunumu />;

  const dosya = async (f?: File) => {
    if (!f) return;
    setHata('');
    if (!/\.(xlsx|csv|txt)$/i.test(f.name)) return setHata('Yalnızca .xlsx ve .csv dosyası açılır. Eski .xls dosyasını Excel\'de açıp "Farklı kaydet" ile .xlsx yapın.');
    if (f.size > ENCOK) return setHata('Dosya 5 MB\'tan büyük. Yalnızca cihaz listesini içeren bir dosya seçin.');
    setMesgul(true);
    try {
      setTablo(await dosyaOku(f));
    } catch {
      setHata('Dosya açılamadı. Şifreli veya bozuk olabilir. Hücreleri kopyalayıp aşağıya yapıştırmayı deneyin.');
    }
    setMesgul(false);
  };

  if (!tablo) {
    return (
      <div className="sayfa orta">
        <h1>Excel'den cihaz al</h1>
        <Bolum>
          <div className="ic">
            <p>İlk satırda sütun adları olmalı. <b>IMEI</b>, <b>Model</b> ve <b>Alış fiyatı</b> zorunlu; hafıza, renk, pil, etiket, tarih, satan kişi ve not isteğe bağlı. Sütunların sırası önemli değil.</p>
            <button className="yazi" onClick={() => indir('ornek-liste.csv', csvYaz(kalip))}>Boş örnek dosyayı indir</button>
            <label
              className="birak" onDragOver={(e) => e.preventDefault()}
              onDrop={(e) => { e.preventDefault(); void dosya(e.dataTransfer.files[0]); }}
            >
              <input type="file" accept=".xlsx,.csv,.txt" onChange={(e) => { void dosya(e.target.files?.[0]); e.target.value = ''; }} />
              {mesgul ? 'Açılıyor…' : 'Dosya seçin veya buraya bırakın (.xlsx, .csv)'}
            </label>
            {hata && <p className="hata" role="alert">{hata}</p>}
            <div className="alan">
              <label htmlFor="yapistir">Ya da Excel'de hücreleri kopyalayıp buraya yapıştırın</label>
              <textarea id="yapistir" rows={5} onPaste={(e) => { const s = e.clipboardData.getData('text/plain'); if (s.includes('\n') || s.includes('\t')) { e.preventDefault(); setHata(''); setTablo(metinTablosu(s)); } }} />
            </div>
          </div>
        </Bolum>
      </div>
    );
  }

  const o = onizle(tablo, d);
  const dogru = o.satirlar.filter((s) => !s.hatalar.length);
  const hatali = o.satirlar.filter((s) => s.hatalar.length);
  const goster = (yalnizHatali ? hatali : [...hatali, ...dogru]).slice(0, 300);
  const kaydet = async () => {
    setMesgul(true);
    if (await dene(() => d.topluAl(dogru.map((s) => s.girdi)), `${dogru.length} cihaz stoğa eklendi.`)) git('stok');
    setMesgul(false);
  };
  return (
    <div className="sayfa">
      <h1>Kontrol edin</h1>
      {o.eksik.length > 0 ? (
        <Bos yazi={`Şu sütunlar bulunamadı: ${o.eksik.join(', ')}. İlk satırdaki sütun adlarını düzeltip yeniden deneyin.`} />
      ) : !o.satirlar.length ? <Bos yazi="Dosyada cihaz satırı yok." /> : (
        <>
          <p><b>{dogru.length}</b> cihaz eklenmeye hazır.{hatali.length > 0 && <> <b className="zarar">{hatali.length}</b> satırda sorun var, bunlar eklenmez. Dosyada düzeltip yeniden seçebilirsiniz.</>}</p>
          {hatali.length > 0 && dogru.length > 0 && <label className="onayk"><input type="checkbox" checked={yalnizHatali} onChange={(e) => setYalniz(e.target.checked)} /> Yalnızca sorunlu satırları göster</label>}
          <div className="tablo onizleme" tabIndex={0} role="region" aria-label="Önizleme">
            <table>
              <thead><tr>{['Satır', 'IMEI / seri no', 'Model', 'Hafıza', 'Renk', 'Tarih', 'Alış', 'Etiket', 'Sorun'].map((x) => <th key={x}>{x}</th>)}</tr></thead>
              <tbody>
                {goster.map((s) => (
                  <tr key={s.no}>
                    <td>{s.no}</td><td className="numara">{s.girdi.kimlik}</td><td>{s.girdi.model}</td><td>{s.girdi.hafiza}</td><td>{s.girdi.renk}</td>
                    <td>{s.girdi.tarih ? gunKodu(s.girdi.tarih) : 'bugün'}</td><td>{s.girdi.alis}</td><td>{s.girdi.etiket}</td><td className="hata">{s.hatalar.join(' ')}</td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
          {o.satirlar.length > goster.length && !yalnizHatali && <p className="kucuk">İlk {goster.length} satır gösteriliyor, hepsi denetlendi.</p>}
        </>
      )}
      <div className="form-alt">
        {dogru.length > 0 && <button className="ana" disabled={mesgul} onClick={() => void kaydet()}>{dogru.length} cihazı stoğa ekle</button>}
        <button className="ikinci" onClick={() => setTablo(null)}>Başka dosya seç</button>
      </div>
    </div>
  );
}
