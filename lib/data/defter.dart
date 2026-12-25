import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';

import '../core/bicim.dart';
import '../core/kurallar/denetim.dart';
import '../core/kurallar/sinirlar.dart';
import '../domain/girdiler.dart';
import '../domain/hesap.dart';
import '../domain/kayitlar.dart';
import 'depo.dart';

const _harfler = 'abcdefghijkmnpqrstuvwxyzABCDEFGHJKLMNPQRSTUVWXYZ23456789';
final _zar = Random.secure();
String yeniId() =>
    [for (var i = 0; i < 20; i++) _harfler[_zar.nextInt(_harfler.length)]].join();

/// Dükkânın bütün kayıtları ve yapılabilecek işlemler. Her işlem önce telefona
/// yazılır, yazılabildiyse ekrana yansır.
class Defter extends ChangeNotifier {
  Defter(this._depo, {DateTime Function()? saat}) : saat = saat ?? DateTime.now;

  final Depo _depo;
  DateTime Function() saat;

  Dukkan? dukkan;
  final _cihazlar = <String, Cihaz>{};
  final _kisiler = <String, Kisi>{};
  final _hareketler = <String, Hareket>{};

  // ---- okuma ----

  Iterable<Cihaz> get cihazlar => _cihazlar.values;
  Cihaz? cihaz(String? id) => _cihazlar[id];
  Kisi? kisi(String? id) => _kisiler[id];
  Iterable<Kisi> get kisiler => _kisiler.values;
  bool get bos => _cihazlar.isEmpty;

  List<Cihaz> get stok =>
      cihazlar.where((c) => c.stokta).toList()
        ..sort((a, b) => b.alisTarih.compareTo(a.alisTarih));

  List<Cihaz> get cop =>
      cihazlar.where((c) => c.silindi != null).toList()
        ..sort((a, b) => b.silindi!.compareTo(a.silindi!));

  int get stoktakiPara => stok.fold(0, (a, c) => a + c.maliyet);
  int stokGunu(Cihaz c) => gunFarki(c.alisTarih, saat());
  bool bekliyor(Cihaz c) => stokGunu(c) > Sinir.bekleyenGun;

  /// Aynı telefonun önceki kayıtları, yeniden eskiye.
  List<Cihaz> gecmisi(String kimlik, {String? haric}) =>
      cihazlar
          .where((c) => c.kimlik == kimlik && c.id != haric && c.silindi == null)
          .toList()
        ..sort((a, b) => b.alisTarih.compareTo(a.alisTarih));

  Cihaz? stoktaki(String kimlik) =>
      kimlik.isEmpty ? null : gecmisi(kimlik).where((c) => c.stokta).firstOrNull;

  /// Son kullanılan modeller önce.
  List<String> get sonModeller {
    final l = cihazlar.toList()
      ..sort((a, b) => b.alisTarih.compareTo(a.alisTarih));
    return {for (final c in l) c.model}.toList();
  }

  List<Hareket> hareketleri(String kisiId) =>
      _hareketler.values.where((h) => h.kisiId == kisiId).toList()
        ..sort((a, b) => b.tarih.compareTo(a.tarih));

  int kalan(String kisiId) => kalanBorc(hareketleri(kisiId));

  bool terslendi(Hareket h) => _hareketler.values.any((x) => x.tersi == h.id);

  /// Borcu olanlar; günü geçen ve günü yakın olan üstte.
  List<Alacak> get alacaklar {
    final gruplar = <String, List<Hareket>>{};
    for (final h in _hareketler.values) {
      (gruplar[h.kisiId] ??= []).add(h);
    }
    final uzak = DateTime(9999);
    return [
      for (final MapEntry(:key, :value) in gruplar.entries)
        if (kalanBorc(value) case final k when k > 0 && _kisiler[key] != null)
          Alacak(_kisiler[key]!, k, siradakiVade(value)),
    ]..sort((a, b) {
      final v = (a.vade ?? uzak).compareTo(b.vade ?? uzak);
      return v != 0 ? v : b.kalan.compareTo(a.kalan);
    });
  }

  AyOzeti ozet(DateTime ay) => AyOzeti(ay, cihazlar);

  Future<Gizli> gizli(String cihazId) => _depo.gizliOku(cihazId);

  // ---- yazma ----

  Future<void>? _sira;

  /// İşlemler sırayla çalışır; çift dokunuş ikinci kaydı açamaz.
  Future<T> _sirayla<T>(Future<T> Function() is_) async {
    final onceki = _sira;
    final bitti = Completer<void>();
    _sira = bitti.future;
    if (onceki != null) await onceki;
    try {
      return await is_();
    } finally {
      bitti.complete();
    }
  }

