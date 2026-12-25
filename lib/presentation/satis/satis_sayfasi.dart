import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/bicim.dart';
import '../../core/katalog.dart';
import '../../core/kurallar/denetim.dart';
import '../../core/kurallar/sinirlar.dart';
import '../../core/tema.dart';
import '../../data/defter.dart';
import '../../domain/girdiler.dart';
import '../../domain/hesap.dart';
import '../../domain/kayitlar.dart';
import '../alis/alis_sayfasi.dart' show Bolum0;
import '../alis/okuyucu_sayfasi.dart';
import '../ortak/alanlar.dart';
import '../ortak/cihaz_sec.dart';
import '../ortak/kapsam.dart';
import '../ortak/parcalar.dart';
import '../ozet/ozet_sayfasi.dart' show MusteriDugmesi;
import '../stok/cihaz_sayfasi.dart';

/// Tek sayfada satış. Takas ve veresiye kapalı gelir.
class SatisSayfasi extends StatefulWidget {
  const SatisSayfasi(this.cihazId, {super.key});
  final String cihazId;
  @override
  State<SatisSayfasi> createState() => _SatisSayfasiState();
}

class _SatisSayfasiState extends State<SatisSayfasi> {
  late final Defter _d = Kapsam.oku(context).defter;
  late final Cihaz _c = _d.cihaz(widget.cihazId)!;
  late final _fiyat = TextEditingController(
    text: _c.etiket == null ? '' : paraYalin(_c.etiket!),
  );
  final _takasKimlik = TextEditingController();
  final _takasModel = TextEditingController();
  final _takasHafiza = TextEditingController();
  final _takasRenk = TextEditingController();
  final _takasBedel = TextEditingController();
  final _pesin = TextEditingController();
  final _ad = TextEditingController();
  final _tel = TextEditingController();
  Odeme _odeme = Odeme.nakit;
  bool _takas = false;
  bool _veresiye = false;
  Kisi? _kisi;
  DateTime? _vade;
  bool _denendi = false;
  bool _mesgul = false;
  IslemHatasi? _hata;

  @override
  void dispose() {
    for (final k in [_fiyat, _takasKimlik, _takasModel, _takasHafiza, _takasRenk, _takasBedel, _pesin, _ad, _tel]) {
      k.dispose();
    }
    super.dispose();
  }

  int? get _satis => paraCoz(_fiyat.text);
  int get _takasTutar => _takas ? paraCoz(_takasBedel.text) ?? 0 : 0;

  /// Takastan sonra elden veya veresiye tamamlanacak tutar.
  int get _tamamlanacak => (_satis ?? 0) - _takasTutar;
  int get _alinan => _veresiye ? paraCoz(_pesin.text) ?? 0 : _tamamlanacak;
  int get _borc => _tamamlanacak - _alinan;

  Map<String, String?> get _hatalar {
    final kimlik = _takasKimlik.text;
    return {
      'fiyat': tutarHatasi(_satis, alan: 'Satış fiyatı'),
      if (_takas) ...{
        'takasKimlik':
            imeiHatasi(kimlik) ??
            (kimlik == _c.kimlik
                ? 'Sattığınız telefonun IMEI\'si.'
                : _d.stoktaki(kimlik) != null
                ? 'Bu telefon stokta kayıtlı.'
                : null),
        'takasModel': adHatasi(_takasModel.text, alan: 'Model'),
        'takasBedel':
            tutarHatasi(paraCoz(_takasBedel.text), alan: 'Takas bedeli') ??
            (_tamamlanacak < 0 ? 'Takas bedeli satış fiyatını geçiyor.' : null),
      },
      if (_veresiye) ...{
        'pesin': _borc < 0
            ? 'En çok ${para(_tamamlanacak)} olabilir.'
            : _borc == 0
            ? 'Borç kalmıyor. Veresiyeyi kapatın.'
            : null,
        'ad': _kisi != null ? null : adHatasi(_ad.text, alan: 'Müşterinin adı'),
        'tel': _kisi != null ? null : telefonHatasi(_tel.text),
      },
    };
  }

  String? _h(String alan) => _denendi ? _hatalar[alan] : null;
  void _yenile([String? _]) => setState(() => _hata = null);

  /// Önceki modelin hafızası veya rengi yeni modelde yoksa silinir.
  void _takasModelDegis(String s) {
    if (katalogda(s) != null) {
      if (!hafizalari(s).contains(_takasHafiza.text)) _takasHafiza.clear();
      if (!renkleri(s).contains(_takasRenk.text)) _takasRenk.clear();
    }
    _yenile();
  }

