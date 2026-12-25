import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:telefon_defteri/core/bicim.dart';
import 'package:telefon_defteri/data/ayarlar.dart';
import 'package:telefon_defteri/data/ornek_dukkan.dart';
import 'package:telefon_defteri/domain/hesap.dart';
import 'package:telefon_defteri/main.dart';
import 'package:telefon_defteri/presentation/ortak/alanlar.dart';

import 'yardimci.dart';

void main() {
  sqfliteFfiInit();

  setUpAll(yaziTipleri);

  // Taşan veya kesilen yazı testte hata verir.
  for (final (ad, boyut, yazi) in [
    ('360', const Size(360, 760), 1.0),
    ('dar 320, yazı %200', const Size(320, 640), 2.0),
    ('tablet', const Size(800, 1280), 1.0),
  ]) {
    testWidgets('bütün ekranlar sığar: $ad', (t) async {
      final (d, a) = await baslat(t, boyut: boyut, yazi: yazi);
      final fotolu = d.stok.firstWhere((c) => c.model == 'iPhone 14 Pro');
      await t.runAsync(() => d.fotolarEkle(fotolu.id, [ornekFoto(90, 60, 120), ornekFoto(20, 20, 20)]));
      await t.pumpAndSettle();
      Future<void> kaydir() async {
        final l = find.byType(ListView).hitTestable();
        if (l.evaluate().isEmpty) return;
        for (var i = 0; i < 4; i++) {
          await t.drag(l.last, const Offset(0, -500), warnIfMissed: false);
          await t.pumpAndSettle();
        }
        await t.drag(l.last, const Offset(0, 9000), warnIfMissed: false);
        await t.pumpAndSettle();
      }

      final nav = t.state<NavigatorState>(find.byType(Navigator).first);
      Future<void> sekme(String s) async {
        nav.popUntil((r) => r.isFirst);
        await t.pumpAndSettle();
        await t.tap(sekmeDugmesi(s));
        await t.pumpAndSettle();
      }

      for (final s in ['Özet', 'Stok', 'Veresiye', 'Dükkânım']) {
        await sekme(s);
        await kaydir();
        a.musteriYanimda = true;
        await t.pumpAndSettle();
        a.musteriYanimda = false;
        await t.pumpAndSettle();
      }
      await sekme('Özet');
      await bas(t, find.textContaining('alış'));
      await kaydir();

      await sekme('Stok');
      await bas(t, find.text('Satılan'));
      await bas(t, find.text('iPhone 14 128\u00A0GB'));
      await kaydir();
      await bas(t, find.text('İade al'));
      await sekme('Stok');
      await bas(t, find.textContaining('Stokta '));
      await bas(t, find.text('iPhone 14 Pro 256\u00A0GB'));
      await kaydir();
      await bas(t, find.bySemanticsLabel('2. fotoğrafı aç'));
      expect(find.text('2 / 2'), findsOneWidget);
      await bas(t, find.byTooltip('Fotoğrafı sil'));
      await bas(t, find.text('Vazgeç'));
      await t.tap(find.byType(BackButton));
      await t.pumpAndSettle();
      await bas(t, find.byTooltip('Diğer işlemler'));
      await bas(t, find.text('Bilgileri düzelt'));
      await kaydir();
      await t.tap(find.byType(BackButton));
      await t.pumpAndSettle();
      await bas(t, find.text('Sat'));
      await bas(t, find.widgetWithText(SwitchListTile, 'Takas var'));
      await bas(t, find.widgetWithText(SwitchListTile, 'Veresiye'));
      await bas(t, find.text('Satışı kaydet'));
      await kaydir();

      await sekme('Veresiye');
      await bas(t, find.text(d.alacaklar.first.kisi.ad));
      await kaydir();
      await bas(t, find.text('Tahsilat gir'));

      await sekme('Dükkânım');
      await bas(t, find.text('Düzelt'));

      await sekme('Özet');
      await bas(t, find.text('+ Alış'));
      await kaydir();
      await yaz(t, 'IMEI', ornekImei(900));
      await bas(t, find.text('Marka ve model listesi'));
      await kaydir();
      await bas(t, find.text('Apple'));
      await kaydir();
      await t.enterText(find.byType(TextField).last, 'galaxy tab');
      await t.pumpAndSettle();
      await kaydir();
      await bas(t, find.textContaining('olarak yaz'));
      await bas(t, find.text('Fotoğraf ekle'));
      nav.pop();
      await t.pumpAndSettle();
      await bas(t, find.text('Devam'));
      await bas(t, find.textContaining('Etiket fiyatı, pil'));
      await kaydir();
      await yaz(t, 'Alış fiyatı', '20000');
      await bas(t, find.text('Devam'));
      await bas(t, find.textContaining('Kimlik bilgisi'));
      await kaydir();
      await bas(t, find.text('Kaydet'));
    });
  }

  testWidgets('H-5 müşteri yanımda: alış, kâr, borç ve bekleme süresi görünmez', (t) async {
    final (d, a) = await baslat(t);
    a.musteriYanimda = true;
    await t.pumpAndSettle();
    final gizliler = {
      for (final c in d.cihazlar) ...[
        para(c.alis),
        para(c.maliyet),
        if (c.satildi || c.etiket != null) paraIsaretli(c.satildi ? c.kar : c.karFiyatla(c.etiket!)),
        for (final m in c.masraflar) para(m.tutar),
      ],
      paraIsaretli(d.ozet(bugun).netKar),
      para(d.stoktakiPara),
      for (final x in d.alacaklar) ...[para(x.kalan), x.kisi.ad],
    };
    void denetle(String nerede) {
      final yazilar = [
        for (final e in find.byType(RichText).evaluate())
          (e.widget as RichText).text.toPlainText(),
        for (final e in find.byType(EditableText).evaluate())
          (e.widget as EditableText).controller.text,
      ];
      for (final y in yazilar) {
        for (final g in gizliler) {
          expect(y.contains(g), isFalse, reason: '$nerede: "$y" içinde $g');
        }
        expect(y.contains('bekliyor') || y.contains('gündür'), isFalse, reason: '$nerede: $y');
      }
    }

    for (final s in ['Özet', 'Stok', 'Veresiye', 'Dükkânım']) {
      await t.tap(sekmeDugmesi(s));
      await t.pumpAndSettle();
      denetle(s);
    }
    await t.tap(sekmeDugmesi('Stok'));
    await t.pumpAndSettle();
    await bas(t, find.text('iPhone 13 128\u00A0GB'));
    denetle('cihaz');
    await bas(t, find.text('Sat'));
    denetle('satış');
  });

  testWidgets('saat ve pil yazısı her sekmede okunur', (t) async {
    await baslat(t);
    for (final (s, yazi) in [
      ('Stok', Brightness.dark),
      ('Özet', Brightness.light),
      ('Veresiye', Brightness.dark),
      ('Dükkânım', Brightness.dark),
    ]) {
      await t.tap(sekmeDugmesi(s));
      await t.pumpAndSettle();
      expect(SystemChrome.latestStyle!.statusBarIconBrightness, yazi, reason: s);
    }
  });

  testWidgets('H-5 seçim uygulama yeniden açılınca korunur', (t) async {
    final (_, a) = await baslat(t);
    a.musteriYanimda = true;
    expect(Ayarlar(await SharedPreferences.getInstance()).musteriYanimda, isTrue);
  });

  testWidgets('boş dükkân ne yapılacağını söyler', (t) async {
    await baslat(t, dolu: false);
    await t.tap(sekmeDugmesi('Stok'));
    await t.pumpAndSettle();
    expect(find.text('Stokta telefon yok.'), findsOneWidget);
    await bas(t, find.text('Alış ekle'));
    expect(find.text('Alış: cihaz'), findsOneWidget);
  });

  testWidgets('uçtan uca: imzalı alış → masraf → takaslı veresiye satış → tahsilat', (t) async {
    final (d, _) = await baslat(t, dolu: false);
    await bas(t, find.text('+ Alış'));

    await bas(t, find.text('Devam'));
    expect(find.text('IMEI yazın veya okutun.'), findsOneWidget);
    await yaz(t, 'IMEI', '490154203237519');
    expect(find.textContaining('IMEI hatalı'), findsOneWidget);
    await yaz(t, 'IMEI', '490154203237518');
    await yaz(t, 'Model', 'iPhone 13');
    await bas(t, find.text('128 GB'));
    await bas(t, find.text('Devam'));

    await yaz(t, 'Alış fiyatı', '20000');
    expect(find.text('20.000'), findsOneWidget);
    await yaz(t, 'Satan kişinin adı', 'Veli Kaya');
    await bas(t, find.text('Devam'));

    await bas(t, find.text('Kaydet'));
    expect(find.textContaining('Satıcı imzalamadı'), findsOneWidget);
    await imzala(t);
    await bas(t, find.text('Kaydet'));
    final c = d.stok.single;
    expect(c.tutanak, isTrue);
    expect(c.alis, 2000000);
    expect((await t.runAsync(() => d.gizli(c.id)))!.imza, isNotNull);

    await bas(t, find.text('Masraf ekle'));
    await bas(t, find.text('Ekran'));
    await yaz(t, 'Tutar', '500');
    await bas(t, find.text('Kaydet'));
    expect(d.cihaz(c.id)!.masrafToplam, 50000);

    await bas(t, find.text('Sat'));
    await yaz(t, 'Satış fiyatı', '27000');
    expect(find.text('+6.500 ₺'), findsWidgets);
    await bas(t, find.text('Takas var'));
    await yaz(t, 'Aldığınız telefonun IMEI\'si', '356938035643809');
    await yaz(t, 'Modeli', 'iPhone 11');
    await bas(t, find.text('128 GB'));
    await bas(t, find.text('Mor'));
    await yaz(t, 'Takas bedeli', '9000');
    await bas(t, find.widgetWithText(SwitchListTile, 'Veresiye'));
    await yaz(t, 'Şimdi alınan', '10000');
    await bas(t, find.text('Satışı kaydet'));
    expect(find.text('Müşterinin adı yazın.'), findsOneWidget);
    await yaz(t, 'Müşterinin adı', 'Ali Can');
    await bas(t, find.text('Satışı kaydet'));

    final satilan = d.cihaz(c.id)!;
    expect(satilan.kar, 650000);
    expect(satilan.satis!.borc, 800000);
    expect(d.stok.single.alis, 900000);
    expect(d.stok.single.hafiza, '128 GB');
    expect(d.stok.single.renk, 'Mor');
    expect(d.alacaklar.single.kalan, 800000);

    await t.tap(find.byType(BackButton));
    await t.pumpAndSettle();
    await t.tap(sekmeDugmesi('Veresiye'));
    await t.pumpAndSettle();
    await bas(t, find.text('Ali Can').hitTestable());
    await bas(t, find.text('Tahsilat gir'));
    await yaz(t, 'Alınan para', '9000');
    await bas(t, find.text('Kaydet'));
    expect(find.textContaining('Kalan borç 8.000 ₺'), findsOneWidget);
    await yaz(t, 'Alınan para', '3000');
    await bas(t, find.text('Kaydet'));
    expect(d.alacaklar.single.kalan, 500000);
  });

  testWidgets('A-4 IMEI tamamlanınca klavye açık kalır, son rakam silinebilir', (t) async {
    await baslat(t);
    await bas(t, find.textContaining('Alış').hitTestable());
    final kutu = find.descendant(of: find.widgetWithText(Alan, 'IMEI'), matching: find.byType(EditableText));
    await t.enterText(kutu, '490154203237518');
    await t.pumpAndSettle();
    expect(find.byIcon(Icons.check), findsOneWidget);
    expect(t.widget<EditableText>(kutu).focusNode.hasFocus, isTrue);
  });

  testWidgets('A-9 marka, model, hafıza ve renk listeden seçilir', (t) async {
    final (d, _) = await baslat(t, dolu: false);
    await bas(t, find.text('+ Alış'));
    await yaz(t, 'IMEI', '490154203237518');
    expect(find.text('Hafıza'), findsNothing);

    await bas(t, find.text('Marka ve model listesi'));
    await bas(t, find.text('Apple'));
    await bas(t, find.text('iPhone 15'));
    final imei = find.descendant(of: find.widgetWithText(Alan, 'IMEI'), matching: find.byType(EditableText));
    expect(t.widget<EditableText>(imei).focusNode.hasFocus, isFalse, reason: 'klavye formu örtmesin');
    await bas(t, find.text('512 GB'));
    await bas(t, find.text('Pembe'));
    // Yeni modelde olmayan renk ve hafıza silinir, olan kalır.
    await bas(t, find.text('Marka ve model listesi'));
    await t.enterText(find.byType(TextField).hitTestable().first, 'iphone 13');
    await t.pumpAndSettle();
    await bas(t, find.text('iPhone 13'));
    expect(t.widget<ChoiceChip>(find.widgetWithText(ChoiceChip, '512 GB')).selected, isTrue);
    expect(t.widget<ChoiceChip>(find.widgetWithText(ChoiceChip, 'Pembe')).selected, isTrue);
    await bas(t, find.text('Marka ve model listesi'));
    await bas(t, find.text('Apple'));
    await bas(t, find.text('iPhone XR'));
    expect(find.text('512 GB'), findsNothing);

    await bas(t, find.text('128 GB'));
    await bas(t, find.text('Mercan'));
    await bas(t, find.text('Devam'));
    await yaz(t, 'Alış fiyatı', '9000');
    await bas(t, find.text('Devam'));
    await bas(t, find.text('İmzasız kaydet'));
    final c = d.stok.single;
    expect((c.model, c.hafiza, c.renk), ('iPhone XR', '128 GB', 'Mercan'));
  });

  testWidgets('A-9 listede olmayan model, hafıza ve renk elle yazılır', (t) async {
    final (d, _) = await baslat(t, dolu: false);
    await bas(t, find.text('+ Alış'));
    await yaz(t, 'IMEI', '490154203237518');
    await bas(t, find.text('Marka ve model listesi'));
    await bas(t, find.text('Listede yok, elle yazacağım'));
    await t.enterText(find.byType(TextField).hitTestable().first, 'Kaan N1');
    await t.pumpAndSettle();
    await bas(t, find.text('"Kaan N1" olarak yaz'));
    await bas(t, find.text('Başka').first);
    await yaz(t, 'Hafıza (elle)', '16 GB');
    await bas(t, find.text('Başka').last);
    await yaz(t, 'Renk (elle)', 'Bej');
    await bas(t, find.text('Devam'));
    await yaz(t, 'Alış fiyatı', '1000');
    await bas(t, find.text('Devam'));
    await bas(t, find.text('İmzasız kaydet'));
    final c = d.stok.single;
    expect((c.model, c.hafiza, c.renk), ('Kaan N1', '16 GB', 'Bej'));
  });

  testWidgets('A-9 liste içinde geri tuşu önce markalara döner', (t) async {
    await baslat(t, dolu: false);
    await bas(t, find.text('+ Alış'));
    await bas(t, find.text('Marka ve model listesi'));
    await bas(t, find.text('Saat'));
    await bas(t, find.text('Samsung'));
    expect(find.text('Galaxy Watch7'), findsOneWidget);
    await t.binding.handlePopRoute();
    await t.pumpAndSettle();
    expect(find.text('Apple'), findsOneWidget);
    await t.binding.handlePopRoute();
    await t.pumpAndSettle();
    expect(find.text('Alış: cihaz'), findsOneWidget);
  });

  testWidgets('A-10 müşteri fotoğrafa bakar, ekleyip silemez', (t) async {
    final (d, a) = await baslat(t);
    final c = d.stok.firstWhere((c) => c.model == 'iPhone 14 Pro');
    await t.runAsync(() => d.fotolarEkle(c.id, [ornekFoto(90, 60, 120), ornekFoto(1, 1, 1)]));
    a.musteriYanimda = true;
    await t.pumpAndSettle();
    await t.tap(sekmeDugmesi('Stok'));
    await t.pumpAndSettle();
    await bas(t, find.text('iPhone 14 Pro 256\u00A0GB'));
    expect(find.bySemanticsLabel('Fotoğraf ekle'), findsNothing);
    await bas(t, find.bySemanticsLabel('2. fotoğrafı aç'));
    expect(find.byTooltip('Fotoğrafı sil'), findsNothing);
    expect(find.text('Kapak yap'), findsNothing);
    a.musteriYanimda = false;
    final id = d.fotolari(c.id)[1];
    await t.tap(find.byType(BackButton));
    await t.pumpAndSettle();
    await bas(t, find.bySemanticsLabel('2. fotoğrafı aç'));
    await bas(t, find.text('Kapak yap'));
    expect(d.fotolari(c.id).first, id);
    expect(find.text('1 / 2'), findsOneWidget);
    await bas(t, find.byTooltip('Fotoğrafı sil'));
    await bas(t, find.text('Sil'));
    expect(d.fotolari(c.id), hasLength(1));
  });

  testWidgets('A-5 saat seri numarasıyla, hafıza sorulmadan alınır', (t) async {
    final (d, _) = await baslat(t, dolu: false);
    await bas(t, find.text('+ Alış'));
    await bas(t, find.textContaining('seri no ile'));
    await yaz(t, 'Seri no', 'ab1');
    await bas(t, find.text('Devam'));
    expect(find.text('Alış: cihaz'), findsOneWidget, reason: 'kısa seri no geçmemeli');
    await yaz(t, 'Seri no', 'h4x9k2lmp1');
    await bas(t, find.text('Marka ve model listesi'));
    await bas(t, find.text('Saat'));
    await bas(t, find.text('Samsung'));
    await bas(t, find.text('Galaxy Watch6'));
    expect(find.text('Hafıza'), findsNothing);
    await bas(t, find.text('Devam'));
    await yaz(t, 'Alış fiyatı', '3400');
    await bas(t, find.text('Devam'));
    await bas(t, find.text('İmzasız kaydet'));
    final c = d.stok.single;
    expect(c.seri, 'H4X9K2LMP1');
    expect(c.imei, isNull);
    expect(c.model, 'Galaxy Watch6');
    expect(c.hafiza, isNull);
    expect(find.text('H4X9K2LMP1'), findsOneWidget);
  });

  testWidgets('A-8 yarım kalan alış kaldığı adımdan açılır', (t) async {
    final (d, _) = await baslat(t, dolu: false);
    await bas(t, find.text('+ Alış'));
    await yaz(t, 'IMEI', '490154203237518');
    await yaz(t, 'Model', 'iPhone 13');
    await bas(t, find.text('Devam'));
    await yaz(t, 'Alış fiyatı', '20000');
    // Uygulama kapanıp açılmış gibi yeniden kur.
    await t.pumpWidget(const SizedBox());
    await t.pumpWidget(TelefonDefteri(defter: d, ayarlar: Ayarlar(await SharedPreferences.getInstance())));
    await t.pumpAndSettle();
    await bas(t, find.text('+ Alış'));
    expect(find.text('Alış: fiyat ve satıcı'), findsOneWidget);
    expect(find.text('20.000'), findsOneWidget);
  });

  testWidgets('para kutusu yazarken nokta koyar, imleci bozmaz', (t) async {
    const b = ParaBicimi();
    TextEditingValue v(String s, [int? i]) => TextEditingValue(
      text: s,
      selection: TextSelection.collapsed(offset: i ?? s.length),
    );
    expect(b.formatEditUpdate(v('1.250'), v('1.2500')).text, '12.500');
    expect(b.formatEditUpdate(v('12.500'), v('12.500.')).text, '12.500,');
    expect(b.formatEditUpdate(v('12,50'), v('12,505')).text, '12,50');
    expect(b.formatEditUpdate(v(''), v('007')).text, '7');
    expect(b.formatEditUpdate(v('9.999.999'), v('9.999.9999')).text, '9.999.999');
    // Ortaya rakam girince imleç yerinde kalır: 1|.250 → 19|.250
    final o = b.formatEditUpdate(v('1.250', 1), v('19.250', 2));
    expect((o.text, o.selection.end), ('19.250', 2));
  });
}
