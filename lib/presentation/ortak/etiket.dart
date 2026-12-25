import 'package:material_ui/material_ui.dart';

import '../../core/bicim.dart';
import '../../core/tema.dart';

/// Sarı fiyat etiketi: uygulamanın akılda kalan tek öğesi. Uygulamada, vitrinde
/// ve karekod çıktısında aynı biçimdedir.
class FiyatEtiketi extends StatelessWidget {
  const FiyatEtiketi(this.kurus, {super.key, this.buyuk = false});
  final int kurus;
  final bool buyuk;

  @override
  Widget build(BuildContext context) => CustomPaint(
    painter: const _EtiketCizimi(),
    child: Padding(
      // Delik yazıyla birlikte büyüdüğü için soldaki boşluk da büyür.
      padding: buyuk
          ? EdgeInsets.fromLTRB(MediaQuery.textScalerOf(context).scale(38), 9, 18, 9)
          : EdgeInsets.fromLTRB(MediaQuery.textScalerOf(context).scale(26), 5, 11, 5),
      child: Text(
        para(kurus),
        style: (buyuk ? Yazi.buyuk : Yazi.guclu).copyWith(
          fontWeight: FontWeight.w700,
        ),
      ),
    ),
  );
}

class _EtiketCizimi extends CustomPainter {
  const _EtiketCizimi();

  @override
  void paint(Canvas canvas, Size s) {
    final uc = (s.height * .36).clamp(8.0, 40.0);
    const r = Radius.circular(4);
    final delik = s.height * .1;
    final yol = Path()
      ..moveTo(uc, 0)
      ..lineTo(s.width - 4, 0)
      ..arcToPoint(Offset(s.width, 4), radius: r)
      ..lineTo(s.width, s.height - 4)
      ..arcToPoint(Offset(s.width - 4, s.height), radius: r)
      ..lineTo(uc, s.height)
      ..lineTo(2, s.height / 2 + 3)
      ..quadraticBezierTo(0, s.height / 2, 2, s.height / 2 - 3)
      ..close()
      ..addOval(
        Rect.fromCircle(center: Offset(uc + delik * .6, s.height / 2), radius: delik),
      )
      ..fillType = PathFillType.evenOdd;
    canvas.drawPath(yol, Paint()..color = Renk.etiket);
  }

  @override
  bool shouldRepaint(_EtiketCizimi old) => false;
}

/// Fiyatı yazılmamış cihaz.
class FiyatYok extends StatelessWidget {
  const FiyatYok({super.key});
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
    decoration: BoxDecoration(
      border: Border.all(color: Renk.cizgiGuclu),
      borderRadius: BorderRadius.circular(4),
    ),
    child: Text('Fiyat yok', style: Yazi.ikincil),
  );
}