  Future<void> _kaydet() async {
    setState(() => _denendi = true);
    if (_hatalar.values.any((h) => h != null)) {
      HapticFeedback.heavyImpact();
      setState(() => _hata = const IslemHatasi('Kırmızı yazılı yerleri düzeltin.'));
      return;
    }
    setState(() => _mesgul = true);
    try {
      await _d.sat(
        _c.id,
        SatisGirdi(
          fiyat: _satis!,
          pesin: _alinan,
          odeme: _odeme,
          takas: _takas
              ? TakasGirdi(
                  kimlik: _takasKimlik.text,
                  model: _takasModel.text,
                  hafiza: hafizasiOlur(_takasModel.text) ? _takasHafiza.text : '',
                  renk: _takasRenk.text,
                  tutar: _takasTutar,
                )
              : null,
          kisiId: _veresiye ? _kisi?.id : null,
          kisiAd: _veresiye ? _ad.text : '',
          kisiTel: _veresiye ? _tel.text : '',
          vade: _veresiye ? _vade : null,
        ),
      );
      HapticFeedback.lightImpact();
      if (!mounted) return;
      bildir(context, '${_c.baslik} satıldı.');
      Navigator.pop(context);
    } on IslemHatasi catch (h) {
      if (mounted) {
        setState(() {
          _hata = h;
          _mesgul = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final gizli = Kapsam.of(context).ayarlar.musteriYanimda;
    return Scaffold(
      appBar: AppBar(title: const Text('Satış'), actions: const [MusteriDugmesi()]),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          Text(_c.baslik, style: Yazi.baslik),
          const SizedBox(height: 16),
          Alan(
            ad: 'Satış fiyatı',
            kontrol: _fiyat,
            para: true,
            buyuk: true,
            hata: _h('fiyat'),
            degisti: _yenile,
            bitti: TextInputAction.done,
          ),
          if (!gizli) ...[
            const SizedBox(height: 10),
            Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 8,
              children: [
                if (_satis != null) ...[
                  Text('Kâr', style: Yazi.govde),
                  KarYazisi(_c.karFiyatla(_satis!), stil: Yazi.baslik),
                ],
                Text(
                  'alış ${para(_c.alis)}'
                  '${_c.masrafToplam == 0 ? '' : ' + masraf ${para(_c.masrafToplam)}'}',
                  style: Yazi.kucuk,
                ),
              ],
            ),
          ],
          const SizedBox(height: 20),
          Text('Ödeme', style: Yazi.govde.copyWith(fontWeight: FontWeight.w500)),
          const SizedBox(height: 4),
          Secim(
            secenekler: {for (final o in Odeme.values) o: o.ad},
            secili: _odeme,
            sec: (o) => setState(() => _odeme = o),
          ),
          const SizedBox(height: 12),
          Bolum0(
            child: Column(
              children: [
                _anahtar('Takas var', _takas, (v) => _takas = v),
                if (_takas) _bosluklu(_takasFormu()),
                const Divider(),
                _anahtar('Veresiye', _veresiye, (v) => _veresiye = v),
                if (_veresiye) _bosluklu(_veresiyeFormu()),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
        child: AltDugme(
          ust: _hata != null
              ? HataKutusu(
                  _hata!.mesaj,
                  dugme: _hata!.cihazId == null ? null : 'Kaydı aç',
                  islem: () => git(context, CihazSayfasi(_hata!.cihazId!)),
                )
              : _satis == null || _tamamlanacak < 0 || _borc < 0
              ? null
              : Wrap(
                  spacing: 16,
                  children: [
                    if (_takas) Text('Takas ${para(_takasTutar)}', style: Yazi.govde),
                    Text('${_odeme.ad} ${para(_alinan)}', style: Yazi.govde.copyWith(fontWeight: FontWeight.w600)),
                    if (_veresiye) Text('Borç ${para(_borc)}', style: Yazi.govde),
                  ],
                ),
          child: FilledButton(
            onPressed: _mesgul ? null : _kaydet,
            child: const Text('Satışı kaydet'),
          ),
        ),
      ),
    );
  }

  Widget _anahtar(String ad, bool deger, void Function(bool) yaz) => SwitchListTile(
    title: Text(ad, style: Yazi.guclu),
    value: deger,
    onChanged: (v) => setState(() {
      yaz(v);
      _hata = null;
    }),
    contentPadding: const EdgeInsets.symmetric(horizontal: 14),
  );

  Widget _bosluklu(List<Widget> l) => Padding(
    padding: const EdgeInsets.fromLTRB(14, 0, 14, 16),
    child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: l),
  );

  List<Widget> _takasFormu() => [
    Alan(
      ad: 'Aldığınız telefonun IMEI\'si',
      kontrol: _takasKimlik,
      klavye: TextInputType.number,
      bicim: [RakamAlani()],
      enCok: Sinir.imei,
      hata: _takasKimlik.text.length == Sinir.imei ? _hatalar['takasKimlik'] : _h('takasKimlik'),
      degisti: _yenile,
      son: IconButton(
        tooltip: 'Barkod okut',
        icon: const Icon(Icons.photo_camera_outlined),
        onPressed: () async {
          final s = await git<String>(context, const OkuyucuSayfasi());
          if (s != null && mounted) setState(() => _takasKimlik.text = s);
        },
      ),
    ),
    const SizedBox(height: 14),
    ModelAlani(
      ad: 'Modeli',
      kontrol: _takasModel,
      hata: _h('takasModel'),
      degisti: _takasModelDegis,
    ),
    if (adHatasi(_takasModel.text) == null) ...[
      const SizedBox(height: 14),
      if (hafizasiOlur(_takasModel.text)) ...[
        OzellikSec(
          key: const ValueKey('takasHafiza'),
          ad: 'Hafıza',
          secenekler: hafizalari(_takasModel.text),
          kontrol: _takasHafiza,
          degisti: _yenile,
        ),
        const SizedBox(height: 14),
      ],
      OzellikSec(
        key: const ValueKey('takasRenk'),
        ad: 'Renk',
        secenekler: renkleri(_takasModel.text),
        kontrol: _takasRenk,
        enCok: 30,
        degisti: _yenile,
      ),
    ],
    const SizedBox(height: 14),
    Alan(
      ad: 'Takas bedeli',
      kontrol: _takasBedel,
      para: true,
      hata: _h('takasBedel'),
      yardim: 'Telefon bu fiyatla stoğa girer.',
      degisti: _yenile,
      bitti: TextInputAction.done,
    ),
  ];

  List<Widget> _veresiyeFormu() {
    final aranan = _ad.text.trim().toLowerCase();
    final oneri = _kisi != null || aranan.length < 2
        ? const <Kisi>[]
        : _d.kisiler.where((k) => k.ad.toLowerCase().contains(aranan)).take(3).toList();
    return [
      Alan(
        ad: 'Şimdi alınan',
        kontrol: _pesin,
        para: true,
        ipucu: '0',
        hata: _h('pesin'),
        degisti: _yenile,
      ),
      const SizedBox(height: 14),
      if (_kisi case final k?)
        AdDeger(
          k.ad,
          k.telefon.isEmpty ? '' : telefonYaz(k.telefon),
          alt: _d.kalan(k.id) > 0 ? 'Eski borcu ${para(_d.kalan(k.id))}' : 'Kayıtlı müşteri',
          son: IconButton(
            tooltip: 'Kişiyi değiştir',
            icon: const Icon(Icons.close, size: 20),
            onPressed: () => setState(() => _kisi = null),
          ),
        )
      else ...[
        Alan(
          ad: 'Müşterinin adı',
          kontrol: _ad,
          enCok: Sinir.adEnCok,
          buyukHarf: TextCapitalization.words,
          hata: _h('ad'),
          degisti: _yenile,
        ),
        for (final k in oneri)
          AdDeger(k.ad, k.telefon.isEmpty ? 'Seç' : telefonYaz(k.telefon), dokun: () => setState(() => _kisi = k)),
        const SizedBox(height: 14),
        Alan(
          ad: 'Telefonu',
          kontrol: _tel,
          klavye: TextInputType.phone,
          enCok: 20,
          hata: _h('tel'),
          degisti: _yenile,
          bitti: TextInputAction.done,
        ),
      ],
      const SizedBox(height: 14),
      OutlinedButton(
        onPressed: () async {
          final simdi = _d.saat();
          FocusScope.of(context).unfocus();
          final v = await showDatePicker(
            context: context,
            initialDate: _vade ?? DateTime(simdi.year, simdi.month + 1, simdi.day),
            firstDate: simdi,
            lastDate: DateTime(simdi.year + 3),
            helpText: 'Ne zaman ödeyecek?',
          );
          if (v != null && mounted) setState(() => _vade = v);
        },
        child: Text(
          _vade == null ? 'Ödeme günü seç' : 'Ödeme günü: ${tarihYaz(_vade!)}',
          textAlign: TextAlign.center,
        ),
      ),
    ];
  }
}
