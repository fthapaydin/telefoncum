import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

import '../../core/bicim.dart';
import '../../core/katalog.dart';
import '../../core/kurallar/denetim.dart';
import '../../core/kurallar/sinirlar.dart';
import '../../core/tema.dart';
import '../../data/depo.dart';
import '../../domain/hesap.dart';
import '../../domain/kayitlar.dart';
import '../alis/tutanak_paylas.dart';
import '../ortak/alanlar.dart';
import '../ortak/cihaz_sec.dart';
import '../ortak/etiket.dart';
import '../ortak/fotograflar.dart';
import '../ortak/kapsam.dart';
import '../ortak/parcalar.dart';
import '../ozet/ozet_sayfasi.dart';
import '../satis/satis_sayfasi.dart';
import '../veresiye/kisi_sayfasi.dart';

class CihazSayfasi extends StatelessWidget {
  const CihazSayfasi(this.id, {super.key});
  final String id;

  @override
  Widget build(BuildContext context) {
    final k = Kapsam.of(context);
    final d = k.defter;
    final c = d.cihaz(id);
    if (c == null) {
      return Scaffold(appBar: AppBar(), body: const BosHal(yazi: 'Bu kayıt silinmiş.'));
    }
    final gizli = k.ayarlar.musteriYanimda;
    final gecmis = d.gecmisi(c.kimlik, haric: c.id);

    return Scaffold(
      appBar: AppBar(
        actions: [
          const MusteriDugmesi(),
          if (!gizli)
            PopupMenuButton<VoidCallback>(
              tooltip: 'Diğer işlemler',
              color: Renk.yuzey,
              onSelected: (f) => f(),
              itemBuilder: (_) => [
                PopupMenuItem(
                  value: () => git(context, CihazDuzeltSayfasi(c.id)),
                  child: const Text('Bilgileri düzelt'),
                ),
                if (c.stokta)
                  PopupMenuItem(
                    value: () => _sil(context, c),
                    child: const Text('Kaydı sil'),
                  ),
              ],
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 16),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(c.baslik, style: Yazi.baslik),
                const SizedBox(height: 2),
                Text(
                  [
                    ?c.renk,
                    if (c.pil != null) 'Pil sağlığı %${c.pil}',
                    if (c.stokta && !gizli)
                      d.stokGunu(c) == 0 ? 'bugün alındı' : '${d.stokGunu(c)} gündür stokta',
                  ].join(' · '),
                  style: Yazi.ikincil,
                ),
                const SizedBox(height: 14),
                if (c.satildi)
                  Text('Satıldı · ${tarihYaz(c.satis!.tarih, simdi: d.saat())}', style: Yazi.guclu)
                else
                  _etiket(context, c, gizli),
                if (!gizli || d.fotolari(c.id).isNotEmpty) ...[
                  const SizedBox(height: 14),
                  FotoSeridi(c.id, salt: gizli),
                ],
              ],
            ),
          ),
          if (!gizli) _hesap(context, c),
          if (c.satis != null && !gizli) _satis(context, c),
          Bolum(
            baslik: 'Bilgiler',
            children: [
              AdDeger(c.imei != null ? 'IMEI' : 'Seri no', c.kimlik),
              if (c.sorgu != null && !gizli) ...[
                const Divider(),
                AdDeger('IMEI sorgusu', c.sorgu!.ad),
              ],
              if (!gizli) ...[
                const Divider(),
                AdDeger('Alış tarihi', '${tarihYaz(c.alisTarih)} ${saatYaz(c.alisTarih)}'),
                if (c.saticiAd.isNotEmpty) ...[
                  const Divider(),
                  AdDeger(
                    c.takasSatisId == null ? 'Satan kişi' : 'Takas eden',
                    c.saticiAd,
                    alt: c.saticiTel.isEmpty ? null : telefonYaz(c.saticiTel),
                  ),
                ],
                if (c.aciklama.isNotEmpty) ...[
                  const Divider(),
                  Padding(
                    padding: const EdgeInsets.all(14),
                    child: Text(c.aciklama, style: Yazi.govde),
                  ),
                ],
                if (c.tutanak) ...[
                  const Divider(),
                  AdDeger(
                    'Alım tutanağı',
                    'Paylaş',
                    alt: 'İmzalı PDF',
                    dokun: () => tutanakPaylas(context, c),
                  ),
                ],
                _GizliSatiri(c.id),
              ],
            ],
          ),
          if (!gizli && (gecmis.isNotEmpty || c.iadeler.isNotEmpty))
            Bolum(
              baslik: 'Geçmişi',
              children: [
                for (final s in c.iadeler.reversed)
                  AdDeger(
                    'İade edildi',
                    para(s.fiyat),
                    alt: '${tarihYaz(s.tarih)} satıldı, ${tarihYaz(s.iadeTarih!)} geri geldi',
                  ),
                for (final g in gecmis)
                  AdDeger(
                    '${tarihYaz(g.alisTarih)} alındı',
                    paraIsaretli(g.kar),
                    alt: g.satildi ? '${tarihYaz(g.satis!.tarih)} satıldı' : null,
                    dokun: () => git(context, CihazSayfasi(g.id)),
                  ),
              ],
            ),
        ],
      ),
      bottomNavigationBar: c.stokta
          ? AltDugme(
              child: FilledButton(
                onPressed: () => git(context, SatisSayfasi(c.id)),
                child: const Text('Sat'),
              ),
            )
          : null,
    );
  }

  Widget _etiket(BuildContext context, Cihaz c, bool gizli) {
    final icerik = c.etiket == null ? const FiyatYok() : FiyatEtiketi(c.etiket!, buyuk: true);
    if (gizli) return icerik;
    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 4,
      children: [
        icerik,
        TextButton(
          onPressed: () => _tutarSor(
            context,
            baslik: 'Etiket fiyatı',
            ilk: c.etiket,
            kaydet: (t) => Kapsam.oku(context).defter.cihazDuzelt(
              c.id,
              (c) => c.degistir(etiket: () => t),
            ),
          ),
          child: Text(c.etiket == null ? 'Fiyat yaz' : 'Değiştir'),
        ),
      ],
    );
  }

  Widget _hesap(BuildContext context, Cihaz c) {
    final fiyat = c.satis?.fiyat ?? c.etiket;
    return Bolum(
      baslik: 'Hesap',
      children: [
        AdDeger('Alış', para(c.alis), alt: c.takasSatisId == null ? null : 'Takas bedeli'),
        for (final m in c.masraflar)
          AdDeger(
            m.ad,
            para(m.tutar),
            alt: tarihYaz(m.tarih, simdi: Kapsam.of(context).defter.saat()),
            son: IconButton(
              tooltip: '${m.ad} masrafını sil',
              icon: const Icon(Icons.close, size: 20, color: Renk.ikincil),
              onPressed: () => _masrafSil(context, c, m),
            ),
          ),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            onPressed: () => masrafEkle(context, c.id),
            icon: const Icon(Icons.add, size: 20),
            label: const Text('Masraf ekle'),
          ),
        ),
        const Divider(),
        Padding(
          padding: const EdgeInsets.all(14),
          child: Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 12,
            children: [
              Text(
                c.satildi
                    ? 'Kâr'
                    : fiyat == null
                    ? 'Bağlanan para'
                    : 'Etiketten satılırsa kâr',
                style: Yazi.govde,
              ),
              if (fiyat == null)
                Text(para(c.maliyet), style: Yazi.baslik)
              else
                KarYazisi(c.karFiyatla(fiyat), stil: Yazi.baslik),
            ],
          ),
        ),
      ],
    );
  }

  Widget _satis(BuildContext context, Cihaz c) {
    final d = Kapsam.of(context).defter;
    final s = c.satis!;
    final takas = d.cihaz(s.takasCihazId);
    final kisi = d.kisi(s.kisiId);
    return Bolum(
      baslik: 'Satış',
      children: [
        AdDeger('Satış fiyatı', para(s.fiyat)),
        if (s.takas > 0)
          AdDeger(
            'Takas',
            para(s.takas),
            alt: takas?.baslik,
            dokun: takas == null ? null : () => git(context, CihazSayfasi(takas.id)),
          ),
        if (s.pesin > 0) AdDeger('Alınan', para(s.pesin), alt: s.odeme.ad),
        if (s.borc > 0) AdDeger('Veresiye', para(s.borc)),
        if (kisi != null) ...[
          const Divider(),
          AdDeger(
            'Müşteri',
            kisi.ad,
            alt: kisi.telefon.isEmpty ? null : telefonYaz(kisi.telefon),
            dokun: d.hareketleri(kisi.id).isEmpty
                ? null
                : () => git(context, KisiSayfasi(kisi.id)),
          ),
        ],
        const Divider(),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton(
            onPressed: () => _iade(context, c),
            child: const Text('İade al'),
          ),
        ),
      ],
    );
  }

  Future<void> _iade(BuildContext context, Cihaz c) async {
    final d = Kapsam.oku(context).defter;
    final o = d.iadeOnizle(c.id);
    final satirlar = [
      'Telefon stoğa döner, bu satışın kârı silinir.',
      if (o.geriVerilecek > 0) 'Müşteriye ${para(o.geriVerilecek)} geri verin.',
      if (o.kapananBorc > 0) 'Kalan ${para(o.kapananBorc)} borcu kapanır.',
      if (o.takasCihaz != null)
        'Takasta aldığınız ${o.takasCihaz!.baslik} stokta kalır. Müşteriye '
            'verirseniz o kaydı silin; geri vermezseniz ${para(c.satis!.takas)} ödeyin.',
    ];
    final tamam = await onayla(
      context,
      baslik: 'İade alınsın mı?',
      yazi: satirlar.join('\n\n'),
      dugme: 'İade al',
    );
    if (!tamam || !context.mounted) return;
    if (await dene(context, () => d.iade(c.id)) && context.mounted) {
      bildir(context, 'İade alındı. Telefon stokta.');
    }
  }

  Future<void> _sil(BuildContext context, Cihaz c) async {
    final d = Kapsam.oku(context).defter;
    final nav = Navigator.of(context);
    if (!await dene(context, () => d.sil(c.id)) || !context.mounted) return;
    bildir(
      context,
      '${c.baslik} silindi. 30 gün çöp kutusunda durur.',
      dugme: 'Geri al',
      islem: () => d.geriAl(c.id).ignore(),
    );
    nav.pop();
  }

  Future<void> _masrafSil(BuildContext context, Cihaz c, Masraf m) async {
    final d = Kapsam.oku(context).defter;
    if (await dene(context, () => d.masrafSil(c.id, m.id)) && context.mounted) {
      bildir(
        context,
        '${m.ad} masrafı silindi.',
        dugme: 'Geri al',
        islem: () => d.masrafEkle(c.id, m.ad, m.tutar).ignore(),
      );
    }
  }
}

