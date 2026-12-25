import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/tema.dart';

class ImzaKontrol extends ChangeNotifier {
  final List<List<Offset>> cizgiler = [];
  Size boyut = Size.zero;

  /// Tek nokta veya küçük bir çizik imza sayılmaz.
  bool get dolu {
    var uzunluk = 0.0;
    for (final c in cizgiler) {
      for (var i = 1; i < c.length; i++) {
        uzunluk += (c[i] - c[i - 1]).distance;
      }
    }
    return uzunluk > 60;
  }

  void basla(Offset o) {
    cizgiler.add([o]);
    notifyListeners();
  }

  void ekle(Offset o) {
    cizgiler.last.add(o);
    notifyListeners();
  }

  void temizle() {
    cizgiler.clear();
    notifyListeners();
  }

  Future<Uint8List?> png() async {
    if (!dolu) return null;
    final k = ui.PictureRecorder();
    final olcek = 600 / boyut.width;
    final tuval = Canvas(k)..scale(olcek);
    _ciz(tuval, cizgiler);
    final r = await k.endRecording().toImage(600, (boyut.height * olcek).ceil());
    final b = await r.toByteData(format: ui.ImageByteFormat.png);
    r.dispose();
    return b!.buffer.asUint8List();
  }
}

void _ciz(Canvas tuval, List<List<Offset>> cizgiler) {
  final kalem = Paint()
    ..color = Renk.murekkep
    ..strokeWidth = 2.6
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round
    ..style = PaintingStyle.stroke;
  for (final c in cizgiler) {
    final y = Path()..moveTo(c.first.dx, c.first.dy);
    for (var i = 1; i < c.length; i++) {
      final orta = (c[i - 1] + c[i]) / 2;
      y.quadraticBezierTo(c[i - 1].dx, c[i - 1].dy, orta.dx, orta.dy);
    }
    y.lineTo(c.last.dx + .1, c.last.dy);
    tuval.drawPath(y, kalem);
  }
}

class ImzaAlani extends StatelessWidget {
  const ImzaAlani(this.k, {super.key});
  final ImzaKontrol k;

  @override
  Widget build(BuildContext context) => Semantics(
    label: 'İmza alanı',
    child: Container(
      height: 170,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: Renk.yuzey,
        border: Border.all(color: Renk.cizgiGuclu),
        borderRadius: BorderRadius.circular(10),
      ),
      // Sayfa kaymasın diye dokunuşu hemen üstlenir.
      child: RawGestureDetector(
        gestures: {
          _HemenAl: GestureRecognizerFactoryWithHandlers<_HemenAl>(
            _HemenAl.new,
            (g) => g
              ..onStart = ((d) => k.basla(d.localPosition))
              ..onUpdate = ((d) => k.ekle(d.localPosition)),
          ),
        },
        child: LayoutBuilder(
          builder: (_, s) {
            k.boyut = s.biggest;
            return ListenableBuilder(
              listenable: k,
              builder: (_, _) => Stack(
                fit: StackFit.expand,
                children: [
                  CustomPaint(painter: _ImzaCizimi(k)),
                  if (k.cizgiler.isEmpty)
                    Center(child: Text('Satıcı buraya imzalar', style: Yazi.ikincil)),
                ],
              ),
            );
          },
        ),
      ),
    ),
  );
}

class _HemenAl extends PanGestureRecognizer {
  @override
  void addAllowedPointer(PointerDownEvent event) {
    super.addAllowedPointer(event);
    resolve(GestureDisposition.accepted);
  }
}

class _ImzaCizimi extends CustomPainter {
  _ImzaCizimi(this.k) : super(repaint: k);
  final ImzaKontrol k;
  @override
  void paint(Canvas canvas, Size size) => _ciz(canvas, k.cizgiler);
  @override
  bool shouldRepaint(_ImzaCizimi old) => old.k != k;
}
