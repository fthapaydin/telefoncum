import 'dart:convert';
import 'dart:io';
import 'dart:isolate';
import 'dart:math';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';
import 'package:cryptography/dart.dart';

import '../core/kurallar/sinirlar.dart';
import '../domain/girdiler.dart';
import '../domain/kayitlar.dart';
import 'defter.dart';
import 'depo.dart';

// Dosya: başlık (açık) + sırayla şifreli parçalar. Anahtar her dosyada yeni
// tuzdan üretildiği için parça numarası tek kullanımlık sayı olarak yeter.
// Son parça işaretlidir; dosya kesilirse anlaşılır.

const _imza = [0x54, 0x45, 0x4c, 0x52, 0x41, 0x46]; // TELRAF
const _bicim = 1;
const _baslikBoyu = 6 + 1 + 4 + 1 + 16;
const _parcaEnCok = 16 * 1024 * 1024;
const _bozuk = 'Yedek dosyası eksik veya bozuk. Hiçbir kayıt eklenmedi.';

enum _P { bilgi, kayit, gizli, foto, son }

/// Yedeğin açılmadan önce gösterilen özeti.
class YedekBilgisi {
  const YedekBilgisi({
    required this.dukkan,
    required this.tarih,
    required this.ornek,
    required this.cihaz,
    required this.kisi,
    required this.foto,
  });
  final String dukkan;
  final DateTime tarih;
  final bool ornek;
  final int cihaz;
  final int kisi;
  final int foto;

  Json toJson() => {
    'dukkan': dukkan,
    'tarih': tarih.millisecondsSinceEpoch,
    'ornek': ornek,
    'cihaz': cihaz,
    'kisi': kisi,
    'foto': foto,
  };
  static YedekBilgisi fromJson(Json j) => YedekBilgisi(
    dukkan: j['dukkan']! as String,
    tarih: DateTime.fromMillisecondsSinceEpoch(j['tarih']! as int),
    ornek: j['ornek']! as bool,
    cihaz: j['cihaz']! as int,
    kisi: j['kisi']! as int,
    foto: j['foto']! as int,
  );
}

class YuklemeSonucu {
  int cihaz = 0;
  int kisi = 0;
  int foto = 0;

  /// Telefonda zaten olan cihaz.
  int vardi = 0;

  /// Aynı IMEI telefonda başka kayıtla stokta olduğu için alınmayanlar.
  final alinmayan = <Cihaz>[];
}

String? sifreHatasi(String s) => switch (s.length) {
  < 8 => 'Şifre en az 8 karakter olsun.',
  > 64 => 'Şifre en çok 64 karakter olabilir.',
  _ => null,
};

