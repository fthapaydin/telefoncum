@Tags(['goruntu'])
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:telefon_defteri/data/ornek_dukkan.dart';

import 'yardimci.dart';

/// Ana ekranların kayıtlı görüntüsü. Arayüz bilerek değiştiyse:
/// flutter test --update-goldens test/goruntu_test.dart
void main() {
  sqfliteFfiInit();
  setUpAll(yaziTipleri);

  Future<void> cek(WidgetTester t, String ad) async {
    await t.pumpAndSettle(const Duration(seconds: 1));
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goruntu/$ad.png'));
  }

  testWidgets('sekmeler', (t) async {
    final (_, a) = await baslat(t);
    await cek(t, '1_ozet');
    await t.tap(sekmeDugmesi('Stok'));
    await cek(t, '2_stok');
    await t.tap(sekmeDugmesi('Veresiye'));
    await cek(t, '3_veresiye');
    await t.tap(sekmeDugmesi('Dükkânım'));
    await cek(t, '4_dukkanim');
    a.musteriYanimda = true;
    await t.pumpAndSettle();
    await t.tap(sekmeDugmesi('Stok'));
    await cek(t, '5_stok_musteri');
  });

  testWidgets('yedek ve aylık tablo', (t) async {
    await baslat(t);
    await t.tap(find.textContaining(RegExp(r'^\d+ satış$')));
    await cek(t, '13_ay');
    Navigator.pop(t.element(find.text('Net kâr')));
    await t.pumpAndSettle();
    await t.tap(sekmeDugmesi('Dükkânım'));
    await t.pumpAndSettle();
    await bas(t, find.text('Yedek'));
    await cek(t, '13_yedek');
    await t.tap(find.widgetWithText(FilledButton, 'Yedek al'));
    await t.pumpAndSettle();
    await t.tap(find.text('Yedeği hazırla'));
    await cek(t, '13_sifre');
  });

  testWidgets('cihaz ve satış', (t) async {
    await baslat(t);
    await t.tap(sekmeDugmesi('Stok'));
    await t.pumpAndSettle();
    await bas(t, find.text('iPhone 13 128\u00A0GB'));
    await cek(t, '6_cihaz');
    await bas(t, find.text('Sat'));
    await bas(t, find.widgetWithText(SwitchListTile, 'Takas var'));
    await yaz(t, 'Takas bedeli', '9000');
    await cek(t, '7_satis');
  });

  testWidgets('fotoğraflar', (t) async {
    final (d, _) = await baslat(t);
    final c = d.stok.firstWhere((c) => c.model == 'iPhone 14 Pro');
    await t.runAsync(() => d.fotolarEkle(c.id, [ornekFoto(90, 70, 120), ornekFoto(40, 90, 80)]));
    // Görsel gerçek zamanda çözülür.
    Future<void> coz() async {
      await t.pumpAndSettle();
      await bekle(t);
      for (final e in find.byType(Image).evaluate()) {
        await t.runAsync(() => precacheImage((e.widget as Image).image, e));
      }
    }

    await t.tap(sekmeDugmesi('Stok'));
    await coz();
    await cek(t, '12_stok_fotolu');
    await bas(t, find.text('iPhone 14 Pro 256\u00A0GB'));
    await coz();
    await cek(t, '12_cihaz_fotolu');
    await bas(t, find.bySemanticsLabel('2. fotoğrafı aç'));
    await coz();
    await cek(t, '12_foto');
  });

  testWidgets('alış', (t) async {
    await baslat(t);
    await bas(t, find.text('+ Alış'));
    await cek(t, '8_alis_1');
    await yaz(t, 'IMEI', ornekImei(900));
    await yaz(t, 'Model', 'iPhone 13');
    await cek(t, '8_alis_1b');
    await t.drag(find.byType(ListView).hitTestable().last, const Offset(0, -900));
    await cek(t, '8_alis_1c');
    await bas(t, find.text('Marka ve model listesi'));
    await cek(t, '11_marka');
    await bas(t, find.text('Samsung'));
    await cek(t, '11_model');
    await t.enterText(find.byType(TextField).hitTestable().first, 's23');
    await cek(t, '11_ara');
    await t.tap(find.text('"s23" olarak yaz'));
    await t.pumpAndSettle();
    await yaz(t, 'Model', 'iPhone 13');
    await bas(t, find.text('Devam'));
    await yaz(t, 'Alış fiyatı', '20000');
    await yaz(t, 'Satan kişinin adı', 'Veli Kaya');
    await cek(t, '9_alis_2');
    await bas(t, find.text('Devam'));
    await imzala(t);
    await cek(t, '10_alis_3');
  });
}
