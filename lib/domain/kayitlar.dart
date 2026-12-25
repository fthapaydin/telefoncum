/// Kayıt türleri. Bu dosya Flutter ve Firebase bilmez.
library;

int? _i(Object? o) => (o as num?)?.toInt();
DateTime _t(Object? o) => DateTime.fromMillisecondsSinceEpoch(_i(o)!);
DateTime? _tn(Object? o) => o == null ? null : _t(o);
typedef Json = Map<String, Object?>;

/// Boş alanı kayda yazmaz.
Json _dolu(Json j) => j..removeWhere((_, v) => v == null);

class Dukkan {
  const Dukkan({required this.ad, required this.telefon, this.adres = ''});
  final String ad;
  final String telefon;
  final String adres;

  Json toJson() => {'ad': ad, 'telefon': telefon, 'adres': adres};
  static Dukkan fromJson(Json j) => Dukkan(
    ad: j['ad']! as String,
    telefon: j['telefon']! as String,
    adres: j['adres'] as String? ?? '',
  );
}

class Masraf {
  const Masraf({
    required this.id,
    required this.ad,
    required this.tutar,
    required this.tarih,
  });
  final String id;
  final String ad;
  final int tutar;
  final DateTime tarih;

  Json toJson() => {
    'id': id,
    'ad': ad,
    'tutar': tutar,
    'tarih': tarih.millisecondsSinceEpoch,
  };
  static Masraf fromJson(Json j) => Masraf(
    id: j['id']! as String,
    ad: j['ad']! as String,
    tutar: _i(j['tutar'])!,
    tarih: _t(j['tarih']),
  );
}

enum Odeme {
  nakit('Nakit'),
  kart('Kart'),
  havale('Havale');

  const Odeme(this.ad);
  final String ad;
}

class Satis {
  const Satis({
    required this.id,
    required this.fiyat,
    required this.pesin,
    required this.odeme,
    required this.tarih,
    this.takas = 0,
    this.takasCihazId,
    this.kisiId,
    this.iadeTarih,
  });
  final String id;

  /// Takas ve veresiye dahil toplam satış bedeli.
  final int fiyat;

  /// Satış anında elden alınan.
  final int pesin;
  final int takas;
  final Odeme odeme;
  final DateTime tarih;
  final String? takasCihazId;
  final String? kisiId;
  final DateTime? iadeTarih;

  Satis iadeEdildi(DateTime t) => Satis(
    id: id,
    fiyat: fiyat,
    pesin: pesin,
    odeme: odeme,
    tarih: tarih,
    takas: takas,
    takasCihazId: takasCihazId,
    kisiId: kisiId,
    iadeTarih: t,
  );

  Json toJson() => _dolu({
    'id': id,
    'fiyat': fiyat,
    'pesin': pesin,
    'takas': takas,
    'odeme': odeme.name,
    'tarih': tarih.millisecondsSinceEpoch,
    'takasCihazId': takasCihazId,
    'kisiId': kisiId,
    'iadeTarih': iadeTarih?.millisecondsSinceEpoch,
  });
  static Satis fromJson(Json j) => Satis(
    id: j['id']! as String,
    fiyat: _i(j['fiyat'])!,
    pesin: _i(j['pesin'])!,
    takas: _i(j['takas']) ?? 0,
    odeme: Odeme.values.byName(j['odeme']! as String),
    tarih: _t(j['tarih']),
    takasCihazId: j['takasCihazId'] as String?,
    kisiId: j['kisiId'] as String?,
    iadeTarih: _tn(j['iadeTarih']),
  );
}

/// IMEI sorgusunun sonucunu telefoncu işaretler; uygulama hüküm vermez.
enum Sorgu {
  kayitli('Kayıtlı çıktı'),
  sorunlu('Sorun çıktı');

  const Sorgu(this.ad);
  final String ad;
}

class Cihaz {
  const Cihaz({
    required this.id,
    required this.model,
    required this.alis,
    required this.alisTarih,
    this.imei,
    this.seri,
    this.hafiza,
    this.renk,
    this.pil,
    this.aciklama = '',
    this.saticiAd = '',
    this.saticiTel = '',
    this.tutanak = false,
    this.takasSatisId,
    this.masraflar = const [],
    this.etiket,
    this.sorgu,
    this.satis,
    this.iadeler = const [],
    this.silindi,
  });

  final String id;
  final String? imei;
  final String? seri;
  final String model;
  final String? hafiza;
  final String? renk;
  final int? pil;
  final String aciklama;
  final int alis;
  final DateTime alisTarih;
  final String saticiAd;
  final String saticiTel;

  /// Satıcı imzaladı mı? İmzanın kendisi burada durmaz (G-10).
  final bool tutanak;

  /// Takasla geldiyse hangi satıştan.
  final String? takasSatisId;
  final List<Masraf> masraflar;

  /// Etikette yazan satış fiyatı.
  final int? etiket;
  final Sorgu? sorgu;
  final Satis? satis;
  final List<Satis> iadeler;
  final DateTime? silindi;

  bool get satildi => satis != null;
  bool get stokta => satis == null && silindi == null;
  String get kimlik => imei ?? seri ?? '';
  /// Hafıza bölünmez boşlukla yazılır; "256" ile "GB" ayrı satıra düşmez.
  String get baslik =>
      hafiza == null ? model : '$model ${hafiza!.replaceAll(' ', '\u00A0')}';

