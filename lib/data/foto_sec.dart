import 'dart:async';
import 'dart:typed_data';

import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../domain/girdiler.dart';
import 'ayarlar.dart';
import 'defter.dart';

/// Kamerayı veya galeriyi açar. Büyük fotoğraf Android'de küçültülür ki eski
/// telefonda bellek dolmasın. Vazgeçilirse boş liste döner.
Future<List<Uint8List>> fotoSec({
  required bool kamera,
  int enCok = 1,
  double kenar = 1600,
  int kalite = 90,
}) async {
  final s = ImagePicker();
  try {
    final l = kamera
        ? [
            ?await s.pickImage(
              source: ImageSource.camera,
              maxWidth: kenar,
              maxHeight: kenar,
              imageQuality: kalite,
            ),
          ]
        : await s.pickMultiImage(
            maxWidth: kenar,
            maxHeight: kenar,
            imageQuality: kalite,
            limit: enCok,
          );
    // Eski Android'de galeri sınırı dinlemez.
    return [for (final f in l.take(enCok)) await f.readAsBytes()];
  } finally {
    await fotoOnbellekTemizle();
  }
}

final _gecici = RegExp(r'^(scaled_|[0-9a-f]{8}-[0-9a-f]{4}-)', caseSensitive: false);

/// Eklenti, seçilen fotoğrafın aslını önbellekte bırakıyor. İçinde kimlik
/// fotoğrafı ve konum bilgisi olabilir, bu yüzden her seferinde silinir.
Future<void> fotoOnbellekTemizle() async {
  try {
    await for (final e in (await getTemporaryDirectory()).list()) {
      if (_gecici.hasMatch(p.basename(e.path))) await e.delete(recursive: true);
    }
  } on Exception {
    // Silinemeyen dosya bir sonraki seçimde veya açılışta yeniden denenir.
  }
}

/// Kamera açıkken Android uygulamayı kapattıysa çekilen fotoğraf kaybolmaz.
Future<void> yarimFotoAl(Defter d, Ayarlar a) async {
  final hedef = a.fotoHedef;
  try {
    final r = await ImagePicker().retrieveLostData();
    // Hedefi olmayan, kimlik fotoğrafıdır; formu kapandığı için yeniden çekilir.
    if (hedef != null) {
      await d.fotolarEkle(hedef, [
        for (final f in r.files ?? const <XFile>[]) await f.readAsBytes(),
      ]);
    }
  } on IslemHatasi {
    // Cihaz bu arada silinmiş veya fotoğraf sınırı dolmuş.
  } on Exception {
    // Android geri verecek fotoğraf bulamadı.
  } finally {
    await a.fotoHedefYaz(null);
    await fotoOnbellekTemizle();
  }
}
