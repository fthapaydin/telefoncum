import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:telefon_defteri/data/depo.dart';
import 'package:telefon_defteri/data/tutanak.dart';
import 'package:telefon_defteri/domain/kayitlar.dart';
import 'package:telefon_defteri/presentation/stok/stok_sayfasi.dart';
import 'package:telefon_defteri/presentation/veresiye/kisi_sayfasi.dart';
import 'package:telefon_defteri/presentation/veresiye/veresiye_sayfasi.dart';

final _c = Cihaz(
  id: 'c',
  imei: '490154203237518',
  model: 'iPhone 13',
  hafiza: '128 GB',
  renk: 'Gece yarısı',
  alis: 1950050,
  alisTarih: DateTime(2026, 12, 13, 12, 10),
  saticiAd: 'Şükrü Işığıçok',
  saticiTel: '+905550000015',
  tutanak: true,
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('A-6 tutanak PDF olarak çıkar', () async {
    final imza = img.Image(width: 600, height: 280, numChannels: 4);
    img.drawLine(imza, x1: 80, y1: 200, x2: 480, y2: 90, color: img.ColorRgba8(20, 33, 29, 255), thickness: 6);
    final pdf = await tutanakPdf(
      dukkan: const Dukkan(ad: 'Yıldız İletişim', telefon: '+905550000000', adres: 'Örnek Mah. Çarşı Cad. No: 1'),
      cihaz: _c,
      gizli: Gizli(kimlikNo: '10000000146', imza: Uint8List.fromList(img.encodePng(imza))),
      ornek: true,
    );
    expect(String.fromCharCodes(pdf.take(4)), '%PDF');
    // Gözle bakmak için; build/ depoya girmez.
    File('build/tutanak_ornek.pdf')
      ..createSync(recursive: true)
      ..writeAsBytesSync(pdf);
  });

  test('S-1 model, renk ve IMEI son 4 haneyle, Türkçe harf fark etmeden aranır', () {
    for (final s in ['iphone', 'IPHONE 13', '7518', '13 128', 'gece yarisi', 'YARISI']) {
      expect(aramayaUyar(_c, s), isTrue, reason: s);
    }
    expect(aramayaUyar(_c, 'samsung'), isFalse);
    expect(aramayaUyar(_c, 'iphone 14'), isFalse);
  });

  test('V-1 ödeme günü yazısı', () {
    final s = DateTime(2026, 12, 25, 15);
    expect(vadeYazisi(null, s), 'Ödeme günü yok');
    expect(vadeYazisi(DateTime(2026, 12, 21), s), 'Ödeme günü 4 gün geçti');
    expect(vadeYazisi(DateTime(2026, 12, 25), s), 'Bugün ödeyecek');
    expect(vadeYazisi(DateTime(2026, 12, 26), s), 'Yarın ödeyecek');
    expect(vadeYazisi(DateTime(2027, 3, 1), s), '1 Mart 2027 ödeyecek');
  });

  test('V-4 hatırlatma mesajı', () {
    expect(
      hatirlatmaMesaji(ad: 'Hasan Demir', dukkan: 'Yıldız İletişim', kalan: 775000, vade: DateTime(2026, 12, 21)),
      'Merhaba Hasan, Yıldız İletişim hesabınızda 7.750 ₺ borç görünüyor. '
      'Ödeme günü 21 Aralık 2026. Bilginize.',
    );
  });
}
