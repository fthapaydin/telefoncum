import 'package:flutter/foundation.dart';
import 'package:image/image.dart' as img;

import '../domain/girdiler.dart';

typedef HazirFoto = ({Uint8List buyuk, Uint8List kucuk});

const _buyukKenar = 1280;
const _kucukKenar = 320;

/// Seçilen görseli küçültür ve baştan JPEG yazar. Böylece içindeki konum ve
/// telefon bilgisi silinir, dosya başka bir şeyse kabul edilmez (G-17).
Future<HazirFoto> fotoHazirla(Uint8List ham) async {
  final h = await compute(_hazirla, ham);
  if (h == null) {
    throw const IslemHatasi('Bu dosya fotoğraf olarak açılamadı. Başka bir fotoğraf seçin.');
  }
  return h;
}

HazirFoto? _hazirla(Uint8List ham) {
  img.Image? asil;
  try {
    asil = img.decodeImage(ham);
  } on Object {
    // Bozuk dosyada çözücü her türlü hatayı atabilir.
    return null;
  }
  if (asil == null) return null;
  final duz = img.bakeOrientation(asil);
  Uint8List yaz(int kenar, int kalite) {
    final yatik = duz.width >= duz.height;
    final uzun = yatik ? duz.width : duz.height;
    final k = uzun <= kenar
        ? img.Image.from(duz)
        : img.copyResize(
            duz,
            width: yatik ? kenar : null,
            height: yatik ? null : kenar,
            interpolation: img.Interpolation.average,
          );
    k.exif.clear();
    return img.encodeJpg(k, quality: kalite);
  }

  return (buyuk: yaz(_buyukKenar, 78), kucuk: yaz(_kucukKenar, 72));
}
