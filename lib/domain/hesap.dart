/// Kâr ve borç hesabının tek yeri. Sonuç kayda yazılmaz, her seferinde buradan
/// çıkar. Örnekler: specs/ornekler/kar_ornekleri.json
library;

import 'kayitlar.dart';

int karHesapla({
  required int alis,
  required Iterable<int> masraflar,
  required int satis,
}) => satis - alis - masraflar.fold(0, (a, b) => a + b);

int borcHesapla({required int satis, required int takas, required int pesin}) =>
    satis - takas - pesin;

extension CihazHesabi on Cihaz {
  int get masrafToplam => masraflar.fold(0, (a, m) => a + m.tutar);

  /// Cihaza bağlanan para.
  int get maliyet => alis + masrafToplam;

  int karFiyatla(int fiyat) =>
      karHesapla(alis: alis, masraflar: masraflar.map((m) => m.tutar), satis: fiyat);

  /// Satılmadıysa veya iade edildiyse 0.
  int get kar => satis == null ? 0 : karFiyatla(satis!.fiyat);
}

extension SatisHesabi on Satis {
  int get borc => borcHesapla(satis: fiyat, takas: takas, pesin: pesin);
}

int kalanBorc(Iterable<Hareket> h) => h.fold(0, (a, x) => a + x.etki);

/// Ödemeler en eski borçtan düşülür; kapanmamış ilk borcun günü döner.
DateTime? siradakiVade(Iterable<Hareket> hareketler) {
  final borclar = [
    for (final h in hareketler)
      if (h.tip == HareketTipi.borc) h,
  ]..sort((a, b) => a.tarih.compareTo(b.tarih));
  var odenen = 0;
  for (final h in hareketler) {
    if (h.tip != HareketTipi.borc) odenen -= h.etki;
  }
  for (final b in borclar) {
    if (odenen >= b.tutar) {
      odenen -= b.tutar;
    } else {
      return b.vade;
    }
  }
  return null;
}

class AyOzeti {
  AyOzeti(this.ay, Iterable<Cihaz> cihazlar)
    : satislar = [
        for (final c in cihazlar)
          if (c.silindi == null && c.satildi && _ayni(c.satis!.tarih, ay)) c,
      ]..sort((a, b) => b.satis!.tarih.compareTo(a.satis!.tarih)),
      alislar = [
        for (final c in cihazlar)
          if (c.silindi == null && _ayni(c.alisTarih, ay)) c,
      ]..sort((a, b) => b.alisTarih.compareTo(a.alisTarih));

  final DateTime ay;
  final List<Cihaz> satislar;
  final List<Cihaz> alislar;

  int get netKar => satislar.fold(0, (a, c) => a + c.kar);
  int get satisToplam => satislar.fold(0, (a, c) => a + c.satis!.fiyat);
  int get alisToplam => alislar.fold(0, (a, c) => a + c.alis);

  /// Bu ay satılan cihazlara yapılmış masraf; net kârın içindedir.
  int get masrafToplam => satislar.fold(0, (a, c) => a + c.masrafToplam);

  static bool _ayni(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month;
}
