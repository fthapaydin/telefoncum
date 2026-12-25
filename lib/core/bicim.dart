/// Para ve tarih yazımı. Para her yerde kuruş cinsinden tam sayıdır.
library;

String _binlik(int n) {
  final s = n.toString();
  final b = StringBuffer();
  for (var i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) b.write('.');
    b.write(s[i]);
  }
  return b.toString();
}

/// `1250000` → `12.500 ₺`, `1250050` → `12.500,50 ₺`
String para(int kurus) => '${kurus < 0 ? '−' : ''}${paraYalin(kurus.abs())} ₺';

/// Kâr ve zararda işaret her zaman yazılır: renk tek başına anlatmaz.
String paraIsaretli(int kurus) => kurus > 0 ? '+${para(kurus)}' : para(kurus);

/// Para birimi olmadan, yazı kutusu için.
String paraYalin(int kurus) {
  final k = kurus % 100;
  final kesir = k == 0 ? '' : ',${k.toString().padLeft(2, '0')}';
  return '${_binlik(kurus ~/ 100)}$kesir';
}

/// Yazı kutusundaki tutarı kuruşa çevirir. Ondalıklı sayı hiç kullanılmaz.
int? paraCoz(String s) {
  final t = s.replaceAll(RegExp(r'[\s₺.]'), '');
  final m = RegExp(r'^([0-9]{1,9})(?:,([0-9]{0,2}))?$').firstMatch(t);
  if (m == null) return null;
  return int.parse(m[1]!) * 100 + int.parse((m[2] ?? '').padRight(2, '0'));
}

const aylar = [
  'Ocak', 'Şubat', 'Mart', 'Nisan', 'Mayıs', 'Haziran', 'Temmuz', //
  'Ağustos', 'Eylül', 'Ekim', 'Kasım', 'Aralık',
];

DateTime gunBasi(DateTime t) => DateTime(t.year, t.month, t.day);

/// Takvim günü farkı. Yaz saati geçişinden etkilenmesin diye UTC ile sayılır.
int gunFarki(DateTime eski, DateTime yeni) => DateTime.utc(
  yeni.year,
  yeni.month,
  yeni.day,
).difference(DateTime.utc(eski.year, eski.month, eski.day)).inDays;

String tarihYaz(DateTime t, {DateTime? simdi}) {
  final yil = simdi != null && simdi.year == t.year ? '' : ' ${t.year}';
  return '${t.day} ${aylar[t.month - 1]}$yil';
}

String saatYaz(DateTime t) =>
    '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

String kacGun(DateTime eski, DateTime simdi) {
  final g = gunFarki(eski, simdi);
  return g <= 0 ? 'bugün' : (g == 1 ? 'dün' : '$g gün önce');
}

/// `+905551112233` → `0555 111 22 33`
String telefonYaz(String s) {
  if (!RegExp(r'^\+90[0-9]{10}$').hasMatch(s)) return s;
  final r = s.substring(3);
  return '0${r.substring(0, 3)} ${r.substring(3, 6)} '
      '${r.substring(6, 8)} ${r.substring(8)}';
}
