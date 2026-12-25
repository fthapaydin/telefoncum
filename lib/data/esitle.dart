/// Eşitleme: her işlem önce telefona yazılır, internet varken sırayla gönderilir
/// (H-3, H-4, W-1). Paneldeki karşılığı panel/src/veri/esitle.ts
library;

import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';

import '../domain/kayitlar.dart';
import 'birlestir.dart';
import 'depo.dart';

/// [yeni] null ise kayıt kalıcı silinir.
class Kalem {
  const Kalem(this.tur, this.id, this.eski, this.yeni);
  final Tur tur;
  final String id;
  final Json? eski;
  final Json? yeni;
  (Tur, String) get anahtar => (tur, id);

  Json toJson() => {'tur': tur.name, 'id': id, 'eski': eski, 'yeni': yeni};
  static Kalem fromJson(Json j) => Kalem(
    Tur.values.byName(j['tur']! as String),
    j['id']! as String,
    (j['eski'] as Map?)?.cast(),
    (j['yeni'] as Map?)?.cast(),
  );
}

/// Tek işlemde olan değişiklikler; hepsi gider ya da hiçbiri gitmez.
class Is {
  Is(this.no, this.zaman, this.kalemler, {this.red});
  final String no;
  final int zaman;
  final List<Kalem> kalemler;

  /// Doluysa sunucu kabul etmedi; nedeniyle listede durur (H-4).
  String? red;

  Json toJson() => {
    'no': no,
    'zaman': zaman,
    'kalemler': [for (final k in kalemler) k.toJson()],
    'red': red,
  };
  static Is fromJson(Json j) => Is(
    j['no']! as String,
    j['zaman']! as int,
    [for (final k in j['kalemler']! as List) Kalem.fromJson((k as Map).cast())],
    red: j['red'] as String?,
  );
}

typedef SonHal = ({List<Kayit> kayitlar, List<(Tur, String)> silinen});
typedef Imlec = Map<Tur, int>;

/// Sunucunun kalıcı reddi; yeniden denemek sonucu değiştirmez.
class Red implements Exception {
  const Red(this.mesaj);
  final String mesaj;
}

/// Oturum bitmiş; yeniden girilene kadar iş gönderilmez.
class OturumBitti implements Exception {}

/// Günlük ücretsiz kota doldu; ertesi gün kendiliğinden gider.
class KotaDoldu implements Exception {}

abstract interface class Sunucu {
  /// İşi tek seferde yazar ve sunucudaki yeni hâli döndürür.
  Future<SonHal> gonder(Is is_);

  /// Dinlemeyi başlatır; dönen işlev kapatır.
  void Function() dinle({
    required Imlec imlec,
    required void Function(SonHal, Imlec) geldi,
    required void Function(bool) baglanti,
    required void Function() ilk,
    required void Function(Exception) hata,
  });
}

/// Telefondaki kopya: sunucudan gelen son hâl ve bekleyen işler.
abstract interface class YerelKopya {
  Future<({List<Kayit> sunucu, List<Is> kuyruk, Imlec imlec})> kopyaOku();
  Future<void> isYaz(List<Is> isler);
  Future<void> isSil(String no);

  /// İş gitti: yeni hâli yazar ve işi kuyruktan düşürür.
  Future<void> gitti(String no, SonHal s);
  Future<void> geldi(SonHal s, Imlec imlec);
}

enum Sorun { oturum, kota }

class Esitleme extends ChangeNotifier {
  Esitleme(this._yerel, this._sunucu, {DateTime Function()? saat}) : _saat = saat ?? DateTime.now;
  final YerelKopya _yerel;
  final Sunucu _sunucu;
  final DateTime Function() _saat;

  final _sunucuda = <(Tur, String), Json>{};
  final _gorunen = <(Tur, String), Json>{};
  var _kuyruk = <Is>[];
  final Imlec _imlec = {};
  void Function()? _kapat;
  Timer? _zamanlayici;
  Future<void>? _gonderiyor;
  Future<void> _alma = Future.value();
  var _deneme = 0;
  static var _sira = 0;
  static final _zar = Random.secure();