/// Bütün kayıtları şifreli tek dosyaya yazar (O-2, G-13). Bitmeyen dosya silinir.
Future<void> yedekYaz(
  Defter d,
  File dosya,
  String sifre, {
  required bool ornek,
  void Function(double oran)? ilerle,
  int bellekKiB = 19456,
}) async {
  if (sifreHatasi(sifre) case final h?) throw IslemHatasi(h);
  final baslik = Uint8List(_baslikBoyu)
    ..setAll(0, _imza)
    ..[6] = _bicim
    ..[11] = 2;
  ByteData.sublistView(baslik).setUint32(7, bellekKiB);
  final zar = Random.secure();
  for (var i = 12; i < _baslikBoyu; i++) {
    baslik[i] = zar.nextInt(256);
  }
  final sifreci = _Sifreci(await _anahtarUret(sifre, baslik), baslik);
  try {
    // Yedek sürerken kayıt değişmesin diye deftere sırayla girer.
    await d.kilitli((depo) async {
      final cikis = await dosya.open(mode: FileMode.write);
      try {
        await cikis.writeFrom(baslik);
        Future<void> yaz(_P tur, List<int> veri) async =>
            cikis.writeFrom(await sifreci.kapat(tur, veri));

        final kayitlar = await depo.yukle();
        final gizliler = await depo.gizliCihazlar();
        final fotolar = await depo.fotolar()..remove(taslakCihaz);
        final fotoSayisi = fotolar.values.fold(0, (a, l) => a + l.length);
        int say(Tur t) => kayitlar.where((k) => k.tur == t).length;
        await yaz(
          _P.bilgi,
          _json(
            YedekBilgisi(
              dukkan: d.dukkan?.ad ?? '',
              tarih: d.saat(),
              ornek: ornek,
              cihaz: say(Tur.cihaz),
              kisi: say(Tur.kisi),
              foto: fotoSayisi,
            ).toJson(),
          ),
        );
        final toplam = 1 + gizliler.length + fotoSayisi;
        var biten = 0;
        for (var i = 0; i < kayitlar.length; i += 200) {
          await yaz(
            _P.kayit,
            _json([
              for (final k in kayitlar.skip(i).take(200)) [k.tur.name, k.id, k.json],
            ]),
          );
        }
        ilerle?.call(++biten / toplam);
        for (final id in gizliler) {
          final g = await depo.gizliOku(id);
          await yaz(
            _P.gizli,
            _paket({'cihazId': id, 'kimlikNo': g.kimlikNo}, [g.kimlikFoto, g.imza]),
          );
          ilerle?.call(++biten / toplam);
        }
        for (final MapEntry(key: cihazId, value: idler) in fotolar.entries) {
          for (final (sira, id) in idler.indexed) {
            await yaz(
              _P.foto,
              _paket(
                {'id': id, 'cihazId': cihazId, 'sira': sira},
                [
                  await depo.fotoOku(id, buyuk: false),
                  await depo.fotoOku(id, buyuk: true),
                ],
              ),
            );
            ilerle?.call(++biten / toplam);
          }
        }
        await yaz(_P.son, const []);
        await cikis.flush();
      } finally {
        await cikis.close();
      }
    });
  } on Exception {
    try {
      if (dosya.existsSync()) dosya.deleteSync();
    } on FileSystemException {
      // Geçici klasör ekran açılınca yeniden temizlenir.
    }
    throw const IslemHatasi(
      'Yedek hazırlanamadı. Telefonda boş yer olduğuna bakıp yeniden deneyin.',
    );
  }
}

/// Şifresi doğrulanmış yedek. [yukle] çağrılana kadar hiçbir şey yazılmaz.
class AcikYedek {
  AcikYedek._(this._dosya, this._anahtar, this._baslik, this.bilgi);
  final File _dosya;
  final SecretKey _anahtar;
  final Uint8List _baslik;
  final YedekBilgisi bilgi;

  static Future<AcikYedek> ac(File dosya, String sifre) async {
    final Uint8List baslik;
    final RandomAccessFile f;
    try {
      f = await dosya.open();
    } on FileSystemException {
      throw const IslemHatasi('Dosya açılamadı. Yeniden seçin.');
    }
    try {
      baslik = await f.read(_baslikBoyu);
      if (baslik.length < _baslikBoyu ||
          !Iterable<int>.generate(6).every((i) => baslik[i] == _imza[i])) {
        throw const IslemHatasi('Bu dosya bir Telraf yedeği değil.');
      }
      if (baslik[6] > _bicim) {
        throw const IslemHatasi(
          'Bu yedek uygulamanın daha yeni sürümüyle alınmış. Önce uygulamayı güncelleyin.',
        );
      }
      // Bozuk başlık telefonun belleğini doldurmasın.
      final kib = ByteData.sublistView(baslik).getUint32(7);
      if (kib < 8 || kib > 65536 || baslik[11] < 1 || baslik[11] > 8) {
        throw const IslemHatasi(_bozuk);
      }
      final anahtar = await _anahtarUret(sifre, baslik);
      final (tur, veri) = await _Sifreci(anahtar, baslik).oku(f);
      if (tur != _P.bilgi) throw const IslemHatasi(_bozuk);
      return AcikYedek._(
        dosya,
        anahtar,
        baslik,
        YedekBilgisi.fromJson((jsonDecode(utf8.decode(veri)) as Map).cast()),
      );
    } on SecretBoxAuthenticationError {
      throw const IslemHatasi('Şifre yanlış. Büyük ve küçük harfe dikkat edin.');
    } finally {
      await f.close();
    }
  }

