/// Ekranlardan gelen, henüz kayda dönmemiş bilgiler.
library;

import '../core/bicim.dart';
import '../core/kurallar/denetim.dart';
import '../core/kurallar/sinirlar.dart';
import 'kayitlar.dart';

/// Yapılamayan işlem. [mesaj] kullanıcıya olduğu gibi gösterilir.
class IslemHatasi implements Exception {
  const IslemHatasi(this.mesaj, {this.cihazId});
  final String mesaj;

  /// Doluysa ekranda "Kaydı aç" düğmesi çıkar.
  final String? cihazId;
  @override
  String toString() => mesaj;
}

/// Yarım kalan alış. Yazılar kutudaki hâliyle durur ki geri gelince aynı görünsün.
class AlisTaslagi {
  AlisTaslagi({DateTime? baslangic}) : baslangic = baslangic ?? DateTime.now();

  DateTime baslangic;
  bool seriIle = false;
  String kimlik = '';
  String model = '';
  String? hafiza;
  String renk = '';
  String pil = '';
  String alis = '';
  String etiket = '';
  String saticiAd = '';
  String saticiTel = '';
  String kimlikNo = '';
  String aciklama = '';
  Sorgu? sorgu;
  int adim = 0;

  bool get bos =>
      kimlik.isEmpty && model.isEmpty && alis.isEmpty && saticiAd.isEmpty;

  String? get kimlikHatasi => seriIle ? seriHatasi(kimlik) : imeiHatasi(kimlik);
  String? get modelHatasi => adHatasi(model, alan: 'Model');
  String? get alisHatasi => tutarHatasi(paraCoz(alis), alan: 'Alış fiyatı');
  String? get etiketHatasi =>
      etiket.isEmpty ? null : tutarHatasi(paraCoz(etiket), alan: 'Etiket fiyatı');
  String? get saticiAdHatasi => saticiAd.trim().isEmpty ? null : adHatasi(saticiAd);
  String? get saticiTelHatasi => telefonHatasi(saticiTel);
  String? get kimlikNoHatasi => kimlikNo.isEmpty || kimlikNoGecerli(kimlikNo)
      ? null
      : 'Kimlik no hatalı. 11 rakamı kontrol edin.';
  String? get aciklamaHatasi => aciklama.length > Sinir.notEnCok
      ? 'Not en çok ${Sinir.notEnCok} harf olabilir.'
      : null;

  Json toJson() => {
    'baslangic': baslangic.millisecondsSinceEpoch,
    'seriIle': seriIle,
    'kimlik': kimlik,
    'model': model,
    'hafiza': hafiza,
    'renk': renk,
    'pil': pil,
    'alis': alis,
    'etiket': etiket,
    'saticiAd': saticiAd,
    'saticiTel': saticiTel,
    'kimlikNo': kimlikNo,
    'aciklama': aciklama,
    'sorgu': sorgu?.name,
    'adim': adim,
  };

  static AlisTaslagi fromJson(Json j) {
    String s(String k) => j[k] as String? ?? '';
    return AlisTaslagi(
        baslangic: DateTime.fromMillisecondsSinceEpoch(j['baslangic'] as int? ?? 0),
      )
      ..seriIle = j['seriIle'] as bool? ?? false
      ..kimlik = s('kimlik')
      ..model = s('model')
      ..hafiza = j['hafiza'] as String?
      ..renk = s('renk')
      ..pil = s('pil')
      ..alis = s('alis')
      ..etiket = s('etiket')
      ..saticiAd = s('saticiAd')
      ..saticiTel = s('saticiTel')
      ..kimlikNo = s('kimlikNo')
      ..aciklama = s('aciklama')
      ..sorgu = Sorgu.values.where((x) => x.name == j['sorgu']).firstOrNull
      ..adim = j['adim'] as int? ?? 0;
  }
}

class TakasGirdi {
  const TakasGirdi({
    required this.kimlik,
    required this.model,
    required this.tutar,
    this.hafiza = '',
    this.renk = '',
    this.seriIle = false,
  });
  final String kimlik;
  final String model;
  final int tutar;
  final String hafiza;
  final String renk;
  final bool seriIle;
}

class SatisGirdi {
  const SatisGirdi({
    required this.fiyat,
    required this.pesin,
    required this.odeme,
    this.takas,
    this.kisiId,
    this.kisiAd = '',
    this.kisiTel = '',
    this.vade,
  });
  final int fiyat;
  final int pesin;
  final Odeme odeme;
  final TakasGirdi? takas;

  /// Var olan kişi seçildiyse; yoksa ad ve telefonla yeni kişi açılır.
  final String? kisiId;
  final String kisiAd;
  final String kisiTel;
  final DateTime? vade;
}

/// İade edilince müşteriye ne verileceğini anlatır.
class IadeSonucu {
  const IadeSonucu({
    required this.geriVerilecek,
    required this.kapananBorc,
    this.takasCihaz,
  });
  final int geriVerilecek;
  final int kapananBorc;

  /// Takasta alınmış ve hâlâ stokta duran telefon.
  final Cihaz? takasCihaz;
}