  Future<void> _yaz(List<Kayit> k, {(String, Gizli)? gizli}) async {
    try {
      await _depo.yaz(k, gizli: gizli);
    } on Exception {
      throw const IslemHatasi(
        'Kayıt telefona yazılamadı. Telefonda boş yer olduğuna bakıp yeniden deneyin.',
      );
    }
    k.forEach(_isle);
    notifyListeners();
  }

  void _isle(Kayit k) {
    switch (k.tur) {
      case Tur.dukkan:
        dukkan = Dukkan.fromJson(k.json);
      case Tur.cihaz:
        _cihazlar[k.id] = Cihaz.fromJson(k.json);
      case Tur.kisi:
        _kisiler[k.id] = Kisi.fromJson(k.json);
      case Tur.hareket:
        _hareketler[k.id] = Hareket.fromJson(k.json);
    }
  }

  Future<void> yukle() async {
    final kayitlar = await _depo.yukle();
    dukkan = null;
    _cihazlar.clear();
    _kisiler.clear();
    _hareketler.clear();
    kayitlar.forEach(_isle);
    final eski = [
      for (final c in cop)
        if (gunFarki(c.silindi!, saat()) > Sinir.copGun) c.id,
    ];
    if (eski.isNotEmpty) {
      await _depo.cihazSil(eski);
      eski.forEach(_cihazlar.remove);
    }
    notifyListeners();
  }

  Future<void> bosalt() => _sirayla(() async {
    await _depo.bosalt();
    await yukle();
  });

  Future<void> dukkanKaydet({
    required String ad,
    required String telefon,
    String adres = '',
  }) => _sirayla(() async {
    _denetle(adHatasi(ad, alan: 'Dükkân adı'));
    _denetle(telefonHatasi(telefon, zorunlu: true));
    final d = Dukkan(
      ad: temizle(ad),
      telefon: telefonDuzelt(telefon)!,
      adres: temizle(adres),
    );
    await _yaz([Kayit(Tur.dukkan, 'dukkan', d.toJson())]);
  });

  Future<Cihaz> alisYap(AlisTaslagi t, {Gizli gizli = const Gizli()}) =>
      _sirayla(() async {
        for (final h in [
          t.kimlikHatasi,
          t.modelHatasi,
          t.alisHatasi,
          t.etiketHatasi,
          t.saticiAdHatasi,
          t.saticiTelHatasi,
          t.kimlikNoHatasi,
          t.aciklamaHatasi,
          pilHatasi(t.pil),
        ]) {
          _denetle(h);
        }
        if (gizli.imza != null && temizle(t.saticiAd).isEmpty) {
          throw const IslemHatasi('Tutanak için satıcının adını yazın.');
        }
        final kimlik = t.kimlik.toUpperCase();
        _yerVar(1);
        _stoktaDegil(kimlik);
        final c = Cihaz(
          id: yeniId(),
          imei: t.seriIle ? null : kimlik,
          seri: t.seriIle ? kimlik : null,
          model: temizle(t.model),
          hafiza: t.hafiza,
          renk: _bosNull(temizle(t.renk)),
          pil: int.tryParse(t.pil),
          aciklama: temizleCokSatir(t.aciklama),
          alis: paraCoz(t.alis)!,
          alisTarih: saat(),
          etiket: t.etiket.isEmpty ? null : paraCoz(t.etiket),
          saticiAd: temizle(t.saticiAd),
          saticiTel: telefonDuzelt(t.saticiTel) ?? '',
          sorgu: t.sorgu,
          tutanak: gizli.imza != null,
        );
        await _yaz([Kayit.cihaz(c)], gizli: (c.id, gizli));
        return c;
      });

  /// Model, renk, etiket gibi alanları değiştirir. Satış ve silme buradan geçmez.
  Future<void> cihazDuzelt(String id, Cihaz Function(Cihaz) degistir) =>
      _sirayla(() async {
        final eski = _bul(id);
        final c = degistir(eski);
        assert(c.id == id && c.satis == eski.satis && c.silindi == eski.silindi);
        _denetle(adHatasi(c.model, alan: 'Model'));
        _denetle(tutarHatasi(c.alis, alan: 'Alış fiyatı'));
        if (c.etiket != null) {
          _denetle(tutarHatasi(c.etiket, alan: 'Etiket fiyatı'));
        }
        await _yaz([Kayit.cihaz(c)]);
      });

