import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;

import 'yardimci.dart';

/// Şifre hazırlama gerçek zamanda birkaç saniye sürebilir.
Future<void> gelene(WidgetTester t, Finder f) async {
  for (var i = 0; i < 300 && f.evaluate().isEmpty; i++) {
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
    await t.pump(const Duration(milliseconds: 50));
  }
  expect(f, findsWidgets);
  await t.pump(const Duration(milliseconds: 400));
}

void main() {
  late Directory klasor;
  late File drive;
  var vazgec = false;

  setUp(() {
    vazgec = false;
    klasor = Directory.systemTemp.createTempSync('ekran_test');
    drive = File(p.join(klasor.path, 'drive.telraf'));
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(
      const MethodChannel('telraf/dosya'),
      (c) async {
        if (vazgec) return false;
        final yol = (c.arguments as Map)['yol'] as String;
        if (c.method == 'kaydet') {
          File(yol).copySync(drive.path);
        } else {
          drive.copySync(yol);
        }
        return true;
      },
    );
  });
  tearDown(() => klasor.deleteSync(recursive: true));

  Future<void> ekranaGit(WidgetTester t) async {
    await bas(t, sekmeDugmesi('Dükkânım'));
    await bas(t, find.text('Yedek'));
  }

  Future<void> yedekAl(WidgetTester t) async {
    await bas(t, find.widgetWithText(FilledButton, 'Yedek al'));
    await yaz(t, 'Şifre', 'dukkan-1234');
    await yaz(t, 'Şifre, bir daha', 'dukkan-1234');
    await t.tap(find.text('Yedeği hazırla'));
    await t.pump();
  }

  testWidgets('O-2, O-3 yedek alınır, boş dükkâna ekrandan geri yüklenir', (t) async {
    final (d, a) = await baslat(t);
    await ekranaGit(t);
    expect(find.textContaining('henüz yedek alınmadı'), findsOneWidget);

    await bas(t, find.widgetWithText(FilledButton, 'Yedek al'));
    await yaz(t, 'Şifre', 'kisa');
    await yaz(t, 'Şifre, bir daha', 'baska');
    await bas(t, find.text('Yedeği hazırla'));
    expect(find.textContaining('en az 8 karakter olsun'), findsOneWidget);
    expect(find.text('İki şifre aynı değil.'), findsOneWidget);
    Navigator.pop(t.element(find.text('Yedeği hazırla')));
    await t.pumpAndSettle();

    await yedekAl(t);
    await gelene(t, find.text('Yedek kaydedildi.'));
    expect(drive.existsSync(), isTrue);
    expect(a.sonYedek, bugun);
    expect(find.textContaining('Son yedek: 25 Aralık'), findsOneWidget);

    final sayi = d.cihazlar.length, para = d.stoktakiPara;
    await t.runAsync(d.bosalt);
    await t.pumpAndSettle(const Duration(seconds: 1));
    await bas(t, find.text('Yedek dosyası seç'));
    await gelene(t, find.text('Yedeğin şifresi'));
    await yaz(t, 'Şifre', 'yanlis-sifre');
    await t.tap(find.text('Aç'));
    await gelene(t, find.textContaining('Şifre yanlış'));
    await yaz(t, 'Şifre', 'dukkan-1234');
    await t.tap(find.text('Aç'));
    await gelene(t, find.text('Bu yedek yüklensin mi?'));
    expect(find.textContaining('$sayi cihaz'), findsOneWidget);
    expect(d.cihazlar, isEmpty, reason: 'onaydan önce bir şey yazılmaz');
    await t.tap(find.text('Yükle'));
    await gelene(t, find.text('Yedek yüklendi'));
    expect(d.cihazlar.length, sayi);
    expect(d.stoktakiPara, para);
  });

  testWidgets('O-2 yer seçilmezse yedek alınmış sayılmaz', (t) async {
    final (_, a) = await baslat(t, dolu: false);
    vazgec = true;
    await ekranaGit(t);
    await yedekAl(t);
    await gelene(t, find.textContaining('yedek kaydedilmedi'));
    expect(a.sonYedek, isNull);
  });
}
