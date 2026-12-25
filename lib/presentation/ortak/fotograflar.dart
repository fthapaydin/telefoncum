import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

import '../../core/kurallar/sinirlar.dart';
import '../../core/tema.dart';
import '../../data/foto_sec.dart';
import '../../domain/girdiler.dart';
import 'kapsam.dart';
import 'parcalar.dart';

/// Cihazın fotoğrafları ve ekleme düğmesi (A-10). [salt] iken yalnızca bakılır.
class FotoSeridi extends StatefulWidget {
  const FotoSeridi(this.cihazId, {super.key, this.salt = false});
  final String cihazId;
  final bool salt;
  @override
  State<FotoSeridi> createState() => _FotoSeridiState();
}

class _FotoSeridiState extends State<FotoSeridi> {
  bool _mesgul = false;

  Future<void> _ekle() async {
    final kamera = await altSayfa<bool>(
      context,
      'Fotoğraf ekle',
      (c) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          OutlinedButton.icon(
            onPressed: () => Navigator.pop(c, true),
            icon: const Icon(Icons.photo_camera_outlined, size: 20),
            label: const Text('Kamerayla çek'),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: () => Navigator.pop(c, false),
            icon: const Icon(Icons.photo_library_outlined, size: 20),
            label: const Text('Galeriden seç'),
          ),
        ],
      ),
    );
    if (kamera == null || !mounted) return;
    final k = Kapsam.oku(context);
    setState(() => _mesgul = true);
    try {
      await k.ayarlar.fotoHedefYaz(widget.cihazId);
      final l = await fotoSec(
        kamera: kamera,
        enCok: Sinir.foto - k.defter.fotolari(widget.cihazId).length,
      );
      await k.ayarlar.fotoHedefYaz(null);
      await k.defter.fotolarEkle(widget.cihazId, l);
    } on IslemHatasi catch (h) {
      if (mounted) bildir(context, h.mesaj);
    } on Exception {
      await k.ayarlar.fotoHedefYaz(null);
      if (mounted) {
        bildir(
          context,
          kamera
              ? 'Fotoğraf çekilemedi. Kamera iznini kontrol edin.'
              : 'Fotoğraf alınamadı. Galeriden başka bir fotoğraf seçin.',
        );
      }
    } finally {
      if (mounted) setState(() => _mesgul = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = Kapsam.of(context).defter.fotolari(widget.cihazId);
    if (l.isEmpty && !_mesgul) {
      if (widget.salt) return const SizedBox.shrink();
      return OutlinedButton.icon(
        onPressed: _ekle,
        icon: const Icon(Icons.add_a_photo_outlined, size: 20),
        label: const Text('Fotoğraf ekle'),
      );
    }
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final (i, id) in l.indexed)
          Semantics(
            button: true,
            label: '${i + 1}. fotoğrafı aç',
            child: InkWell(
              key: ValueKey(id),
              onTap: () => git(context, FotoSayfasi(widget.cihazId, ilk: i, salt: widget.salt)),
              child: KucukFoto(id),
            ),
          ),
        if (_mesgul)
          const _Kutu(
            child: SizedBox.square(
              dimension: 24,
              child: CircularProgressIndicator(strokeWidth: 2, semanticsLabel: 'Fotoğraf ekleniyor'),
            ),
          )
        else if (!widget.salt && l.length < Sinir.foto)
          InkWell(
            onTap: _ekle,
            child: const _Kutu(
              child: Icon(Icons.add_a_photo_outlined, color: Renk.ana, semanticLabel: 'Fotoğraf ekle'),
            ),
          ),
      ],
    );
  }
}

class _Kutu extends StatelessWidget {
  const _Kutu({required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) => Container(
    width: 80,
    height: 80,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      color: Renk.yuzey,
      border: Border.all(color: Renk.cizgiGuclu),
      borderRadius: BorderRadius.circular(10),
    ),
    child: child,
  );
}

/// Listelerde ve şeritte görünen küçük kare. [id] boşsa yalnızca yerini tutar.
class KucukFoto extends StatefulWidget {
  const KucukFoto(this.id, {super.key, this.boyut = 80});
  final String? id;
  final double boyut;
  @override
  State<KucukFoto> createState() => _KucukFotoState();
}

class _KucukFotoState extends State<KucukFoto> {
  Future<Uint8List?>? _f;

  void _oku() {
    final id = widget.id;
    _f = id == null ? null : Kapsam.oku(context).defter.fotoKucuk(id);
  }

  @override
  void initState() {
    super.initState();
    _oku();
  }

