import 'dart:convert';
import 'dart:typed_data';

import 'package:sqflite_common/sqlite_api.dart';

import '../domain/kayitlar.dart';
import 'foto.dart';

enum Tur { dukkan, cihaz, kisi, hareket }

class Kayit {
  const Kayit(this.tur, this.id, this.json);
  Kayit.cihaz(Cihaz c) : this(Tur.cihaz, c.id, c.toJson());
  Kayit.kisi(Kisi k) : this(Tur.kisi, k.id, k.toJson());
  Kayit.hareket(Hareket h) : this(Tur.hareket, h.id, h.toJson());
  final Tur tur;
  final String id;
  final Json json;
}

/// Telefondan hiç çıkmayan bilgi (G-10). Bilerek [Kayit] değildir: ileride
/// eklenecek gönderim yalnızca [Kayit] görür, buna erişemez.
class Gizli {
  const Gizli({this.kimlikNo = '', this.kimlikFoto, this.imza});
  final String kimlikNo;
  final Uint8List? kimlikFoto;

  /// PNG.
  final Uint8List? imza;
  bool get bos => kimlikNo.isEmpty && kimlikFoto == null && imza == null;
}

/// Alış kaydedilene kadar fotoğraflar bu cihazda durur (A-8).
const taslakCihaz = 'taslak';

/// Bir dükkânın telefondaki kayıtları.
class Depo {
  Depo(this._db);
  final Database _db;

  static OpenDatabaseOptions get ayar => OpenDatabaseOptions(
    version: 2,
    onUpgrade: (db, eski, _) async {
      if (eski < 2) await _fotoTablosu(db);
    },
    onCreate: (db, _) async {
      await db.execute(
        'CREATE TABLE kayit (tur TEXT NOT NULL, id TEXT NOT NULL, '
        'json TEXT NOT NULL, PRIMARY KEY (tur, id)) WITHOUT ROWID',
      );
      await db.execute(
        'CREATE TABLE gizli (cihazId TEXT PRIMARY KEY, kimlikNo TEXT NOT NULL, '
        'kimlikFoto BLOB, imza BLOB)',
      );
      await _fotoTablosu(db);
    },
  );

  static Future<void> _fotoTablosu(Database db) async {
    await db.execute(
      'CREATE TABLE foto (id TEXT PRIMARY KEY, cihazId TEXT NOT NULL, '
      'sira INTEGER NOT NULL, kucuk BLOB NOT NULL, buyuk BLOB NOT NULL)',
    );
    await db.execute('CREATE INDEX foto_cihaz ON foto (cihazId, sira)');
  }

  Future<List<Kayit>> yukle() async => [
    for (final r in await _db.query('kayit'))
      Kayit(
        Tur.values.byName(r['tur']! as String),
        r['id']! as String,
        (jsonDecode(r['json']! as String) as Map).cast(),
      ),
  ];

  /// Hepsi yazılır ya da hiçbiri yazılmaz.
  Future<void> yaz(
    List<Kayit> kayitlar, {
    (String cihazId, Gizli gizli)? gizli,
    String? taslakFotoYeri,
  }) => _db.transaction((tx) async {
    for (final k in kayitlar) {
      await tx.insert('kayit', {
        'tur': k.tur.name,
        'id': k.id,
        'json': jsonEncode(k.json),
      }, conflictAlgorithm: ConflictAlgorithm.replace);
    }
    if (gizli case (final id, final g) when !g.bos) {
      await tx.insert('gizli', {
        'cihazId': id,
        'kimlikNo': g.kimlikNo,
        'kimlikFoto': g.kimlikFoto,
        'imza': g.imza,
      }, conflictAlgorithm: ConflictAlgorithm.replace);
    }
    if (taslakFotoYeri != null) {
      await tx.update(
        'foto',
        {'cihazId': taslakFotoYeri},
        where: 'cihazId = ?',
        whereArgs: [taslakCihaz],
      );
    }
  });

  /// Cihaz → fotoğraf kimlikleri. Görüntünün kendisi istenince okunur.
  Future<Map<String, List<String>>> fotolar() async {
    final m = <String, List<String>>{};
    for (final r in await _db.query(
      'foto',
      columns: ['id', 'cihazId'],
      orderBy: 'cihazId, sira',
    )) {
      (m[r['cihazId']! as String] ??= []).add(r['id']! as String);
    }
    return m;
  }

