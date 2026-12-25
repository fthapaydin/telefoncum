import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:path/path.dart' as p;
import 'package:share_plus/share_plus.dart';

import 'parcalar.dart';

const _kanal = MethodChannel('telraf/dosya');

/// Uygulamanın özel klasöründe geçici klasör. Öncekiler silinir; içlerinde
/// yedek ya da müşteri bilgisi kalmasın (G-12).
Directory geciciKlasor() {
  final kok = Directory.systemTemp;
  try {
    for (final e in kok.listSync()) {
      if (p.basename(e.path).startsWith('telraf_')) e.deleteSync(recursive: true);
    }
  } on FileSystemException {
    // Silinemeyen, bir sonraki sefer yeniden denenir.
  }
  return kok.createTempSync('telraf_');
}

/// Android'in "Nereye kaydedilsin?" ekranını açar. Vazgeçilirse `false`.
Future<bool> dosyaKaydet(File f, String ad) async =>
    await _kanal.invokeMethod<bool>('kaydet', {'yol': f.path, 'ad': ad}) ?? false;

/// Android'in dosya seçme ekranını açar, seçileni [hedef] dosyasına kopyalar.
Future<bool> dosyaSec(File hedef) async =>
    await _kanal.invokeMethod<bool>('sec', {'yol': hedef.path}) ?? false;

Future<void> dosyaPaylas(BuildContext context, String ad, String tur, String icerik) async {
  try {
    final f = File(p.join(geciciKlasor().path, ad));
    await f.writeAsString(icerik);
    await SharePlus.instance.share(ShareParams(files: [XFile(f.path, mimeType: tur)]));
  } on Exception {
    if (context.mounted) {
      bildir(context, 'Dosya hazırlanamadı. Telefonda boş yer olduğuna bakıp yeniden deneyin.');
    }
  }
}
