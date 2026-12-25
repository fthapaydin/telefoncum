import 'package:material_ui/material_ui.dart';

import '../../core/bicim.dart';
import '../../core/katalog.dart';
import '../../core/tema.dart';
import '../../data/defter.dart';
import '../../domain/kayitlar.dart';
import '../alis/alis_sayfasi.dart';
import '../ortak/etiket.dart';
import '../ortak/fotograflar.dart';
import '../ortak/kapsam.dart';
import '../ortak/parcalar.dart';
import '../ozet/ozet_sayfasi.dart';
import 'cihaz_sayfasi.dart';

enum StokSuzgec { tumu, bekleyen, fiyatsiz, satilan }

bool aramayaUyar(Cihaz c, String aranan) {
  final parcalar = aramaBicimi(aranan).split(' ').where((s) => s.isNotEmpty);
  final metin = aramaBicimi('${c.baslik} ${c.renk ?? ''} ${c.kimlik}');
  return parcalar.every(metin.contains);
}

class StokSayfasi extends StatefulWidget {
  const StokSayfasi({super.key, required this.suzgec, required this.suzgecSec});
  final StokSuzgec suzgec;
  final ValueChanged<StokSuzgec> suzgecSec;
  @override
  State<StokSayfasi> createState() => _StokSayfasiState();
}

class _StokSayfasiState extends State<StokSayfasi> {
  final _ara = TextEditingController();

  @override
  void dispose() {
    _ara.dispose();
    super.dispose();
  }

  List<Cihaz> _liste(Defter d, StokSuzgec s) => switch (s) {
    StokSuzgec.tumu => d.stok,
    StokSuzgec.bekleyen => d.stok.where(d.bekliyor).toList().reversed.toList(),
    StokSuzgec.fiyatsiz => d.stok.where((c) => c.etiket == null).toList(),
    StokSuzgec.satilan =>
      d.cihazlar.where((c) => c.satildi && c.silindi == null).toList()
        ..sort((a, b) => b.satis!.tarih.compareTo(a.satis!.tarih)),
  };

  @override
  Widget build(BuildContext context) {
    final k = Kapsam.of(context);
    final d = k.defter;
    final gizli = k.ayarlar.musteriYanimda;
    // Bekleme süresi ve satılanlar müşteriye pazarlık kozu verir.
    final suzgec = gizli ? StokSuzgec.tumu : widget.suzgec;
    final hepsi = _liste(d, suzgec);
    final liste = _ara.text.trim().isEmpty
        ? hepsi
        : hepsi.where((c) => aramayaUyar(c, _ara.text)).toList();
    final fotolu = liste.any((c) => d.fotolari(c.id).isNotEmpty);
    final yatay = MediaQuery.textScalerOf(context).scale(1) < 1.4;

    return SafeArea(
      bottom: false,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 4, 8),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _ara,
                    onChanged: (_) => setState(() {}),
                    textInputAction: TextInputAction.search,
                    decoration: InputDecoration(
                      hintText: 'Model veya IMEI son 4 hane',
                      prefixIcon: const Icon(Icons.search, color: Renk.ikincil),
                      suffixIcon: _ara.text.isEmpty
                          ? null
                          : IconButton(
                              tooltip: 'Aramayı temizle',
                              icon: const Icon(Icons.close),
                              onPressed: () => setState(_ara.clear),
                            ),
                    ),
                  ),
                ),
                const MusteriDugmesi(),
              ],
            ),
          ),
          if (!gizli)
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Secim(
                secenekler: {
                  StokSuzgec.tumu: 'Stokta ${d.stok.length}',
                  StokSuzgec.bekleyen: '30+ gün ${d.stok.where(d.bekliyor).length}',
                  StokSuzgec.fiyatsiz: 'Fiyatsız',
                  StokSuzgec.satilan: 'Satılan',
                },
                secili: suzgec,
                sec: widget.suzgecSec,
              ),
            ),
          const SizedBox(height: 8),
          Expanded(
            child: ColoredBox(
              color: Renk.yuzey,
              child: liste.isEmpty
                  ? Align(alignment: Alignment.topCenter, child: _bosHal(context, d, suzgec))
                  : ListView.separated(
                      // Süzgeç değişince liste baştan başlar.
                      key: ValueKey(suzgec),
                      padding: EdgeInsets.zero,
                      itemCount: liste.length,
                      separatorBuilder: (_, _) => const Divider(indent: 16),
                      itemBuilder: (_, i) =>
                          _Satir(
                            liste[i],
                            key: ValueKey(liste[i].id),
                            gizli: gizli,
                            yatay: yatay,
                            fotolu: fotolu,
                          ),
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _bosHal(BuildContext context, Defter d, StokSuzgec s) {
    if (_ara.text.trim().isNotEmpty) {
      return BosHal(
        yazi: '"${_ara.text.trim()}" bulunamadı.',
        dugme: 'Aramayı temizle',
        islem: () => setState(_ara.clear),
      );
    }
    return switch (s) {
      StokSuzgec.tumu => BosHal(
        yazi: 'Stokta telefon yok.',
        dugme: 'Alış ekle',
        islem: () => git(context, const AlisSayfasi()),
      ),
      StokSuzgec.bekleyen => const BosHal(yazi: '30 günden uzun bekleyen telefon yok.'),
      StokSuzgec.fiyatsiz => const BosHal(yazi: 'Bütün telefonların fiyatı yazılı.'),
      StokSuzgec.satilan => const BosHal(yazi: 'Henüz satış yok.'),
    };
  }
}

class _Satir extends StatelessWidget {
  const _Satir(
    this.c, {
    super.key,
    required this.gizli,
    required this.yatay,
    required this.fotolu,
  });
  final Cihaz c;
  final bool gizli;
  final bool yatay;

  /// Listede fotoğraflı cihaz varsa hepsi aynı hizada başlar.
  final bool fotolu;

  @override
  Widget build(BuildContext context) {
    final d = Kapsam.of(context).defter;
    final gun = d.stokGunu(c);
    final uzun = c.stokta && d.bekliyor(c);
    final ayrinti = [
      ?c.renk,
      if (c.pil != null) 'Pil\u00A0%${c.pil}',
      if (c.satildi) '${kacGun(c.satis!.tarih, d.saat())} satıldı',
      if (c.stokta && !gizli && !uzun) gun == 0 ? 'bugün alındı' : '$gun\u00A0gün',
    ].join(' · ');
    final yazi = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(c.baslik, style: Yazi.guclu),
        if (ayrinti.isNotEmpty) Text(ayrinti, style: Yazi.kucuk),
        if (uzun && !gizli)
          Text(
            '$gun gündür bekliyor',
            style: Yazi.kucuk.copyWith(color: Renk.hata, fontWeight: FontWeight.w600),
          ),
      ],
    );
    final sol = !fotolu
        ? yazi
        : Row(
            children: [
              KucukFoto(d.fotolari(c.id).firstOrNull, boyut: 48),
              const SizedBox(width: 12),
              Expanded(child: yazi),
            ],
          );
    final fiyat = c.satildi
        ? Text(para(c.satis!.fiyat), style: Yazi.guclu)
        : c.etiket == null
        ? const FiyatYok()
        : FiyatEtiketi(c.etiket!);
    return InkWell(
      onTap: () => git(context, CihazSayfasi(c.id)),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: yatay
            ? Row(children: [Expanded(child: sol), const SizedBox(width: 12), fiyat])
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [sol, const SizedBox(height: 8), fiyat],
              ),
      ),
    );
  }
}
