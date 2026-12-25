import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:telefon_defteri/data/defter.dart';
import 'package:telefon_defteri/data/depo.dart';
import 'package:telefon_defteri/data/ornek_dukkan.dart';
import 'package:telefon_defteri/domain/girdiler.dart';
import 'package:telefon_defteri/domain/hesap.dart';
import 'package:telefon_defteri/domain/kayitlar.dart';

final bugun = DateTime(2026, 12, 25, 15);

Future<(Database, Defter)> ac() async {
  final db = await databaseFactoryFfiNoIsolate.openDatabase(
    inMemoryDatabasePath,
    options: Depo.ayar,
  );
  addTearDown(db.close);
  final d = Defter(Depo(db), saat: () => bugun);
  await d.yukle();
  return (db, d);
}

AlisTaslagi taslak(int no, {String alis = '10.000', String model = 'iPhone 11'}) =>
    AlisTaslagi()
      ..kimlik = ornekImei(no)
      ..model = model
      ..alis = alis;

Matcher hata([String? parca]) => throwsA(
  isA<IslemHatasi>().having((h) => h.mesaj, 'mesaj', contains(parca ?? '')),
);

SatisGirdi nakit(int f) => SatisGirdi(fiyat: f, pesin: f, odeme: Odeme.nakit);

