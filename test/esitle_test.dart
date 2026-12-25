import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:telefon_defteri/data/birlestir.dart';
import 'package:telefon_defteri/data/depo.dart';
import 'package:telefon_defteri/data/esitle.dart';
import 'package:telefon_defteri/domain/kayitlar.dart';

Json? _j(Object? o) => (o as Map?)?.cast();

/// Bellekte, tek işlemlik sahte sunucu.
class SahteBulut {
  final kayit = <(Tur, String), (Json, int)>{};
  final dinleyen = <void Function(SonHal)>[];
  int an = 1000;
  bool cevapKaybi = false;
  Exception? hata;
}

class SahteSunucu implements Sunucu {
  SahteSunucu(this.b);
  final SahteBulut b;
  bool acik = true;
  void Function(bool)? _baglanti;
  final _kacan = <SonHal>[];
  void Function(SonHal)? _ver;

  void ag(bool v) {
    acik = v;
    if (v) _kacan.toList().forEach(_ver!);
    if (v) _kacan.clear();
    _baglanti?.call(v);
  }

  @override
  Future<SonHal> gonder(Is is_) async {
    await Future<void>.delayed(const Duration(milliseconds: 1));
    if (!acik) throw Exception('internet yok');
    if (b.hata case final h?) {
      b.hata = null;
      throw h;
    }
    final s = (
      kayitlar: [
        for (final k in is_.kalemler)
          if (k.yeni != null) Kayit(k.tur, k.id, birlestir(k.eski, k.yeni!, b.kayit[k.anahtar]?.$1)),
      ],
      silinen: [for (final k in is_.kalemler) if (k.yeni == null) k.anahtar],
    );
    b.an++;
    for (final k in s.kayitlar) {
      // Gerçek sunucuda olduğu gibi JSON'dan geçer.
      b.kayit[(k.tur, k.id)] = (_j(jsonDecode(jsonEncode(k.json)))!, b.an);
    }
    s.silinen.forEach(b.kayit.remove);
    for (final f in b.dinleyen.toList()) {
      f(s);
    }
    if (b.cevapKaybi) {
      b.cevapKaybi = false;
      throw Exception('cevap gelmedi');
    }
    return s;
  }

  @override
  void Function() dinle({required imlec, required geldi, required baglanti, required ilk, required hata}) {
    _baglanti = baglanti;
    Imlec i() => {for (final t in Tur.values) t: b.an};
    final ver = _ver = (SonHal s) => acik ? geldi(s, i()) : _kacan.add(s);
    b.dinleyen.add(ver);
    scheduleMicrotask(() {
      geldi((
        kayitlar: [
          for (final MapEntry(:key, :value) in b.kayit.entries)
            if (value.$2 > (imlec[key.$1] ?? 0)) Kayit(key.$1, key.$2, value.$1),
        ],
        silinen: const [],
      ), i());
      ilk();
      baglanti(acik);
    });
    return () => b.dinleyen.remove(ver);
  }
}

class BellekKopya implements YerelKopya {
  final s = <(Tur, String), Json>{};
  final k = <String, String>{};
  final Imlec i = {};
  @override
  Future<({List<Kayit> sunucu, List<Is> kuyruk, Imlec imlec})> kopyaOku() async => (
    sunucu: [for (final MapEntry(:key, :value) in s.entries) Kayit(key.$1, key.$2, value)],
    kuyruk: [for (final x in k.values) Is.fromJson(_j(jsonDecode(x))!)],
    imlec: {...i},
  );
  @override
  Future<void> isYaz(List<Is> l) async => k.addAll({for (final x in l) x.no: jsonEncode(x.toJson())});
  @override
  Future<void> isSil(String no) async => k.remove(no);
  @override
  Future<void> gitti(String no, SonHal h) async {
    k.remove(no);
    await geldi(h, const {});
  }

  @override
  Future<void> geldi(SonHal h, Imlec imlec) async {
    s.addAll({for (final x in h.kayitlar) (x.tur, x.id): x.json});
    h.silinen.forEach(s.remove);
    i.addAll(imlec);
  }
}

Future<void> _olana(bool Function() f) async {
  for (var n = 0; n < 400 && !f(); n++) {
    await Future<void>.delayed(const Duration(milliseconds: 5));
  }
  expect(f(), isTrue);
}

