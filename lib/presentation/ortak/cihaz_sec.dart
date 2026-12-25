import 'package:material_ui/material_ui.dart';

import '../../core/katalog.dart';
import '../../core/kurallar/sinirlar.dart';
import '../../core/tema.dart';
import 'alanlar.dart';
import 'kapsam.dart';
import 'parcalar.dart';

/// Model: listeden seçilir ya da elle yazılır (A-9).
class ModelAlani extends StatefulWidget {
  const ModelAlani({
    super.key,
    this.ad = 'Model',
    required this.kontrol,
    required this.degisti,
    this.hata,
    this.ilkTur = CihazTuru.telefon,
  });
  final String ad;
  final TextEditingController kontrol;
  final ValueChanged<String> degisti;
  final String? hata;
  final CihazTuru ilkTur;
  @override
  State<ModelAlani> createState() => _ModelAlaniState();
}

class _ModelAlaniState extends State<ModelAlani> {
  final _odak = FocusNode();

  @override
  void initState() {
    super.initState();
    _odak.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _odak.dispose();
    super.dispose();
  }

  void _sec(String m) {
    _odak.unfocus();
    widget.kontrol.text = m;
    widget.degisti(m);
  }

  @override
  Widget build(BuildContext context) {
    final yazilan = widget.kontrol.text.trim();
    final son = Kapsam.of(context).defter.sonModeller;
    final oneri = yazilan.isEmpty
        ? son
        : _odak.hasFocus
        ? {for (final m in modelAra(yazilan)) m.ad}.where((m) => m != yazilan)
        : const <String>[];
    final secim = Wrap(
      spacing: 8,
      children: [
        for (final m in oneri.take(6))
          ActionChip(label: Text(m), onPressed: () => _sec(m)),
      ],
    );
    final dugme = OutlinedButton.icon(
      onPressed: () async {
        final m = await git<String>(context, ModelSecSayfasi(ilkTur: widget.ilkTur));
        if (m != null && mounted) _sec(m);
      },
      icon: const Icon(Icons.list, size: 20),
      label: const Text('Marka ve model listesi'),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Alan(
          ad: widget.ad,
          kontrol: widget.kontrol,
          odak: _odak,
          ipucu: 'Yazın veya listeden seçin',
          enCok: Sinir.adEnCok,
          buyukHarf: TextCapitalization.words,
          hata: widget.hata,
          degisti: widget.degisti,
          bitti: TextInputAction.done,
        ),
        const SizedBox(height: 8),
        // Yazarken öneri kutunun dibinde olsun; boşken önce liste görünsün.
        if (yazilan.isEmpty) ...[
          dugme,
          if (oneri.isNotEmpty) ...[const SizedBox(height: 8), secim],
        ] else ...[
          if (oneri.isNotEmpty) ...[secim, const SizedBox(height: 8)],
          dugme,
        ],
      ],
    );
  }
}

/// Hafıza ve renk: hazır seçenekler, olmazsa "Başka" ile elle.
class OzellikSec extends StatefulWidget {
  const OzellikSec({
    super.key,
    required this.ad,
    required this.secenekler,
    required this.kontrol,
    required this.degisti,
    this.enCok = 20,
  });
  final String ad;
  final List<String> secenekler;
  final TextEditingController kontrol;
  final ValueChanged<String> degisti;
  final int enCok;
  @override
  State<OzellikSec> createState() => _OzellikSecState();
}

class _OzellikSecState extends State<OzellikSec> {
  bool _elle = false;

  void _yaz(String s, {bool elle = false}) {
    setState(() => _elle = elle);
    widget.kontrol.text = s;
    widget.degisti(s);
  }

  @override
  Widget build(BuildContext context) {
    final deger = widget.kontrol.text;
    final elle = _elle || (deger.isNotEmpty && !widget.secenekler.contains(deger));
    const baska = 'Başka';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(widget.ad, style: Yazi.govde.copyWith(fontWeight: FontWeight.w500)),
        const SizedBox(height: 4),
        Secim(
          secenekler: {for (final s in widget.secenekler) s: s, baska: baska},
          secili: elle ? baska : deger,
          sec: (s) => s == baska
              ? _yaz('', elle: !elle)
              : _yaz(s == deger && !elle ? '' : s),
        ),
        if (elle) ...[
          const SizedBox(height: 8),
          Alan(
            ad: '${widget.ad} (elle)',
            kontrol: widget.kontrol,
            enCok: widget.enCok,
            buyukHarf: TextCapitalization.sentences,
            // Yazarken hazır bir seçeneğe denk gelirse kutu kapanmasın.
            degisti: (s) => _yazildi(s),
            bitti: TextInputAction.done,
          ),
        ],
      ],
    );
  }

  void _yazildi(String s) {
    setState(() => _elle = true);
    widget.degisti(s);
  }
}