/// Kimlik bilgisi varsa gösterir; yalnızca telefondan okunur (A-7).
class _GizliSatiri extends StatefulWidget {
  const _GizliSatiri(this.cihazId);
  final String cihazId;
  @override
  State<_GizliSatiri> createState() => _GizliSatiriState();
}

class _GizliSatiriState extends State<_GizliSatiri> {
  Future<Gizli>? _g;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _g ??= Kapsam.of(context).defter.gizli(widget.cihazId);
  }

  @override
  Widget build(BuildContext context) => FutureBuilder(
    future: _g,
    builder: (context, s) {
      final g = s.data;
      if (g == null || (g.kimlikNo.isEmpty && g.kimlikFoto == null)) {
        return const SizedBox.shrink();
      }
      return Column(
        children: [
          const Divider(),
          AdDeger(
            'Kimlik bilgisi',
            'Göster',
            alt: 'Yalnızca bu telefonda',
            dokun: () => altSayfa<void>(
              context,
              'Kimlik bilgisi',
              (_) => Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (g.kimlikNo.isNotEmpty) AdDeger('T.C. kimlik no', g.kimlikNo),
                  if (g.kimlikFoto case final Uint8List f)
                    ClipRRect(borderRadius: BorderRadius.circular(10), child: Image.memory(f)),
                ],
              ),
            ),
          ),
        ],
      );
    },
  );
}

