import 'dart:math';

import '../core/bicim.dart';
import '../core/kurallar/denetim.dart';
import '../domain/girdiler.dart';
import '../domain/kayitlar.dart';
import 'defter.dart';

/// Gerçek bir telefona ait olmayan, denetim basamağı doğru numara.
String ornekImei(int sira) {
  final govde = '35000000${sira.toString().padLeft(6, '0')}';
  return [for (var i = 0; i < 10; i++) '$govde$i'].firstWhere(imeiGecerli);
}

/// Örnek dükkânı doldurur (H-2). Kayıtlar gerçek işlemlerle, geçmiş tarihli
/// girilir; böylece ekrandaki her sayı uygulamanın kendi hesabından çıkar.
Future<void> ornekDoldur(Defter d) async {
  final asil = d.saat;
  final bugun = asil();
  void gun(int once, [int saat = 14, int dakika = 0]) {
    final g = DateTime(bugun.year, bugun.month, bugun.day - once, saat, dakika);
    d.saat = () => g.isAfter(bugun) ? bugun : g;
  }

  // Satışlar bu ayın içinde kalsın ki özet ayın başında da dolu görünsün.
  int buAy(int once) => min(once, bugun.day - 1);

  Future<Cihaz> al(
    int no,
    int once,
    String model,
    String? hafiza,
    String renk,
    int alisTl, {
    int? etiketTl,
    int? pil,
    String satici = '',
    String tel = '',
    String? seri,
  }) {
    gun(once, 10 + no % 8, no * 7 % 60);
    return d.alisYap(
      AlisTaslagi()
        ..seriIle = seri != null
        ..kimlik = seri ?? ornekImei(no)
        ..model = model
        ..hafiza = hafiza
        ..renk = renk
        ..pil = pil?.toString() ?? ''
        ..alis = paraYalin(alisTl * 100)
        ..etiket = etiketTl == null ? '' : paraYalin(etiketTl * 100)
        ..saticiAd = satici
        ..saticiTel = tel
        ..sorgu = seri == null ? Sorgu.kayitli : null,
    );
  }

  try {
    await d.dukkanKaydet(
      ad: 'Yıldız İletişim',
      telefon: '0555 000 00 00',
      adres: 'Örnek Mah. Çarşı Cad. No: 1',
    );

    // Satılanlar
    final s1 = await al(1, 60, 'iPhone 12', '128 GB', 'Siyah', 14500, pil: 84, satici: 'Kerem Aydın', tel: '0555 000 00 11');
    await d.masrafEkle(s1.id, 'Batarya', 120000);
    gun(buAy(18), 16, 20);
    await d.sat(s1.id, const SatisGirdi(fiyat: 1890000, pesin: 1890000, odeme: Odeme.nakit));

    final s2 = await al(2, 47, 'Galaxy A55', '128 GB', 'Lacivert', 10200, pil: 96);
    gun(buAy(12), 12, 5);
    await d.sat(
      s2.id,
      SatisGirdi(
        fiyat: 1375000,
        pesin: 600000,
        odeme: Odeme.nakit,
        kisiAd: 'Hasan Demir',
        kisiTel: '0555 000 00 21',
        vade: DateTime(bugun.year, bugun.month, bugun.day - 4),
      ),
    );

    final s3 = await al(3, 40, 'iPhone 14', '128 GB', 'Mavi', 24500, pil: 89, satici: 'Selin Koç', tel: '0555 000 00 12');
    await d.masrafEkle(s3.id, 'Ekran', 260000);
    gun(buAy(8), 17, 40);
    await d.sat(
      s3.id,
      SatisGirdi(
        fiyat: 3150000,
        pesin: 2170000,
        odeme: Odeme.havale,
        takas: TakasGirdi(kimlik: ornekImei(4), model: 'iPhone 11', tutar: 980000),
        kisiAd: 'Elif Şahin',
        kisiTel: '0555 000 00 22',
      ),
    );

    final s4 = await al(5, 33, 'Redmi Note 12', '128 GB', 'Gri', 5600, pil: 93);
    gun(buAy(5), 11, 15);
    await d.sat(s4.id, const SatisGirdi(fiyat: 540000, pesin: 540000, odeme: Odeme.kart));

    final s5 = await al(6, 21, 'iPhone 13', '256 GB', 'Yeşil', 21800, pil: 88, satici: 'Murat Yılmaz', tel: '0555 000 00 13');
    gun(buAy(2), 18, 30);
    await d.sat(
      s5.id,
      SatisGirdi(
        fiyat: 2790000,
        pesin: 1500000,
        odeme: Odeme.nakit,
        kisiAd: 'Zeynep Arı',
        kisiTel: '0555 000 00 23',
        vade: DateTime(bugun.year, bugun.month, bugun.day + 12),
      ),
    );

    // Stoktakiler
    await al(7, 41, 'Galaxy A54', '128 GB', 'Beyaz', 8900, etiketTl: 11750, pil: 90);
    final r = await al(8, 34, 'Redmi Note 13 Pro', '256 GB', 'Siyah', 8200, etiketTl: 10900, pil: 95);
    await d.masrafEkle(r.id, 'Kargo', 15000);
    await al(9, 18, 'Galaxy S23', '256 GB', 'Yeşil', 19400, etiketTl: 24500, pil: 91, satici: 'Burak Ekinci', tel: '0555 000 00 14');
    final i = await al(10, 12, 'iPhone 13', '128 GB', 'Gece yarısı', 19500, etiketTl: 24900, pil: 87, satici: 'Derya Kurt', tel: '0555 000 00 15');
    await d.masrafEkle(i.id, 'Arka cam', 85000);
    await al(11, 6, 'Galaxy Watch 6', null, 'Gümüş', 3400, etiketTl: 4750, seri: 'RFAW6000001');
    await al(12, 3, 'iPhone 14 Pro', '256 GB', 'Derin mor', 34000, etiketTl: 41500, pil: 92, satici: 'Onur Taş', tel: '0555 000 00 16');
    await al(13, 0, 'iPhone 12', '64 GB', 'Mavi', 12800, pil: 81);

    gun(1, 15, 30);
    final zeynep = d.kisiler.firstWhere((k) => k.ad == 'Zeynep Arı');
    await d.tahsilat(zeynep.id, 300000);
  } finally {
    d.saat = asil;
  }
}