/// Önce marka, sonra model. Arama bütün markalarda çalışır.
class ModelSecSayfasi extends StatefulWidget {
  const ModelSecSayfasi({super.key, this.ilkTur = CihazTuru.telefon});
  final CihazTuru ilkTur;
  @override
  State<ModelSecSayfasi> createState() => _ModelSecSayfasiState();
}

class _ModelSecSayfasiState extends State<ModelSecSayfasi> {
  final _ara = TextEditingController();
  final _odak = FocusNode();
  late CihazTuru _tur = widget.ilkTur;
  String? _marka;

  @override
  void dispose() {
    _ara.dispose();
    _odak.dispose();
    super.dispose();
  }

  String get _aranan => _ara.text.trim();

  void _geri() => setState(() {
    if (_ara.text.isNotEmpty) {
      _ara.clear();
    } else {
      _marka = null;
    }
  });

  void _elle() {
    setState(() => _ara.text = _marka == null ? '' : '$_marka ');
    _odak.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    final kok = _marka == null && _ara.text.isEmpty;
    return PopScope(
      canPop: kok,
      onPopInvokedWithResult: (gitti, _) {
        if (!gitti) _geri();
      },
      child: Scaffold(
        appBar: AppBar(title: Text(_aranan.isEmpty ? _marka ?? 'Cihaz seçin' : 'Cihaz seçin')),
        body: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
              child: TextField(
                controller: _ara,
                focusNode: _odak,
                onChanged: (_) => setState(() {}),
                textInputAction: TextInputAction.search,
                textCapitalization: TextCapitalization.words,
                decoration: InputDecoration(
                  hintText: 'Model arayın veya yazın',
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
            if (_aranan.isEmpty)
              Align(
                alignment: Alignment.centerLeft,
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Secim(
                    secenekler: {for (final t in CihazTuru.values) t: t.ad},
                    secili: _tur,
                    sec: (t) => setState(() {
                      _tur = t;
                      if (_marka != null && _modeller(_marka!).isEmpty) _marka = null;
                    }),
                  ),
                ),
              ),
            const SizedBox(height: 4),
            Expanded(
              child: Material(
                color: Renk.yuzey,
                child: _aranan.isNotEmpty
                    ? _sonuclar()
                    : _marka == null
                    ? _markalar()
                    : _markaninModelleri(_marka!),
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<KatalogModel> _modeller(String marka) =>
      katalog.where((m) => m.marka == marka && m.tur == _tur).toList();

  Widget _liste(Object anahtar, List<Widget> satirlar) => ListView.separated(
    key: ValueKey(anahtar),
    padding: EdgeInsets.only(bottom: MediaQuery.paddingOf(context).bottom),
    itemCount: satirlar.length,
    separatorBuilder: (_, _) => const Divider(indent: 16),
    itemBuilder: (_, i) => satirlar[i],
  );

  Widget _markalar() => _liste(('marka', _tur), [
    for (final m in markalar)
      if (_modeller(m).length case final n when n > 0)
        ListTile(
          title: Text(m, style: Yazi.govde),
          trailing: Text('$n', style: Yazi.kucuk),
          onTap: () => setState(() => _marka = m),
        ),
    _elleSatiri(),
  ]);

  Widget _markaninModelleri(String marka) => _liste((marka, _tur), [
    for (final m in _modeller(marka)) _model(m),
    _elleSatiri(),
  ]);

  Widget _sonuclar() {
    final l = modelAra(_aranan);
    final ayni = l.any((m) => aramaBicimi(m.ad) == aramaBicimi(_aranan));
    return _liste('ara', [
      // Listede birebir yoksa yazılanı kullanmak en üstte durur.
      if (!ayni && _aranan.length >= 2)
        ListTile(
          leading: const Icon(Icons.edit_outlined, color: Renk.ana),
          title: Text('"$_aranan" olarak yaz', style: Yazi.govde),
          onTap: () => _bitir(_aranan),
        ),
      for (final m in l) _model(m, turuyle: true),
    ]);
  }

  Widget _model(KatalogModel m, {bool turuyle = false}) => ListTile(
    title: Text(m.ad, style: Yazi.govde),
    subtitle: turuyle && m.tur != CihazTuru.telefon ? Text(m.tur.ad, style: Yazi.kucuk) : null,
    onTap: () => _bitir(m.ad),
  );

  Widget _elleSatiri() => ListTile(
    leading: const Icon(Icons.edit_outlined, color: Renk.ana),
    title: Text('Listede yok, elle yazacağım', style: Yazi.govde),
    onTap: _elle,
  );

  void _bitir(String ad) => Navigator.pop(
    context,
    ad.length > Sinir.adEnCok ? ad.substring(0, Sinir.adEnCok).trim() : ad,
  );
}
