import 'package:flutter_test/flutter_test.dart';
import 'package:telefon_defteri/core/katalog.dart';
import 'package:telefon_defteri/core/kurallar/sinirlar.dart';

void main() {
  test('A-9 listede tekrar yok, bütün adlar kayıt sınırına uyar', () {
    final adlar = [for (final m in katalog) aramaBicimi(m.ad)];
    expect(adlar.toSet().length, adlar.length);
    for (final m in katalog) {
      expect(m.ad.length, inInclusiveRange(2, Sinir.adEnCok), reason: m.ad);
      expect(m.ad, m.ad.trim());
      expect(m.hafizalar ?? ['x'], isNotEmpty);
      for (final h in m.hafizalar ?? const <String>[]) {
        expect(h, matches(r'^\d+ (GB|TB)$'), reason: m.ad);
      }
      for (final r in m.renkler ?? const <String>[]) {
        expect(r.length, inInclusiveRange(2, 30), reason: m.ad);
      }
    }
    for (final t in CihazTuru.values) {
      expect(katalog.where((m) => m.tur == t), isNotEmpty, reason: t.ad);
    }
  });

  test('A-9 arama: boşluk, harf ve marka fark etmez, birebir olan önce gelir', () {
    String ilk(String s) => modelAra(s).first.ad;
    expect(ilk('iphone 13'), 'iPhone 13');
    expect(ilk('IPHONE13'), 'iPhone 13');
    expect(ilk('13 pro max'), 'iPhone 13 Pro Max');
    expect(ilk('s23ultra'), 'Galaxy S23 Ultra');
    expect(ilk('samsung s23'), startsWith('Galaxy S23'));
    expect(ilk('a54'), 'Galaxy A54');
    expect(modelAra('  '), isEmpty);
    expect(modelAra('olmayan telefon'), isEmpty);
  });

  test('A-9 hafıza ve renk modele göre gelir, bilinmeyende genel liste', () {
    expect(hafizalari('iPhone 18 Pro'), ['256 GB', '512 GB', '1 TB', '2 TB']);
    expect(renkleri('iphone 13'), contains('Gece yarısı'));
    expect(hafizalari('Eski Telefon'), genelHafizalar);
    expect(renkleri('Galaxy S23'), genelRenkler);
    expect(hafizasiOlur('Galaxy Watch6'), isFalse);
    expect(hafizasiOlur('AirPods Pro 3'), isFalse);
    expect(hafizasiOlur('Eski Telefon'), isTrue);
  });
}