  Future<void> masrafEkle(String cihazId, String ad, int? tutar) =>
      _sirayla(() async {
        final c = _bul(cihazId);
        final a = temizle(ad);
        if (a.isEmpty || a.length > Sinir.masrafAdEnCok) {
          throw const IslemHatasi('Masrafın adını yazın, en çok 40 harf.');
        }
        _denetle(tutarHatasi(tutar));
        if (c.masraflar.length >= Sinir.masrafSatiri) {
          throw const IslemHatasi('Bir cihaza en çok 30 masraf eklenir.');
        }
        final m = Masraf(id: yeniId(), ad: a, tutar: tutar!, tarih: saat());
        await _yaz([Kayit.cihaz(c.degistir(masraflar: [...c.masraflar, m]))]);
      });

  Future<void> masrafSil(String cihazId, String masrafId) => _sirayla(() async {
    final c = _bul(cihazId);
    await _yaz([
      Kayit.cihaz(
        c.degistir(
          masraflar: c.masraflar.where((m) => m.id != masrafId).toList(),
        ),
      ),
    ]);
  });

  Future<Cihaz> sat(String cihazId, SatisGirdi g) => _sirayla(() async {
    final c = _bul(cihazId);
    if (c.satildi) {
      throw IslemHatasi('Bu telefon zaten satılmış.', cihazId: c.id);
    }
    if (c.silindi != null) {
      throw const IslemHatasi('Bu kayıt çöp kutusunda. Önce geri alın.');
    }
    _denetle(tutarHatasi(g.fiyat, alan: 'Satış fiyatı'));
    final takasTutar = g.takas?.tutar ?? 0;
    final borc = borcHesapla(satis: g.fiyat, takas: takasTutar, pesin: g.pesin);
    if (g.pesin < 0 || borc < 0) {
      throw const IslemHatasi('Takas ve alınan para satış fiyatını geçiyor.');
    }

    final satisId = yeniId();
    final simdi = saat();
    final yazilacak = <Kayit>[];

    Cihaz? yeniCihaz;
    if (g.takas case final t?) {
      final kimlik = t.kimlik.toUpperCase();
      _denetle(t.seriIle ? seriHatasi(kimlik) : imeiHatasi(kimlik));
      _denetle(adHatasi(t.model, alan: 'Takas telefonunun modeli'));
      _denetle(tutarHatasi(t.tutar, alan: 'Takas bedeli'));
      if (kimlik == c.kimlik) {
        throw const IslemHatasi('Takas telefonu, sattığınız telefonla aynı.');
      }
      _yerVar(1);
      _stoktaDegil(kimlik);
      yeniCihaz = Cihaz(
        id: yeniId(),
        imei: t.seriIle ? null : kimlik,
        seri: t.seriIle ? kimlik : null,
        model: temizle(t.model),
        alis: t.tutar,
        alisTarih: simdi,
        takasSatisId: satisId,
        saticiAd: temizle(g.kisiAd),
        saticiTel: telefonDuzelt(g.kisiTel) ?? '',
      );
      yazilacak.add(Kayit.cihaz(yeniCihaz));
    }

    var kisi = _kisiler[g.kisiId];
    if (kisi == null && (borc > 0 || g.kisiAd.trim().isNotEmpty)) {
      _denetle(adHatasi(g.kisiAd, alan: 'Müşterinin adı'));
      _denetle(telefonHatasi(g.kisiTel));
      final tel = telefonDuzelt(g.kisiTel) ?? '';
      kisi = tel.isEmpty
          ? null
          : _kisiler.values.where((k) => k.telefon == tel).firstOrNull;
      if (kisi == null) {
        if (_kisiler.length >= Sinir.kisi) {
          throw const IslemHatasi('Kişi sınırı doldu (2.000).');
        }
        kisi = Kisi(id: yeniId(), ad: temizle(g.kisiAd), telefon: tel);
        yazilacak.add(Kayit.kisi(kisi));
      }
    }

    if (borc > 0) {
      _hareketYeri();
      yazilacak.add(
        Kayit.hareket(
          Hareket(
            id: yeniId(),
            kisiId: kisi!.id,
            tip: HareketTipi.borc,
            tutar: borc,
            tarih: simdi,
            vade: g.vade,
            cihazId: c.id,
          ),
        ),
      );
    }

    final satilan = c.degistir(
      satis: () => Satis(
        id: satisId,
        fiyat: g.fiyat,
        pesin: g.pesin,
        odeme: g.odeme,
        tarih: simdi,
        takas: takasTutar,
        takasCihazId: yeniCihaz?.id,
        kisiId: kisi?.id,
      ),
    );
    await _yaz([Kayit.cihaz(satilan), ...yazilacak]);
    return satilan;
  });

