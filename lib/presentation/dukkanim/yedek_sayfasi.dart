import 'dart:io';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;

import '../../core/bicim.dart';
import '../../core/tema.dart';
import '../../data/tablo.dart';
import '../../data/yedek.dart';
import '../../domain/girdiler.dart';
import '../ortak/alanlar.dart';
import '../ortak/dosya.dart';
import '../ortak/kapsam.dart';
import '../ortak/parcalar.dart';

/// Şifreli yedek alma ve geri yükleme (O-2, O-3).
class YedekSayfasi extends StatelessWidget {
  const YedekSayfasi({super.key});

  Future<void> _al(BuildContext context) async {
    final sifre = await altSayfa<String>(
      context,
      'Yedeğe şifre koyun',
      (_) => const _SifreFormu(yeni: true),
    );
    if (sifre == null || !context.mounted) return;
    final k = Kapsam.oku(context);
    final d = k.defter;
    final klasor = geciciKlasor();
    final ad = 'telraf-yedek-${gunKodu(d.saat())}.telraf';
    final f = File(p.join(klasor.path, ad));
    await _dosyaIsi(context, klasor, () async {
      if (await _bekle(
            context,
            'Yedek hazırlanıyor',
            (ilerle) async {
              await yedekYaz(d, f, sifre, ornek: k.ornek, ilerle: ilerle);
              return true;
            },
          ) !=
          true) {
        return;
      }
      if (!await dosyaKaydet(f, ad)) {
        if (context.mounted) bildir(context, 'Yer seçilmedi, yedek kaydedilmedi.');
        return;
      }
      await k.ayarlar.sonYedekYaz(d.saat());
      if (context.mounted) bildir(context, 'Yedek kaydedildi.');
    });
  }

  Future<void> _yukle(BuildContext context) async {
    final k = Kapsam.oku(context);
    final klasor = geciciKlasor();
    final f = File(p.join(klasor.path, 'gelen.telraf'));
    await _dosyaIsi(context, klasor, () async {
      if (!await dosyaSec(f) || !context.mounted) return;
      final yedek = await altSayfa<AcikYedek>(
        context,
        'Yedeğin şifresi',
        (_) => _SifreFormu(yeni: false, dosya: f),
      );
      if (yedek == null || !context.mounted) return;
      final b = yedek.bilgi;
      if (!await onayla(
            context,
            baslik: 'Bu yedek yüklensin mi?',
            yazi: '${b.dukkan}\n'
                '${tarihYaz(b.tarih)}, ${saatYaz(b.tarih)}\n'
                '${b.cihaz} cihaz, ${b.kisi} kişi, ${b.foto} fotoğraf\n\n'
                'Telefondaki kayıtlar değişmez, yalnızca eksikler eklenir.',
            dugme: 'Yükle',
          ) ||
          !context.mounted) {
        return;
      }
      final s = await _bekle(
        context,
        'Kayıtlar yükleniyor',
        (ilerle) => yedek.yukle(k.defter, ornek: k.ornek, ilerle: ilerle),
      );
      if (s != null && context.mounted) await _sonucGoster(context, s);
    });
  }

