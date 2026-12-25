import 'dart:convert';
import 'dart:typed_data';

import 'package:sqflite_common/sqlite_api.dart';

import '../domain/kayitlar.dart';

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

/// Bir dükkânın telefondaki kayıtları.
class Depo {
  Depo(this._db);
  final Database _db;

  static OpenDatabaseOptions get ayar => OpenDatabaseOptions(
    version: 1,
    onCreate: (db, _) async {
      await db.execute(
        'CREATE TABLE kayit (tur TEXT NOT NULL, id TEXT NOT NULL, '
        'json TEXT NOT NULL, PRIMARY KEY (tur, id)) WITHOUT ROWID',
      );
      await db.execute(
        'CREATE TABLE gizli (cihazId TEXT PRIMARY KEY, kimlikNo TEXT NOT NULL, '
        'kimlikFoto BLOB, imza BLOB)',
      );
    },
  );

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

  /// Çöp kutusunda süresi dolan cihazı ve gizli bilgisini kalıcı siler.
  Future<void> cihazSil(Iterable<String> idler) => _db.transaction((tx) async {
    for (final id in idler) {
      await tx.delete('kayit', where: "tur = 'cihaz' AND id = ?", whereArgs: [id]);
      await tx.delete('gizli', where: 'cihazId = ?', whereArgs: [id]);
    }
  });

  Future<void> bosalt() => _db.transaction((tx) async {
    await tx.delete('kayit');
    await tx.delete('gizli');
  });

  Future<void> kapat() => _db.close();
}
