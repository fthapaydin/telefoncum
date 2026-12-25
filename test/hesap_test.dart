import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:telefon_defteri/core/bicim.dart';
import 'package:telefon_defteri/core/kurallar/denetim.dart';
import 'package:telefon_defteri/domain/hesap.dart';
import 'package:telefon_defteri/domain/kayitlar.dart';

final _t = DateTime(2026, 12, 1);
Hareket _h(HareketTipi tip, int tutar, {int gun = 0, DateTime? vade}) => Hareket(
  id: '$tip$tutar$gun',
  kisiId: 'k',
  tip: tip,
  tutar: tutar,
  tarih: _t.add(Duration(days: gun)),
  vade: vade,
);

void main() {
  final j = jsonDecode(File('specs/ornekler/kar_ornekleri.json').readAsStringSync());

  group('S-6 kâr örnekleri', () {
    for (final o in j['ornekler'] as List) {
      test(o['ad'], () {
        final satis = Satis(
          id: 's',
          fiyat: o['satis'],
          pesin: o['pesin'],
          takas: o['takas'],
          odeme: Odeme.nakit,
          tarih: _t,
        );
        final iade = o['iade'] as bool;
        final c = Cihaz(
          id: 'c',
          model: 'Deneme',
          alis: o['alis'],
          alisTarih: _t,
          masraflar: [
            for (final m in o['masraflar'] as List)
              Masraf(id: '$m', ad: 'masraf', tutar: m as int, tarih: _t),
          ],
          satis: iade ? null : satis,
          iadeler: iade ? [satis.iadeEdildi(_t)] : const [],
        );
        expect(c.kar, o['beklenen']['kar']);
        expect(c.satis?.borc ?? 0, o['beklenen']['borc']);
        expect(c.stokta ? 'stokta' : 'satildi', o['beklenen']['durum']);
      });
    }
  });

  test('A-1 IMEI denetimi', () {
    for (final s in j['imei']['gecerli'] as List) {
      expect(imeiGecerli(s), isTrue, reason: s);
      expect(imeiHatasi(s), isNull);
    }
    for (final s in j['imei']['gecersiz'] as List) {
      expect(imeiGecerli(s), isFalse, reason: s);
      expect(imeiHatasi(s), isNotNull);
    }
    expect(imeiGecerli('0' * 15), isFalse);
  });

  test('A-1 kutudaki diğer barkodlar IMEI sayılmaz', () {
    expect(barkoddanImei('8690000000005'), isNull);
    expect(barkoddanImei('490154203237519'), isNull);
    expect(barkoddanImei('IMEI1:490154203237518;SN:F2L'), '490154203237518');
    expect(barkoddanImei('1490154203237518'), isNull);
  });

  test('para yazımı ve okunması kuruş kaybetmez', () {
    expect(para(1250000), '12.500 ₺');
    expect(para(1250050), '12.500,50 ₺');
    expect(para(5), '0,05 ₺');
    expect(paraIsaretli(-150000), '−1.500 ₺');
    expect(paraIsaretli(300000), '+3.000 ₺');
    expect(paraIsaretli(0), '0 ₺');
    for (final k in [100, 199990, 10005, 1250050, 99999999, 100000000]) {
      expect(paraCoz(paraYalin(k)), k);
    }
    expect(paraCoz('12,5'), 1250);
    expect(paraCoz('12500,'), 1250000);
    expect(paraCoz(''), isNull);
    expect(paraCoz('12,505'), isNull);
    expect(paraCoz('-5'), isNull);
  });

  test('telefon numarası tek biçime döner', () {
    for (final s in ['0555 111 22 33', '5551112233', '+90 555 111 22 33', '00905551112233']) {
      expect(telefonDuzelt(s), '+905551112233', reason: s);
    }
    expect(telefonDuzelt('0212 111 22 33'), '+902121112233');
    expect(telefonDuzelt('0155 111 22 33'), isNull);
    expect(telefonDuzelt('123'), isNull);
    expect(telefonYaz('+905551112233'), '0555 111 22 33');
  });

  test('kimlik no denetimi', () {
    expect(kimlikNoGecerli('10000000146'), isTrue);
    expect(kimlikNoGecerli('10000000147'), isFalse);
    expect(kimlikNoGecerli('01234567890'), isFalse);
  });

  test('görünmeyen karakterler silinir', () {
    expect(temizle(' Ali\u200B\n  Veli\u202E '), 'Ali Veli');
    expect(temizleCokSatir('bir\r\niki\u0007'), 'bir\niki');
  });

  test('tutar ve tarih sınırları', () {
    expect(tutarHatasi(99), isNotNull);
    expect(tutarHatasi(100), isNull);
    expect(tutarHatasi(100000000), isNull);
    expect(tutarHatasi(100000001), isNotNull);
    final s = DateTime(2026, 12, 25, 12);
    expect(tarihHatasi(s.add(const Duration(hours: 23)), s), isNull);
    expect(tarihHatasi(s.add(const Duration(hours: 25)), s), isNotNull);
    expect(tarihHatasi(DateTime(2021, 12, 25), s), isNull);
    expect(tarihHatasi(DateTime(2021, 12, 24), s), isNotNull);
  });

  test('V-3 ters kayıt borcu eski hâline getirir', () {
    final h = [
      _h(HareketTipi.borc, 1000000),
      _h(HareketTipi.tahsilat, 400000, gun: 1),
      _h(HareketTipi.tahsilatTersi, 400000, gun: 2),
      _h(HareketTipi.tahsilat, 40000, gun: 3),
    ];
    expect(kalanBorc(h), 960000);
  });

  test('V-1 ödeme önce eski borcu kapatır', () {
    final ilk = DateTime(2026, 12, 10), son = DateTime(2027, 1, 10);
    final h = [
      _h(HareketTipi.borc, 500000, vade: ilk),
      _h(HareketTipi.borc, 700000, gun: 5, vade: son),
      _h(HareketTipi.tahsilat, 400000, gun: 6),
    ];
    expect(siradakiVade(h), ilk);
    expect(siradakiVade([...h, _h(HareketTipi.tahsilat, 100000, gun: 7)]), son);
    expect(siradakiVade([...h, _h(HareketTipi.tahsilat, 800000, gun: 7)]), isNull);
  });

  test('gün farkı takvim gününe göredir', () {
    expect(gunFarki(DateTime(2026, 3, 28, 23), DateTime(2026, 3, 29, 1)), 1);
    expect(gunFarki(DateTime(2026, 10, 1), DateTime(2026, 10, 1, 23)), 0);
  });

  test('kayıt yazılıp okununca aynı kalır', () {
    final c = Cihaz(
      id: 'c',
      imei: '490154203237518',
      model: 'iPhone 13',
      hafiza: '128 GB',
      pil: 87,
      alis: 1950000,
      alisTarih: _t,
      tutanak: true,
      sorgu: Sorgu.kayitli,
      etiket: 2490000,
      masraflar: [Masraf(id: 'm', ad: 'Ekran', tutar: 10005, tarih: _t)],
      satis: Satis(id: 's', fiyat: 2400000, pesin: 1000000, takas: 500000, odeme: Odeme.havale, tarih: _t, kisiId: 'k'),
      iadeler: [Satis(id: 'e', fiyat: 1, pesin: 1, odeme: Odeme.kart, tarih: _t, iadeTarih: _t)],
      silindi: _t,
    );
    final metin = jsonEncode(c.toJson());
    expect(jsonEncode(Cihaz.fromJson(jsonDecode(metin)).toJson()), metin);
  });
}
