import '../domain/hesap.dart';
import '../domain/kayitlar.dart';

// Web panelindeki tablo ile (panel/src/veri/aktar.ts) aynı sütunlar, aynı yazım.

String _iki(int n) => '$n'.padLeft(2, '0');
String ayKodu(DateTime t) => '${t.year}-${_iki(t.month)}';
String gunKodu(DateTime t) => '${ayKodu(t)}-${_iki(t.day)}';

String _tl(int? kurus) => kurus == null
    ? ''
    : '${kurus < 0 ? '-' : ''}${kurus.abs() ~/ 100},${_iki(kurus.abs() % 100)}';

List<List<Object>> cihazTablosu(Iterable<Cihaz> l) => [
  const [
    'IMEI', 'Model', 'Hafıza', 'Renk', 'Pil', 'Alış tarihi', 'Alış fiyatı', //
    'Masraf', 'Etiket', 'Satış tarihi', 'Satış fiyatı', 'Ödeme', 'Kâr', 'Not',
  ],
  for (final c in l)
    [
      c.kimlik,
      c.model,
      c.hafiza ?? '',
      c.renk ?? '',
      c.pil ?? '',
      gunKodu(c.alisTarih),
      _tl(c.alis),
      _tl(c.masrafToplam),
      _tl(c.etiket),
      c.satis == null ? '' : gunKodu(c.satis!.tarih),
      _tl(c.satis?.fiyat),
      c.satis?.odeme.ad ?? '',
      c.satis == null ? '' : _tl(c.kar),
      c.aciklama,
    ],
];

/// Türkçe Excel'in çift tıklayınca açtığı biçim: noktalı virgül ve BOM.
String csvYaz(List<List<Object>> satirlar) {
  String hucre(Object x) {
    var s = '$x';
    // Excel 15 rakamı sayı sanıp yuvarlamasın diye formül içinde metin yazılır.
    if (RegExp(r'^\d{12,}$').hasMatch(s)) return '"=""$s"""';
    // "=..." ile başlayan yazı Excel'de formül gibi çalışmasın.
    if (x is String &&
        RegExp(r'^[=+\-@\t\r]').hasMatch(s) &&
        !RegExp(r'^-?[\d.,]+$').hasMatch(s)) {
      s = "'$s";
    }
    return RegExp('[;"\\n\\r]').hasMatch(s) ? '"${s.replaceAll('"', '""')}"' : s;
  }

  return '\uFEFF${satirlar.map((r) => r.map(hucre).join(';')).join('\r\n')}\r\n';
}