  @override
  void didUpdateWidget(KucukFoto eski) {
    super.didUpdateWidget(eski);
    if (eski.id != widget.id) _oku();
  }

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(10),
    child: ColoredBox(
      color: Renk.zemin,
      child: SizedBox.square(
        dimension: widget.boyut,
        child: FutureBuilder(
          future: _f,
          builder: (_, s) => s.data == null
              ? const SizedBox.shrink()
              : Image.memory(s.data!, fit: BoxFit.cover, gaplessPlayback: true),
        ),
      ),
    ),
  );
}

/// Tam ekran fotoğraf; yana kaydırılır, iki parmakla büyütülür.
class FotoSayfasi extends StatefulWidget {
  const FotoSayfasi(this.cihazId, {super.key, this.ilk = 0, this.salt = false});
  final String cihazId;
  final int ilk;
  final bool salt;
  @override
  State<FotoSayfasi> createState() => _FotoSayfasiState();
}

class _FotoSayfasiState extends State<FotoSayfasi> {
  late final _sayfa = PageController(initialPage: widget.ilk);
  late int _i = widget.ilk;
  bool _buyutuldu = false;

  @override
  void dispose() {
    _sayfa.dispose();
    super.dispose();
  }

  Future<void> _sil(String id) async {
    final tamam = await onayla(
      context,
      baslik: 'Fotoğraf silinsin mi?',
      yazi: 'Silinen fotoğraf geri getirilemez.',
      dugme: 'Sil',
      tehlikeli: true,
    );
    if (!tamam || !mounted) return;
    final d = Kapsam.oku(context).defter;
    if (!await dene(context, () => d.fotoSil(widget.cihazId, id)) || !mounted) return;
    final kalan = d.fotolari(widget.cihazId).length;
    if (kalan == 0) return Navigator.pop(context);
    setState(() => _i = _i.clamp(0, kalan - 1));
  }

  Future<void> _kapak(String id) async {
    final d = Kapsam.oku(context).defter;
    if (!await dene(context, () => d.fotoKapak(widget.cihazId, id)) || !mounted) return;
    _sayfa.jumpToPage(0);
    bildir(context, 'Listede artık bu fotoğraf görünür.');
  }

  @override
  Widget build(BuildContext context) {
    final l = Kapsam.of(context).defter.fotolari(widget.cihazId);
    final i = l.isEmpty ? 0 : _i.clamp(0, l.length - 1);
    return Scaffold(
      appBar: AppBar(
        title: l.isEmpty ? null : Text('${i + 1} / ${l.length}'),
        actions: [
          if (!widget.salt && l.isNotEmpty) ...[
            if (i > 0)
              TextButton(onPressed: () => _kapak(l[i]), child: const Text('Kapak yap')),
            IconButton(
              tooltip: 'Fotoğrafı sil',
              icon: const Icon(Icons.delete_outline),
              onPressed: () => _sil(l[i]),
            ),
          ],
        ],
      ),
      body: PageView.builder(
        controller: _sayfa,
        physics: _buyutuldu ? const NeverScrollableScrollPhysics() : null,
        onPageChanged: (i) => setState(() {
          _i = i;
          _buyutuldu = false;
        }),
        itemCount: l.length,
        itemBuilder: (_, i) => _BuyukFoto(
          l[i],
          key: ValueKey(l[i]),
          buyutuldu: (b) {
            if (b != _buyutuldu) setState(() => _buyutuldu = b);
          },
        ),
      ),
    );
  }
}

class _BuyukFoto extends StatefulWidget {
  const _BuyukFoto(this.id, {super.key, required this.buyutuldu});
  final String id;
  final ValueChanged<bool> buyutuldu;
  @override
  State<_BuyukFoto> createState() => _BuyukFotoState();
}

class _BuyukFotoState extends State<_BuyukFoto> {
  late final Future<Uint8List?> _f = Kapsam.oku(context).defter.fotoBuyuk(widget.id);
  final _t = TransformationController();
  bool _buyuk = false;

  @override
  void initState() {
    super.initState();
    _t.addListener(() {
      final b = _t.value.getMaxScaleOnAxis() > 1.01;
      if (b == _buyuk) return;
      setState(() => _buyuk = b);
      widget.buyutuldu(b);
    });
  }

  @override
  void dispose() {
    _t.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FutureBuilder(
    future: _f,
    builder: (_, s) {
      if (s.hasError || (s.connectionState == ConnectionState.done && s.data == null)) {
        return const Center(child: BosHal(yazi: 'Fotoğraf açılamadı.'));
      }
      if (s.data == null) return const Center(child: CircularProgressIndicator());
      return InteractiveViewer(
        transformationController: _t,
        // Büyütülmemişken parmak hareketi sayfayı çevirir.
        panEnabled: _buyuk,
        maxScale: 4,
        child: Center(child: Image.memory(s.data!, semanticLabel: 'Cihaz fotoğrafı')),
      );
    },
  );
}
