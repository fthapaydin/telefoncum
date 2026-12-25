import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/bicim.dart';
import '../../core/kurallar/denetim.dart';
import '../../core/kurallar/sinirlar.dart';
import '../../core/tema.dart';
import '../../data/ayarlar.dart';
import '../../data/defter.dart';
import '../../data/depo.dart';
import '../../domain/girdiler.dart';
import '../../domain/kayitlar.dart';
import '../ortak/alanlar.dart';
import '../ortak/kapsam.dart';
import '../ortak/parcalar.dart';
import '../stok/cihaz_sayfasi.dart';
import 'imza_alani.dart';
import 'okuyucu_sayfasi.dart';

const _bilinenModeller = [
  'iPhone 11', 'iPhone 12', 'iPhone 13', 'iPhone 14', 'iPhone 15', //
  'Galaxy A54', 'Galaxy S23', 'Redmi Note 13',
];

/// Üç adımlı alış: cihaz, fiyat ve satıcı, imza. Her değişiklik taslağa
/// yazılır; uygulama kapanırsa form kaldığı yerden açılır (A-8).
class AlisSayfasi extends StatefulWidget {
  const AlisSayfasi({super.key});
  @override
  State<AlisSayfasi> createState() => _AlisSayfasiState();
}

class _AlisSayfasiState extends State<AlisSayfasi> {
  late final Defter _d = Kapsam.oku(context).defter;
  late final Ayarlar _a = Kapsam.oku(context).ayarlar;
  late final AlisTaslagi _t;
  late final bool _geriGeldi;

  late final _kimlik = TextEditingController(text: _t.kimlik);
  late final _model = TextEditingController(text: _t.model);
  late final _renk = TextEditingController(text: _t.renk);
  late final _pil = TextEditingController(text: _t.pil);
  late final _alis = TextEditingController(text: _t.alis);
  late final _etiket = TextEditingController(text: _t.etiket);
  late final _ad = TextEditingController(text: _t.saticiAd);
  late final _tel = TextEditingController(text: _t.saticiTel);
  late final _kimlikNo = TextEditingController(text: _t.kimlikNo);
  late final _not = TextEditingController(text: _t.aciklama);
  final _imza = ImzaKontrol();
  final _kaydir = ScrollController();
  Uint8List? _foto;

  /// "Devam"a basılan adımda eksikler kırmızı yazılır, öncesinde yazılmaz.
  bool _denendi = false;
  bool _mesgul = false;
  String? _imzaHatasi;
  IslemHatasi? _hata;

  @override
  void initState() {
    super.initState();
    final eski = _a.taslak;
    _geriGeldi = eski != null;
    _t = eski ?? AlisTaslagi();
    _imza.addListener(() {
      if (_imzaHatasi != null) setState(() => _imzaHatasi = null);
    });
  }

  @override
  void dispose() {
    for (final k in [_kimlik, _model, _renk, _pil, _alis, _etiket, _ad, _tel, _kimlikNo, _not]) {
      k.dispose();
    }
    _imza.dispose();
    _kaydir.dispose();
    super.dispose();
  }

  void _degis(VoidCallback f) {
    setState(() {
      f();
      _hata = null;
    });
    unawaited(_a.taslakYaz(_t));
  }

  String? _h(String? hata) => _denendi ? hata : null;

  bool get _adimTamam => switch (_t.adim) {
    0 => _t.kimlikHatasi == null && _t.modelHatasi == null && _d.stoktaki(_t.kimlik) == null,
    1 => [
      _t.alisHatasi,
      _t.etiketHatasi,
      _t.saticiAdHatasi,
      _t.saticiTelHatasi,
      pilHatasi(_t.pil),
    ].every((h) => h == null),
    _ => _t.kimlikNoHatasi == null,
  };

  void _adimaGit(int n) {
    FocusScope.of(context).unfocus();
    _degis(() {
      _t.adim = n;
      _denendi = false;
    });
    if (_kaydir.hasClients) _kaydir.jumpTo(0);
  }

  void _devam() {
    if (!_adimTamam) {
      HapticFeedback.heavyImpact();
      setState(() => _denendi = true);
      return;
    }
    _adimaGit(_t.adim + 1);
  }

