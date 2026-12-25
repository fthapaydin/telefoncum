import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:telefon_defteri/core/kurallar/sinirlar.dart';
import 'package:telefon_defteri/data/defter.dart';
import 'package:telefon_defteri/data/depo.dart';
import 'package:telefon_defteri/data/foto.dart';
import 'package:telefon_defteri/data/ornek_dukkan.dart';
import 'package:telefon_defteri/domain/girdiler.dart';

import 'yardimci.dart';

AlisTaslagi _alis(int no) => AlisTaslagi()
  ..kimlik = ornekImei(no)
  ..model = 'iPhone 13'
  ..alis = '20.000';

void main() {
  sqfliteFfiInit();
  late Directory klasor;
  late String yol;
  setUp(() {
    klasor = Directory.systemTemp.createTempSync('telefoncum_foto');
    yol = '${klasor.path}/a.db';
  });
  tearDown(() => klasor.deleteSync(recursive: true));

  Future<(Depo, Defter)> ac({DateTime Function()? saat}) async {
    final p = Depo(await databaseFactoryFfi.openDatabase(yol, options: Depo.ayar));
    final d = Defter(p, saat: saat);
    await d.yukle();
    return (p, d);
  }

  test('G-17 fotoğraf küçülür, konum bilgisi silinir, başka dosya reddedilir', () async {
    final b = img.Image(width: 3000, height: 2000);
    b.exif.gpsIfd['GPSLatitudeRef'] = img.IfdValueAscii('N');
    b.exif.imageIfd['Model'] = img.IfdValueAscii('GIZLI-TELEFON');
    final ham = img.encodeJpg(b);
    expect(String.fromCharCodes(ham), contains('GIZLI-TELEFON'));

    final f = await fotoHazirla(ham);
    for (final (bayt, uzun) in [(f.buyuk, 1280), (f.kucuk, 320)]) {
      final s = img.decodeJpg(bayt)!;
      expect(s.width, uzun);
      expect(s.width / s.height, closeTo(1.5, .01));
      expect(s.exif.gpsIfd.isEmpty, isTrue);
      expect(String.fromCharCodes(bayt), isNot(contains('GIZLI-TELEFON')));
    }
    for (final bozuk in [Uint8List(0), Uint8List.fromList('MZ program'.codeUnits), ham.sublist(0, 40)]) {
      await expectLater(fotoHazirla(bozuk), throwsA(isA<IslemHatasi>()));
    }
  });

  test('A-10 alışta eklenen fotoğraf cihaza geçer, uygulama yeniden açılınca durur', () async {
    var (p, d) = await ac();
    await d.fotolarEkle(taslakCihaz, [ornekFoto(200, 0, 0), ornekFoto(0, 200, 0)]);
    final idler = d.fotolari(taslakCihaz);
    expect(idler, hasLength(2));
    await p.kapat();
    (p, d) = await ac();
    expect(d.fotolari(taslakCihaz), idler, reason: 'yarım kalan alışta da durur');

    final c = await d.alisYap(_alis(1));
    expect(d.fotolari(c.id), idler);
    expect(d.fotolari(taslakCihaz), isEmpty);

    await d.fotoKapak(c.id, idler[1]);
    await p.kapat();
    (p, d) = await ac();
    expect(d.fotolari(c.id), [idler[1], idler[0]]);
    expect(await d.fotoBuyuk(idler[0]), isNotNull);

    await d.fotoSil(c.id, idler[1]);
    await d.fotolarEkle(c.id, [ornekFoto(0, 0, 200)]);
    final son = d.fotolari(c.id);
    await p.kapat();
    (p, d) = await ac();
    expect(d.fotolari(c.id), son);
    expect(son.first, idler[0]);
    expect(await d.fotoBuyuk(idler[1]), isNull);
    await p.kapat();
  });

  test('A-10 hazırlanan fotoğraf bir sonraki telefona karışmaz', () async {
    final (p, d) = await ac();
    final ekleme = d.fotolarEkle(taslakCihaz, [ornekFoto(9, 9, 9), ornekFoto(8, 8, 8)]);
    final c = await d.alisYap(_alis(1)); // fotoğraf bitmeden Kaydet'e basıldı
    await ekleme;
    expect(d.fotolari(c.id), hasLength(2));
    expect(d.fotolari(taslakCihaz), isEmpty);
    await p.kapat();
  });

  test('A-10 sınır aşılmaz, bozuk dosya diğerlerini engellemez', () async {
    final (p, d) = await ac();
    final c = await d.alisYap(_alis(1));
    await expectLater(
      d.fotolarEkle(c.id, [Uint8List.fromList([1, 2, 3]), ornekFoto(1, 1, 1)]),
      throwsA(isA<IslemHatasi>()),
    );
    expect(d.fotolari(c.id), hasLength(1));
    await expectLater(
      d.fotolarEkle(c.id, [for (var i = 0; i < Sinir.foto; i++) ornekFoto(i, 0, 0)]),
      throwsA(isA<IslemHatasi>()),
    );
    expect(d.fotolari(c.id), hasLength(Sinir.foto));
    await expectLater(d.fotolarEkle('yok', [ornekFoto(1, 1, 1)]), throwsA(isA<IslemHatasi>()));
    await p.kapat();
  });

  test('A-10 baştan başlayınca ve çöp süresi dolunca fotoğraf da silinir', () async {
    var simdi = DateTime(2026, 11, 1, 12);
    final (p, d) = await ac(saat: () => simdi);
    await d.fotolarEkle(taslakCihaz, [ornekFoto(1, 1, 1)]);
    final taslak = d.fotolari(taslakCihaz).single;
    await d.taslakFotoSil();
    expect(d.fotolari(taslakCihaz), isEmpty);
    expect(await d.fotoBuyuk(taslak), isNull);

    final c = await d.alisYap(_alis(1));
    await d.fotolarEkle(c.id, [ornekFoto(2, 2, 2)]);
    final id = d.fotolari(c.id).single;
    await d.sil(c.id);
    simdi = simdi.add(const Duration(days: 10));
    await d.yukle();
    expect(d.fotolari(c.id), [id], reason: 'geri alınabilir');
    simdi = simdi.add(const Duration(days: 40));
    await d.yukle();
    expect(d.fotolari(c.id), isEmpty);
    expect(await d.fotoBuyuk(id), isNull);
    await p.kapat();
  });

  test('eski sürümün kayıtları yeni sürümde kaybolmadan açılır', () async {
    final eski = await databaseFactoryFfi.openDatabase(
      yol,
      options: OpenDatabaseOptions(
        version: 1,
        onCreate: (db, _) async {
          await db.execute(
            'CREATE TABLE kayit (tur TEXT NOT NULL, id TEXT NOT NULL, '
            'json TEXT NOT NULL, PRIMARY KEY (tur, id)) WITHOUT ROWID',
          );
          await db.execute(
            'CREATE TABLE gizli (cihazId TEXT PRIMARY KEY, kimlikNo TEXT NOT NULL, '
            'kimlikFoto BLOB, imza BLOB)',
          );
          await db.insert('kayit', {
            'tur': 'dukkan',
            'id': 'dukkan',
            'json': '{"ad":"Eski Dükkân","telefon":"+905550000000","adres":""}',
          });
        },
      ),
    );
    await eski.close();
    final (p, d) = await ac();
    expect(d.dukkan!.ad, 'Eski Dükkân');
    final c = await d.alisYap(_alis(1));
    await d.fotolarEkle(c.id, [ornekFoto(1, 1, 1)]);
    expect(d.fotolari(c.id), hasLength(1));
    await p.kapat();
  });
}
