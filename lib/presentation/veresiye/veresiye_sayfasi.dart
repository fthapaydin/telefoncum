import 'package:material_ui/material_ui.dart';

import '../../core/bicim.dart';
import '../../core/tema.dart';
import '../ortak/kapsam.dart';
import '../ortak/parcalar.dart';
import '../ozet/ozet_sayfasi.dart';
import 'kisi_sayfasi.dart';

String vadeYazisi(DateTime? vade, DateTime simdi) {
  if (vade == null) return 'Ödeme günü yok';
  final g = gunFarki(simdi, vade);
  return switch (g) {
    < 0 => 'Ödeme günü ${-g} gün geçti',
    0 => 'Bugün ödeyecek',
    1 => 'Yarın ödeyecek',
    < 30 => '$g gün sonra ödeyecek',
    _ => '${tarihYaz(vade, simdi: simdi)} ödeyecek',
  };
}

class VeresiyeSayfasi extends StatelessWidget {
  const VeresiyeSayfasi({super.key});

  @override
  Widget build(BuildContext context) {
    final k = Kapsam.of(context);
    final simdi = k.defter.saat();
    final liste = k.defter.alacaklar;
    return Scaffold(
      appBar: AppBar(title: const Text('Veresiye'), actions: const [MusteriDugmesi()]),
      body: k.ayarlar.musteriYanimda
          ? const MusteriGorunumu()
          : liste.isEmpty
          ? const BosHal(
              yazi: 'Size borcu olan yok. Satışta "Veresiye"yi açınca kalan borç buraya yazılır.',
            )
          : ListView(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Toplam alacak', style: Yazi.ikincil),
                      Text(
                        para(liste.fold(0, (a, x) => a + x.kalan)),
                        style: Yazi.buyuk,
                      ),
                    ],
                  ),
                ),
                Bolum(
                  children: [
                    for (final (i, a) in liste.indexed) ...[
                      if (i > 0) const Divider(),
                      _satir(context, a.kisi.id, a.kisi.ad, a.kalan, a.vade, simdi),
                    ],
                  ],
                ),
              ],
            ),
    );
  }

  Widget _satir(BuildContext context, String id, String ad, int kalan, DateTime? vade, DateTime simdi) {
    final gecti = vade != null && gunFarki(simdi, vade) < 0;
    return AdDeger(
      ad,
      para(kalan),
      alt: vadeYazisi(vade, simdi),
      stil: Yazi.guclu.copyWith(color: gecti ? Renk.hata : null),
      dokun: () => git(context, KisiSayfasi(id)),
    );
  }
}
