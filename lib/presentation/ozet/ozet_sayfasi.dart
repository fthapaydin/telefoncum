import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/bicim.dart';
import '../../core/tema.dart';
import '../../data/tablo.dart';
import '../../domain/hesap.dart';
import '../../domain/kayitlar.dart';
import '../ortak/dosya.dart';
import '../ortak/kapsam.dart';
import '../ortak/parcalar.dart';
import '../stok/cihaz_sayfasi.dart';
import '../stok/stok_sayfasi.dart';
import '../veresiye/kisi_sayfasi.dart';

class OzetSayfasi extends StatefulWidget {
  const OzetSayfasi({super.key, required this.sekmeAc});
  final void Function(int sekme, {StokSuzgec? suzgec}) sekmeAc;
  @override
  State<OzetSayfasi> createState() => _OzetSayfasiState();
}

class _OzetSayfasiState extends State<OzetSayfasi> {
  int _geri = 0;

  @override
  Widget build(BuildContext context) {
    final k = Kapsam.of(context);
    final d = k.defter;
    final gizli = k.ayarlar.musteriYanimda;
    final simdi = d.saat();
    final o = d.ozet(DateTime(simdi.year, simdi.month - _geri));
    final zemin = !gizli && o.netKar < 0 ? Renk.hata : Renk.ana;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(statusBarColor: Colors.transparent),
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          _Tepe(
            zemin: zemin,
            ozet: o,
            gizli: gizli,
            onceki: () => setState(() => _geri++),
            sonraki: _geri == 0 ? null : () => setState(() => _geri--),
          ),
          if (gizli)
            const MusteriGorunumu()
          else ...[
            const SizedBox(height: 16),
            _durum(context, k),
            ..._bakilacaklar(context, k),
            _sonSatislar(context, o),
          ],
        ],
      ),
    );
  }

  Widget _durum(BuildContext context, Kapsam k) {
    final d = k.defter;
    final alacak = d.alacaklar.fold(0, (a, x) => a + x.kalan);
    return Bolum(
      children: [
        AdDeger(
          'Stoktaki para',
          para(d.stoktakiPara),
          alt: '${d.stok.length} cihaz, masraflarla',
          stil: Yazi.guclu,
          dokun: () => widget.sekmeAc(1, suzgec: StokSuzgec.tumu),
        ),
        const Divider(),
        AdDeger(
          'Alacak',
          para(alacak),
          alt: '${d.alacaklar.length} kişi',
          stil: Yazi.guclu,
          dokun: () => widget.sekmeAc(2),
        ),
      ],
    );
  }

  List<Widget> _bakilacaklar(BuildContext context, Kapsam k) {
    final d = k.defter;
    final bugun = gunBasi(d.saat());
    final geciken = [
      for (final a in d.alacaklar)
        if (a.vade != null && a.vade!.isBefore(bugun)) a,
    ];
    final bekleyen = d.stok.where(d.bekliyor).length;
    final fiyatsiz = d.stok.where((c) => c.etiket == null).toList();
    if (geciken.isEmpty && bekleyen == 0 && fiyatsiz.isEmpty) return const [];
    final satirlar = <Widget>[
      for (final a in geciken.take(3))
        AdDeger(
          a.kisi.ad,
          para(a.kalan),
          alt: 'Ödeme günü ${gunFarki(a.vade!, bugun)} gün geçti',
          stil: Yazi.govde.copyWith(color: Renk.hata, fontWeight: FontWeight.w600),
          dokun: () => git(context, KisiSayfasi(a.kisi.id)),
        ),
      if (bekleyen > 0)
        AdDeger(
          '30 günden uzun bekleyen',
          '$bekleyen cihaz',
          dokun: () => widget.sekmeAc(1, suzgec: StokSuzgec.bekleyen),
        ),
      if (fiyatsiz.isNotEmpty)
        AdDeger(
          'Fiyatı yazılmamış',
          '${fiyatsiz.length} cihaz',
          dokun: fiyatsiz.length == 1
              ? () => git(context, CihazSayfasi(fiyatsiz.single.id))
              : () => widget.sekmeAc(1, suzgec: StokSuzgec.fiyatsiz),
        ),
    ];
    return [
      Bolum(
        baslik: 'Bakılacaklar',
        children: [
          for (final (i, s) in satirlar.indexed) ...[if (i > 0) const Divider(), s],
        ],
      ),
    ];
  }

  Widget _sonSatislar(BuildContext context, AyOzeti o) => Bolum(
    baslik: '${aylar[o.ay.month - 1]} satışları',
    sag: o.satislar.length <= 3
        ? null
        : TextButton(
            onPressed: () => git(context, AySayfasi(o.ay, AyListesi.satis)),
            child: const Text('Tümü'),
          ),
    children: o.satislar.isEmpty
        ? const [BosHal(yazi: 'Bu ay satış yok.')]
        : [
            for (final (i, c) in o.satislar.take(3).indexed) ...[
              if (i > 0) const Divider(),
              SatisSatiri(c),
            ],
          ],
  );
}