Future<void> _tutarSor(
  BuildContext context, {
  required String baslik,
  required Future<void> Function(int) kaydet,
  int? ilk,
}) => altSayfa<void>(
  context,
  baslik,
  (_) => TutarFormu(ad: baslik, ilk: ilk, kaydet: (_, t) => kaydet(t)),
);

Future<void> masrafEkle(BuildContext context, String cihazId) {
  final d = Kapsam.oku(context).defter;
  return altSayfa<void>(
    context,
    'Masraf ekle',
    (_) => TutarFormu(
      ad: 'Tutar',
      adlar: const ['Ekran', 'Batarya', 'Arka cam', 'Kargo', 'Komisyon', 'Kutu'],
      kaydet: (ad, t) => d.masrafEkle(cihazId, ad, t),
    ),
  );
}

/// Tek tutar soran küçük form; istenirse üstünde ad seçimi olur.
class TutarFormu extends StatefulWidget {
  const TutarFormu({super.key, required this.ad, required this.kaydet, this.ilk, this.adlar, this.enCok});
  final String ad;
  final int? ilk;
  final List<String>? adlar;

  /// Doluysa "Hepsi" düğmesi çıkar.
  final int? enCok;
  final Future<void> Function(String ad, int tutar) kaydet;
  @override
  State<TutarFormu> createState() => _TutarFormuState();
}

