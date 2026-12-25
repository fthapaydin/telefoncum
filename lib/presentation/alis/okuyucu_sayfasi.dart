import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../../core/kurallar/denetim.dart';
import '../../core/tema.dart';

/// Barkoddan IMEI veya seri no okur (A-1). Okunan numarayı döndürür.
class OkuyucuSayfasi extends StatefulWidget {
  const OkuyucuSayfasi({super.key, this.seri = false});
  final bool seri;
  @override
  State<OkuyucuSayfasi> createState() => _OkuyucuSayfasiState();
}

class _OkuyucuSayfasiState extends State<OkuyucuSayfasi> {
  final _kamera = MobileScannerController(detectionSpeed: DetectionSpeed.normal);
  bool _bitti = false;
  bool _baskaBarkod = false;

  @override
  void dispose() {
    _kamera.dispose();
    super.dispose();
  }

  void _okundu(BarcodeCapture b) {
    if (_bitti) return;
    for (final x in b.barcodes) {
      final ham = x.rawValue?.trim() ?? '';
      final sonuc = widget.seri
          ? (seriHatasi(ham) == null && !imeiGecerli(ham) ? ham.toUpperCase() : null)
          : barkoddanImei(ham);
      if (sonuc != null) {
        _bitti = true;
        HapticFeedback.mediumImpact();
        Navigator.pop(context, sonuc);
        return;
      }
    }
    if (b.barcodes.isNotEmpty && !_baskaBarkod) setState(() => _baskaBarkod = true);
  }

  @override
  Widget build(BuildContext context) {
    final ne = widget.seri ? 'seri no' : 'IMEI';
    return Scaffold(
      backgroundColor: Renk.murekkep,
      appBar: AppBar(
        backgroundColor: Renk.murekkep,
        foregroundColor: Renk.yuzey,
        systemOverlayStyle: SystemUiOverlayStyle.light,
        titleTextStyle: Yazi.guclu.copyWith(color: Renk.yuzey),
        title: Text(widget.seri ? 'Seri no okut' : 'IMEI okut'),
        actions: [
          ValueListenableBuilder(
            valueListenable: _kamera,
            builder: (_, s, _) => s.torchState == TorchState.unavailable
                ? const SizedBox.shrink()
                : IconButton(
                    tooltip: 'Işık',
                    onPressed: _kamera.toggleTorch,
                    icon: Icon(
                      s.torchState == TorchState.on ? Icons.flash_on : Icons.flash_off,
                    ),
                  ),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: MobileScanner(
              controller: _kamera,
              onDetect: _okundu,
              placeholderBuilder: (_) => Center(
                child: Text('Kamera açılıyor…', style: Yazi.govde.copyWith(color: Renk.yuzey)),
              ),
              errorBuilder: (_, h) => Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text(
                    h.errorCode == MobileScannerErrorCode.permissionDenied
                        ? 'Kamera izni verilmedi. Telefonun ayarlarından izin verin '
                              'veya numarayı elle yazın.'
                        : 'Kamera açılamadı. Numarayı elle yazın.',
                    style: Yazi.govde.copyWith(color: Renk.yuzey),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    _baskaBarkod
                        ? 'Bu barkod $ne değil. Üstünde ${widget.seri ? 'Serial No' : 'IMEI'} yazan barkodu gösterin.'
                        : widget.seri
                        ? 'Kutudaki seri no barkodunu gösterin.'
                        : 'Kutudaki IMEI barkodunu veya telefonda *#06# yazınca çıkan barkodu gösterin.',
                    style: Yazi.govde.copyWith(color: Renk.yuzey),
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Renk.yuzey,
                      side: const BorderSide(color: Renk.yuzey),
                    ),
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Elle yaz'),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
