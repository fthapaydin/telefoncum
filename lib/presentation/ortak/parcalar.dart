import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/bicim.dart';
import '../../core/tema.dart';
import '../../domain/girdiler.dart';
import '../stok/cihaz_sayfasi.dart';
import 'kapsam.dart';

Future<T?> git<T>(BuildContext c, Widget sayfa) {
  klavyeKapat();
  return Navigator.of(c).push<T>(MaterialPageRoute(builder: (_) => sayfa));
}

/// Kapatılmazsa geri dönünce eski kutunun klavyesi yeniden açılır ve formu örter.
void klavyeKapat() => FocusManager.instance.primaryFocus?.unfocus();

void bildir(BuildContext c, String yazi, {String? dugme, VoidCallback? islem}) =>
    ScaffoldMessenger.of(c)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(yazi),
          persist: false,
          duration: Duration(seconds: dugme == null ? 3 : 6),
          action: dugme == null
              ? null
              : SnackBarAction(label: dugme, onPressed: islem!),
        ),
      );

/// İşlemi yapar; olmazsa nedenini gösterir. Başarılıysa kısa titreşim verir.
Future<bool> dene(BuildContext c, Future<void> Function() islem) async {
  try {
    await islem();
    HapticFeedback.lightImpact();
    return true;
  } on IslemHatasi catch (h) {
    if (c.mounted) {
      bildir(
        c,
        h.mesaj,
        dugme: h.cihazId == null ? null : 'Kaydı aç',
        islem: h.cihazId == null
            ? null
            : () => git(c, CihazSayfasi(h.cihazId!)),
      );
    }
    return false;
  }
}

/// Altta sabit duran ana düğme. Klavye açılınca üstünde kalır.
class AltDugme extends StatelessWidget {
  const AltDugme({super.key, required this.child, this.ust});
  final Widget child;
  final Widget? ust;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: const BoxDecoration(
      color: Renk.yuzey,
      border: Border(top: BorderSide(color: Renk.cizgi)),
    ),
    child: SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (ust != null) ...[ust!, const SizedBox(height: 10)],
            child,
          ],
        ),
      ),
    ),
  );
}

/// Beyaz bölüm. İç içe konmaz.
class Bolum extends StatelessWidget {
  const Bolum({super.key, this.baslik, this.sag, required this.children, this.bosluk});
  final String? baslik;
  final Widget? sag;
  final List<Widget> children;
  final EdgeInsets? bosluk;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (baslik != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              children: [
                Expanded(child: Text(baslik!, style: Yazi.guclu)),
                ?sag,
              ],
            ),
          ),
        Material(
          color: Renk.yuzey,
          clipBehavior: Clip.antiAlias,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: const BorderSide(color: Renk.cizgi),
          ),
          child: Padding(
            padding: bosluk ?? EdgeInsets.zero,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: children,
            ),
          ),
        ),
      ],
    ),
  );
}

/// Ad solda, değer sağda; sığmazsa alt satıra iner.
class AdDeger extends StatelessWidget {
  const AdDeger(this.ad, this.deger, {super.key, this.alt, this.stil, this.dokun, this.son});
  final String ad;
  final String deger;
  final String? alt;
  final TextStyle? stil;
  final VoidCallback? dokun;
  final Widget? son;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: dokun,
    child: ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 48),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        child: Row(
          children: [
            Expanded(
              child: Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 12,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(ad, style: Yazi.govde),
                      if (alt != null) Text(alt!, style: Yazi.kucuk),
                    ],
                  ),
                  Text(
                    deger,
                    style: stil ?? Yazi.govde.copyWith(fontWeight: FontWeight.w600),
                  ),
                ],
              ),
            ),
            if (son != null) ...[const SizedBox(width: 4), son!],
            if (dokun != null && son == null)
              const Padding(
                padding: EdgeInsets.only(left: 6),
                child: Icon(Icons.chevron_right, color: Renk.ikincil, size: 20),
              ),
          ],
        ),
      ),
    ),
  );
}