class _Tepe extends StatelessWidget {
  const _Tepe({
    required this.zemin,
    required this.ozet,
    required this.gizli,
    required this.onceki,
    required this.sonraki,
  });
  final Color zemin;
  final AyOzeti ozet;
  final bool gizli;
  final VoidCallback onceki;
  final VoidCallback? sonraki;

  @override
  Widget build(BuildContext context) {
    final k = Kapsam.of(context);
    final beyaz = Yazi.govde.copyWith(color: Renk.yuzey);
    Widget sayi(int n, String ad, AyListesi l) => TextButton(
      style: TextButton.styleFrom(
        foregroundColor: Renk.yuzey,
        padding: const EdgeInsets.symmetric(horizontal: 8),
      ),
      onPressed: () => git(context, AySayfasi(ozet.ay, l)),
      child: Text('$n $ad', style: const TextStyle(
        decoration: TextDecoration.underline,
        decorationColor: Renk.yuzey,
      )),
    );
    return AnimatedContainer(
      duration: sureKisa,
      color: zemin,
      padding: EdgeInsets.fromLTRB(
        16,
        MediaQuery.paddingOf(context).top + 8,
        8,
        gizli ? 12 : 10,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 8,
                  children: [
                    Text(
                      k.defter.dukkan?.ad ?? '',
                      style: Yazi.guclu.copyWith(color: Renk.yuzey),
                    ),
                    if (k.ornek)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                        decoration: BoxDecoration(
                          border: Border.all(color: Renk.yuzey),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text('ÖRNEK', style: Yazi.kucuk.copyWith(color: Renk.yuzey)),
                      ),
                  ],
                ),
              ),
              const MusteriDugmesi(renk: Renk.yuzey),
            ],
          ),
          if (!gizli) ...[
            Row(
              children: [
                Transform.translate(
                  offset: const Offset(-12, 0),
                  child: IconButton(
                    tooltip: 'Önceki ay',
                    onPressed: onceki,
                    icon: const Icon(Icons.chevron_left, color: Renk.yuzey),
                  ),
                ),
                Flexible(
                  child: Transform.translate(
                    offset: const Offset(-12, 0),
                    child: Text(
                      '${aylar[ozet.ay.month - 1]}'
                      '${ozet.ay.year == k.defter.saat().year ? '' : ' ${ozet.ay.year}'} net kâr',
                      style: beyaz,
                    ),
                  ),
                ),
                if (sonraki != null)
                  IconButton(
                    tooltip: 'Sonraki ay',
                    onPressed: sonraki,
                    icon: const Icon(Icons.chevron_right, color: Renk.yuzey),
                  ),
              ],
            ),
            InkWell(
              onTap: () => git(context, AySayfasi(ozet.ay, AyListesi.satis)),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: KarYazisi(
                  ozet.netKar,
                  stil: Yazi.buyuk.copyWith(fontSize: 30),
                  renk: Renk.yuzey,
                ),
              ),
            ),
            Transform.translate(
              offset: const Offset(-8, 0),
              child: Wrap(
                children: [
                  sayi(ozet.satislar.length, 'satış', AyListesi.satis),
                  sayi(ozet.alislar.length, 'alış', AyListesi.alis),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// H-5: tek dokunuşla müşteri görünümü.
class MusteriDugmesi extends StatelessWidget {
  const MusteriDugmesi({super.key, this.renk = Renk.murekkep});
  final Color renk;

  @override
  Widget build(BuildContext context) {
    final a = Kapsam.of(context).ayarlar;
    return IconButton(
      tooltip: a.musteriYanimda ? 'Müşteri görünümünü kapat' : 'Müşteri yanımda',
      onPressed: () {
        HapticFeedback.selectionClick();
        a.musteriYanimda = !a.musteriYanimda;
      },
      icon: Icon(
        a.musteriYanimda ? Icons.visibility_off_outlined : Icons.visibility_outlined,
        color: renk,
      ),
    );
  }
}

class SatisSatiri extends StatelessWidget {
  const SatisSatiri(this.c, {super.key});
  final Cihaz c;
  @override
  Widget build(BuildContext context) => AdDeger(
    c.baslik,
    paraIsaretli(c.kar),
    alt: '${tarihYaz(c.satis!.tarih, simdi: Kapsam.of(context).defter.saat())} · ${para(c.satis!.fiyat)}',
    stil: Yazi.guclu.copyWith(color: c.kar < 0 ? Renk.hata : Renk.ana),
    dokun: () => git(context, CihazSayfasi(c.id)),
  );
}

enum AyListesi { satis, alis }

/// Özetteki sayının hangi kayıtlardan çıktığını gösterir (O-1).
class AySayfasi extends StatelessWidget {
  const AySayfasi(this.ay, this.liste, {super.key});
  final DateTime ay;
  final AyListesi liste;

  @override
  Widget build(BuildContext context) {
    final k = Kapsam.of(context);
    final o = k.defter.ozet(ay);
    final satis = liste == AyListesi.satis;
    final kayitlar = satis ? o.satislar : o.alislar;
    return Scaffold(
      appBar: AppBar(
        title: Text('${aylar[ay.month - 1]} ${ay.year} ${satis ? 'satışları' : 'alışları'}'),
        actions: const [MusteriDugmesi()],
      ),
      body: k.ayarlar.musteriYanimda
          ? const MusteriGorunumu()
          : ListView(
              padding: const EdgeInsets.only(top: 8),
              children: [
                Bolum(
                  children: satis
                      ? [
                          AdDeger('Satış', para(o.satisToplam)),
                          AdDeger(
                            'Alış fiyatları',
                            '− ${para(o.satislar.fold(0, (a, c) => a + c.alis))}',
                          ),
                          AdDeger('Masraf', '− ${para(o.masrafToplam)}'),
                          const Divider(),
                          AdDeger(
                            'Net kâr',
                            paraIsaretli(o.netKar),
                            stil: Yazi.baslik.copyWith(
                              color: o.netKar < 0 ? Renk.hata : Renk.ana,
                            ),
                          ),
                        ]
                      : [AdDeger('Alışa verilen', para(o.alisToplam), stil: Yazi.baslik)],
                ),
                if (kayitlar.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
                    child: OutlinedButton.icon(
                      icon: const Icon(Icons.table_chart_outlined, size: 20),
                      label: const Text('Excel tablosu olarak gönder'),
                      onPressed: () => dosyaPaylas(
                        context,
                        '${satis ? 'satislar' : 'alislar'}-${ayKodu(ay)}.csv',
                        'text/csv',
                        csvYaz(cihazTablosu(kayitlar)),
                      ),
                    ),
                  ),
                Bolum(
                  children: kayitlar.isEmpty
                      ? [BosHal(yazi: satis ? 'Bu ay satış yok.' : 'Bu ay alış yok.')]
                      : [
                          for (final (i, c) in kayitlar.indexed) ...[
                            if (i > 0) const Divider(),
                            if (satis)
                              SatisSatiri(c)
                            else
                              AdDeger(
                                c.baslik,
                                para(c.alis),
                                alt: '${tarihYaz(c.alisTarih, simdi: k.defter.saat())}'
                                    '${c.takasSatisId == null ? '' : ' · takasla geldi'}',
                                dokun: () => git(context, CihazSayfasi(c.id)),
                              ),
                          ],
                        ],
                ),
              ],
            ),
    );
  }
}
