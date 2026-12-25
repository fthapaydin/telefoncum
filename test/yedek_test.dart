import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:telefon_defteri/core/kurallar/sinirlar.dart';
import 'package:telefon_defteri/data/defter.dart';
import 'package:telefon_defteri/data/depo.dart';
import 'package:telefon_defteri/data/ornek_dukkan.dart';
import 'package:telefon_defteri/data/tablo.dart';
import 'package:telefon_defteri/data/yedek.dart';
import 'package:telefon_defteri/domain/girdiler.dart';
import 'package:telefon_defteri/domain/kayitlar.dart';

import 'yardimci.dart';

const sifre = 'Çarşı-Şifre 42';

void main() {
  sqfliteFfiInit();
  late Directory klasor;
  late File dosya;
  setUp(() {
    klasor = Directory.systemTemp.createTempSync('telraf_test');
    dosya = File(p.join(klasor.path, 'y.telraf'));
  });
  tearDown(() => klasor.deleteSync(recursive: true));

  Future<Defter> defter() async => Defter(
    Depo(
      await databaseFactoryFfiNoIsolate.openDatabase(
        inMemoryDatabasePath,
        options: OpenDatabaseOptions(
          version: Depo.ayar.version,
          onCreate: Depo.ayar.onCreate,
          singleInstance: false,
        ),
      ),
    ),
    saat: () => bugun,
  );

  AlisTaslagi taslak(String imei, {String model = 'iPhone 13'}) => AlisTaslagi()
    ..kimlik = imei
    ..model = model
    ..alis = '10.000'
    ..saticiAd = 'Veli Kaya';

  Future<void> al(Defter d) => yedekYaz(d, dosya, sifre, ornek: true, bellekKiB: 64);
  Future<YuklemeSonucu> yukle(Defter d) async =>
      (await AcikYedek.ac(dosya, sifre)).yukle(d, ornek: true);
  Matcher hata(String parca) =>
      throwsA(isA<IslemHatasi>().having((h) => h.mesaj, 'mesaj', contains(parca)));

  Object goruntu(Defter d) => [
    d.dukkan?.toJson(),
    {for (final c in d.cihazlar) c.id: c.toJson()},
    {for (final k in d.kisiler) k.id: k.toJson()},
    d.hareketSayisi,
    {
      for (final k in d.kisiler)
        for (final h in d.hareketleri(k.id)) h.id: h.toJson(),
    },
    {for (final k in d.kisiler) k.id: d.kalan(k.id)},
    {for (final c in d.cihazlar) c.id: d.fotolari(c.id)},
  ];

  test('O-2, O-3 yedek yeni telefonda eksiksiz açılır, ikinci kez eklenmez', () async {
    final d = await defter();
    await ornekDoldur(d);
    final imza = Uint8List.fromList([1, 2, 3]), kimlik = ornekFoto(9, 9, 9);
    final c = await d.alisYap(
      taslak(ornekImei(900)),
      gizli: Gizli(kimlikNo: '10000000146', kimlikFoto: kimlik, imza: imza),
    );
    await d.fotolarEkle(c.id, [ornekFoto(200, 0, 0), ornekFoto(0, 200, 0)]);
    await d.fotoKapak(c.id, d.fotolari(c.id).last);
    await d.fotolarEkle(taslakCihaz, [ornekFoto(0, 0, 200)]);
    await d.sil((d.stok..removeWhere((x) => x.id == c.id)).first.id);
    await al(d);

    final yeni = await defter();
    final bilgi = (await AcikYedek.ac(dosya, sifre)).bilgi;
    expect(bilgi.cihaz, d.cihazlar.length);
    expect(bilgi.dukkan, d.dukkan!.ad);
    expect(bilgi.foto, 2, reason: 'yarım kalan alış yedeğe girmez');

    final s = await yukle(yeni);
    expect(s.cihaz, d.cihazlar.length);
    expect(goruntu(yeni), goruntu(d));
    expect(yeni.ozet(bugun).netKar, d.ozet(bugun).netKar);
    expect(yeni.stoktakiPara, d.stoktakiPara);
    final g = await yeni.gizli(c.id);
    expect([g.kimlikNo, g.imza, g.kimlikFoto], ['10000000146', imza, kimlik]);
    expect(
      await yeni.fotoBuyuk(yeni.fotolari(c.id).first),
      await d.fotoBuyuk(d.fotolari(c.id).first),
    );

    final once = goruntu(yeni);
    final iki = await yukle(yeni);
    expect((iki.cihaz, iki.kisi, iki.foto), (0, 0, 0));
    expect(iki.vardi, d.cihazlar.length);
    expect(goruntu(yeni), once);
  });

  test('O-3 telefondaki değişmez, aynı IMEI ikinci kez stoğa girmez', () async {
    final d = await defter();
    await d.dukkanKaydet(ad: 'Eski Ad', telefon: '05550000000');
    final a = await d.alisYap(
      taslak(ornekImei(1)),
      gizli: Gizli(imza: Uint8List.fromList([7])),
    );
    await d.fotolarEkle(a.id, [ornekFoto(1, 1, 1)]);
    await al(d);
    await d.dukkanKaydet(ad: 'Yeni Ad', telefon: '05550000000');
    await d.cihazDuzelt(a.id, (c) => c.degistir(model: 'iPhone 13 Pro'));
    await d.fotoSil(a.id, d.fotolari(a.id).single);
    await d.fotolarEkle(a.id, [ornekFoto(2, 2, 2)]);
    final foto = d.fotolari(a.id);
    await yukle(d);
    expect(d.dukkan!.ad, 'Yeni Ad');
    expect(d.cihaz(a.id)!.model, 'iPhone 13 Pro');
    expect(d.fotolari(a.id), foto, reason: 'silinen fotoğraf geri gelmez');

    final baska = await defter();
    await baska.dukkanKaydet(ad: 'Başka', telefon: '05550000000');
    await baska.alisYap(taslak(ornekImei(1), model: 'Elle girilen'));
    final s = await yukle(baska);
    expect(s.alinmayan.single.id, a.id);
    expect(baska.stok.single.model, 'Elle girilen');
    expect((await baska.gizli(a.id)).bos, isTrue);
    expect(baska.fotolari(a.id), isEmpty);
  });

  test('G-13 yanlış şifre, kesik, değişmiş ve yabancı dosya açılmaz, kayıt eklenmez', () async {
    final d = await defter();
    await d.dukkanKaydet(ad: 'Gizli Dükkân', telefon: '05550000000');
    final c = await d.alisYap(
      taslak(ornekImei(1)),
      gizli: const Gizli(kimlikNo: '10000000146'),
    );
    await d.fotolarEkle(c.id, [ornekFoto(1, 1, 1)]);
    await al(d);
    final asil = await dosya.readAsBytes();
    final metin = String.fromCharCodes(asil);
    for (final x in ['10000000146', 'iPhone', 'Veli', 'kkan', ornekImei(1)]) {
      expect(metin, isNot(contains(x)));
    }

    await expectLater(AcikYedek.ac(dosya, 'çarşı-Şifre 42'), hata('Şifre yanlış'));

    final bos = await defter();
    Future<void> dene(List<int> b) async {
      await dosya.writeAsBytes(b, flush: true);
      await expectLater(yukle(bos), throwsA(isA<IslemHatasi>()));
      expect(bos.dukkan, isNull);
      expect(bos.cihazlar, isEmpty);
    }

    for (final n in [0, 5, 28, 40, asil.length ~/ 2, asil.length - 21, asil.length - 1]) {
      await dene(asil.sublist(0, n));
    }
    for (final i in [0, 6, 8, 20, 30, 33, asil.length ~/ 2, asil.length - 3]) {
      await dene(Uint8List.fromList(asil)..[i] ^= 0x55);
    }
    await dene([...asil, 0]);
    await dene(ornekFoto(1, 2, 3));

    await dosya.writeAsBytes(asil, flush: true);
    expect((await yukle(bos)).cihaz, 1);
  });

  test('G-13 parçaların yeri değişirse ve yeni biçimde yedek açılmaz', () async {
    final d = await defter();
    await d.dukkanKaydet(ad: 'Dükkân', telefon: '05550000000');
    for (var i = 1; i < 3; i++) {
      await d.alisYap(
        taslak(ornekImei(i)),
        gizli: const Gizli(kimlikNo: '10000000146'),
      );
    }
    await al(d);
    final asil = await dosya.readAsBytes();
    final parca = <Uint8List>[];
    for (var i = 28; i < asil.length;) {
      final son = i + 21 + ByteData.sublistView(asil).getUint32(i);
      parca.add(asil.sublist(i, son));
      i = son;
    }
    expect(parca, hasLength(5), reason: 'bilgi, kayıtlar, iki kimlik, son');
    final bos = await defter();
    for (final sira in [
      [0, 1, 3, 2, 4],
      [0, 1, 2, 4],
      [0, 1, 2, 2, 3, 4],
      [0, 4],
    ]) {
      await dosya.writeAsBytes([...asil.take(28), for (final i in sira) ...parca[i]]);
      await expectLater(yukle(bos), hata('bozuk'));
      expect(bos.cihazlar, isEmpty);
    }
    await dosya.writeAsBytes(Uint8List.fromList(asil)..[6] = 2);
    await expectLater(AcikYedek.ac(dosya, sifre), hata('güncelleyin'));
  });

  test('O-3 kayıt sınırı aşılırsa hiçbir şey eklenmez', () async {
    final d = await defter();
    await d.dukkanKaydet(ad: 'Dükkân', telefon: '05550000000');
    final c = await d.alisYap(taslak(ornekImei(1)));
    await d.kilitli((depo) async {
      await depo.yaz([
        for (var i = 1; i < Sinir.cihaz; i++)
          Kayit(Tur.cihaz, 'c$i', {...c.toJson(), 'id': 'c$i'}),
      ]);
      await d.yukle();
    });
    expect(d.cihazlar, hasLength(Sinir.cihaz));
    await al(d);
    final dolu = await defter();
    await dolu.dukkanKaydet(ad: 'Yeni', telefon: '05550000000');
    await dolu.alisYap(taslak(ornekImei(2)));
    await expectLater(yukle(dolu), hata('sınırı'));
    expect(dolu.cihazlar, hasLength(1));
    await dolu.yukle();
    expect(dolu.cihazlar, hasLength(1), reason: 'telefona da yazılmadı');
  });

  test('G-13 aynı yedek iki kez alınınca dosyalar benzemez, kısa şifre geçmez', () async {
    final d = await defter();
    await d.dukkanKaydet(ad: 'Dükkân', telefon: '05550000000');
    await al(d);
    final bir = await dosya.readAsBytes();
    await al(d);
    expect((await dosya.readAsBytes()).sublist(12), isNot(bir.sublist(12)));
    await expectLater(yedekYaz(d, dosya, '1234567', ornek: true), hata('en az 8'));
  });

  test('O-3 örnek dükkânın yedeği gerçek dükkâna yüklenmez', () async {
    final d = await defter();
    await d.dukkanKaydet(ad: 'Dükkân', telefon: '05550000000');
    await al(d);
    final y = await AcikYedek.ac(dosya, sifre);
    await expectLater(y.yukle(await defter(), ornek: false), hata('örnek dükkândan'));
  });

  test('gerçek şifre ayarı bir telefonda beklenebilir sürede çalışır', () async {
    final d = await defter();
    await d.dukkanKaydet(ad: 'Dükkân', telefon: '05550000000');
    final s = Stopwatch()..start();
    await yedekYaz(d, dosya, sifre, ornek: true);
    // ignore: avoid_print
    print('şifre hazırlama: ${s.elapsedMilliseconds} ms');
    expect((await AcikYedek.ac(dosya, sifre)).bilgi.dukkan, 'Dükkân');
  });

  test('O-4 tablo panelle aynı yazılır, IMEI ve formül bozulmaz', () {
    final c = Cihaz(
      id: 'a',
      imei: '350000000000019',
      model: 'iPhone 13',
      hafiza: '128 GB',
      alis: 1000050,
      alisTarih: DateTime(2026, 12, 3),
      aciklama: '=HYPERLINK("x");\nçizik',
      masraflar: [Masraf(id: 'm', ad: 'Ekran', tutar: 50000, tarih: DateTime(2026, 12, 4))],
      satis: Satis(
        id: 's',
        fiyat: 1000000,
        pesin: 1000000,
        odeme: Odeme.kart,
        tarih: DateTime(2026, 12, 9),
      ),
    );
    final s = csvYaz(cihazTablosu([c]));
    expect(s, startsWith('\uFEFFIMEI;Model;Hafıza;Renk;Pil;Alış tarihi;'));
    expect(
      s.split('\r\n')[1],
      '"=""350000000000019""";iPhone 13;128 GB;;;2026-12-03;10000,50;500,00;;'
      '2026-12-09;10000,00;Kart;-500,50;"\'=HYPERLINK(""x"");\nçizik"',
    );
  });
}