void main() {
  sqfliteFfiInit();

  test('alış, masraf, satış ve kâr; kapatıp açınca aynı', () async {
    final (db, d) = await ac();
    final c = await d.alisYap(taslak(1));
    await d.masrafEkle(c.id, 'Ekran', 120000);
    await d.sat(c.id, nakit(1300000));
    expect(d.cihaz(c.id)!.kar, 180000);
    final d2 = Defter(Depo(db), saat: () => bugun);
    await d2.yukle();
    expect(d2.cihaz(c.id)!.kar, 180000);
    expect(d2.ozet(bugun).netKar, 180000);
  });

  test('A-2 stoktaki telefon ikinci kez alınmaz, satılan geri alınır', () async {
    final (_, d) = await ac();
    final c = await d.alisYap(taslak(1));
    await expectLater(
      d.alisYap(taslak(1)),
      throwsA(isA<IslemHatasi>().having((h) => h.cihazId, 'cihazId', c.id)),
    );
    await d.sat(c.id, nakit(1200000));
    final yeni = await d.alisYap(taslak(1, alis: '9.000'));
    expect(d.gecmisi(yeni.kimlik, haric: yeni.id).single.id, c.id);
    // Yeniden alınan telefonun eski satışı iade edilemez: iki kez stokta olurdu.
    await expectLater(d.iade(c.id), hata('yeniden alınmış'));
  });

  test('aynı anda iki kez kaydet: tek kayıt açılır', () async {
    final (_, d) = await ac();
    final ilk = d.alisYap(taslak(1));
    await expectLater(d.alisYap(taslak(1)), hata('stokta kayıtlı'));
    await ilk;
    expect(d.stok, hasLength(1));
  });

  test('G-9 satılan telefon yeniden satılmaz', () async {
    final (_, d) = await ac();
    final c = await d.alisYap(taslak(1));
    final bir = d.sat(c.id, nakit(1200000));
    await expectLater(d.sat(c.id, nakit(1300000)), hata('zaten satılmış'));
    await bir;
    expect(d.cihaz(c.id)!.satis!.fiyat, 1200000);
  });

  test('S-4 takasta yeni telefon stoğa bedeliyle girer', () async {
    final (_, d) = await ac();
    final c = await d.alisYap(taslak(1, alis: '20.000'));
    final s = await d.sat(
      c.id,
      SatisGirdi(
        fiyat: 2700000,
        pesin: 1800000,
        odeme: Odeme.nakit,
        takas: TakasGirdi(kimlik: ornekImei(2), model: 'Galaxy S21', tutar: 900000),
      ),
    );
    expect(d.stok.single.alis, 900000);
    expect(d.stok.single.id, s.satis!.takasCihazId);
    expect(d.alacaklar, isEmpty);
  });

  test('satışta bir şey yanlışsa hiçbir kayıt değişmez', () async {
    final (_, d) = await ac();
    final c = await d.alisYap(taslak(1));
    await d.alisYap(taslak(2));
    // Takas telefonu zaten stokta.
    await expectLater(
      d.sat(
        c.id,
        SatisGirdi(
          fiyat: 2000000,
          pesin: 1000000,
          odeme: Odeme.nakit,
          takas: TakasGirdi(kimlik: ornekImei(2), model: 'x1', tutar: 500000),
          kisiAd: 'Ali Can',
        ),
      ),
      hata('stokta kayıtlı'),
    );
    expect(d.stok, hasLength(2));
    expect(d.kisiler, isEmpty);
    await expectLater(d.sat(c.id, const SatisGirdi(fiyat: 100000, pesin: 200000, odeme: Odeme.nakit)), hata('geçiyor'));
    await expectLater(d.sat(c.id, const SatisGirdi(fiyat: 200000, pesin: 100000, odeme: Odeme.nakit)), hata('Müşterinin adı'));
    expect(d.cihaz(c.id)!.stokta, isTrue);
  });

  Future<(Defter, Cihaz, String)> veresiye() async {
    final (_, d) = await ac();
    final c = await d.alisYap(taslak(1));
    await d.sat(
      c.id,
      const SatisGirdi(fiyat: 1500000, pesin: 500000, odeme: Odeme.nakit, kisiAd: 'Ali Can', kisiTel: '05550000001'),
    );
    return (d, c, d.kisiler.single.id);
  }

  test('V-2 borçtan fazla tahsilat olmaz; V-3 yanlış tahsilat ters kayıtla düzelir', () async {
    final (d, _, k) = await veresiye();
    expect(d.kalan(k), 1000000);
    await expectLater(d.tahsilat(k, 1000001), hata('10.000 ₺'));
    await d.tahsilat(k, 400000);
    final satir = d.hareketleri(k).firstWhere((h) => h.tip == HareketTipi.tahsilat);
    await d.tahsilatDuzelt(satir.id);
    expect(d.kalan(k), 1000000);
    expect(d.hareketleri(k), hasLength(3));
    await expectLater(d.tahsilatDuzelt(satir.id), hata());
  });

  test('aynı numaralı müşteri ikinci kez açılmaz', () async {
    final (d, _, k) = await veresiye();
    final c = await d.alisYap(taslak(2));
    await d.sat(c.id, const SatisGirdi(fiyat: 1100000, pesin: 0, odeme: Odeme.nakit, kisiAd: 'Ali C.', kisiTel: '+90 555 000 00 01'));
    expect(d.kisiler, hasLength(1));
    expect(d.kalan(k), 2100000);
  });

  test('S-5 iade: borç kapanır, alınan para geri verilir, satış izi kalır', () async {
    final (d, c, k) = await veresiye();
    await d.tahsilat(k, 400000);
    final s = await d.iade(c.id);
    expect(s.kapananBorc, 600000);
    expect(s.geriVerilecek, 900000); // 5.000 peşin + 4.000 tahsilat
    expect(d.kalan(k), 0);
    final son = d.cihaz(c.id)!;
    expect(son.stokta, isTrue);
    expect(son.kar, 0);
    expect(son.iadeler.single.fiyat, 1500000);
    expect(d.ozet(bugun).netKar, 0);
    await d.sat(c.id, nakit(1400000));
    expect(d.cihaz(c.id)!.kar, 400000);
  });

  test('S-7 silinen kayıt 30 gün geri alınır, sonra kalıcı gider', () async {
    final (db, d) = await ac();
    final imza = Uint8List.fromList([1, 2, 3]);
    final c = await d.alisYap(taslak(1)..saticiAd = 'Veli Kaya', gizli: Gizli(kimlikNo: '10000000146', imza: imza));
    await d.sil(c.id);
    expect(d.stok, isEmpty);
    await d.geriAl(c.id);
    expect(d.stok, hasLength(1));
    await d.sil(c.id);

    Future<Defter> sonra(int gun) async {
      final x = Defter(Depo(db), saat: () => bugun.add(Duration(days: gun)));
      await x.yukle();
      return x;
    }

    expect((await sonra(30)).cop, hasLength(1));
    final x = await sonra(31);
    expect(x.cop, isEmpty);
    expect((await x.gizli(c.id)).bos, isTrue);
  });

  test('silinenin yerine aynı telefon alındıysa geri alınmaz', () async {
    final (_, d) = await ac();
    final c = await d.alisYap(taslak(1));
    await d.sil(c.id);
    await d.alisYap(taslak(1));
    await expectLater(d.geriAl(c.id), hata('stokta kayıtlı'));
  });

  test('G-10 kimlik no ve imza gönderilebilir kayıtlarda bulunmaz', () async {
    final (db, d) = await ac();
    await d.alisYap(
      taslak(1)
        ..saticiAd = 'Veli Kaya'
        ..kimlikNo = '10000000146',
      gizli: Gizli(kimlikNo: '10000000146', imza: Uint8List.fromList([7, 7, 7])),
    );
    final hepsi = (await db.query('kayit')).toString();
    expect(hepsi, contains('Veli Kaya'));
    expect(hepsi, isNot(contains('10000000146')));
    expect(hepsi, isNot(contains('imza')));
  });

  test('H-2 örnek dükkân her ekranı doldurur', () async {
    final (_, d) = await ac();
    await ornekDoldur(d);
    expect(d.saat(), bugun);
    expect(d.stok, hasLength(8));
    expect(d.stok.where(d.bekliyor), hasLength(2));
    final o = d.ozet(bugun);
    expect(o.satislar, hasLength(5));
    expect(o.satislar.any((c) => c.kar < 0), isTrue);
    expect(d.alacaklar, hasLength(2));
    expect(d.alacaklar.first.vade!.isBefore(bugun), isTrue);
  });

  test('örnek dükkân ayın ilk gününde de dolar', () async {
    final (_, d) = await ac();
    d.saat = () => DateTime(2027, 1, 1, 0, 5);
    await ornekDoldur(d);
    expect(d.ozet(DateTime(2027)).satislar, hasLength(5));
  });

  test('5.000 cihaz bir saniyede açılır, sınırdan fazlası alınmaz', () async {
    final (db, d) = await ac();
    await Depo(db).yaz([
      for (var i = 0; i < 5000; i++)
        Kayit.cihaz(Cihaz(id: 'c$i', imei: ornekImei(i + 1), model: 'Model $i', alis: 1000000, alisTarih: bugun)),
    ]);
    final s = Stopwatch()..start();
    await d.yukle();
    expect(d.stok, hasLength(5000));
    printOnFailure('${s.elapsedMilliseconds} ms');
    expect(s.elapsedMilliseconds, lessThan(1000));
    await expectLater(d.alisYap(taslak(6000)), hata('sınırı doldu'));
  });
}