  /// Eksik kayıtları ekler, telefonda olana dokunmaz (O-3). Ya hepsi ya hiçbiri.
  Future<YuklemeSonucu> yukle(
    Defter d, {
    required bool ornek,
    void Function(double oran)? ilerle,
  }) async {
    if (bilgi.ornek != ornek) {
      throw IslemHatasi(
        bilgi.ornek
            ? 'Bu yedek örnek dükkândan alınmış, gerçek kayıtlarla karışmasın diye yüklenmez.'
            : 'Bu yedek gerçek bir dükkânın. Örnek dükkâna yüklenmez.',
      );
    }
    final sonuc = YuklemeSonucu();
    try {
      await d.kilitli((depo) async {
        await depo.geriYukle((yaz) => _aktar(d, depo, yaz, sonuc, ilerle));
        await d.yukle();
      });
    } on IslemHatasi {
      rethrow;
    } on SecretBoxAuthenticationError {
      throw const IslemHatasi(_bozuk);
    } on FileSystemException {
      throw const IslemHatasi('Dosya okunamadı. Hiçbir kayıt eklenmedi.');
    } on Exception {
      throw const IslemHatasi(
        'Kayıtlar telefona yazılamadı. Telefonda boş yer olduğuna bakıp yeniden deneyin. '
        'Hiçbir kayıt eklenmedi.',
      );
    }
    return sonuc;
  }

  Future<void> _aktar(
    Defter d,
    Depo depo,
    GeriYazici yaz,
    YuklemeSonucu sonuc,
    void Function(double)? ilerle,
  ) async {
    final f = await _dosya.open();
    try {
      final boy = await f.length();
      await f.setPosition(_baslikBoyu);
      final sifreci = _Sifreci(_anahtar, _baslik);
      final fotolu = {for (final c in d.cihazlar) if (d.fotolari(c.id).isNotEmpty) c.id};
      final gecerli = {for (final c in d.cihazlar) c.id};
      var cihaz = gecerli.length, kisi = d.kisiler.length, hareket = d.hareketSayisi;
      while (true) {
        final (tur, veri) = await sifreci.oku(f);
        switch (tur) {
          case _P.bilgi:
            break;
          case _P.kayit:
            for (final s in jsonDecode(utf8.decode(veri)) as List) {
              final [ad as String, id as String, j as Map] = s as List;
              final k = Kayit(Tur.values.byName(ad), id, j.cast());
              switch (k.tur) {
                case Tur.dukkan:
                  Dukkan.fromJson(k.json);
                  if (d.dukkan == null) await yaz.kayit(k);
                case Tur.cihaz:
                  final c = Cihaz.fromJson(k.json);
                  if (d.cihaz(id) != null) {
                    sonuc.vardi++;
                  } else if (c.stokta && d.stoktaki(c.kimlik) != null) {
                    sonuc.alinmayan.add(c);
                  } else {
                    await yaz.kayit(k);
                    gecerli.add(id);
                    sonuc.cihaz++;
                    cihaz++;
                  }
                case Tur.kisi:
                  Kisi.fromJson(k.json);
                  if (d.kisi(id) == null) {
                    await yaz.kayit(k);
                    sonuc.kisi++;
                    kisi++;
                  }
                case Tur.hareket:
                  Hareket.fromJson(k.json);
                  if (await yaz.kayit(k)) hareket++;
              }
            }
            if (cihaz > Sinir.cihaz || kisi > Sinir.kisi || hareket > Sinir.hareket) {
              throw const IslemHatasi(
                'Yedekle birlikte kayıt sınırı aşılıyor (5.000 cihaz, 2.000 kişi, '
                '20.000 veresiye satırı). Hiçbir kayıt eklenmedi.',
              );
            }
          case _P.gizli:
            final (b, [foto, imza]) = _ac(veri, 2);
            final id = b['cihazId']! as String;
            if (gecerli.contains(id)) {
              await yaz.gizli(
                id,
                Gizli(kimlikNo: b['kimlikNo']! as String, kimlikFoto: foto, imza: imza),
              );
            }
          case _P.foto:
            final (b, [kucuk, buyuk]) = _ac(veri, 2);
            final cihazId = b['cihazId']! as String;
            if (gecerli.contains(cihazId) &&
                !fotolu.contains(cihazId) &&
                await yaz.foto(b['id']! as String, cihazId, b['sira']! as int, (
                  kucuk: kucuk!,
                  buyuk: buyuk!,
                ))) {
              sonuc.foto++;
            }
          case _P.son:
            if (await f.position() != boy) throw const IslemHatasi(_bozuk);
            return;
        }
        ilerle?.call(await f.position() / boy);
      }
    } on FormatException {
      throw const IslemHatasi(_bozuk);
    } on TypeError {
      throw const IslemHatasi(_bozuk);
    } on ArgumentError {
      throw const IslemHatasi(_bozuk);
    } finally {
      await f.close();
    }
  }
}