/// Kâr ve zarar: işaret ve renk birlikte.
class KarYazisi extends StatelessWidget {
  const KarYazisi(this.kurus, {super.key, this.stil, this.renk});
  final int kurus;
  final TextStyle? stil;
  final Color? renk;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    duration: MediaQuery.disableAnimationsOf(context) ? Duration.zero : sureKisa,
    tween: Tween(end: kurus.toDouble()),
    builder: (_, v, _) {
      // Ara kareler tam liraya yuvarlanır, son kare kuruşu kuruşuna yazılır.
      final k = v == kurus ? kurus : (v / 100).round() * 100;
      return Text(
        paraIsaretli(k),
        style: (stil ?? Yazi.guclu).copyWith(
          color: renk ?? (kurus < 0 ? Renk.hata : Renk.ana),
        ),
      );
    },
  );
}

class BosHal extends StatelessWidget {
  const BosHal({super.key, required this.yazi, this.dugme, this.islem});
  final String yazi;
  final String? dugme;
  final VoidCallback? islem;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 40),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(yazi, style: Yazi.ikincil, textAlign: TextAlign.center),
        if (dugme != null) ...[
          const SizedBox(height: 16),
          OutlinedButton(onPressed: islem, child: Text(dugme!)),
        ],
      ],
    ),
  );
}

/// H-5 açıkken gizli bilgi olan sayfanın yerine gelir. Müşteri de okuyabileceği
/// için neyin gizlendiğini yazmaz.
class MusteriGorunumu extends StatelessWidget {
  const MusteriGorunumu({super.key});
  @override
  Widget build(BuildContext context) => BosHal(
    yazi: 'Müşteri görünümü açık.',
    dugme: 'Kapat',
    islem: () => Kapsam.oku(context).ayarlar.musteriYanimda = false,
  );
}

class HataKutusu extends StatelessWidget {
  const HataKutusu(this.yazi, {super.key, this.dugme, this.islem});
  final String yazi;
  final String? dugme;
  final VoidCallback? islem;

  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: true,
    child: Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Renk.yuzey,
        border: Border.all(color: Renk.hata),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(yazi, style: Yazi.govde.copyWith(color: Renk.hata)),
          if (dugme != null) TextButton(onPressed: islem, child: Text(dugme!)),
        ],
      ),
    ),
  );
}

/// Alttan açılan küçük form.
Future<T?> altSayfa<T>(BuildContext c, String baslik, WidgetBuilder icerik) {
  klavyeKapat();
  return showModalBottomSheet<T>(
      context: c,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (c) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(c).bottom),
        child: SafeArea(
          top: false,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(baslik, style: Yazi.baslik),
                const SizedBox(height: 16),
                icerik(c),
              ],
            ),
          ),
        ),
      ),
    );
}

/// Geri dönüşü zor işlerden önce sorar.
Future<bool> onayla(
  BuildContext c, {
  required String baslik,
  required String yazi,
  required String dugme,
  bool tehlikeli = false,
}) async =>
    await altSayfa<bool>(
      c,
      baslik,
      (c) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(yazi, style: Yazi.govde),
          const SizedBox(height: 20),
          FilledButton(
            style: tehlikeli
                ? FilledButton.styleFrom(backgroundColor: Renk.hata)
                : null,
            onPressed: () => Navigator.pop(c, true),
            child: Text(dugme),
          ),
          TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: const Text('Vazgeç'),
          ),
        ],
      ),
    ) ??
    false;

/// Tek seçimli düğme sırası; dar ekranda alta iner.
class Secim<T> extends StatelessWidget {
  const Secim({super.key, required this.secenekler, required this.secili, required this.sec});
  final Map<T, String> secenekler;
  final T? secili;
  final ValueChanged<T> sec;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 8,
    children: [
      for (final MapEntry(:key, :value) in secenekler.entries)
        ChoiceChip(
          label: Text(value),
          labelStyle: Yazi.govde.copyWith(
            color: key == secili ? Renk.yuzey : Renk.murekkep,
          ),
          selected: key == secili,
          onSelected: (_) => sec(key),
        ),
    ],
  );
}
