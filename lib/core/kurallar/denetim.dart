import 'sinirlar.dart';

/// Tek satırlık yazıyı temizler: satır sonu boşluğa döner, görünmeyen denetim
/// karakterleri silinir, boşluklar teke iner.
String temizle(String s) => _gorunmez(s.replaceAll(RegExp(r'[\r\n\t]+'), ' '))
    .replaceAll(RegExp(r' {2,}'), ' ')
    .trim();

/// Not gibi çok satırlık yazılar için; satır sonları kalır.
String temizleCokSatir(String s) => _gorunmez(s.replaceAll('\r\n', '\n')).trim();

String _gorunmez(String s) => s.replaceAll(
  RegExp(
    '[\u0000-\u0009\u000B-\u001F\u007F-\u009F\u200B-\u200F\u202A-\u202E'
    '\u2060-\u2069\uFEFF]',
  ),
  '',
);

String rakamlar(String s) => s.replaceAll(RegExp(r'[^0-9]'), '');

/// IMEI denetim basamağı (Luhn).
bool imeiGecerli(String s) {
  if (!RegExp(r'^[0-9]{15}$').hasMatch(s)) return false;
  if (RegExp(r'^0+$').hasMatch(s)) return false;
  var toplam = 0;
  for (var i = 0; i < 15; i++) {
    var r = s.codeUnitAt(i) - 48;
    if (i.isOdd) {
      r *= 2;
      if (r > 9) r -= 9;
    }
    toplam += r;
  }
  return toplam % 10 == 0;
}

/// Okunan barkoddan IMEI çıkarır. Kutularda seri no ve ürün barkodu da
/// bulunduğu için geçerli IMEI olmayan her şey yok sayılır.
String? barkoddanImei(String ham) {
  for (final m in RegExp(r'(?<![0-9])[0-9]{15}(?![0-9])').allMatches(ham)) {
    if (imeiGecerli(m[0]!)) return m[0];
  }
  return null;
}

/// Türkiye numarasını `+90XXXXXXXXXX` yapar, geçersizse null döner.
String? telefonDuzelt(String s) {
  var r = rakamlar(s);
  if (r.startsWith('0090')) r = r.substring(4);
  if (r.length == 12 && r.startsWith('90')) r = r.substring(2);
  if (r.length == 11 && r.startsWith('0')) r = r.substring(1);
  return RegExp(r'^[2-5][0-9]{9}$').hasMatch(r) ? '+90$r' : null;
}

/// T.C. kimlik no denetimi. Numara yalnızca telefonda durur.
bool kimlikNoGecerli(String s) {
  if (!RegExp(r'^[1-9][0-9]{10}$').hasMatch(s)) return false;
  final r = [for (final c in s.codeUnits) c - 48];
  final tek = r[0] + r[2] + r[4] + r[6] + r[8];
  final cift = r[1] + r[3] + r[5] + r[7];
  if ((tek * 7 - cift) % 10 != r[9]) return false;
  return r.take(10).reduce((a, b) => a + b) % 10 == r[10];
}

// Aşağıdakiler hata metni döndürür; null ise alan doğrudur.

String? imeiHatasi(String s) {
  if (s.isEmpty) return 'IMEI yazın veya okutun.';
  if (s.length != Sinir.imei) return 'IMEI 15 rakam olmalı. Şu an ${s.length}.';
  if (!imeiGecerli(s)) return 'Bu IMEI hatalı. Rakamları kontrol edin.';
  return null;
}

String? seriHatasi(String s) =>
    RegExp('^[A-Za-z0-9]{${Sinir.seriEnAz},${Sinir.seriEnCok}}\$').hasMatch(s)
    ? null
    : 'Seri no ${Sinir.seriEnAz}-${Sinir.seriEnCok} harf veya rakam olmalı.';

String? adHatasi(String s, {String alan = 'Ad'}) {
  final n = temizle(s).length;
  if (n < Sinir.adEnAz) return '$alan yazın.';
  if (n > Sinir.adEnCok) return '$alan en çok ${Sinir.adEnCok} harf olabilir.';
  return null;
}

String? tutarHatasi(int? kurus, {String alan = 'Tutar'}) {
  if (kurus == null || kurus == 0) return '$alan yazın.';
  if (kurus < Sinir.tutarEnAz) return '$alan en az 1 ₺ olmalı.';
  if (kurus > Sinir.tutarEnCok) return '$alan en çok 1.000.000 ₺ olabilir.';
  return null;
}

String? telefonHatasi(String s, {bool zorunlu = false}) {
  if (s.trim().isEmpty) return zorunlu ? 'Telefon numarası yazın.' : null;
  return telefonDuzelt(s) == null ? 'Numarayı 05XX XXX XX XX gibi yazın.' : null;
}

String? pilHatasi(String s) {
  if (s.isEmpty) return null;
  final n = int.tryParse(s);
  return n == null || n < 1 || n > 100 ? 'Pil sağlığı 1-100 arası olmalı.' : null;
}

String? tarihHatasi(DateTime t, DateTime simdi) {
  if (t.isAfter(simdi.add(const Duration(hours: Sinir.ileriSaat)))) {
    return 'Tarih ileride olamaz. Telefonun saatini kontrol edin.';
  }
  if (t.isBefore(DateTime(simdi.year - Sinir.gecmisYil, simdi.month, simdi.day))) {
    return 'Tarih en çok ${Sinir.gecmisYil} yıl geride olabilir.';
  }
  return null;
}
