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