  Future<Uint8List?> fotoOku(String id, {required bool buyuk}) async {
    final ad = buyuk ? 'buyuk' : 'kucuk';
    final r = await _db.query('foto', columns: [ad], where: 'id = ?', whereArgs: [id]);
    return r.firstOrNull?[ad] as Uint8List?;
  }

  Future<void> fotoEkle(String id, String cihazId, int sira, HazirFoto f) =>
      _db.insert('foto', {
        'id': id,
        'cihazId': cihazId,
        'sira': sira,
        'kucuk': f.kucuk,
        'buyuk': f.buyuk,
      });

  Future<void> fotoSil(Iterable<String> idler) => _db.transaction((tx) async {
    for (final id in idler) {
      await tx.delete('foto', where: 'id = ?', whereArgs: [id]);
    }
  });

  Future<void> fotoSirala(List<String> idler) => _db.transaction((tx) async {
    for (final (i, id) in idler.indexed) {
      await tx.update('foto', {'sira': i}, where: 'id = ?', whereArgs: [id]);
    }
  });

  Future<Gizli> gizliOku(String cihazId) async {
    final r = await _db.query('gizli', where: 'cihazId = ?', whereArgs: [cihazId]);
    if (r.isEmpty) return const Gizli();
    return Gizli(
      kimlikNo: r.first['kimlikNo']! as String,
      kimlikFoto: r.first['kimlikFoto'] as Uint8List?,
      imza: r.first['imza'] as Uint8List?,
    );
  }

  Future<List<String>> gizliCihazlar() async => [
    for (final r in await _db.query('gizli', columns: ['cihazId']))
      r['cihazId']! as String,
  ];

  /// Yedekten gelenler tek seferde yazılır; [is_] hata verirse hiçbiri kalmaz.
  Future<void> geriYukle(Future<void> Function(GeriYazici) is_) =>
      _db.transaction((tx) => is_(GeriYazici._(tx)));

  /// Çöp kutusunda süresi dolan cihazı, gizli bilgisini ve fotoğraflarını
  /// kalıcı siler.
  Future<void> cihazSil(Iterable<String> idler) => _db.transaction((tx) async {
    for (final id in idler) {
      await tx.delete('kayit', where: "tur = 'cihaz' AND id = ?", whereArgs: [id]);
      await tx.delete('gizli', where: 'cihazId = ?', whereArgs: [id]);
      await tx.delete('foto', where: 'cihazId = ?', whereArgs: [id]);
    }
  });

  Future<void> bosalt() => _db.transaction((tx) async {
    await tx.delete('kayit');
    await tx.delete('gizli');
    await tx.delete('foto');
  });

  Future<void> kapat() => _db.close();
}

/// Yalnızca olmayanı ekler. Yazdıysa `true` döner.
class GeriYazici {
  GeriYazici._(this._tx);
  final Transaction _tx;

  Future<bool> kayit(Kayit k) =>
      _ekle('kayit', {'tur': k.tur.name, 'id': k.id, 'json': jsonEncode(k.json)}, {
        'tur': k.tur.name,
        'id': k.id,
      });

  Future<bool> gizli(String cihazId, Gizli g) => _ekle(
    'gizli',
    {'cihazId': cihazId, 'kimlikNo': g.kimlikNo, 'kimlikFoto': g.kimlikFoto, 'imza': g.imza},
    {'cihazId': cihazId},
  );

  Future<bool> foto(String id, String cihazId, int sira, HazirFoto f) => _ekle(
    'foto',
    {'id': id, 'cihazId': cihazId, 'sira': sira, 'kucuk': f.kucuk, 'buyuk': f.buyuk},
    {'id': id},
  );

  Future<bool> _ekle(String tablo, Json satir, Map<String, String> anahtar) async {
    final var_ = await _tx.query(
      tablo,
      columns: [anahtar.keys.last],
      where: anahtar.keys.map((k) => '$k = ?').join(' AND '),
      whereArgs: anahtar.values.toList(),
    );
    if (var_.isNotEmpty) return false;
    await _tx.insert(tablo, satir);
    return true;
  }
}
