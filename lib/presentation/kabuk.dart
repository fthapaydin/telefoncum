import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../core/tema.dart';
import 'alis/alis_sayfasi.dart';
import 'dukkanim/dukkanim_sayfasi.dart';
import 'ortak/parcalar.dart';
import 'ozet/ozet_sayfasi.dart';
import 'stok/stok_sayfasi.dart';
import 'veresiye/veresiye_sayfasi.dart';

/// Alt çubuk: Özet · Stok · + Alış · Veresiye · Dükkânım
class Kabuk extends StatefulWidget {
  const Kabuk({super.key});
  @override
  State<Kabuk> createState() => KabukState();
}

class KabukState extends State<Kabuk> {
  int _sekme = 0;
  StokSuzgec _suzgec = StokSuzgec.tumu;

  void ac(int sekme, {StokSuzgec? suzgec}) => setState(() {
    _sekme = sekme;
    if (suzgec != null) _suzgec = suzgec;
  });

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: _sekme == 0,
    onPopInvokedWithResult: (gitti, _) {
      if (!gitti) ac(0);
    },
    child: Scaffold(
      // Özet kendi koyu başlığı için beyaz yazı ister; diğer sekmelerde saat ve
      // pil açık zeminde okunmalı.
      body: AnnotatedRegion(
        value: SystemUiOverlayStyle.dark.copyWith(statusBarColor: Colors.transparent),
        child: IndexedStack(
          index: _sekme,
          children: [
            OzetSayfasi(sekmeAc: ac),
            StokSayfasi(suzgec: _suzgec, suzgecSec: (s) => setState(() => _suzgec = s)),
            const VeresiyeSayfasi(),
            const DukkanimSayfasi(),
          ],
        ),
      ),
      bottomNavigationBar: _cubuk(),
    ),
  );

  Widget _cubuk() => DecoratedBox(
    decoration: const BoxDecoration(
      color: Renk.yuzey,
      border: Border(top: BorderSide(color: Renk.cizgi)),
    ),
    child: SafeArea(
      top: false,
      child: MediaQuery.withClampedTextScaling(
        maxScaleFactor: 1.4,
        child: Material(
          type: MaterialType.transparency,
          child: Row(
            children: [
              _dugme(0, 'Özet', Icons.insert_chart_outlined),
              _dugme(1, 'Stok', Icons.smartphone),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 2),
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      minimumSize: const Size(48, 48),
                    ),
                    onPressed: () => git(context, const AlisSayfasi()),
                    child: const FittedBox(child: Text('+ Alış')),
                  ),
                ),
              ),
              _dugme(2, 'Veresiye', Icons.menu_book_outlined),
              _dugme(3, 'Dükkânım', Icons.storefront_outlined),
            ],
          ),
        ),
      ),
    ),
  );

  Widget _dugme(int i, String ad, IconData simge) {
    final secili = i == _sekme;
    final renk = secili ? Renk.ana : Renk.ikincil;
    return Expanded(
      child: Semantics(
        selected: secili,
        button: true,
        child: InkWell(
          onTap: () => ac(i),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 64),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(simge, color: renk, size: 24),
                const SizedBox(height: 2),
                FittedBox(
                  child: Text(
                    ' $ad ',
                    style: Yazi.kucuk.copyWith(
                      color: renk,
                      fontWeight: secili ? FontWeight.w600 : FontWeight.w400,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