class _TutarFormuState extends State<TutarFormu> {
  late final _tutar = TextEditingController(
    text: widget.ilk == null ? '' : paraYalin(widget.ilk!),
  );
  final _ad = TextEditingController();
  String? _hata, _adHata;
  bool _mesgul = false;

  @override
  void dispose() {
    _tutar.dispose();
    _ad.dispose();
    super.dispose();
  }

  Future<void> _kaydet() async {
    final t = paraCoz(_tutar.text);
    setState(() {
      _adHata = widget.adlar != null && _ad.text.trim().isEmpty ? 'Masrafı seçin veya yazın.' : null;
      _hata = tutarHatasi(t, alan: widget.ad);
      if (_hata == null && widget.enCok != null && t! > widget.enCok!) {
        _hata = 'Kalan borç ${para(widget.enCok!)}. Daha fazlası yazılamaz.';
      }
    });
    if (_hata != null || _adHata != null) return;
    setState(() => _mesgul = true);
    try {
      await widget.kaydet(_ad.text, t!);
      if (mounted) Navigator.pop(context);
    } on Exception catch (h) {
      if (mounted) {
        setState(() {
          _hata = '$h';
          _mesgul = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      if (widget.adlar case final adlar?) ...[
        Secim(
          secenekler: {for (final a in adlar) a: a},
          secili: _ad.text,
          sec: (a) => setState(() {
            _ad.text = a;
            _adHata = null;
          }),
        ),
        const SizedBox(height: 12),
        Alan(
          ad: 'Masraf',
          kontrol: _ad,
          hata: _adHata,
          enCok: Sinir.masrafAdEnCok,
          buyukHarf: TextCapitalization.sentences,
          degisti: (_) => setState(() => _adHata = null),
        ),
        const SizedBox(height: 16),
      ],
      Alan(
        ad: widget.ad,
        kontrol: _tutar,
        para: true,
        buyuk: true,
        hata: _hata,
        otomatikOdak: widget.adlar == null,
        bitti: TextInputAction.done,
        degisti: (_) => setState(() => _hata = null),
      ),
      if (widget.enCok != null)
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton(
            onPressed: () => setState(() => _tutar.text = paraYalin(widget.enCok!)),
            child: Text('Hepsi: ${para(widget.enCok!)}'),
          ),
        ),
      const SizedBox(height: 20),
      FilledButton(onPressed: _mesgul ? null : _kaydet, child: const Text('Kaydet')),
    ],
  );
}

class CihazDuzeltSayfasi extends StatefulWidget {
  const CihazDuzeltSayfasi(this.id, {super.key});
  final String id;
  @override
  State<CihazDuzeltSayfasi> createState() => _CihazDuzeltSayfasiState();
}

class _CihazDuzeltSayfasiState extends State<CihazDuzeltSayfasi> {
  late final Cihaz _c = Kapsam.oku(context).defter.cihaz(widget.id)!;
  late final _model = TextEditingController(text: _c.model);
  late final _hafiza = TextEditingController(text: _c.hafiza);
  late final _renk = TextEditingController(text: _c.renk);
  late final _pil = TextEditingController(text: _c.pil?.toString());
  late final _alis = TextEditingController(text: paraYalin(_c.alis));
  late final _ad = TextEditingController(text: _c.saticiAd);
  late final _tel = TextEditingController(
    text: _c.saticiTel.isEmpty ? '' : telefonYaz(_c.saticiTel),
  );
  late final _not = TextEditingController(text: _c.aciklama);
  bool _denendi = false;

  @override
  void dispose() {
    for (final k in [_model, _hafiza, _renk, _pil, _alis, _ad, _tel, _not]) {
      k.dispose();
    }
    super.dispose();
  }

  String? _h(String? hata) => _denendi ? hata : null;

  Future<void> _kaydet() async {
    setState(() => _denendi = true);
    if ([
      adHatasi(_model.text, alan: 'Model'),
      tutarHatasi(paraCoz(_alis.text)),
      pilHatasi(_pil.text),
      telefonHatasi(_tel.text),
      if (_ad.text.trim().isNotEmpty) adHatasi(_ad.text),
    ].any((h) => h != null)) {
      return;
    }
    String? bosNull(TextEditingController k) =>
        temizle(k.text).isEmpty ? null : temizle(k.text);
    final tamam = await dene(
      context,
      () => Kapsam.oku(context).defter.cihazDuzelt(
        _c.id,
        (c) => c.degistir(
          model: temizle(_model.text),
          hafiza: () => hafizasiOlur(_model.text) ? bosNull(_hafiza) : null,
          renk: () => bosNull(_renk),
          pil: () => int.tryParse(_pil.text),
          // İmzalı tutanaktaki bilgi sonradan değişmez.
          alis: c.tutanak ? null : paraCoz(_alis.text),
          saticiAd: c.tutanak ? null : temizle(_ad.text),
          saticiTel: c.tutanak ? null : telefonDuzelt(_tel.text) ?? '',
          aciklama: temizleCokSatir(_not.text),
        ),
      ),
    );
    if (tamam && mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    void yenile(String _) => setState(() {});
    return Scaffold(
      appBar: AppBar(title: const Text('Bilgileri düzelt')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          for (final a in [
            ModelAlani(kontrol: _model, degisti: yenile, hata: _h(adHatasi(_model.text, alan: 'Model'))),
            if (hafizasiOlur(_model.text))
              OzellikSec(ad: 'Hafıza', secenekler: hafizalari(_model.text), kontrol: _hafiza, degisti: yenile),
            OzellikSec(ad: 'Renk', secenekler: renkleri(_model.text), kontrol: _renk, enCok: 30, degisti: yenile),
            Alan(ad: 'Pil sağlığı (%)', kontrol: _pil, klavye: TextInputType.number, bicim: [RakamAlani()], enCok: 3, degisti: yenile, hata: _h(pilHatasi(_pil.text))),
            if (_c.tutanak)
              Text(
                'Alış fiyatı ve satan kişi imzalı tutanakta yazdığı için değiştirilemez.',
                style: Yazi.ikincil,
              )
            else ...[
              Alan(ad: 'Alış fiyatı', kontrol: _alis, para: true, degisti: yenile, hata: _h(tutarHatasi(paraCoz(_alis.text), alan: 'Alış fiyatı'))),
              Alan(ad: 'Satan kişi', kontrol: _ad, enCok: 60, buyukHarf: TextCapitalization.words, degisti: yenile, hata: _h(_ad.text.trim().isEmpty ? null : adHatasi(_ad.text))),
              Alan(ad: 'Telefonu', kontrol: _tel, klavye: TextInputType.phone, enCok: 20, degisti: yenile, hata: _h(telefonHatasi(_tel.text))),
            ],
            Alan(ad: 'Not', kontrol: _not, satir: 4, enCok: Sinir.notEnCok),
          ]) ...[a, const SizedBox(height: 16)],
        ],
      ),
      bottomNavigationBar: Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
        child: AltDugme(
          child: FilledButton(onPressed: _kaydet, child: const Text('Kaydet')),
        ),
      ),
    );
  }
}
