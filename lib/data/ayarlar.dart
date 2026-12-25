import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../domain/girdiler.dart';

/// Telefonda duran küçük tercihler ve yarım kalan alış.
class Ayarlar extends ChangeNotifier {
  Ayarlar(this._p)
    : _musteriYanimda = _p.getBool(_musteri) ?? false;

  static const _musteri = 'musteri_yanimda';
  static const _taslak = 'alis_taslagi';
  static const _foto = 'foto_hedef';
  static const _yedek = 'son_yedek';
  final SharedPreferences _p;

  bool _musteriYanimda;

  /// H-5: açıkken alış, masraf, kâr, alacak ve stokta bekleme süresi gizlenir.
  bool get musteriYanimda => _musteriYanimda;
  set musteriYanimda(bool v) {
    if (v == _musteriYanimda) return;
    _musteriYanimda = v;
    _p.setBool(_musteri, v);
    notifyListeners();
  }

  /// Kamera açıkken Android uygulamayı kapatırsa fotoğrafın hangi cihaza
  /// ait olduğu buradan bulunur.
  String? get fotoHedef => _p.getString(_foto);
  Future<void> fotoHedefYaz(String? cihazId) =>
      cihazId == null ? _p.remove(_foto) : _p.setString(_foto, cihazId);

  DateTime? get sonYedek => switch (_p.getInt(_yedek)) {
    final t? => DateTime.fromMillisecondsSinceEpoch(t),
    null => null,
  };
  Future<void> sonYedekYaz(DateTime t) async {
    await _p.setInt(_yedek, t.millisecondsSinceEpoch);
    notifyListeners();
  }

  AlisTaslagi? get taslak {
    final s = _p.getString(_taslak);
    if (s == null) return null;
    try {
      return AlisTaslagi.fromJson((jsonDecode(s) as Map).cast());
    } on Object {
      return null; // Eski sürümden kalan okunamayan taslak; kayıt değildir.
    }
  }

  Future<void> taslakYaz(AlisTaslagi? t) => t == null || t.bos
      ? _p.remove(_taslak)
      : _p.setString(_taslak, jsonEncode(t.toJson()));
}