  /// İade edilirse ne olacağını hesaplar, bir şey yazmaz.
  IadeSonucu iadeOnizle(String cihazId) {
    final s = _bul(cihazId).satis;
    if (s == null) throw const IslemHatasi('Bu telefon satılmış görünmüyor.');
    final kapanan = s.kisiId == null ? 0 : max(0, min(kalan(s.kisiId!), s.borc));
    final t = _cihazlar[s.takasCihazId];
    return IadeSonucu(
      geriVerilecek: s.fiyat - s.takas - kapanan,
      kapananBorc: kapanan,
      takasCihaz: t != null && t.stokta ? t : null,
    );
  }

  Future<IadeSonucu> iade(String cihazId) => _sirayla(() async {
    final sonuc = iadeOnizle(cihazId);
    final c = _bul(cihazId);
    if (stoktaki(c.kimlik) case final v?) {
      throw IslemHatasi('Bu telefon yeniden alınmış, stokta duruyor.', cihazId: v.id);
    }
    if (c.iadeler.length >= Sinir.iadeSatiri) {
      throw const IslemHatasi('Bir cihazda en çok 20 iade yazılır.');
    }
    final s = c.satis!;
    final borc = _hareketler.values
        .where((h) => h.cihazId == c.id && h.tip == HareketTipi.borc && !terslendi(h))
        .firstOrNull;
    if (sonuc.kapananBorc > 0) _hareketYeri();
    await _yaz([
      Kayit.cihaz(
        c.degistir(
          satis: () => null,
          iadeler: [...c.iadeler, s.iadeEdildi(saat())],
        ),
      ),
      if (sonuc.kapananBorc > 0)
        Kayit.hareket(
          Hareket(
            id: yeniId(),
            kisiId: s.kisiId!,
            tip: HareketTipi.borcTersi,
            tutar: sonuc.kapananBorc,
            tarih: saat(),
            cihazId: c.id,
            tersi: borc?.id,
          ),
        ),
    ]);
    return sonuc;
  });

  Future<void> tahsilat(String kisiId, int? tutar) => _sirayla(() async {
    _denetle(tutarHatasi(tutar));
    final k = kalan(kisiId);
    if (tutar! > k) {
      throw IslemHatasi('Kalan borç ${para(k)}. Daha fazlası yazılamaz.');
    }
    _hareketYeri();
    await _yaz([
      Kayit.hareket(
        Hareket(
          id: yeniId(),
          kisiId: kisiId,
          tip: HareketTipi.tahsilat,
          tutar: tutar,
          tarih: saat(),
        ),
      ),
    ]);
  });

  /// Yanlış girilen tahsilatı ters kayıtla düzeltir; eski satır durur.
  Future<void> tahsilatDuzelt(String hareketId) => _sirayla(() async {
    final h = _hareketler[hareketId];
    if (h == null || h.tip != HareketTipi.tahsilat || terslendi(h)) {
      throw const IslemHatasi('Bu satır düzeltilemez.');
    }
    _hareketYeri();
    await _yaz([
      Kayit.hareket(
        Hareket(
          id: yeniId(),
          kisiId: h.kisiId,
          tip: HareketTipi.tahsilatTersi,
          tutar: h.tutar,
          tarih: saat(),
          tersi: h.id,
        ),
      ),
    ]);
  });

  Future<void> sil(String cihazId) => _sirayla(() async {
    final c = _bul(cihazId);
    if (c.satildi) {
      throw const IslemHatasi('Satılan telefon silinmez. Yanlışsa önce iade alın.');
    }
    await _yaz([Kayit.cihaz(c.degistir(silindi: saat))]);
  });

  Future<void> geriAl(String cihazId) => _sirayla(() async {
    final c = _bul(cihazId);
    _stoktaDegil(c.kimlik);
    await _yaz([Kayit.cihaz(c.degistir(silindi: () => null))]);
  });

  // ---- denetim ----

  Cihaz _bul(String id) =>
      _cihazlar[id] ?? (throw const IslemHatasi('Kayıt bulunamadı.'));

  void _denetle(String? hata) {
    if (hata != null) throw IslemHatasi(hata);
  }

  void _stoktaDegil(String kimlik) {
    if (stoktaki(kimlik) case final v?) {
      throw IslemHatasi('Bu telefon stokta kayıtlı: ${v.baslik}.', cihazId: v.id);
    }
  }

  void _yerVar(int n) {
    if (_cihazlar.length + n > Sinir.cihaz) {
      throw const IslemHatasi('Cihaz sınırı doldu (5.000).');
    }
  }

  void _hareketYeri() {
    if (_hareketler.length >= Sinir.hareket) {
      throw const IslemHatasi('Veresiye hareketi sınırı doldu (20.000).');
    }
  }

  static String? _bosNull(String s) => s.isEmpty ? null : s;
}

class Alacak {
  const Alacak(this.kisi, this.kalan, this.vade);
  final Kisi kisi;
  final int kalan;
  final DateTime? vade;
}
