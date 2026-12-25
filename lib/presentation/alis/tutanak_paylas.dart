import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../data/tutanak.dart';
import '../../domain/kayitlar.dart';
import '../ortak/kapsam.dart';
import '../ortak/parcalar.dart';

Future<void> tutanakPaylas(BuildContext context, Cihaz c) async {
  final k = Kapsam.oku(context);
  try {
    final pdf = await tutanakPdf(
      dukkan: k.defter.dukkan!,
      cihaz: c,
      gizli: await k.defter.gizli(c.id),
      ornek: k.ornek,
    );
    // Uygulamanın özel klasörü. Önceki belge her seferinde silinir (G-12).
    final klasor = Directory(p.join((await getTemporaryDirectory()).path, 'tutanak'));
    if (klasor.existsSync()) klasor.deleteSync(recursive: true);
    klasor.createSync();
    final son4 = c.kimlik.substring(c.kimlik.length - 4);
    final dosya = File(p.join(klasor.path, 'alim-tutanagi-$son4.pdf'));
    await dosya.writeAsBytes(pdf);
    await SharePlus.instance.share(
      ShareParams(files: [XFile(dosya.path, mimeType: 'application/pdf')]),
    );
  } on Exception {
    if (context.mounted) {
      bildir(context, 'Tutanak hazırlanamadı. Telefonda boş yer olduğuna bakıp yeniden deneyin.');
    }
  }
}
