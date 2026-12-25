import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/bicim.dart';
import '../../core/tema.dart';
import '../../domain/hesap.dart';
import '../../domain/kayitlar.dart';
import '../ortak/kapsam.dart';
import '../ortak/parcalar.dart';
import '../ozet/ozet_sayfasi.dart';
import '../stok/cihaz_sayfasi.dart';
import 'veresiye_sayfasi.dart';

String hatirlatmaMesaji({
  required String ad,
  required String dukkan,
  required int kalan,
  DateTime? vade,
}) =>
    'Merhaba ${ad.split(' ').first}, $dukkan hesabınızda ${para(kalan)} borç görünüyor.'
    '${vade == null ? '' : ' Ödeme günü ${tarihYaz(vade)}.'} Bilginize.';

class KisiSayfasi extends StatelessWidget {
  const KisiSayfasi(this.id, {super.key});
  final String id;

  @override
  Widget build(BuildContext context) {
    final k = Kapsam.of(context);
    final d = k.defter;
    final kisi = d.kisi(id);
    if (k.ayarlar.musteriYanimda || kisi == null) {
      return Scaffold(
        appBar: AppBar(actions: const [MusteriDugmesi()]),
        body: const MusteriGorunumu(),
      );
    }
    final hareketler = d.hareketleri(id);
    final kalan = kalanBorc(hareketler);
    final vade = siradakiVade(hareketler);
    final simdi = d.saat();

    return Scaffold(
      appBar: AppBar(title: Text(kisi.ad), actions: const [MusteriDugmesi()]),
      body: ListView(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (kisi.telefon.isNotEmpty) Text(telefonYaz(kisi.telefon), style: Yazi.ikincil),
                const SizedBox(height: 12),
                Text('Kalan borç', style: Yazi.ikincil),
                Text(para(kalan), style: Yazi.buyuk),
                if (kalan > 0)
                  Text(
                    vadeYazisi(vade, simdi),
                    style: Yazi.govde.copyWith(
                      color: vade != null && gunFarki(simdi, vade) < 0 ? Renk.hata : Renk.ikincil,
                    ),
                  ),
                if (kalan > 0 && kisi.telefon.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  OutlinedButton(
                    onPressed: () => _hatirlat(context, kisi, kalan, vade),
                    child: const Text('WhatsApp\'tan hatırlat'),
                  ),
                ],
              ],
            ),
          ),
          Bolum(
            baslik: 'Hareketler',
            children: [
              for (final (i, h) in hareketler.indexed) ...[
                if (i > 0) const Divider(),
                _hareket(context, h),
              ],
            ],
          ),
        ],
      ),
      bottomNavigationBar: kalan <= 0
          ? null
          : AltDugme(
              child: FilledButton(
                onPressed: () => altSayfa<void>(
                  context,
                  'Tahsilat',
                  (_) => TutarFormu(
                    ad: 'Alınan para',
                    enCok: kalan,
                    kaydet: (_, t) => d.tahsilat(id, t),
                  ),
                ),
                child: const Text('Tahsilat gir'),
              ),
            ),
    );
  }

  Widget _hareket(BuildContext context, Hareket h) {
    final d = Kapsam.of(context).defter;
    final c = d.cihaz(h.cihazId);
    final terslendi = d.terslendi(h);
    final ad = switch (h.tip) {
      HareketTipi.borc => c?.baslik ?? 'Borç',
      HareketTipi.tahsilat => 'Tahsilat',
      HareketTipi.borcTersi => 'İade, borç kapandı',
      HareketTipi.tahsilatTersi => 'Yanlış tahsilat düzeltildi',
    };
    return AdDeger(
      ad,
      '${h.etki < 0 ? '−' : '+'}${para(h.tutar)}',
      alt: '${tarihYaz(h.tarih, simdi: d.saat())} ${saatYaz(h.tarih)}'
          '${terslendi ? ' · geçersiz' : ''}',
      stil: Yazi.govde.copyWith(
        fontWeight: FontWeight.w600,
        decoration: terslendi ? TextDecoration.lineThrough : null,
      ),
      dokun: h.tip == HareketTipi.borc && c != null
          ? () => git(context, CihazSayfasi(c.id))
          : h.tip == HareketTipi.tahsilat && !terslendi
          ? () => _duzelt(context, h)
          : null,
    );
  }

  Future<void> _duzelt(BuildContext context, Hareket h) async {
    final d = Kapsam.oku(context).defter;
    final tamam = await onayla(
      context,
      baslik: 'Bu tahsilat yanlış mı?',
      yazi: '${para(h.tutar)} tahsilat geçersiz sayılır ve borca geri eklenir. '
          'Satır silinmez, geçersiz olarak durur. Doğrusunu sonra yeniden girebilirsiniz.',
      dugme: 'Geçersiz say',
    );
    if (tamam && context.mounted) await dene(context, () => d.tahsilatDuzelt(h.id));
  }

  Future<void> _hatirlat(BuildContext context, Kisi kisi, int kalan, DateTime? vade) async {
    final k = Kapsam.oku(context);
    final mesaj = hatirlatmaMesaji(ad: kisi.ad, dukkan: k.defter.dukkan!.ad, kalan: kalan, vade: vade);
    if (k.ornek) {
      await altSayfa<void>(
        context,
        'Hazır mesaj',
        (c) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(mesaj, style: Yazi.govde),
            const SizedBox(height: 12),
            Text(
              'Gerçek dükkânda bu mesaj WhatsApp\'ta açılır, siz gönderirsiniz. '
              'Örnek dükkânda açılmaz.',
              style: Yazi.kucuk,
            ),
            const SizedBox(height: 16),
            FilledButton(onPressed: () => Navigator.pop(c), child: const Text('Tamam')),
          ],
        ),
      );
      return;
    }
    final acildi = await launchUrl(
      Uri.https('wa.me', '/${kisi.telefon.substring(1)}', {'text': mesaj}),
      mode: LaunchMode.externalApplication,
    ).catchError((_) => false);
    if (!acildi && context.mounted) bildir(context, 'WhatsApp açılamadı.');
  }
}
