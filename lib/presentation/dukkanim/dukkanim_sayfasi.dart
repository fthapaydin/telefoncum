import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../core/bicim.dart';
import '../../core/kurallar/denetim.dart';
import '../../core/kurallar/sinirlar.dart';
import '../../core/tema.dart';
import '../../data/ornek_dukkan.dart';
import '../ortak/alanlar.dart';
import '../ortak/kapsam.dart';
import '../ortak/parcalar.dart';
import 'yedek_sayfasi.dart';

class DukkanimSayfasi extends StatelessWidget {
  const DukkanimSayfasi({super.key});

  @override
  Widget build(BuildContext context) {
    final k = Kapsam.of(context);
    final d = k.defter;
    final dukkan = d.dukkan;
    final gizli = k.ayarlar.musteriYanimda;
    return Scaffold(
      appBar: AppBar(title: const Text('Dükkânım')),
      body: ListView(
        padding: const EdgeInsets.only(top: 4),
        children: [
          if (dukkan != null)
            Bolum(
              children: [
                AdDeger(
                  dukkan.ad,
                  'Düzelt',
                  alt: [telefonYaz(dukkan.telefon), if (dukkan.adres.isNotEmpty) dukkan.adres].join('\n'),
                  dokun: () => altSayfa<void>(context, 'Dükkân bilgisi', (_) => const _DukkanFormu()),
                ),
              ],
            ),
          Bolum(
            children: [
              SwitchListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                title: Text(gizli ? 'Müşteri görünümü' : 'Müşteri yanımda', style: Yazi.govde),
                subtitle: gizli
                    ? null
                    : Text(
                        'Alış fiyatı, masraf, kâr, veresiye ve bekleme süresi gizlenir. '
                        'Üstteki göz simgesiyle de açılır.',
                        style: Yazi.kucuk,
                      ),
                value: gizli,
                onChanged: (v) => k.ayarlar.musteriYanimda = v,
              ),
            ],
          ),
          if (!gizli)
            Bolum(
              children: [
                AdDeger(
                  'Yedek',
                  switch (k.ayarlar.sonYedek) {
                    null => 'Alınmadı',
                    final t => kacGun(t, d.saat()),
                  },
                  alt: 'Şifreli dosya ve geri yükleme',
                  dokun: () => git(context, const YedekSayfasi()),
                ),
                const Divider(),
                AdDeger(
                  'Çöp kutusu',
                  '${d.cop.length}',
                  alt: 'Silinen kayıt 30 gün durur',
                  dokun: () => git(context, const CopSayfasi()),
                ),
                const Divider(),
                AdDeger(
                  'Lisanslar',
                  '',
                  dokun: () async {
                    final p = await PackageInfo.fromPlatform();
                    if (!context.mounted) return;
                    showLicensePage(
                      context: context,
                      applicationName: uygulamaAdi,
                      applicationVersion: p.version,
                    );
                  },
                ),
              ],
            ),
          if (k.ornek && !gizli)
            Bolum(
              baslik: 'Örnek dükkân',
              bosluk: const EdgeInsets.all(14),
              children: [
                Text(
                  'Kayıtlar uydurmadır ve bu telefondan çıkmaz. İstediğinizi ekleyip '
                  'silebilirsiniz.',
                  style: Yazi.govde,
                ),
                const SizedBox(height: 12),
                OutlinedButton(
                  onPressed: () async {
                    if (!await onayla(
                          context,
                          baslik: 'Örnek dükkân baştan dolsun mu?',
                          yazi: 'Örnekte yaptığınız değişiklikler silinir, geri gelmez.',
                          dugme: 'Baştan doldur',
                        ) ||
                        !context.mounted) {
                      return;
                    }
                    await dene(context, () async {
                      await d.bosalt();
                      await ornekDoldur(d);
                      await k.ayarlar.taslakYaz(null);
                    });
                  },
                  child: const Text('Baştan doldur'),
                ),
                TextButton(
                  onPressed: () async {
                    final x = d.dukkan!;
                    if (!await onayla(
                          context,
                          baslik: 'Boş dükkânla denensin mi?',
                          yazi: 'Bütün örnek kayıtlar silinir. Sonra "Baştan doldur" ile geri getirebilirsiniz.',
                          dugme: 'Kayıtları boşalt',
                        ) ||
                        !context.mounted) {
                      return;
                    }
                    await dene(context, () async {
                      await d.bosalt();
                      await d.dukkanKaydet(ad: x.ad, telefon: x.telefon, adres: x.adres);
                    });
                  },
                  child: const Text('Boş dükkânla dene'),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

class _DukkanFormu extends StatefulWidget {
  const _DukkanFormu();
  @override
  State<_DukkanFormu> createState() => _DukkanFormuState();
}

class _DukkanFormuState extends State<_DukkanFormu> {
  late final _d = Kapsam.oku(context).defter;
  late final _ad = TextEditingController(text: _d.dukkan!.ad);
  late final _tel = TextEditingController(text: telefonYaz(_d.dukkan!.telefon));
  late final _adres = TextEditingController(text: _d.dukkan!.adres);
  bool _denendi = false;

  @override
  void dispose() {
    _ad.dispose();
    _tel.dispose();
    _adres.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final adH = adHatasi(_ad.text, alan: 'Dükkân adı');
    final telH = telefonHatasi(_tel.text, zorunlu: true);
    void yenile(String _) => setState(() {});
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Alan(ad: 'Dükkân adı', kontrol: _ad, enCok: Sinir.adEnCok, buyukHarf: TextCapitalization.words, degisti: yenile, hata: _denendi ? adH : null),
        const SizedBox(height: 16),
        Alan(ad: 'Telefon', kontrol: _tel, klavye: TextInputType.phone, enCok: 20, degisti: yenile, hata: _denendi ? telH : null),
        const SizedBox(height: 16),
        Alan(ad: 'Adres (tutanakta yazar)', kontrol: _adres, enCok: 160, bitti: TextInputAction.done),
        const SizedBox(height: 20),
        FilledButton(
          onPressed: () async {
            setState(() => _denendi = true);
            if (adH != null || telH != null) return;
            final tamam = await dene(
              context,
              () => _d.dukkanKaydet(ad: _ad.text, telefon: _tel.text, adres: _adres.text),
            );
            if (tamam && context.mounted) Navigator.pop(context);
          },
          child: const Text('Kaydet'),
        ),
      ],
    );
  }
}

class CopSayfasi extends StatelessWidget {
  const CopSayfasi({super.key});

  @override
  Widget build(BuildContext context) {
    final d = Kapsam.of(context).defter;
    return Scaffold(
      appBar: AppBar(title: const Text('Çöp kutusu')),
      body: d.cop.isEmpty
          ? const Align(
              alignment: Alignment.topCenter,
              child: BosHal(yazi: 'Çöp kutusu boş.'),
            )
          : ListView(
              padding: const EdgeInsets.only(top: 4),
              children: [
                Bolum(
                  children: [
                    for (final (i, c) in d.cop.indexed) ...[
                      if (i > 0) const Divider(),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(14, 8, 6, 8),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(c.baslik, style: Yazi.guclu),
                                  Text(
                                    '${Sinir.copGun - gunFarki(c.silindi!, d.saat())} gün sonra kalıcı silinir',
                                    style: Yazi.kucuk,
                                  ),
                                ],
                              ),
                            ),
                            TextButton(
                              onPressed: () => dene(context, () => d.geriAl(c.id)),
                              child: const Text('Geri al'),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
    );
  }
}
