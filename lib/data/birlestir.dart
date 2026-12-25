/// İki cihazda değişen aynı kaydın birleştirilmesi (H-3, H-4, G-9).
/// Paneldeki karşılığı panel/src/veri/birlestir.ts; ikisi de aynı örneklerden
/// geçer: specs/ornekler/birlestirme.json
library;

import '../domain/kayitlar.dart';

/// Gönderilemeyecek değişiklik; mesaj telefoncuya olduğu gibi gösterilir.
class Catisma implements Exception {
  const Catisma(this.mesaj);
  final String mesaj;
  @override
  String toString() => mesaj;
}

bool ayniVeri(Object? a, Object? b) {
  if (a is Map && b is Map) {
    return a.length == b.length &&
        a.entries.every((e) => b.containsKey(e.key) && ayniVeri(e.value, b[e.key]));
  }
  if (a is List && b is List) {
    return a.length == b.length && [for (var i = 0; i < a.length; i++) i].every((i) => ayniVeri(a[i], b[i]));
  }
  return a == b;
}

List<Map<dynamic, dynamic>> _satirlar(Object? v) => ((v ?? const []) as List).cast<Map<dynamic, dynamic>>();

/// `eski → yeni` değişikliğini sunucudaki son hâlin üstüne taşır.
Json birlestir(Json? eski, Json yeni, Json? sunucu) {
  // Sunucuda varsa daha önce gitmiş ama cevabı gelmemiştir; ikinci kez yazılmaz.
  if (eski == null) return sunucu ?? yeni;
  if (sunucu == null) throw const Catisma('Bu kayıt başka bir cihazdan silinmiş.');

  final son = {...sunucu};
  const ayri = {'satis', 'iadeler', 'masraflar'};
  for (final k in {...eski.keys, ...yeni.keys}) {
    if (ayri.contains(k) || ayniVeri(eski[k], yeni[k])) continue;
    if (yeni[k] == null) {
      son.remove(k);
    } else {
      son[k] = yeni[k];
    }
  }

  final eskiSatis = (eski['satis'] as Map?)?['id'];
  final yeniSatis = (yeni['satis'] as Map?)?['id'];
  final satis = (sunucu['satis'] as Map?)?['id'];
  final iadeler = _satirlar(sunucu['iadeler']);
  if (eskiSatis != null && eskiSatis != yeniSatis) {
    final iade = _satirlar(yeni['iadeler']).where((i) => i['id'] == eskiSatis).firstOrNull;
    if (satis == eskiSatis) {
      son.remove('satis');
      son['iadeler'] = [...iadeler, ?iade];
    } else if (!iadeler.any((i) => i['id'] == iade?['id'] && i['iadeTarih'] == iade?['iadeTarih'])) {
      throw const Catisma('Bu satış başka bir cihazdan iade alınmış.');
    }
  }
  if (yeniSatis != null && yeniSatis != eskiSatis) {
    if (satis != null && satis != yeniSatis) {
      throw const Catisma('Bu telefon başka bir cihazdan satılmış.');
    }
    if (sunucu['silindi'] != null) throw const Catisma('Bu telefon başka bir cihazdan silinmiş.');
    if (!iadeler.any((i) => i['id'] == yeniSatis)) son['satis'] = yeni['satis'];
  }
  if (yeni['silindi'] != null && eski['silindi'] == null && satis != null) {
    throw const Catisma('Bu telefon başka bir cihazdan satılmış, silinmedi.');
  }

  if (eski['masraflar'] != null || yeni['masraflar'] != null) {
    final once = {for (final m in _satirlar(eski['masraflar'])) m['id']};
    final sonra = {for (final m in _satirlar(yeni['masraflar'])) m['id']};
    final kalan = [
      for (final m in _satirlar(sunucu['masraflar']))
        if (!once.contains(m['id']) || sonra.contains(m['id'])) m,
    ];
    final varOlan = {for (final m in kalan) m['id']};
    son['masraflar'] = [
      ...kalan,
      for (final m in _satirlar(yeni['masraflar']))
        if (!once.contains(m['id']) && !varOlan.contains(m['id'])) m,
    ];
  }
  return son;
}