  /// `null` verilebilen alanlar işlev olarak geçirilir: `satis: () => null`.
  Cihaz degistir({
    String? model,
    String? Function()? hafiza,
    String? Function()? renk,
    int? Function()? pil,
    String? aciklama,
    int? alis,
    String? saticiAd,
    String? saticiTel,
    List<Masraf>? masraflar,
    int? Function()? etiket,
    Sorgu? Function()? sorgu,
    Satis? Function()? satis,
    List<Satis>? iadeler,
    DateTime? Function()? silindi,
  }) => Cihaz(
    id: id,
    imei: imei,
    seri: seri,
    alisTarih: alisTarih,
    tutanak: tutanak,
    takasSatisId: takasSatisId,
    model: model ?? this.model,
    hafiza: hafiza == null ? this.hafiza : hafiza(),
    renk: renk == null ? this.renk : renk(),
    pil: pil == null ? this.pil : pil(),
    aciklama: aciklama ?? this.aciklama,
    alis: alis ?? this.alis,
    saticiAd: saticiAd ?? this.saticiAd,
    saticiTel: saticiTel ?? this.saticiTel,
    masraflar: masraflar ?? this.masraflar,
    etiket: etiket == null ? this.etiket : etiket(),
    sorgu: sorgu == null ? this.sorgu : sorgu(),
    satis: satis == null ? this.satis : satis(),
    iadeler: iadeler ?? this.iadeler,
    silindi: silindi == null ? this.silindi : silindi(),
  );

  Json toJson() => _dolu({
    'id': id,
    'imei': imei,
    'seri': seri,
    'model': model,
    'hafiza': hafiza,
    'renk': renk,
    'pil': pil,
    'aciklama': aciklama,
    'alis': alis,
    'alisTarih': alisTarih.millisecondsSinceEpoch,
    'saticiAd': saticiAd,
    'saticiTel': saticiTel,
    'tutanak': tutanak,
    'takasSatisId': takasSatisId,
    'masraflar': [for (final m in masraflar) m.toJson()],
    'etiket': etiket,
    'sorgu': sorgu?.name,
    'satis': satis?.toJson(),
    'iadeler': [for (final s in iadeler) s.toJson()],
    'silindi': silindi?.millisecondsSinceEpoch,
  });

  static Cihaz fromJson(Json j) => Cihaz(
    id: j['id']! as String,
    imei: j['imei'] as String?,
    seri: j['seri'] as String?,
    model: j['model']! as String,
    hafiza: j['hafiza'] as String?,
    renk: j['renk'] as String?,
    pil: _i(j['pil']),
    aciklama: j['aciklama'] as String? ?? '',
    alis: _i(j['alis'])!,
    alisTarih: _t(j['alisTarih']),
    saticiAd: j['saticiAd'] as String? ?? '',
    saticiTel: j['saticiTel'] as String? ?? '',
    tutanak: j['tutanak'] as bool? ?? false,
    takasSatisId: j['takasSatisId'] as String?,
    masraflar: [
      for (final m in j['masraflar'] as List? ?? const [])
        Masraf.fromJson((m as Map).cast()),
    ],
    etiket: _i(j['etiket']),
    sorgu: j['sorgu'] == null ? null : Sorgu.values.byName(j['sorgu']! as String),
    satis: j['satis'] == null
        ? null
        : Satis.fromJson((j['satis']! as Map).cast()),
    iadeler: [
      for (final s in j['iadeler'] as List? ?? const [])
        Satis.fromJson((s as Map).cast()),
    ],
    silindi: _tn(j['silindi']),
  );
}

class Kisi {
  const Kisi({required this.id, required this.ad, this.telefon = ''});
  final String id;
  final String ad;
  final String telefon;

  Json toJson() => {'id': id, 'ad': ad, 'telefon': telefon};
  static Kisi fromJson(Json j) => Kisi(
    id: j['id']! as String,
    ad: j['ad']! as String,
    telefon: j['telefon'] as String? ?? '',
  );
}

enum HareketTipi { borc, tahsilat, borcTersi, tahsilatTersi }

/// Veresiye satırı. Yazıldıktan sonra değişmez (V-3).
class Hareket {
  const Hareket({
    required this.id,
    required this.kisiId,
    required this.tip,
    required this.tutar,
    required this.tarih,
    this.vade,
    this.cihazId,
    this.tersi,
  });
  final String id;
  final String kisiId;
  final HareketTipi tip;

  /// Her zaman artı; yönü [etki] söyler.
  final int tutar;
  final DateTime tarih;
  final DateTime? vade;
  final String? cihazId;

  /// Ters kayıtsa düzelttiği satır.
  final String? tersi;

  int get etki => switch (tip) {
    HareketTipi.borc || HareketTipi.tahsilatTersi => tutar,
    HareketTipi.tahsilat || HareketTipi.borcTersi => -tutar,
  };

  Json toJson() => _dolu({
    'id': id,
    'kisiId': kisiId,
    'tip': tip.name,
    'tutar': tutar,
    'tarih': tarih.millisecondsSinceEpoch,
    'vade': vade?.millisecondsSinceEpoch,
    'cihazId': cihazId,
    'tersi': tersi,
  });
  static Hareket fromJson(Json j) => Hareket(
    id: j['id']! as String,
    kisiId: j['kisiId']! as String,
    tip: HareketTipi.values.byName(j['tip']! as String),
    tutar: _i(j['tutar'])!,
    tarih: _t(j['tarih']),
    vade: _tn(j['vade']),
    cihazId: j['cihazId'] as String?,
    tersi: j['tersi'] as String?,
  );
}