  /// Başka cihazdan gelen veya reddedildiği için geri dönen değişiklikler.
  void Function(List<Kayit>, List<(Tur, String)>) degisti = (_, _) {};

  /// Açılışta henüz bilinmiyorsa null.
  bool? bagli;
  DateTime? sonEsitleme;
  Sorun? sorun;

  /// Sunucudaki kayıtlar en az bir kez tam alındı mı?
  bool hazir = false;
  int get bekleyen => _kuyruk.where((i) => i.red == null).length;
  List<Is> get reddedilen => _kuyruk.where((i) => i.red != null).toList();

  Future<List<Kayit>> yukle() async {
    final h = await _yerel.kopyaOku();
    _sunucuda
      ..clear()
      ..addAll({for (final k in h.sunucu) (k.tur, k.id): k.json});
    _kuyruk = h.kuyruk..sort((a, b) => a.no.compareTo(b.no));
    _imlec.addAll(h.imlec);
    _gorunen.clear();
    final hepsi = {
      ..._sunucuda.keys,
      for (final i in _kuyruk)
        for (final k in i.kalemler) k.anahtar,
    };
    hepsi.forEach(_hesapla);
    hazir = hazir || _sunucuda.containsKey((Tur.dukkan, 'dukkan'));
    return [for (final MapEntry(:key, :value) in _gorunen.entries) Kayit(key.$1, key.$2, value)];
  }

  /// Sunucudaki hâlin üstüne bekleyen işleri uygular.
  Kayit? _hesapla((Tur, String) a) {
    var v = _sunucuda[a];
    for (final i in _kuyruk) {
      if (i.red != null) continue;
      for (final k in i.kalemler) {
        if (k.anahtar != a) continue;
        try {
          v = k.yeni == null ? null : birlestir(k.eski, k.yeni!, v);
        } on Catisma {
          // Gönderirken reddedilecek; ekranda sunucudaki hâli kalır.
        }
      }
    }
    if (v == null) {
      _gorunen.remove(a);
      return null;
    }
    _gorunen[a] = v;
    return Kayit(a.$1, a.$2, v);
  }

  Json? gorunen(Tur tur, String id) => _gorunen[(tur, id)];

  /// Kayıtlardan gönderilecek işleri kurar. Sayaç kuralı bir işte her türden tek
  /// yeni kayda izin verir (G-7); toplu eklemede kayıtlar ayrı ayrı gider.
  List<Is> isKur(List<Kayit> l, {Iterable<String> silinen = const []}) {
    final kalemler = [for (final k in l) Kalem(k.tur, k.id, _gorunen[(k.tur, k.id)], k.json)];
    final yeni = <Tur, int>{};
    for (final k in kalemler) {
      if (k.eski == null) yeni[k.tur] = (yeni[k.tur] ?? 0) + 1;
    }
    final toplu = yeni.values.any((n) => n > 1);
    // Hareket, kişisi gitmeden kabul edilmez.
    if (toplu) kalemler.sort((a, b) => a.tur.index.compareTo(b.tur.index));
    return [
      if (toplu)
        for (final k in kalemler) _is([k])
      else if (kalemler.isNotEmpty)
        _is(kalemler),
      for (final id in silinen) _is([Kalem(Tur.cihaz, id, _gorunen[(Tur.cihaz, id)], null)]),
    ];
  }

  Is _is(List<Kalem> k) {
    final an = _saat().millisecondsSinceEpoch;
    // Saat geri alınsa da sıra bozulmasın.
    final son = _kuyruk.lastOrNull?.no.split('-').first;
    final bas = max(DateTime.now().millisecondsSinceEpoch, int.tryParse(son ?? '') ?? 0);
    return Is(
      '${'$bas'.padLeft(15, '0')}-${'${_sira++}'.padLeft(6, '0')}-${_zar.nextInt(1 << 32).toRadixString(16)}',
      an,
      k,
    );
  }

  /// Diske yazılmış işleri görünüme ve gönderime alır.
  List<Kayit> isEklendi(List<Is> isler) {
    _kuyruk.addAll(isler);
    final son = [
      for (final a in {for (final i in isler) for (final k in i.kalemler) k.anahtar}) ?_hesapla(a),
    ];
    notifyListeners();
    unawaited(gonder());
    return son;
  }

