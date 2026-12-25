import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/bicim.dart';
import '../../core/tema.dart';

/// Yazarken binlik nokta koyar: 12500 → 12.500
class ParaBicimi extends TextInputFormatter {
  const ParaBicimi();
  @override
  TextEditingValue formatEditUpdate(TextEditingValue eski, TextEditingValue yeni) {
    // Kullanıcı ondalık için nokta tuşuna bastıysa virgül say.
    var ham = yeni.text;
    final imlec = yeni.selection.end.clamp(0, ham.length);
    if (yeni.text.length == eski.text.length + 1 &&
        imlec == ham.length &&
        ham.endsWith('.')) {
      ham = '${ham.substring(0, ham.length - 1)},';
    }
    ham = ham.replaceAll(RegExp(r'[^0-9,]'), '');
    final v = ham.indexOf(',');
    var tam = (v < 0 ? ham : ham.substring(0, v)).replaceFirst(RegExp(r'^0+(?=[0-9])'), '');
    if (tam.length > 7) return eski;
    var kesir = v < 0 ? null : ham.substring(v + 1).replaceAll(',', '');
    if (kesir != null && kesir.length > 2) kesir = kesir.substring(0, 2);
    if (tam.isEmpty && kesir != null) tam = '0';
    final yazi = tam.isEmpty
        ? ''
        : '${paraYalin(int.parse(tam) * 100)}${kesir == null ? '' : ',$kesir'}';

    // İmleç, sağında kalan rakam sayısına göre yerleşir.
    final sagda = yeni.text
        .substring(imlec)
        .replaceAll(RegExp(r'[^0-9,]'), '')
        .length;
    var yer = yazi.length, sayilan = 0;
    while (yer > 0 && sayilan < sagda) {
      yer--;
      if (yazi[yer] != '.') sayilan++;
    }
    // Noktanın solunda dur; yoksa silme tuşu noktayı siler, rakam kalır.
    if (yer > 0 && yer < yazi.length && yazi[yer - 1] == '.') yer--;
    return TextEditingValue(
      text: yazi,
      selection: TextSelection.collapsed(offset: yer),
    );
  }
}

/// Uygulamadaki bütün yazı kutuları. Etiket kutunun üstünde durur, böylece
/// büyük yazıda kesilmez.
class Alan extends StatelessWidget {
  const Alan({
    super.key,
    required this.ad,
    required this.kontrol,
    this.degisti,
    this.hata,
    this.yardim,
    this.ipucu,
    this.klavye,
    this.bicim,
    this.buyukHarf = TextCapitalization.none,
    this.enCok,
    this.satir = 1,
    this.para = false,
    this.buyuk = false,
    this.odak,
    this.otomatikOdak = false,
    this.son,
    this.bitti = TextInputAction.next,
    this.sifreli = false,
  });

  final String ad;
  final TextEditingController kontrol;
  final ValueChanged<String>? degisti;
  final String? hata;
  final String? yardim;
  final String? ipucu;
  final TextInputType? klavye;
  final List<TextInputFormatter>? bicim;
  final TextCapitalization buyukHarf;
  final int? enCok;
  final int satir;
  final bool para;
  final bool buyuk;
  final FocusNode? odak;
  final bool otomatikOdak;
  final Widget? son;
  final TextInputAction bitti;

  /// Yazılan nokta olarak görünür; klavye öğrenmez ve önermez.
  final bool sifreli;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      ExcludeSemantics(
        child: Text(ad, style: Yazi.govde.copyWith(fontWeight: FontWeight.w500)),
      ),
      const SizedBox(height: 6),
      Semantics(
        label: ad,
        child: TextField(
          controller: kontrol,
          focusNode: odak,
          autofocus: otomatikOdak,
          onChanged: degisti,
          style: buyuk ? Yazi.baslik : Yazi.guclu.copyWith(fontWeight: FontWeight.w500),
          keyboardType: para
              ? const TextInputType.numberWithOptions(decimal: true)
              : klavye ?? (satir > 1 ? TextInputType.multiline : TextInputType.text),
          textInputAction: satir > 1 ? null : bitti,
          textCapitalization: buyukHarf,
          maxLines: satir,
          obscureText: sifreli,
          autocorrect: !sifreli,
          enableSuggestions: !sifreli,
          minLines: satir > 1 ? 2 : null,
          inputFormatters: [
            if (para) const ParaBicimi(),
            ...?bicim,
            if (enCok != null) LengthLimitingTextInputFormatter(enCok),
          ],
          scrollPadding: const EdgeInsets.all(96),
          decoration: InputDecoration(
            errorText: hata,
            helperText: yardim,
            hintText: ipucu,
            suffixText: para ? '₺' : null,
            suffixStyle: Yazi.guclu,
            suffixIcon: son,
          ),
        ),
      ),
    ],
  );
}

class RakamAlani extends FilteringTextInputFormatter {
  RakamAlani() : super.allow(RegExp('[0-9]'));
}