  @override
  Widget build(BuildContext context) {
    final k = Kapsam.of(context);
    final son = k.ayarlar.sonYedek;
    final simdi = k.defter.saat();
    return Scaffold(
      appBar: AppBar(title: const Text('Yedek')),
      body: ListView(
        padding: const EdgeInsets.only(top: 4),
        children: [
          Bolum(
            baslik: 'Yedek al',
            bosluk: const EdgeInsets.all(14),
            children: [
              Text(
                'Bütün kayıtlar, imzalar, kimlik bilgileri ve fotoğraflar şifreli tek '
                'dosyaya konur. Dosyayı telefon dışında bir yerde saklayın, örneğin '
                'Google Drive\'da.',
                style: Yazi.govde,
              ),
              const SizedBox(height: 8),
              Text(
                son == null
                    ? 'Bu telefonda henüz yedek alınmadı.'
                    : 'Son yedek: ${tarihYaz(son, simdi: simdi)}, ${saatYaz(son)}',
                style: Yazi.kucuk,
              ),
              const SizedBox(height: 12),
              FilledButton(onPressed: () => _al(context), child: const Text('Yedek al')),
            ],
          ),
          Bolum(
            baslik: 'Geri yükle',
            bosluk: const EdgeInsets.all(14),
            children: [
              Text(
                'Yeni telefonda yedek dosyasını seçin. Telefonda olan kayıt değişmez, '
                'yalnızca eksikler eklenir.',
                style: Yazi.govde,
              ),
              if (k.ornek) ...[
                const SizedBox(height: 8),
                Text(
                  'Örnek dükkânın yedeği yalnızca örnek dükkâna yüklenir.',
                  style: Yazi.kucuk,
                ),
              ],
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: () => _yukle(context),
                child: const Text('Yedek dosyası seç'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Hatayı gösterir, geçici dosyaları her durumda siler.
Future<void> _dosyaIsi(BuildContext context, Directory klasor, Future<void> Function() is_) async {
  try {
    await is_();
  } on IslemHatasi catch (h) {
    if (context.mounted) bildir(context, h.mesaj);
  } on PlatformException {
    if (context.mounted) {
      bildir(context, 'Dosya açılamadı veya kaydedilemedi. Başka bir yer seçip yeniden deneyin.');
    }
  } finally {
    try {
      if (klasor.existsSync()) klasor.deleteSync(recursive: true);
    } on FileSystemException {
      // Bir sonraki yedekte yeniden silinir.
    }
  }
}

/// İş bitene kadar geri tuşunu kapatan ilerleme penceresi.
Future<T?> _bekle<T>(
  BuildContext context,
  String baslik,
  Future<T> Function(void Function(double)) is_,
) async {
  final oran = ValueNotifier<double?>(null);
  final sayfa = Navigator.of(context, rootNavigator: true);
  final pencere = showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (_) => PopScope(
      canPop: false,
      child: AlertDialog(
        title: Text(baslik),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ValueListenableBuilder(
              valueListenable: oran,
              builder: (_, v, _) => LinearProgressIndicator(value: v, semanticsLabel: baslik),
            ),
            const SizedBox(height: 12),
            Text('Bitene kadar uygulamayı kapatmayın.', style: Yazi.kucuk),
          ],
        ),
      ),
    ),
  );
  try {
    return await is_((v) => oran.value = v);
  } finally {
    sayfa.pop();
    await pencere;
    oran.dispose();
  }
}

Future<void> _sonucGoster(BuildContext context, YuklemeSonucu s) => showDialog<void>(
  context: context,
  builder: (c) => AlertDialog(
    title: Text(s.cihaz + s.kisi + s.foto == 0 ? 'Eklenecek kayıt yoktu' : 'Yedek yüklendi'),
    content: SingleChildScrollView(
      child: Text(
        [
          if (s.cihaz + s.kisi + s.foto > 0)
            'Eklenen: ${s.cihaz} cihaz, ${s.kisi} kişi, ${s.foto} fotoğraf.',
          if (s.vardi > 0) '${s.vardi} cihaz telefonda zaten vardı.',
          if (s.alinmayan.isNotEmpty)
            'Aynı IMEI stokta olduğu için alınmayanlar:\n'
                '${s.alinmayan.map((c) => '${c.baslik}, ${c.kimlik}').join('\n')}',
        ].join('\n\n'),
        style: Yazi.govde,
      ),
    ),
    actions: [TextButton(onPressed: () => Navigator.pop(c), child: const Text('Tamam'))],
  ),
);

/// [yeni] iken yeni şifre alır; değilse [dosya] şifresini doğrular ve açar.
class _SifreFormu extends StatefulWidget {
  const _SifreFormu({required this.yeni, this.dosya});
  final bool yeni;
  final File? dosya;
  @override
  State<_SifreFormu> createState() => _SifreFormuState();
}

class _SifreFormuState extends State<_SifreFormu> {
  final _bir = TextEditingController();
  final _iki = TextEditingController();
  bool _gorunur = false;
  bool _denendi = false;
  bool _mesgul = false;
  String? _hata;

  @override
  void dispose() {
    _bir.dispose();
    _iki.dispose();
    super.dispose();
  }

  void _yenile(String _) => setState(() => _hata = null);

  Future<void> _tamam() async {
    setState(() => _denendi = true);
    if (widget.yeni) {
      if (sifreHatasi(_bir.text) == null && _bir.text == _iki.text) {
        Navigator.pop(context, _bir.text);
      }
      return;
    }
    if (_bir.text.isEmpty) return setState(() => _hata = 'Şifreyi yazın.');
    setState(() => _mesgul = true);
    try {
      final y = await AcikYedek.ac(widget.dosya!, _bir.text);
      if (mounted) Navigator.pop(context, y);
    } on IslemHatasi catch (h) {
      if (mounted) setState(() => _hata = h.mesaj);
    } finally {
      if (mounted) setState(() => _mesgul = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final goz = IconButton(
      tooltip: _gorunur ? 'Şifreyi gizle' : 'Şifreyi göster',
      icon: Icon(
        _gorunur ? Icons.visibility_off_outlined : Icons.visibility_outlined,
        color: Renk.ikincil,
      ),
      onPressed: () => setState(() => _gorunur = !_gorunur),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (widget.yeni) ...[
          Text(
            'Şifreyi unutursanız yedek açılamaz, biz de açamayız. Bir yere not edin.',
            style: Yazi.govde,
          ),
          const SizedBox(height: 16),
        ],
        Alan(
          ad: 'Şifre',
          kontrol: _bir,
          sifreli: !_gorunur,
          klavye: TextInputType.visiblePassword,
          otomatikOdak: true,
          son: goz,
          enCok: 64,
          degisti: _yenile,
          yardim: widget.yeni ? 'En az 8 karakter' : null,
          hata: _hata ?? (widget.yeni && _denendi ? sifreHatasi(_bir.text) : null),
          bitti: widget.yeni ? TextInputAction.next : TextInputAction.done,
        ),
        if (widget.yeni) ...[
          const SizedBox(height: 16),
          Alan(
            ad: 'Şifre, bir daha',
            kontrol: _iki,
            sifreli: !_gorunur,
            klavye: TextInputType.visiblePassword,
            enCok: 64,
            degisti: _yenile,
            hata: _denendi && _bir.text != _iki.text ? 'İki şifre aynı değil.' : null,
            bitti: TextInputAction.done,
          ),
        ],
        const SizedBox(height: 20),
        FilledButton(
          onPressed: _mesgul ? null : _tamam,
          child: Text(_mesgul ? 'Açılıyor…' : (widget.yeni ? 'Yedeği hazırla' : 'Aç')),
        ),
      ],
    );
  }
}