  void basla() {
    if (_kapat != null) return;
    _kapat = _sunucu.dinle(
      imlec: {..._imlec},
      geldi: (s, i) => _alma = _alma.then((_) => _al(s, i)),
      baglanti: (b) {
        bagli = b;
        if (b) {
          sonEsitleme = _saat();
          _deneme = 0;
          unawaited(gonder());
        }
        notifyListeners();
      },
      ilk: () => _alma = _alma.then((_) {
        hazir = true;
        notifyListeners();
      }),
      hata: (h) {
        if (h is KotaDoldu) sorun = Sorun.kota;
        if (h is OturumBitti) sorun = Sorun.oturum;
        bagli = false;
        notifyListeners();
      },
    );
    unawaited(gonder());
  }

  void durdur() {
    _kapat?.call();
    _kapat = null;
    _zamanlayici?.cancel();
  }

  Future<void> _al(SonHal s, Imlec i) async {
    await _yerel.geldi(s, i);
    _imlec.addAll(i);
    _sunucuYaz(s);
    sonEsitleme = _saat();
    notifyListeners();
  }

  void _sunucuYaz(SonHal s, [Iterable<(Tur, String)> ek = const []]) {
    for (final k in s.kayitlar) {
      _sunucuda[(k.tur, k.id)] = k.json;
    }
    s.silinen.forEach(_sunucuda.remove);
    final kayitlar = <Kayit>[];
    final giden = <(Tur, String)>[];
    for (final a in {for (final k in s.kayitlar) (k.tur, k.id), ...s.silinen, ...ek}) {
      final k = _hesapla(a);
      k == null ? giden.add(a) : kayitlar.add(k);
    }
    if (kayitlar.isNotEmpty || giden.isNotEmpty) degisti(kayitlar, giden);
  }

  /// Bekleyen işleri sırayla gönderir. Aynı anda tek gönderici çalışır.
  Future<void> gonder() {
    if (_kapat == null || sorun == Sorun.oturum) return Future.value();
    _zamanlayici?.cancel();
    return _gonderiyor ??= _hepsi().whenComplete(() => _gonderiyor = null);
  }

  Future<void> _hepsi() async {
    while (_kapat != null) {
      final is_ = _kuyruk.where((i) => i.red == null).firstOrNull;
      if (is_ == null) return;
      try {
        final s = await _sunucu.gonder(is_);
        await _yerel.gitti(is_.no, s);
        _kuyruk.remove(is_);
        _sunucuYaz(s);
        _deneme = 0;
        sorun = null;
        sonEsitleme = _saat();
        notifyListeners();
      } on Exception catch (h) {
        final neden = h is Catisma ? h.mesaj : (h is Red ? h.mesaj : null);
        if (neden != null) {
          is_.red = neden;
          await _yerel.isYaz([is_]);
          // Ekrandaki hâl sunucudakine döner; yapılan iş listede nedeniyle durur.
          _sunucuYaz((kayitlar: const [], silinen: const []), is_.kalemler.map((k) => k.anahtar));
          notifyListeners();
          continue;
        }
        if (h is OturumBitti) {
          sorun = Sorun.oturum;
          notifyListeners();
          return;
        }
        if (h is KotaDoldu) sorun = Sorun.kota;
        const bekleme = [2, 5, 15, 30, 60];
        final sn = h is KotaDoldu ? 1800 : bekleme[min(_deneme++, bekleme.length - 1)];
        _zamanlayici = Timer(Duration(seconds: sn), () => unawaited(gonder()));
        notifyListeners();
        return;
      }
    }
  }

  /// Telefoncu reddedilen kaydı gördü ve elle düzeltti; listeden kalkar.
  Future<void> redSil(String no) async {
    await _yerel.isSil(no);
    _kuyruk.removeWhere((i) => i.no == no);
    notifyListeners();
  }

  @override
  void dispose() {
    durdur();
    super.dispose();
  }
}