void main() {
  final j = jsonDecode(File('specs/ornekler/birlestirme.json').readAsStringSync()) as Map;
  group('birleştirme örnekleri (panelle ortak)', () {
    for (final o in (j['ornekler'] as List).cast<Map<String, dynamic>>()) {
      test(o['ad'], () {
        Json f() => birlestir(_j(o['eski']), _j(o['yeni'])!, _j(o['sunucu']));
        o['hata'] == null
            ? expect(f(), o['beklenen'])
            : expect(f, throwsA(isA<Catisma>().having((h) => h.mesaj, 'mesaj', o['hata'])));
      });
    }
  });

  late SahteBulut b;
  setUp(() => b = SahteBulut());
  Future<(Esitleme, SahteSunucu, BellekKopya)> ac([BellekKopya? kopya]) async {
    final s = SahteSunucu(b), k = kopya ?? BellekKopya();
    final e = Esitleme(k, s);
    addTearDown(e.durdur);
    await e.yukle();
    e.basla();
    await _olana(() => e.hazir);
    return (e, s, k);
  }

  Future<void> yaz(Esitleme e, BellekKopya k, List<Kayit> l) async {
    final isler = e.isKur(l);
    await k.isYaz(isler);
    e.isEklendi(isler);
  }

  Kayit c(String id, [Json ek = const {}]) => Kayit(Tur.cihaz, id, {'id': id, 'model': 'x', 'masraflar': [], 'iadeler': [], ...ek});

  test('H-3 internetsiz 20 kayıt, uygulama kapanıp açılır, hepsi bir kez gider', () async {
    final (e, s, k) = await ac();
    s.ag(false);
    for (var i = 0; i < 20; i++) {
      await yaz(e, k, [c('c$i')]);
    }
    await yaz(e, k, [c('c3', {'satis': {'id': 's', 'fiyat': 5}})]);
    expect(e.bekleyen, 21);
    e.durdur();
    b.cevapKaybi = true; // İlk kayıt gider ama cevabı gelmez.
    final (e2, _, k2) = await ac(k);
    await _olana(() => b.kayit.isNotEmpty);
    await e2.gonder();
    await _olana(() => e2.bekleyen == 0);
    expect(b.kayit, hasLength(20));
    expect(b.kayit[(Tur.cihaz, 'c3')]!.$1['satis'], isNotNull);
    expect(k2.k, isEmpty);
  });

  test('G-9, H-4 geç satış reddedilir, bağlı kayıtları düşer, listede kalır', () async {
    final (a, sa, ka) = await ac();
    final (b2, _, kb) = await ac();
    await yaz(a, ka, [c('c1')]);
    await _olana(() => b2.gorunen(Tur.cihaz, 'c1') != null);
    sa.ag(false);
    await yaz(a, ka, [
      c('c1', {'satis': {'id': 'gec', 'fiyat': 9}}),
      const Kayit(Tur.kisi, 'k1', {'id': 'k1', 'ad': 'Geç'}),
      const Kayit(Tur.hareket, 'h1', {'id': 'h1', 'kisiId': 'k1'}),
    ]);
    expect(a.gorunen(Tur.kisi, 'k1'), isNotNull);
    await yaz(b2, kb, [c('c1', {'satis': {'id': 'ilk', 'fiyat': 7}})]);
    await _olana(() => b2.bekleyen == 0);
    final giden = <(Tur, String)>[];
    a.degisti = (_, g) => giden.addAll(g);
    sa.ag(true);
    await a.gonder();
    await _olana(() => a.reddedilen.isNotEmpty);
    expect(a.reddedilen.single.red, 'Bu telefon başka bir cihazdan satılmış.');
    expect((a.gorunen(Tur.cihaz, 'c1')!['satis']! as Map)['id'], 'ilk');
    expect(giden, containsAll([(Tur.kisi, 'k1'), (Tur.hareket, 'h1')]));
    a.durdur();
    final (a2, _, _) = await ac(ka);
    expect(a2.reddedilen, hasLength(1));
    await a2.redSil(a2.reddedilen.single.no);
    expect(ka.k, isEmpty);
  });

  test('kota dolunca kayıt bekler; toplu eklemede işler ayrılır, kişi hareketten önce gider', () async {
    final (e, _, k) = await ac();
    b.hata = KotaDoldu();
    await yaz(e, k, [c('c1')]);
    await _olana(() => e.sorun == Sorun.kota);
    expect(e.bekleyen, 1);
    await e.gonder();
    expect((e.bekleyen, e.sorun), (0, null));
    final isler = e.isKur([
      const Kayit(Tur.hareket, 'h1', {'id': 'h1'}),
      const Kayit(Tur.hareket, 'h2', {'id': 'h2'}),
      const Kayit(Tur.kisi, 'k1', {'id': 'k1'}),
    ]);
    expect([for (final i in isler) i.kalemler.single.id], ['k1', 'h1', 'h2']);
    expect(isler.map((i) => i.no).toList(), [...isler.map((i) => i.no)]..sort());
  });
}