class _Sifreci {
  _Sifreci(this._anahtar, this._baslik);
  final SecretKey _anahtar;
  final Uint8List _baslik;
  final _yontem = Chacha20.poly1305Aead();
  int _no = 0;

  /// Parça numarası ve türü şifreye bağlıdır; yeri değişen parça açılmaz.
  List<int> _ek(_P tur) => [..._baslik, tur.index];
  Uint8List _nonce() {
    final n = Uint8List(12);
    ByteData.sublistView(n).setUint64(4, _no++);
    return n;
  }

  Future<Uint8List> kapat(_P tur, List<int> veri) async {
    final k = await _yontem.encrypt(
      veri,
      secretKey: _anahtar,
      nonce: _nonce(),
      aad: _ek(tur),
    );
    final b = Uint8List(5 + 16 + k.cipherText.length)
      ..[4] = tur.index
      ..setAll(5, k.mac.bytes)
      ..setAll(21, k.cipherText);
    ByteData.sublistView(b).setUint32(0, k.cipherText.length);
    return b;
  }

  Future<(_P, Uint8List)> oku(RandomAccessFile f) async {
    final b = await f.read(21);
    if (b.length < 21) throw const IslemHatasi(_bozuk);
    final boy = ByteData.sublistView(b).getUint32(0);
    if (boy > _parcaEnCok || b[4] >= _P.values.length) throw const IslemHatasi(_bozuk);
    final tur = _P.values[b[4]];
    final veri = await f.read(boy);
    if (veri.length < boy) throw const IslemHatasi(_bozuk);
    final acik = await _yontem.decrypt(
      SecretBox(veri, nonce: _nonce(), mac: Mac(b.sublist(5, 21))),
      secretKey: _anahtar,
      aad: _ek(tur),
    );
    return (tur, Uint8List.fromList(acik));
  }
}

/// Yavaş olması bilerek: şifre denemeyi pahalı yapar. Ekran donmasın diye ayrı
/// iş parçacığında çalışır.
Future<SecretKey> _anahtarUret(String sifre, Uint8List baslik) async {
  final kib = ByteData.sublistView(baslik).getUint32(7);
  final tur = baslik[11];
  final tuz = baslik.sublist(12);
  return SecretKey(
    await Isolate.run(() async {
      final k = await DartArgon2id(
        memory: kib,
        iterations: tur,
        parallelism: 1,
        hashLength: 32,
      ).deriveKeyFromPassword(password: sifre, nonce: tuz);
      return k.extractBytes();
    }),
  );
}

List<int> _json(Object o) => utf8.encode(jsonEncode(o));

/// Küçük bir JSON ve arkasına eklenmiş görseller.
Uint8List _paket(Json bilgi, List<Uint8List?> ekler) {
  final j = _json({...bilgi, 'boylar': [for (final e in ekler) e?.length ?? -1]});
  final b = BytesBuilder(copy: false)
    ..add((ByteData(4)..setUint32(0, j.length)).buffer.asUint8List())
    ..add(j);
  for (final e in ekler) {
    if (e != null) b.add(e);
  }
  return b.takeBytes();
}

(Json, List<Uint8List?>) _ac(Uint8List v, int ek) {
  final n = ByteData.sublistView(v).getUint32(0);
  final j = (jsonDecode(utf8.decode(v.sublist(4, 4 + n))) as Map).cast<String, Object?>();
  final boylar = (j['boylar']! as List).cast<int>();
  if (boylar.length != ek) throw const IslemHatasi(_bozuk);
  var yer = 4 + n;
  return (
    j,
    [
      for (final b in boylar)
        if (b < 0) null else v.sublist(yer, yer += b),
    ],
  );
}
