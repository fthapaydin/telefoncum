import 'package:material_ui/material_ui.dart';

import '../../data/ayarlar.dart';
import '../../data/defter.dart';

/// Ekranların deftere ve ayarlara ulaştığı yer. İkisi de değişince ekran yenilenir.
class Kapsam extends InheritedNotifier<Listenable> {
  Kapsam({
    super.key,
    required this.defter,
    required this.ayarlar,
    this.ornek = true,
    required super.child,
  }) : super(notifier: Listenable.merge([defter, ayarlar]));

  final Defter defter;
  final Ayarlar ayarlar;

  /// Örnek dükkânda mesaj gönderilmez, belgelere "ÖRNEK" yazılır.
  final bool ornek;

  static Kapsam of(BuildContext c) =>
      c.dependOnInheritedWidgetOfExactType<Kapsam>()!;

  /// Dinlemeden; düğme işlevlerinde.
  static Kapsam oku(BuildContext c) => c.getInheritedWidgetOfExactType<Kapsam>()!;
}
