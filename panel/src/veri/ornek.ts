// Örnek dükkân; telefondaki örnekle aynı kayıtlar (lib/data/ornek_dukkan.dart).
// Kayıtlar gerçek işlemlerle, geçmiş tarihli girilir: ekrandaki her sayı
// panelin kendi hesabından çıkar.
import { paraYalin } from '../cekirdek/bicim';
import { imeiGecerli } from '../cekirdek/denetim';
import { bosAlis, type Defter } from './defter';

/** Gerçek bir telefona ait olmayan, denetim basamağı doğru numara. */
export function ornekImei(sira: number): string {
  const govde = `35000000${String(sira).padStart(6, '0')}`;
  return [...'0123456789'].map((i) => govde + i).find(imeiGecerli)!;
}

interface Ek { etiket?: number; pil?: number; satici?: string; tel?: string; seri?: string }

export async function ornekDoldur(d: Defter) {
  const asil = d.saat;
  const simdi = asil();
  const b = new Date(simdi);
  const gunSaat = (once: number, saat = 14, dk = 0) => {
    const t = new Date(b.getFullYear(), b.getMonth(), b.getDate() - once, saat, dk).getTime();
    d.saat = () => Math.min(t, simdi);
  };
  const gun = (fark: number) => new Date(b.getFullYear(), b.getMonth(), b.getDate() + fark).getTime();
  // Satışlar bu ayın içinde kalsın ki özet ayın başında da dolu görünsün.
  const buAy = (once: number) => Math.min(once, b.getDate() - 1);
  const al = (no: number, once: number, model: string, hafiza: string, renk: string, tl: number, e: Ek = {}) => {
    gunSaat(once, 10 + (no % 8), (no * 7) % 60);
    return d.alisYap({
      ...bosAlis(),
      seriIle: !!e.seri, kimlik: e.seri ?? ornekImei(no), model, hafiza, renk, pil: e.pil ? String(e.pil) : '',
      alis: paraYalin(tl * 100), etiket: e.etiket ? paraYalin(e.etiket * 100) : '',
      saticiAd: e.satici ?? '', saticiTel: e.tel ?? '', sorgu: e.seri ? undefined : 'kayitli',
    });
  };
  try {
    await d.dukkanKaydet({ ad: 'Yıldız İletişim', telefon: '0555 000 00 00', adres: 'Örnek Mah. Çarşı Cad. No: 1' });

    const s1 = await al(1, 60, 'iPhone 12', '128 GB', 'Siyah', 14500, { pil: 84, satici: 'Kerem Aydın', tel: '0555 000 00 11' });
    await d.masrafEkle(s1.id, 'Batarya', 120000);
    gunSaat(buAy(18), 16, 20);
    await d.sat(s1.id, { fiyat: 1890000, pesin: 1890000, odeme: 'nakit' });

    const s2 = await al(2, 47, 'Galaxy A55', '128 GB', 'Lacivert', 10200, { pil: 96 });
    gunSaat(buAy(12), 12, 5);
    await d.sat(s2.id, { fiyat: 1375000, pesin: 600000, odeme: 'nakit', kisiAd: 'Hasan Demir', kisiTel: '0555 000 00 21', vade: gun(-4) });

    const s3 = await al(3, 40, 'iPhone 14', '128 GB', 'Mavi', 24300, { pil: 89, satici: 'Selin Koç', tel: '0555 000 00 12' });
    await d.masrafEkle(s3.id, 'Ekran', 260000);
    gunSaat(buAy(8), 17, 40);
    await d.sat(s3.id, {
      fiyat: 3150000, pesin: 2170000, odeme: 'havale', takas: { kimlik: ornekImei(4), model: 'iPhone 11', tutar: 980000 },
      kisiAd: 'Elif Şahin', kisiTel: '0555 000 00 22',
    });

    const s4 = await al(5, 33, 'Redmi Note 12', '128 GB', 'Gri', 5600, { pil: 93 });
    gunSaat(buAy(5), 11, 15);
    await d.sat(s4.id, { fiyat: 540000, pesin: 540000, odeme: 'kart' });

    const s5 = await al(6, 21, 'iPhone 13', '256 GB', 'Yeşil', 21800, { pil: 88, satici: 'Murat Yılmaz', tel: '0555 000 00 13' });
    gunSaat(buAy(2), 18, 30);
    await d.sat(s5.id, { fiyat: 2790000, pesin: 1500000, odeme: 'nakit', kisiAd: 'Zeynep Arı', kisiTel: '0555 000 00 23', vade: gun(12) });

    await al(7, 41, 'Galaxy A54', '128 GB', 'Beyaz', 8900, { etiket: 11750, pil: 90 });
    const r = await al(8, 34, 'Redmi Note 13 Pro', '256 GB', 'Siyah', 8200, { etiket: 10900, pil: 95 });
    await d.masrafEkle(r.id, 'Kargo', 15000);
    await al(9, 18, 'Galaxy S23', '256 GB', 'Yeşil', 19400, { etiket: 24500, pil: 91, satici: 'Burak Ekinci', tel: '0555 000 00 14' });
    const i = await al(10, 12, 'iPhone 13', '128 GB', 'Gece yarısı', 19500, { etiket: 24900, pil: 87, satici: 'Derya Kurt', tel: '0555 000 00 15' });
    await d.masrafEkle(i.id, 'Arka cam', 85000);
    await al(11, 6, 'Galaxy Watch 6', '', 'Gümüş', 3400, { etiket: 4750, seri: 'RFAW6000001' });
    await al(12, 3, 'iPhone 14 Pro', '256 GB', 'Derin mor', 34000, { etiket: 41500, pil: 92, satici: 'Onur Taş', tel: '0555 000 00 16' });
    await al(13, 0, 'iPhone 12', '64 GB', 'Mavi', 12800, { pil: 81 });

    gunSaat(1, 15, 30);
    await d.tahsilat(d.kisiler.find((k) => k.ad === 'Zeynep Arı')!.id, 300000);
  } finally {
    d.saat = asil;
  }
}