  Future<void> _kaydet({required bool imzali}) async {
    setState(() {
      _denendi = true;
      _imzaHatasi = !imzali
          ? null
          : temizle(_t.saticiAd).isEmpty
          ? 'Tutanak için önceki adımda satıcının adını yazın.'
          : !_imza.dolu
          ? 'Satıcı imzalamadı. İmza almayacaksanız "İmzasız kaydet"e dokunun.'
          : null;
    });
    if (_imzaHatasi != null || !_adimTamam) return;
    setState(() => _mesgul = true);
    try {
      final c = await _d.alisYap(
        _t,
        gizli: Gizli(
          kimlikNo: _t.kimlikNo,
          kimlikFoto: _foto,
          imza: imzali ? await _imza.png() : null,
        ),
      );
      await _a.taslakYaz(null);
      HapticFeedback.lightImpact();
      if (!mounted) return;
      final sn = DateTime.now().difference(_t.baslangic).inSeconds;
      bildir(
        context,
        // Süre, telefoncu denemelerinde "bir dakikada alış" hedefini ölçer.
        Kapsam.oku(context).ornek && !_geriGeldi
            ? 'Alış kaydedildi. $sn saniye sürdü.'
            : 'Alış kaydedildi.',
      );
      await Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(builder: (_) => CihazSayfasi(c.id)),
      );
    } on IslemHatasi catch (h) {
      if (mounted) {
        setState(() {
          _hata = h;
          _mesgul = false;
        });
      }
    }
  }

  Future<void> _okut() async {
    final s = await git<String>(context, OkuyucuSayfasi(seri: _t.seriIle));
    if (s == null || !mounted) return;
    _kimlik.text = s;
    _degis(() => _t.kimlik = s);
  }

  Future<void> _vazgec() async {
    if (_t.adim > 0) return _adimaGit(_t.adim - 1);
    Navigator.pop(context);
  }

  Future<void> _sifirla() async {
    await _a.taslakYaz(null);
    if (mounted) {
      await Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(builder: (_) => const AlisSayfasi()),
      );
    }
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: _t.adim == 0,
    onPopInvokedWithResult: (gitti, _) {
      if (!gitti) _vazgec();
    },
    child: Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: _t.adim == 0 ? 'Kapat' : 'Önceki adım',
          onPressed: _vazgec,
          icon: Icon(_t.adim == 0 ? Icons.close : Icons.arrow_back),
        ),
        title: Text(const ['Alış: cihaz', 'Alış: fiyat ve satıcı', 'Alış: tutanak'][_t.adim]),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(4),
          child: Semantics(
            label: '3 adımdan ${_t.adim + 1}. adım',
            child: Row(
              children: [
                for (var i = 0; i < 3; i++)
                  Expanded(
                    child: Container(
                      height: 4,
                      margin: EdgeInsets.only(left: i == 0 ? 0 : 2),
                      color: i <= _t.adim ? Renk.ana : Renk.cizgi,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
      body: ListView(
        controller: _kaydir,
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        children: [
          if (_geriGeldi && _t.adim == 0)
            Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text('Yarım kalan alış geri geldi.', style: Yazi.ikincil),
                TextButton(onPressed: _sifirla, child: const Text('Baştan başla')),
              ],
            ),
          ...switch (_t.adim) {
            0 => _cihaz(),
            1 => _fiyat(),
            _ => _tutanak(),
          },
        ],
      ),
      bottomNavigationBar: Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
        child: AltDugme(
          // Uyarı düğmenin üstünde durur; formun içinde ekran dışında kalabilir.
          ust: _hata != null
              ? HataKutusu(
                  _hata!.mesaj,
                  dugme: _hata!.cihazId == null ? null : 'Kaydı aç',
                  islem: () => git(context, CihazSayfasi(_hata!.cihazId!)),
                )
              : _imzaHatasi != null
              ? HataKutusu(_imzaHatasi!)
              : null,
          child: _t.adim < 2
              ? FilledButton(onPressed: _devam, child: const Text('Devam'))
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    FilledButton(
                      onPressed: _mesgul ? null : () => _kaydet(imzali: true),
                      child: const Text('Kaydet'),
                    ),
                    TextButton(
                      onPressed: _mesgul ? null : () => _kaydet(imzali: false),
                      child: const Text('İmzasız kaydet'),
                    ),
                  ],
                ),
        ),
      ),
    ),
  );

  // ---- 1. adım ----

  List<Widget> _cihaz() {
    final stoktaki = _d.stoktaki(_t.kimlik);
    final gecerli = _t.kimlikHatasi == null;
    final eski = gecerli && stoktaki == null ? _d.gecmisi(_t.kimlik).firstOrNull : null;
    final modeller = {..._d.sonModeller.take(6), ..._bilinenModeller}.where(
      (m) =>
          m != _t.model &&
          m.toLowerCase().contains(_t.model.trim().toLowerCase()),
    );
    return [
      if (!gecerli)
        Material(
          color: Renk.murekkep,
          borderRadius: BorderRadius.circular(12),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: _okut,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 26),
              child: Column(
                children: [
                  const Icon(Icons.photo_camera_outlined, color: Renk.yuzey, size: 40),
                  const SizedBox(height: 10),
                  Text(
                    _t.seriIle ? 'Seri no barkodunu okut' : 'IMEI barkodunu okut',
                    style: Yazi.guclu.copyWith(color: Renk.yuzey),
                    textAlign: TextAlign.center,
                  ),
                  if (!_t.seriIle)
                    Text(
                      'Kutudan veya *#06# ekranından',
                      style: Yazi.kucuk.copyWith(color: Renk.yuzey),
                      textAlign: TextAlign.center,
                    ),
                ],
              ),
            ),
          ),
        ),
      if (!gecerli) const SizedBox(height: 16),
      Alan(
        // Üstteki okutma düğmesi kaybolunca kutu yeniden kurulmasın, klavye kapanmasın.
        key: const ValueKey('kimlik'),
        ad: _t.seriIle ? 'Seri no' : 'IMEI',
        kontrol: _kimlik,
        klavye: _t.seriIle ? TextInputType.visiblePassword : TextInputType.number,
        buyukHarf: _t.seriIle ? TextCapitalization.characters : TextCapitalization.none,
        bicim: [if (!_t.seriIle) RakamAlani()],
        enCok: _t.seriIle ? Sinir.seriEnCok : Sinir.imei,
        hata: stoktaki != null
            ? null
            : _denendi || (!_t.seriIle && _t.kimlik.length == Sinir.imei)
            ? _t.kimlikHatasi
            : null,
        degisti: (s) => _degis(() {
          _t.kimlik = s.trim().toUpperCase();
          _t.sorgu = null;
        }),
        son: gecerli
            ? const Icon(Icons.check, color: Renk.ana, semanticLabel: 'Numara doğru')
            : null,
      ),
      Align(
        alignment: Alignment.centerLeft,
        child: TextButton(
          style: TextButton.styleFrom(padding: EdgeInsets.zero),
          onPressed: () {
            _kimlik.clear();
            _degis(() {
              _t
                ..seriIle = !_t.seriIle
                ..kimlik = ''
                ..sorgu = null;
              _denendi = false;
            });
          },
          child: Text(_t.seriIle ? 'IMEI ile kaydet' : 'Tablet, saat, kulaklık: seri no ile'),
        ),
      ),
      if (stoktaki != null)
        HataKutusu(
          'Bu telefon stokta kayıtlı: ${stoktaki.baslik}.',
          dugme: 'Kaydı aç',
          islem: () => git(context, CihazSayfasi(stoktaki.id)),
        ),
      if (eski != null)
        Bolum0(
          child: AdDeger(
            'Bu telefonu daha önce sattınız',
            tarihYaz(eski.satis?.tarih ?? eski.alisTarih),
            alt: 'Geri alım olarak kaydedilir',
            dokun: () => git(context, CihazSayfasi(eski.id)),
          ),
        ),
      if (gecerli && !_t.seriIle && stoktaki == null) _sorgu(),
      const SizedBox(height: 16),
      Alan(
        ad: 'Model',
        kontrol: _model,
        enCok: Sinir.adEnCok,
        buyukHarf: TextCapitalization.words,
        hata: _h(_t.modelHatasi),
        degisti: (s) => _degis(() => _t.model = s),
        bitti: TextInputAction.done,
      ),
      const SizedBox(height: 8),
      Wrap(
        spacing: 8,
        children: [
          for (final m in modeller.take(6))
            ActionChip(
              label: Text(m),
              onPressed: () {
                _model.text = m;
                FocusScope.of(context).unfocus();
                _degis(() => _t.model = m);
              },
            ),
        ],
      ),
      const SizedBox(height: 16),
      Text('Hafıza', style: Yazi.govde.copyWith(fontWeight: FontWeight.w500)),
      const SizedBox(height: 4),
      Secim(
        secenekler: {for (final g in ['64', '128', '256', '512']) '$g GB': g, '1 TB': '1 TB'},
        secili: _t.hafiza,
        sec: (s) => _degis(() => _t.hafiza = _t.hafiza == s ? null : s),
      ),
    ];
  }

  Widget _sorgu() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      OutlinedButton.icon(
        onPressed: () async {
          await Clipboard.setData(ClipboardData(text: _t.kimlik));
          final acildi = await launchUrl(
            Uri.https('www.turkiye.gov.tr', '/imei-sorgulama'),
            mode: LaunchMode.externalApplication,
          ).catchError((_) => false);
          if (!mounted) return;
          bildir(
            context,
            acildi
                ? 'IMEI kopyalandı. Açılan sayfaya yapıştırın.'
                : 'Tarayıcı açılamadı. IMEI kopyalandı, e-Devlet\'te sorgulayın.',
          );
        },
        icon: const Icon(Icons.open_in_new, size: 18),
        label: const Text('e-Devlet\'te sorgula'),
      ),
      const SizedBox(height: 8),
      Text('Sorgu sonucu (isterseniz)', style: Yazi.kucuk),
      Secim(
        secenekler: {for (final s in Sorgu.values) s: s.ad},
        secili: _t.sorgu,
        sec: (s) => _degis(() => _t.sorgu = _t.sorgu == s ? null : s),
      ),
    ],
  );

  // ---- 2. adım ----

  List<Widget> _fiyat() => [
    Text('${_t.model}${_t.hafiza == null ? '' : ' ${_t.hafiza}'}', style: Yazi.baslik),
    const SizedBox(height: 16),
    Alan(
      ad: 'Alış fiyatı',
      kontrol: _alis,
      para: true,
      buyuk: true,
      otomatikOdak: _t.alis.isEmpty,
      hata: _h(_t.alisHatasi),
      degisti: (s) => _degis(() => _t.alis = s),
    ),
    const SizedBox(height: 16),
    Alan(
      ad: 'Satan kişinin adı',
      kontrol: _ad,
      enCok: Sinir.adEnCok,
      buyukHarf: TextCapitalization.words,
      hata: _h(_t.saticiAdHatasi),
      yardim: 'Tutanak için gerekir.',
      degisti: (s) => _degis(() => _t.saticiAd = s),
    ),
    const SizedBox(height: 16),
    Alan(
      ad: 'Telefonu',
      kontrol: _tel,
      klavye: TextInputType.phone,
      enCok: 20,
      hata: _h(_t.saticiTelHatasi),
      degisti: (s) => _degis(() => _t.saticiTel = s),
      bitti: TextInputAction.done,
    ),
    const SizedBox(height: 16),
    Bolum0(
      child: ExpansionTile(
        shape: const Border(),
        collapsedShape: const Border(),
        maintainState: true,
        initiallyExpanded: [_t.etiket, _t.renk, _t.pil, _t.aciklama].any((s) => s.isNotEmpty),
        title: Text('Etiket fiyatı, renk, pil, not', style: Yazi.govde),
        subtitle: Text('Sonra da yazılabilir', style: Yazi.kucuk),
        childrenPadding: const EdgeInsets.fromLTRB(14, 4, 14, 14),
        children: [
          Alan(ad: 'Etiket fiyatı', kontrol: _etiket, para: true, hata: _h(_t.etiketHatasi), degisti: (s) => _degis(() => _t.etiket = s)),
          const SizedBox(height: 16),
          Alan(ad: 'Renk', kontrol: _renk, enCok: 30, buyukHarf: TextCapitalization.sentences, degisti: (s) => _degis(() => _t.renk = s)),
          const SizedBox(height: 16),
          Alan(ad: 'Pil sağlığı (%)', kontrol: _pil, klavye: TextInputType.number, bicim: [RakamAlani()], enCok: 3, hata: _h(pilHatasi(_t.pil)), degisti: (s) => _degis(() => _t.pil = s)),
          const SizedBox(height: 16),
          Alan(ad: 'Not', kontrol: _not, satir: 3, enCok: Sinir.notEnCok, degisti: (s) => _degis(() => _t.aciklama = s)),
        ],
      ),
    ),
  ];

  // ---- 3. adım ----

  List<Widget> _tutanak() => [
    Bolum0(
      child: Column(
        children: [
          AdDeger('Cihaz', '${_t.model}${_t.hafiza == null ? '' : ' ${_t.hafiza}'}'),
          AdDeger(_t.seriIle ? 'Seri no' : 'IMEI', _t.kimlik),
          AdDeger('Satan kişi', _t.saticiAd.trim().isEmpty ? 'Yazılmadı' : temizle(_t.saticiAd)),
          AdDeger('Bedel', para(paraCoz(_t.alis) ?? 0), stil: Yazi.baslik),
        ],
      ),
    ),
    const SizedBox(height: 16),
    Bolum0(
      child: ExpansionTile(
        shape: const Border(),
        collapsedShape: const Border(),
        maintainState: true,
        initiallyExpanded: _t.kimlikNo.isNotEmpty,
        title: Text('Kimlik bilgisi (isteğe bağlı)', style: Yazi.govde),
        subtitle: Text('Yalnızca bu telefonda durur, internete gitmez.', style: Yazi.kucuk),
        childrenPadding: const EdgeInsets.fromLTRB(14, 4, 14, 14),
        children: [
          Alan(
            ad: 'T.C. kimlik no',
            kontrol: _kimlikNo,
            klavye: TextInputType.number,
            bicim: [RakamAlani()],
            enCok: 11,
            hata: _t.kimlikNo.length == 11 ? _t.kimlikNoHatasi : _h(_t.kimlikNoHatasi),
            degisti: (s) => _degis(() => _t.kimlikNo = s),
            bitti: TextInputAction.done,
          ),
          const SizedBox(height: 12),
          if (_foto != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Image.memory(_foto!, height: 160, fit: BoxFit.cover),
              ),
            ),
          OutlinedButton.icon(
            onPressed: _fotoCek,
            icon: const Icon(Icons.photo_camera_outlined, size: 20),
            label: Text(_foto == null ? 'Kimlik fotoğrafı çek' : 'Yeniden çek'),
          ),
        ],
      ),
    ),
    const SizedBox(height: 16),
    Row(
      children: [
        Expanded(child: Text('Satan kişinin imzası', style: Yazi.guclu)),
        TextButton(onPressed: _imza.temizle, child: const Text('Temizle')),
      ],
    ),
    ImzaAlani(_imza),
    const SizedBox(height: 6),
    Text(
      'İmzalayan, telefonu bu bedelle sattığını ve telefonun kendisine ait olduğunu beyan eder.',
      style: Yazi.kucuk,
    ),
  ];

  Future<void> _fotoCek() async {
    try {
      final f = await ImagePicker().pickImage(
        source: ImageSource.camera,
        maxWidth: 1400,
        maxHeight: 1400,
        imageQuality: 70,
      );
      if (f == null) return;
      final b = await f.readAsBytes();
      // Kameranın bıraktığı ara dosya telefonda kalmasın.
      await File(f.path).delete();
      if (mounted) setState(() => _foto = b);
    } on Exception {
      if (mounted) bildir(context, 'Fotoğraf çekilemedi. Kamera iznini kontrol edin.');
    }
  }
}

/// Kenar boşluğu olmayan beyaz kutu; form içinde kullanılır.
class Bolum0 extends StatelessWidget {
  const Bolum0({super.key, required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) => Material(
    color: Renk.yuzey,
    clipBehavior: Clip.antiAlias,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(12),
      side: const BorderSide(color: Renk.cizgi),
    ),
    child: child,
  );
}
