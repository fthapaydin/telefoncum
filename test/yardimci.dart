import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:telefon_defteri/data/ayarlar.dart';
import 'package:telefon_defteri/data/defter.dart';
import 'package:telefon_defteri/data/depo.dart';
import 'package:telefon_defteri/data/ornek_dukkan.dart';
import 'package:telefon_defteri/main.dart';
import 'package:telefon_defteri/presentation/alis/imza_alani.dart';
import 'package:telefon_defteri/presentation/ortak/alanlar.dart';

/// Kamera fotoğrafı yerine geçen düz renkli görsel.
Uint8List ornekFoto(int r, int g, int b) {
  final i = img.Image(width: 640, height: 480);
  img.fill(i, color: img.ColorRgb8(r, g, b));
  return img.encodeJpg(i);
}

final bugun = DateTime(2026, 12, 25, 15);

Future<(Defter, Ayarlar)> baslat(
  WidgetTester t, {
  Size boyut = const Size(360, 760),
  double yazi = 1,
  bool dolu = true,
}) async {
  t.view
    ..physicalSize = boyut * 2
    ..devicePixelRatio = 2;
  t.platformDispatcher.textScaleFactorTestValue = yazi;
  addTearDown(t.view.reset);
  addTearDown(t.platformDispatcher.clearAllTestValues);
  SharedPreferences.setMockInitialValues({});
  final (d, a) = (await t.runAsync(() async {
    final db = await databaseFactoryFfiNoIsolate.openDatabase(
      inMemoryDatabasePath,
      options: Depo.ayar,
    );
    final d = Defter(Depo(db), saat: () => bugun);
    if (dolu) {
      await ornekDoldur(d);
    } else {
      await d.dukkanKaydet(ad: 'Boş Dükkân', telefon: '05550000000');
    }
    return (d, Ayarlar(await SharedPreferences.getInstance()));
  }))!;
  await t.pumpWidget(TelefonDefteri(defter: d, ayarlar: a));
  await t.pumpAndSettle();
  return (d, a);
}

/// Veritabanı gerçek zamanda çalışır; bitmesini bekler.
Future<void> bekle(WidgetTester t) async {
  for (var i = 0; i < 5; i++) {
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
    await t.pumpAndSettle();
  }
}

/// Aranan yazı ekranda değilse listeyi kaydırıp getirir.
Future<Finder> getir(WidgetTester t, Finder f) async {
  if (f.hitTestable().evaluate().isNotEmpty) return f.hitTestable().first;
  if (f.evaluate().isEmpty) {
    final liste = find
        .descendant(
          of: find.byWidgetPredicate((w) => w is ScrollView).hitTestable().last,
          matching: find.byType(Scrollable),
        )
        .first;
    t.state<ScrollableState>(liste).position.jumpTo(0);
    await t.pumpAndSettle();
    await t.scrollUntilVisible(f, 100, scrollable: liste, maxScrolls: 80);
  }
  await t.ensureVisible(f.first);
  await t.pumpAndSettle();
  return f.first;
}

Future<void> bas(WidgetTester t, Finder f0) async {
  final f = await getir(t, f0);
  await t.pumpAndSettle();
  await t.tap(f);
  await bekle(t);
}

Finder alan(String ad) => find.descendant(
  of: find.byWidgetPredicate((w) => w is Alan && w.ad == ad),
  matching: find.byType(TextField),
);

Future<void> yaz(WidgetTester t, String ad, String metin) async {
  await getir(t, alan(ad));
  await t.enterText(alan(ad), metin);
  await t.pumpAndSettle();
}

Future<void> imzala(WidgetTester t) async {
  final f = find.byType(ImzaAlani);
  await t.ensureVisible(f);
  await t.pumpAndSettle();
  final g = await t.startGesture(t.getCenter(f) - const Offset(60, 0));
  for (var i = 0; i < 8; i++) {
    await g.moveBy(Offset(15, i.isEven ? 20 : -20));
  }
  await g.up();
  await t.pump();
}

/// Yazı tiplerini ve simgeleri yükler; yoksa testte kutu çizilir.
Future<void> yaziTipleri() async {
  final liste = jsonDecode(await rootBundle.loadString('FontManifest.json')) as List;
  for (final a in liste.cast<Map<String, dynamic>>()) {
    final l = FontLoader(a['family'] as String);
    for (final f in (a['fonts'] as List).cast<Map<String, dynamic>>()) {
      l.addFont(rootBundle.load(f['asset'] as String));
    }
    await l.load();
  }
}

Finder sekmeDugmesi(String ad) => find.text(' $ad ');
