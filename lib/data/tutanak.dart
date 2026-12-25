
import 'package:flutter/services.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart';

import '../core/bicim.dart';
import '../domain/kayitlar.dart';
import 'depo.dart';

/// Alım tutanağı (A-6). Metin yayından önce hukukçuya gösterilecek; uygulama
/// belgenin hukuken geçerli olduğunu söylemez (specs/03, bölüm 5).
Future<Uint8List> tutanakPdf({
  required Dukkan dukkan,
  required Cihaz cihaz,
  required Gizli gizli,
  required bool ornek,
}) async {
  final yazi = Font.ttf(await rootBundle.load('assets/yazi/IBMPlexSans-Regular.ttf'));
  final kalin = Font.ttf(await rootBundle.load('assets/yazi/IBMPlexSans-SemiBold.ttf'));
  final c = cihaz;

  Widget satir(String ad, String deger) => Container(
    padding: const EdgeInsets.symmetric(vertical: 5),
    decoration: const BoxDecoration(
      border: Border(bottom: BorderSide(color: PdfColors.grey400, width: .5)),
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(width: 130, child: Text(ad)),
        Expanded(child: Text(deger, style: TextStyle(font: kalin))),
      ],
    ),
  );
  Widget baslik(String s) => Padding(
    padding: const EdgeInsets.only(top: 18, bottom: 4),
    child: Text(s, style: TextStyle(font: kalin, fontSize: 13)),
  );

  final belge = Document(title: 'Alım tutanağı', theme: ThemeData.withFont(base: yazi, bold: kalin));
  belge.addPage(
    Page(
      pageFormat: PdfPageFormat.a4,
      margin: const EdgeInsets.all(48),
      build: (_) => DefaultTextStyle(
        style: TextStyle(font: yazi, fontSize: 11, lineSpacing: 2),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(dukkan.ad, style: TextStyle(font: kalin, fontSize: 15)),
                      Text(telefonYaz(dukkan.telefon)),
                      if (dukkan.adres.isNotEmpty) Text(dukkan.adres),
                    ],
                  ),
                ),
                if (ornek)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(border: Border.all(width: 1.5)),
                    child: Text('ÖRNEK', style: TextStyle(font: kalin, fontSize: 15)),
                  ),
              ],
            ),
            SizedBox(height: 22),
            Text(
              'İkinci el cihaz alım tutanağı',
              style: TextStyle(font: kalin, fontSize: 19),
            ),
            baslik('Cihaz'),
            satir('Model', c.baslik),
            satir(c.imei != null ? 'IMEI' : 'Seri no', c.kimlik),
            if (c.renk != null) satir('Renk', c.renk!),
            baslik('Satan kişi'),
            satir('Adı', c.saticiAd),
            if (c.saticiTel.isNotEmpty) satir('Telefonu', telefonYaz(c.saticiTel)),
            if (gizli.kimlikNo.isNotEmpty) satir('T.C. kimlik no', gizli.kimlikNo),
            baslik('Alım'),
            satir('Bedel', para(c.alis)),
            satir('Tarih', '${tarihYaz(c.alisTarih)} ${saatYaz(c.alisTarih)}'),
            SizedBox(height: 20),
            Text(
              'Yukarıda bilgileri yazılı cihazı belirtilen bedelle ${dukkan.ad} '
              'işletmesine sattım ve bedelini aldım. Cihazın bana ait olduğunu, '
              'üzerinde başkasının hakkı bulunmadığını beyan ederim.',
            ),
            SizedBox(height: 26),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Satan'),
                    SizedBox(
                      width: 200,
                      height: 70,
                      child: gizli.imza == null
                          ? null
                          : Image(MemoryImage(gizli.imza!), alignment: Alignment.centerLeft),
                    ),
                    Text(c.saticiAd, style: TextStyle(font: kalin)),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Alan'),
                    SizedBox(width: 180, height: 70),
                    Text(dukkan.ad, style: TextStyle(font: kalin)),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    ),
  );
  return belge.save();
}
