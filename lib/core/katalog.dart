/// Türkiye'de ikinci el dolaşan cihazların listesi (A-9). Telefonla birlikte
/// gelir, internet istemez. Listede olmayan cihaz elle yazılır.
///
/// Kaynak: Apple adları, hafızaları ve renkleri support.apple.com model
/// sayfaları; diğer markalar Google Play'in herkese açık cihaz listesi. Play'siz
/// Huawei'ler ve kulaklıklar o listede yoktur, elle yazılmıştır
/// (Aralık 2026). Yeni model eklemek için ilgili satırın başına yazmak yeter.
library;

enum CihazTuru {
  telefon('Telefon'),
  tablet('Tablet'),
  saat('Saat'),
  kulaklik('Kulaklık');

  const CihazTuru(this.ad);
  final String ad;
}

class KatalogModel {
  const KatalogModel(this.marka, this.ad, this.tur, {this.hafizalar, this.renkler});
  final String marka;
  final String ad;
  final CihazTuru tur;

  /// Yalnızca üreticisinden doğrulanan modellerde dolu.
  final List<String>? hafizalar;
  final List<String>? renkler;
}

const genelHafizalar = ['32 GB', '64 GB', '128 GB', '256 GB', '512 GB', '1 TB'];
const genelRenkler = [
  'Siyah', 'Beyaz', 'Gri', 'Gümüş', 'Mavi', 'Lacivert', //
  'Yeşil', 'Mor', 'Pembe', 'Altın', 'Kırmızı', 'Turuncu',
];

// ad | hafıza | renk
const _iphone = '''
iPhone 18 Pro Max|256,512,1T,2T|Siyah,Gümüş,Buzul,Bordo
iPhone 18 Pro|256,512,1T,2T|Siyah,Gümüş,Buzul,Bordo
iPhone Duo|256,512,1T,2T|Gece mavisi,Yıldız beyazı
iPhone 17 Pro Max|256,512,1T,2T|Gümüş,Kozmik turuncu,Koyu mavi
iPhone 17 Pro|256,512,1T|Gümüş,Kozmik turuncu,Koyu mavi
iPhone Air|256,512,1T|Uzay siyahı,Bulut beyazı,Açık altın,Gök mavisi
iPhone 17|256,512|Siyah,Beyaz,Sis mavisi,Adaçayı,Lavanta
iPhone 17e|256,512|Siyah,Beyaz,Pembe
iPhone 16 Pro Max|256,512,1T|Siyah titanyum,Beyaz titanyum,Natürel titanyum,Çöl titanyum
iPhone 16 Pro|128,256,512,1T|Siyah titanyum,Beyaz titanyum,Natürel titanyum,Çöl titanyum
iPhone 16 Plus|128,256,512|Siyah,Beyaz,Pembe,Deniz yeşili,Laciverttaşı
iPhone 16|128,256,512|Siyah,Beyaz,Pembe,Deniz yeşili,Laciverttaşı
iPhone 16e|128,256,512|Siyah,Beyaz
iPhone 15 Pro Max|256,512,1T|Siyah titanyum,Beyaz titanyum,Mavi titanyum,Natürel titanyum
iPhone 15 Pro|128,256,512,1T|Siyah titanyum,Beyaz titanyum,Mavi titanyum,Natürel titanyum
iPhone 15 Plus|128,256,512|Siyah,Mavi,Yeşil,Sarı,Pembe
iPhone 15|128,256,512|Siyah,Mavi,Yeşil,Sarı,Pembe
iPhone 14 Pro Max|128,256,512,1T|Uzay siyahı,Gümüş,Altın,Derin mor
iPhone 14 Pro|128,256,512,1T|Uzay siyahı,Gümüş,Altın,Derin mor
iPhone 14 Plus|128,256,512|Gece yarısı,Yıldız ışığı,Mavi,Mor,Sarı,Kırmızı
iPhone 14|128,256,512|Gece yarısı,Yıldız ışığı,Mavi,Mor,Sarı,Kırmızı
iPhone 13 Pro Max|128,256,512,1T|Grafit,Altın,Gümüş,Köknar yeşili,Sierra mavisi
iPhone 13 Pro|128,256,512,1T|Grafit,Altın,Gümüş,Köknar yeşili,Sierra mavisi
iPhone 13|128,256,512|Gece yarısı,Yıldız ışığı,Mavi,Pembe,Yeşil,Kırmızı
iPhone 13 mini|128,256,512|Gece yarısı,Yıldız ışığı,Mavi,Pembe,Yeşil,Kırmızı
iPhone 12 Pro Max|128,256,512|Gümüş,Grafit,Altın,Pasifik mavisi
iPhone 12 Pro|128,256,512|Gümüş,Grafit,Altın,Pasifik mavisi
iPhone 12|64,128,256|Siyah,Beyaz,Kırmızı,Yeşil,Mavi,Mor
iPhone 12 mini|64,128,256|Siyah,Beyaz,Kırmızı,Yeşil,Mavi,Mor
iPhone SE (3. nesil)|64,128,256|Gece yarısı,Yıldız ışığı,Kırmızı
iPhone SE (2. nesil)|64,128,256|Siyah,Beyaz,Kırmızı
iPhone 11 Pro Max|64,256,512|Gümüş,Uzay grisi,Altın,Gece yeşili
iPhone 11 Pro|64,256,512|Gümüş,Uzay grisi,Altın,Gece yeşili
iPhone 11|64,128,256|Siyah,Beyaz,Mor,Yeşil,Sarı,Kırmızı
iPhone XS Max|64,256,512|Gümüş,Uzay grisi,Altın
iPhone XS|64,256,512|Gümüş,Uzay grisi,Altın
iPhone XR|64,128,256|Siyah,Beyaz,Mavi,Sarı,Mercan,Kırmızı
iPhone X|64,256|Gümüş,Uzay grisi
iPhone 8 Plus|64,128,256|Altın,Gümüş,Uzay grisi,Kırmızı
iPhone 8|64,128,256|Altın,Gümüş,Uzay grisi,Kırmızı
iPhone 7 Plus|32,128,256|Siyah,Simsiyah,Altın,Roze altın,Gümüş,Kırmızı
iPhone 7|32,128,256|Siyah,Simsiyah,Altın,Roze altın,Gümüş,Kırmızı
''';

const _tur = CihazTuru.values;

/// Marka sırası ekrandaki sıradır. Virgülle ayrılır, yeniler önce.
/// Sıra: telefon, tablet, saat, kulaklık.
const _digerleri = <String, List<String>>{
  'Apple': [
    '',
    'iPad Pro 13 (M5), iPad Pro 11 (M5), iPad Pro 13 (M4), iPad Pro 11 (M4), '
        'iPad Pro 12.9 (6. nesil), iPad Pro 11 (4. nesil), iPad Pro 12.9 (5. nesil), '
        'iPad Pro 11 (3. nesil), iPad Pro 12.9 (4. nesil), iPad Pro 11 (2. nesil), '
        'iPad Pro 12.9 (3. nesil), iPad Pro 11 (1. nesil), iPad Pro 12.9 (2. nesil), '
        'iPad Pro 10.5, iPad Air 13 (M4), iPad Air 11 (M4), iPad Air 13 (M3), '
        'iPad Air 11 (M3), iPad Air 13 (M2), iPad Air 11 (M2), iPad Air (5. nesil), '
        'iPad Air (4. nesil), iPad Air (3. nesil), iPad mini (A20 Pro), '
        'iPad mini (A17 Pro), iPad mini (6. nesil), iPad mini (5. nesil), iPad (A16), '
        'iPad (10. nesil), iPad (9. nesil), iPad (8. nesil), iPad (7. nesil), '
        'iPad (6. nesil), iPad (5. nesil)',
    'Apple Watch Ultra 4, Apple Watch Series 12, Apple Watch Ultra 3, '
        'Apple Watch Series 11, Apple Watch SE 3, Apple Watch Series 10, '
        'Apple Watch Ultra 2, Apple Watch Series 9, Apple Watch Ultra, '
        'Apple Watch Series 8, Apple Watch SE 2, Apple Watch Series 7, '
        'Apple Watch Series 6, Apple Watch SE, Apple Watch Series 5, '
        'Apple Watch Series 4, Apple Watch Series 3',
    'AirPods 5, AirPods Max 2, AirPods Pro 3, AirPods 4 (ANC), AirPods 4, '
        'AirPods Pro 2, AirPods Pro, AirPods 3, AirPods 2, AirPods 1, AirPods Max',
  ],
  'Samsung': [
    'Galaxy S26 Ultra, Galaxy S26+, Galaxy S26, Galaxy S26 FE, Galaxy S25 Ultra, '
        'Galaxy S25 Edge, Galaxy S25+, Galaxy S25, Galaxy S25 FE, Galaxy S24 Ultra, '
        'Galaxy S24+, Galaxy S24, Galaxy S24 FE, Galaxy S23 Ultra, Galaxy S23+, '
        'Galaxy S23, Galaxy S23 FE, Galaxy S22 Ultra, Galaxy S22+, Galaxy S22, '
        'Galaxy S21 Ultra, Galaxy S21+, Galaxy S21, Galaxy S21 FE, Galaxy S20 Ultra, '
        'Galaxy S20+, Galaxy S20, Galaxy S20 FE, Galaxy S10+, Galaxy S10, Galaxy S10e, '
        'Galaxy S10 Lite, Galaxy S9+, Galaxy S9, Galaxy S8+, Galaxy S8, '
        'Galaxy Z Fold8 Ultra, Galaxy Z Fold8, Galaxy Z Flip8, Galaxy Z Fold7, '
        'Galaxy Z Flip7, Galaxy Z Flip7 FE, Galaxy Z Fold6, Galaxy Z Flip6, '
        'Galaxy Z Fold5, Galaxy Z Flip5, Galaxy Z Fold4, Galaxy Z Flip4, '
        'Galaxy Z Fold3, Galaxy Z Flip3, Galaxy Z Fold2, Galaxy Z Flip, '
        'Galaxy A57, Galaxy A56, Galaxy A55, Galaxy A54, Galaxy A53, Galaxy A52s, '
        'Galaxy A52, Galaxy A51, Galaxy A50, Galaxy A37, Galaxy A36, Galaxy A35, '
        'Galaxy A34, Galaxy A33, Galaxy A32, Galaxy A31, Galaxy A30s, Galaxy A30, '
        'Galaxy A27, Galaxy A26, Galaxy A25, Galaxy A24, Galaxy A23, Galaxy A22, '
        'Galaxy A21s, Galaxy A20s, Galaxy A20, Galaxy A18, Galaxy A17, Galaxy A16, '
        'Galaxy A15, Galaxy A14, Galaxy A13, Galaxy A12, Galaxy A11, Galaxy A10s, '
        'Galaxy A10, Galaxy A07, Galaxy A06, Galaxy A05s, Galaxy A05, Galaxy A04s, '
        'Galaxy A04e, Galaxy A04, Galaxy A03s, Galaxy A03 Core, Galaxy A03, '
        'Galaxy A02s, Galaxy A02, Galaxy A01, Galaxy A80, Galaxy A73, Galaxy A72, '
        'Galaxy A71, Galaxy A70, Galaxy A42, Galaxy A41, Galaxy A40, '
        'Galaxy M56, Galaxy M55, Galaxy M54, Galaxy M53, Galaxy M52, Galaxy M51, '
        'Galaxy M36, Galaxy M35, Galaxy M34, Galaxy M33, Galaxy M32, Galaxy M31s, '
        'Galaxy M31, Galaxy M30s, Galaxy M23, Galaxy M22, Galaxy M21, Galaxy M20, '
        'Galaxy M16, Galaxy M15, Galaxy M14, Galaxy M13, Galaxy M12, Galaxy M11, '
        'Galaxy M10, Galaxy Note20 Ultra, Galaxy Note20, Galaxy Note10+, '
        'Galaxy Note10, Galaxy Note10 Lite, Galaxy Note9, Galaxy Note8, '
        'Galaxy J8, Galaxy J7 Prime, Galaxy J7 Pro, Galaxy J7, Galaxy J6+, Galaxy J6, '
        'Galaxy J5 Prime, Galaxy J5 Pro, Galaxy J5, Galaxy J4+, Galaxy J4, '
        'Galaxy XCover7 Pro, Galaxy XCover7, Galaxy XCover6 Pro, Galaxy XCover 5',
    'Galaxy Tab S12 Ultra, Galaxy Tab S12+, Galaxy Tab S11 Ultra, Galaxy Tab S11, '
        'Galaxy Tab S10 Ultra, Galaxy Tab S10+, Galaxy Tab S10 FE+, Galaxy Tab S10 FE, '
        'Galaxy Tab S10 Lite, Galaxy Tab S9 Ultra, Galaxy Tab S9+, Galaxy Tab S9, '
        'Galaxy Tab S9 FE+, Galaxy Tab S9 FE, Galaxy Tab S8 Ultra, Galaxy Tab S8+, '
        'Galaxy Tab S8, Galaxy Tab S7+, Galaxy Tab S7, Galaxy Tab S7 FE, '
        'Galaxy Tab S6 Lite, Galaxy Tab S6, Galaxy Tab A11+, Galaxy Tab A11, '
        'Galaxy Tab A9+, Galaxy Tab A9, Galaxy Tab A8, Galaxy Tab A7 Lite, Galaxy Tab A7',
    'Galaxy Watch Ultra2, Galaxy Watch9, Galaxy Watch Ultra, Galaxy Watch8 Classic, '
        'Galaxy Watch8, Galaxy Watch7, Galaxy Watch FE, Galaxy Watch6 Classic, '
        'Galaxy Watch6, Galaxy Watch5 Pro, Galaxy Watch5, Galaxy Watch4 Classic, '
        'Galaxy Watch4',
    'Galaxy Buds3 Pro, Galaxy Buds3, Galaxy Buds FE, Galaxy Buds2 Pro, Galaxy Buds2, '
        'Galaxy Buds Pro, Galaxy Buds Live, Galaxy Buds+, Galaxy Buds',
  ],
  'Xiaomi': [
    'Xiaomi 17 Ultra, Xiaomi 17T Pro, Xiaomi 17T, Xiaomi 17, Xiaomi 15 Ultra, '
        'Xiaomi 15T Pro, Xiaomi 15T, Xiaomi 15, Xiaomi 14 Ultra, Xiaomi 14T Pro, '
        'Xiaomi 14T, Xiaomi 14, Xiaomi 13 Ultra, Xiaomi 13 Pro, Xiaomi 13T Pro, '
        'Xiaomi 13T, Xiaomi 13, Xiaomi 13 Lite, Xiaomi 12 Pro, Xiaomi 12T Pro, '
        'Xiaomi 12T, Xiaomi 12, Xiaomi 12X, Xiaomi 12 Lite, Xiaomi 11T Pro, '
        'Xiaomi 11T, Xiaomi 11 Lite 5G NE, Mi 11 Ultra, Mi 11, Mi 11 Lite, '
        'Mi 10T Pro, Mi 10T, Mi 10T Lite, Mi 10 Pro, Mi 10, Mi 10 Lite 5G, '
        'Mi Note 10 Lite, Mi Note 10, Mi 9T Pro, Mi 9T, Mi 9 SE, Mi 9 Lite, '
        'Mi A3, Mi A2 Lite, Mi A2, Mi A1',
    'Xiaomi Pad 8 Pro, Xiaomi Pad 8, Xiaomi Pad 7 Pro, Xiaomi Pad 7, Xiaomi Pad Mini, '
        'Xiaomi Pad 6S Pro 12.4, Xiaomi Pad 6, Xiaomi Pad 5',
    'Xiaomi Watch 5, Xiaomi Watch 2 Pro, Xiaomi Watch 2',
    '',
  ],
  'Redmi': [
    'Redmi Note 14 Pro+ 5G, Redmi Note 14 Pro 5G, Redmi Note 14 Pro, Redmi Note 14S, '
        'Redmi Note 14 5G, Redmi Note 14, Redmi Note 13 Pro+ 5G, Redmi Note 13 Pro 5G, '
        'Redmi Note 13 Pro, Redmi Note 13 5G, Redmi Note 13, Redmi Note 12 Pro+ 5G, '
        'Redmi Note 12 Pro 5G, Redmi Note 12 Pro, Redmi Note 12S, Redmi Note 12 5G, '
        'Redmi Note 12, Redmi Note 11 Pro+ 5G, Redmi Note 11 Pro 5G, Redmi Note 11 Pro, '
        'Redmi Note 11S, Redmi Note 11, Redmi Note 10 Pro, Redmi Note 10S, '
        'Redmi Note 10 5G, Redmi Note 10, Redmi Note 9 Pro, Redmi Note 9S, '
        'Redmi Note 9T, Redmi Note 9, Redmi Note 8 Pro, Redmi Note 8, Redmi Note 7, '
        'Redmi Note 5, Redmi 15C, Redmi 15, Redmi 14C, Redmi 13C, Redmi 13, Redmi 12C, '
        'Redmi 12, Redmi 10C, Redmi 10A, Redmi 10 2022, Redmi 10, Redmi 9T, Redmi 9C, '
        'Redmi 9A, Redmi 9, Redmi 8A, Redmi 8, Redmi 7A, Redmi 7, Redmi 6A, Redmi 6, '
        'Redmi A5, Redmi A3, Redmi A2+, Redmi A2, Redmi A1',
    'Redmi Pad 2 Pro, Redmi Pad 2, Redmi Pad Pro, Redmi Pad SE 8.7, Redmi Pad SE, Redmi Pad',
    '',
    '',
  ],
  'POCO': [
    'POCO F9 Ultra, POCO F9 Pro, POCO F8 Ultra, POCO F8 Pro, POCO F6 Pro, POCO F6, '
        'POCO F5, POCO F4 GT, POCO F4, POCO F3, POCO F2 Pro, POCO F1, POCO X8 Pro Max, '
        'POCO X8 Pro, POCO X7 Pro, POCO X7, POCO X6 Pro 5G, POCO X6 5G, POCO X5 Pro 5G, '
        'POCO X4 Pro 5G, POCO X4 GT, POCO X3 Pro, POCO X3 NFC, POCO X3, POCO M8 Pro 5G, '
        'POCO M8 5G, POCO M7 Pro 5G, POCO M7, POCO M6 Pro, POCO M6, POCO M5s, POCO M5, '
        'POCO M4 Pro 5G, POCO M4 Pro, POCO M4 5G, POCO M3 Pro 5G, POCO M3, POCO C85, '
        'POCO C75, POCO C71, POCO C65',
    'POCO Pad M1, POCO Pad C1, POCO Pad',
    '',
    '',
  ],
  'Huawei': [
    'Huawei Pura 80 Ultra, Huawei Pura 80 Pro, Huawei Pura 80, Huawei Pura 70 Ultra, '
        'Huawei Pura 70 Pro, Huawei Pura 70, Huawei Mate X6, Huawei Mate 50 Pro, '
        'Huawei Mate 40 Pro, Huawei Mate 30 Pro, Huawei Mate 20 Pro, Huawei Mate 20, '
        'Huawei Mate 20 Lite, Huawei Mate 10 Pro, Huawei Mate 10 Lite, Huawei P60 Pro, '
        'Huawei P50 Pro, Huawei P40 Pro, Huawei P40, Huawei P40 Lite, Huawei P30 Pro, '
        'Huawei P30, Huawei P30 Lite, Huawei P20 Pro, Huawei P20, Huawei P20 Lite, '
        'Huawei P10 Plus, Huawei P10, Huawei P10 Lite, Huawei P9 Lite, Huawei nova 14 Pro, '
        'Huawei nova 13 Pro, Huawei nova 13, Huawei nova 12s, Huawei nova 12i, '
        'Huawei nova 11 Pro, Huawei nova 11, Huawei nova 11i, Huawei nova 10 Pro, '
        'Huawei nova 10, Huawei nova 10 SE, Huawei nova 9, Huawei nova 9 SE, '
        'Huawei nova 8i, Huawei nova 7 Pro, Huawei nova 7, Huawei nova 7i, '
        'Huawei nova 5T, Huawei nova 3i, Huawei nova Y91, Huawei nova Y90, '
        'Huawei nova Y72, Huawei nova Y70, Huawei nova Y61, Huawei P Smart 2021, '
        'Huawei P Smart Pro, Huawei P Smart Z, Huawei P Smart 2019, Huawei P Smart, '
        'Huawei Y9s, Huawei Y9 Prime 2019, Huawei Y9 2019, Huawei Y8p, Huawei Y7 2019, '
        'Huawei Y7 2018, Huawei Y7a, Huawei Y6p, Huawei Y6s, Huawei Y6 2019, '
        'Huawei Y6 2018, Huawei Y5p, Huawei Y5 2019',
    'Huawei MatePad Pro 13.2, Huawei MatePad Pro 11, Huawei MatePad 11.5 S, '
        'Huawei MatePad 11.5, Huawei MatePad Air, Huawei MatePad 11, Huawei MatePad SE, '
        'Huawei MatePad T10s, Huawei MatePad T10, Huawei MediaPad T5, Huawei MediaPad T3 10',
    'Huawei Watch 5, Huawei Watch 4 Pro, Huawei Watch 4, Huawei Watch 3 Pro, '
        'Huawei Watch 3, Huawei Watch GT 6 Pro, Huawei Watch GT 6, Huawei Watch GT 5 Pro, '
        'Huawei Watch GT 5, Huawei Watch GT 4, Huawei Watch GT 3 Pro, Huawei Watch GT 3, '
        'Huawei Watch GT 2 Pro, Huawei Watch GT 2, Huawei Watch Fit 4 Pro, '
        'Huawei Watch Fit 4, Huawei Watch Fit 3, Huawei Watch Fit 2',
    'Huawei FreeBuds Pro 4, Huawei FreeBuds Pro 3, Huawei FreeBuds Pro 2, '
        'Huawei FreeBuds 6i, Huawei FreeBuds 5i, Huawei FreeBuds SE 3, Huawei FreeClip',
  ],
  'Honor': [
    'Honor 600 Pro, Honor 600, Honor 600 Lite, Honor 400 Pro, Honor 400, '
        'Honor 400 Lite, Honor 200 Pro, Honor 200, Honor 200 Lite, Honor 100 Pro, '
        'Honor 100, Honor 90, Honor 90 Lite, Honor 70, Honor 70 Lite, Honor 50, '
        'Honor 50 Lite, Honor Magic8 Pro, Honor Magic8 Lite, Honor Magic7 Pro, '
        'Honor Magic7 Lite, Honor Magic6 Pro, Honor Magic6 Lite 5G, Honor Magic5 Pro, '
        'Honor Magic5 Lite 5G, Honor Magic4 Pro, Honor Magic4 Lite, Honor Magic V5, '
        'Honor Magic V3, Honor Magic V2, Honor X9d, Honor X9c, Honor X9b 5G, '
        'Honor X9a 5G, Honor X9, Honor X8d, Honor X8c, Honor X8b, Honor X8a, Honor X8, '
        'Honor X7d, Honor X7c, Honor X7b, Honor X7a, Honor X7, Honor X6c, Honor X6b, '
        'Honor X6a, Honor X6, Honor X5b, Honor X5',
    'Honor Pad 10, Honor Pad 9, Honor Pad 8, Honor Pad X9a, Honor Pad X9, Honor Pad X8a, '
        'Honor Pad X8',
    '',
    '',
  ],
  'Oppo': [
    'Oppo Find X9 Ultra, Oppo Find X9 Pro, Oppo Find X9, Oppo Find X8 Pro, '
        'Oppo Find X8, Oppo Find X5 Pro, Oppo Find X5, Oppo Find X3 Pro, '
        'Oppo Find X2 Pro, Oppo Find X2, Oppo Find N5, Oppo Find N3 Flip, '
        'Oppo Find N2 Flip, Oppo Reno16 5G, Oppo Reno15 Pro 5G, Oppo Reno15 5G, '
        'Oppo Reno14 Pro 5G, Oppo Reno14 5G, Oppo Reno14 F 5G, Oppo Reno13 Pro 5G, '
        'Oppo Reno13 5G, Oppo Reno13 F 5G, Oppo Reno12 Pro 5G, Oppo Reno12 5G, '
        'Oppo Reno12 F 5G, Oppo Reno11 Pro, Oppo Reno11, Oppo Reno11 F 5G, '
        'Oppo Reno10 Pro 5G, Oppo Reno10 5G, Oppo Reno8 Pro 5G, Oppo Reno8 T, '
        'Oppo Reno8 5G, Oppo Reno7 5G, Oppo Reno7, Oppo Reno6 Pro, Oppo Reno6, '
        'Oppo Reno5 Lite, Oppo Reno5, Oppo Reno4 Pro, Oppo Reno4 Lite, Oppo Reno4, '
        'Oppo Reno3, Oppo Reno2 Z, Oppo Reno 2, Oppo A98 5G, Oppo A96, Oppo A94, '
        'Oppo A93, Oppo A92, Oppo A91, Oppo A79 5G, Oppo A78, Oppo A77, Oppo A74, '
        'Oppo A73, Oppo A72, Oppo A60, Oppo A58, Oppo A57, Oppo A55, Oppo A54, '
        'Oppo A53, Oppo A52, Oppo A40, Oppo A38, Oppo A31, Oppo A18, Oppo A17, '
        'Oppo A16, Oppo A15s, Oppo A15, Oppo A12, Oppo A9 2020, Oppo A6 Pro, Oppo A5 Pro, '
        'Oppo A5 2020, Oppo A5s, Oppo A5, Oppo A3s, Oppo A3, Oppo AX7',
    'Oppo Pad 5, Oppo Pad 3 Pro, Oppo Pad 2, Oppo Pad Air',
    '',
    '',
  ],
  'Realme': [
    'Realme 16 Pro+ 5G, Realme 16 Pro 5G, Realme 16 5G, Realme 15 Pro 5G, '
        'Realme 15 5G, Realme 14 Pro+ 5G, Realme 14 Pro 5G, Realme 14 5G, '
        'Realme 13 Pro+ 5G, Realme 13 Pro 5G, Realme 13 5G, Realme 12 Pro+ 5G, '
        'Realme 12 Pro 5G, Realme 12+ 5G, Realme 12, Realme 11 Pro+, Realme 11 Pro 5G, '
        'Realme 11, Realme 10 Pro+, Realme 10 Pro, Realme 10, Realme 9 Pro+, '
        'Realme 9 Pro 5G, Realme 9i, Realme 9, Realme 8 Pro, Realme 8i, Realme 8, '
        'Realme 7 Pro, Realme 7i, Realme 7, Realme 6 Pro, Realme 6i, Realme 6, '
        'Realme 5 Pro, Realme 5i, Realme 5, Realme GT 7 Pro, Realme GT 7T, Realme GT 6, '
        'Realme GT 6T, Realme GT 2 Pro, Realme GT 2, Realme GT Master Edition, '
        'Realme GT 5G, Realme X3, Realme X2 Pro, Realme XT, Realme C85, Realme C75, '
        'Realme C71, Realme C67, Realme C65, Realme C63, Realme C61, Realme C55, '
        'Realme C53, Realme C51, Realme C35, Realme C33, Realme C31, Realme C30, '
        'Realme C25Y, Realme C25s, Realme C25, Realme C21Y, Realme C21, Realme C20, '
        'Realme C15, Realme C12, Realme C11, Realme C3, Realme C2, Realme Note 70, '
        'Realme Note 60, Realme Note 50',
    'Realme Pad 2, Realme Pad X, Realme Pad mini, Realme Pad',
    '',
    '',
  ],
  'Vivo': [
    'Vivo X300 Pro, Vivo X300, Vivo X200 Pro, Vivo X200 FE, Vivo X100 Pro, Vivo X90 Pro, '
        'Vivo X80 Pro, Vivo X80 Lite 5G, Vivo V70, Vivo V60, Vivo V60 Lite, Vivo V50, '
        'Vivo V50 Lite, Vivo V40, Vivo V40 Lite, Vivo V40 SE 5G, Vivo V30, Vivo V30 Lite, '
        'Vivo V29, Vivo V29 Lite 5G, Vivo V27, Vivo V27e, Vivo V25 Pro, Vivo V25, '
        'Vivo V25e, Vivo V23 5G, Vivo V23e, Vivo V21, Vivo V21e, Vivo V20 SE, Vivo V20, '
        'Vivo Y100, Vivo Y78 5G, Vivo Y55, Vivo Y53s, Vivo Y51, Vivo Y36, Vivo Y35, '
        'Vivo Y33s, Vivo Y31, Vivo Y29, Vivo Y28, Vivo Y27, Vivo Y22s, Vivo Y21s, Vivo Y21, '
        'Vivo Y20s, Vivo Y20, Vivo Y19s, Vivo Y18, Vivo Y17s, Vivo Y16, Vivo Y15, Vivo Y12s, '
        'Vivo Y11s 5G, Vivo Y11, Vivo Y04, Vivo Y03, Vivo Y02s, Vivo Y1s',
    '',
    '',
    '',
  ],
  'Tecno': [
    'Tecno Camon 50 Pro, Tecno Camon 50, Tecno Camon 40 Pro 5G, Tecno Camon 40 Pro, '
        'Tecno Camon 40, Tecno Camon 30 Premier 5G, Tecno Camon 30 Pro 5G, '
        'Tecno Camon 30S Pro, Tecno Camon 30, Tecno Camon 20 Premier 5G, '
        'Tecno Camon 20 Pro, Tecno Camon 20, Tecno Camon 19 Pro, Tecno Camon 19 Neo, '
        'Tecno Camon 19, Tecno Camon 18 Premier, Tecno Camon 18P, Tecno Camon 18, '
        'Tecno Camon 17 Pro, Tecno Camon 17P, Tecno Camon 17, Tecno Camon 16, '
        'Tecno Spark 40 Pro+, Tecno Spark 40 Pro, Tecno Spark 40, Tecno Spark 40C, '
        'Tecno Spark 30 Pro, Tecno Spark 30, Tecno Spark 30C, Tecno Spark 20 Pro+, '
        'Tecno Spark 20 Pro, Tecno Spark 20, Tecno Spark 20C, Tecno Spark 10 Pro, '
        'Tecno Spark 10C, Tecno Spark 10, Tecno Spark 9 Pro, Tecno Spark 8 Pro, '
        'Tecno Spark 8C, Tecno Spark 8P, Tecno Spark 7 Pro, Tecno Spark 7T, '
        'Tecno Spark 7, Tecno Spark 5, Tecno Spark Go 2024, Tecno Spark Go 2023, '
        'Tecno Spark Go 1, Tecno Pova 7, Tecno Pova 6 Pro 5G, Tecno Pova 6 Neo, '
        'Tecno Pova 6, Tecno Pova 5, Tecno Pova 4, Tecno Pova 3, Tecno Pova 2, '
        'Tecno Pova Neo, Tecno Pova, Tecno Pop 9, Tecno Pop 8, Tecno Pop 7, '
        'Tecno Phantom X2 Pro 5G, Tecno Phantom X2 5G, Tecno Phantom X, '
        'Tecno Phantom V Fold, Tecno Phantom V Flip 5G',
    'Tecno MegaPad 11, Tecno MegaPad Pro',
    '',
    '',
  ],
  'Infinix': [
    'Infinix Note 60 Pro, Infinix Note 60, Infinix Note 50 Pro, Infinix Note 50, '
        'Infinix Note 40 Pro 5G, Infinix Note 40 Pro, Infinix Note 40, '
        'Infinix Note 30 Pro, Infinix Note 30, Infinix Note 12 Pro, Infinix Note 12, '
        'Infinix Note 11 Pro, Infinix Note 11, Infinix Note 10 Pro, Infinix Note 10, '
        'Infinix Note 8, Infinix Hot 60 Pro+, Infinix Hot 60 Pro, Infinix Hot 60i, '
        'Infinix Hot 50 Pro+, Infinix Hot 50 Pro, Infinix Hot 50, Infinix Hot 50i, '
        'Infinix Hot 40 Pro, Infinix Hot 40, Infinix Hot 40i, Infinix Hot 30 Play, '
        'Infinix Hot 30i, Infinix Hot 20S, Infinix Hot 20i, Infinix Hot 20, '
        'Infinix Hot 12 Play, Infinix Hot 12i, Infinix Hot 12, Infinix Hot 11S, '
        'Infinix Hot 11, Infinix Hot 10S, Infinix Hot 10 Play, Infinix Hot 10, '
        'Infinix Hot 9, Infinix Smart 10, Infinix Smart 9, Infinix Smart 8 Plus, '
        'Infinix Smart 8 Pro, Infinix Smart 8, Infinix Smart 7, Infinix Smart 6, '
        'Infinix Smart 5, Infinix GT 30 Pro, Infinix GT 20 Pro, Infinix GT 10 Pro, '
        'Infinix Zero 40, Infinix Zero 30, Infinix Zero 20, Infinix Zero X Pro, '
        'Infinix Zero 8i',
    'Infinix XPad 20, Infinix XPad',
    '',
    '',
  ],
  'General Mobile': [
    'General Mobile Phoenix 5G, General Mobile Era 50, General Mobile Era 30 Pro, '
        'General Mobile GM 26 5G, General Mobile GM 24 Pro, General Mobile GM 24, '
        'General Mobile GM 23 SE, General Mobile GM 23, General Mobile GM 22 Pro, '
        'General Mobile GM 22 Plus, General Mobile GM 22, General Mobile GM 21 Pro, '
        'General Mobile GM 21 Plus, General Mobile GM 21, General Mobile GM 20 Pro, '
        'General Mobile GM 20, General Mobile GM 10, General Mobile GM 9 Pro, '
        'General Mobile GM 9 Plus, General Mobile GM 9 Go, General Mobile GM 8 Go, '
        'General Mobile GM 8, General Mobile GM 6, General Mobile GM 5 Plus',
    'General Mobile E-tab 20, General Mobile E-tab 5, General Mobile E-tab 4',
    '',
    '',
  ],
  'Reeder': [
    'Reeder S23 Pro Max, Reeder S23 SE, Reeder S19 Max Pro S Zoom, '
        'Reeder S19 Max Pro S Edge, Reeder S19 Max Pro S, Reeder S19 Max Pro, '
        'Reeder S19 Max, Reeder P13 Blue Max Pro, Reeder P13 Blue Max Lite, '
        'Reeder P13 Blue Max, Reeder P13 Blue Plus, Reeder P13 Blue, Reeder P13, '
        'Reeder P12 Curve, Reeder P12S, Reeder P12, Reeder P10SE, Reeder P10S, Reeder P10',
    'Reeder M11 Pro Max, Reeder M10 Plus, Reeder M10S, Reeder M8 Go, Reeder M8 Plus, '
        'Reeder M7 Plus',
    '',
    '',
  ],
  'Casper': [
    'Casper VIA X45, Casper VIA X40, Casper VIA X30 Plus, Casper VIA X30, Casper VIA X20, '
        'Casper VIA M45, Casper VIA M35, Casper VIA M30 Plus, Casper VIA M30, '
        'Casper VIA A40, Casper VIA A4, Casper VIA A3 Plus, Casper VIA A3, '
        'Casper VIA F30 Plus, Casper VIA F30, Casper VIA F20, Casper VIA G5, '
        'Casper VIA G4, Casper VIA G3, Casper VIA G1 Plus, Casper VIA G1, '
        'Casper VIA E4, Casper VIA E3, Casper VIA S',
    'Casper VIA L50, Casper VIA L40, Casper VIA L30, Casper VIA S48, Casper VIA S30',
    '',
    '',
  ],
  'Omix': [
    'Omix X700, Omix X600, Omix X500, Omix X400, Omix X300, Omix X7, Omix X6, Omix X5, '
        'Omix X4, Omix X3',
    'Omix MixTab Pro 2, Omix MixTab Pro',
    '',
    '',
  ],
  'TCL': [
    'TCL 60 SE, TCL 60 5G, TCL 50 5G, TCL 50 SE, TCL 505, TCL 501, TCL 40 NXTPAPER, '
        'TCL 40 SE, TCL 408, TCL 406, TCL 405, TCL 403, TCL 30+, TCL 30 SE, TCL 30, '
        'TCL 306, TCL 305, TCL 20 Pro 5G, TCL 20 SE, TCL 20L, TCL 20Y, TCL 10 Pro, '
        'TCL 10L, TCL 10 SE, TCL L10 Pro, TCL PLEX',
    'TCL TAB 11, TCL TAB 10s, TCL TAB 10, TCL TAB 8, TCL NXTPAPER 11',
    '',
    '',
  ],
  'OnePlus': [
    'OnePlus 15, OnePlus 15R, OnePlus 13, OnePlus 13R, OnePlus 12, OnePlus 12R, '
        'OnePlus 11 5G, OnePlus 10 Pro, OnePlus 10T 5G, OnePlus 9 Pro 5G, OnePlus 9 5G, '
        'OnePlus 8T, OnePlus 8 Pro, OnePlus 8, OnePlus 7T Pro, OnePlus 7T, OnePlus 7 Pro, '
        'OnePlus 7, OnePlus 6T, OnePlus 6, OnePlus Nord 5, OnePlus Nord 4, '
        'OnePlus Nord 3 5G, OnePlus Nord 2T 5G, OnePlus Nord2 5G, OnePlus Nord, '
        'OnePlus Nord CE4 Lite 5G, OnePlus Nord CE4, OnePlus Nord CE 3 Lite 5G, '
        'OnePlus Nord CE 2 Lite 5G, OnePlus Nord N10 5G, OnePlus Nord N100',
    'OnePlus Pad 3, OnePlus Pad 2, OnePlus Pad Go, OnePlus Pad',
    'OnePlus Watch 3, OnePlus Watch 2',
    '',
  ],
  'Google': [
    'Pixel 11 Pro Fold, Pixel 11 Pro XL, Pixel 11 Pro, Pixel 11, Pixel 10 Pro Fold, '
        'Pixel 10 Pro XL, Pixel 10 Pro, Pixel 10, Pixel 10a, Pixel 9 Pro Fold, '
        'Pixel 9 Pro XL, Pixel 9 Pro, Pixel 9, Pixel 9a, Pixel 8 Pro, Pixel 8, Pixel 8a, '
        'Pixel 7 Pro, Pixel 7, Pixel 7a, Pixel 6 Pro, Pixel 6, Pixel 6a, Pixel 5, '
        'Pixel 4a, Pixel 4 XL, Pixel 4, Pixel 3 XL, Pixel 3, Pixel 3a',
    'Pixel Tablet',
    'Pixel Watch 5, Pixel Watch 4, Pixel Watch 3, Pixel Watch 2, Pixel Watch',
    '',
  ],
  'Nothing': [
    'Nothing Phone (4a) Pro, Nothing Phone (4a), Nothing Phone (3), '
        'Nothing Phone (3a) Pro, Nothing Phone (3a), Nothing Phone (2a) Plus, '
        'Nothing Phone (2a), Nothing Phone (2), Nothing Phone (1)',
    '',
    '',
    '',
  ],
  'Motorola': [
    'Motorola Razr 50 Ultra, Motorola Razr 50, Motorola Razr 40 Ultra, Motorola Razr 40, '
        'Motorola Edge 70 Pro, Motorola Edge 70 Fusion, Motorola Edge 70, '
        'Motorola Edge 60 Pro, Motorola Edge 60 Fusion, Motorola Edge 60, '
        'Motorola Edge 50 Ultra, Motorola Edge 50 Pro, Motorola Edge 50 Neo, '
        'Motorola Edge 50 Fusion, Motorola Edge 50, Motorola Edge 40 Pro, '
        'Motorola Edge 40 Neo, Motorola Edge 40, Motorola Edge 30 Ultra, '
        'Motorola Edge 30 Pro, Motorola Edge 30 Neo, Motorola Edge 30 Fusion, '
        'Motorola Edge 30, Motorola Edge 20 Pro, Motorola Edge 20, Moto G86 5G, '
        'Moto G85 5G, Moto G84 5G, Moto G82 5G, Moto G75 5G, Moto G73 5G, Moto G72, '
        'Moto G62 5G, Moto G56 5G, Moto G55 5G, Moto G54 5G, Moto G53 5G, Moto G52, '
        'Moto G42, Moto G35 5G, Moto G34 5G, Moto G32, Moto G24, Moto G23, Moto G22, '
        'Moto G15, Moto G14, Moto G13, Moto G05, Moto G04, Moto E22, Moto E13',
    'Moto Tab G70',
    '',
    '',
  ],
  'Nokia': [
    'Nokia XR21, Nokia XR20, Nokia X30 5G, Nokia X20, Nokia X10, Nokia G60 5G, '
        'Nokia G42 5G, Nokia G22, Nokia G21, Nokia G20, Nokia G11, Nokia G10, Nokia C32, '
        'Nokia C31, Nokia C21 Plus, Nokia C21, Nokia C20, Nokia C12, Nokia C10, '
        'Nokia 8.3 5G, Nokia 7.2, Nokia 7 plus, Nokia 6.2, Nokia 5.4, Nokia 5.3, '
        'Nokia 5.1 Plus, Nokia 5.1, Nokia 3.4, Nokia 3.2, Nokia 3.1, Nokia 2.4, Nokia 2.3',
    '',
    '',
    '',
  ],
  'Vestel': [
    'Vestel Venus Z40, Vestel Venus Z30, Vestel Venus Z20, Vestel Venus Z10, '
        'Vestel Venus E5, Vestel Venus E4, Vestel Venus E3, Vestel Venus V7, '
        'Vestel Venus V6, Vestel Venus V5, Vestel Venus V4, Vestel Venus V3',
    '',
    '',
    '',
  ],
};

List<String> get markalar => _digerleri.keys.toList();

final List<KatalogModel> katalog = [
  for (final s in _iphone.trim().split('\n'))
    if (s.split('|') case [final ad, final h, final r])
      KatalogModel(
        'Apple',
        ad,
        CihazTuru.telefon,
        hafizalar: [
          for (final x in h.split(',')) x.endsWith('T') ? '${x[0]} TB' : '$x GB',
        ],
        renkler: r.split(','),
      ),
  for (final MapEntry(key: marka, value: gruplar) in _digerleri.entries)
    for (final (i, g) in gruplar.indexed)
      for (final ad in g.split(', '))
        if (ad.isNotEmpty) KatalogModel(marka, ad, _tur[i]),
];

final _adla = {for (final m in katalog) _anahtar(m.ad): m};

/// Yazılmış model adını listede arar; elle yazılan ad bulunmayabilir.
KatalogModel? katalogda(String ad) => _adla[_anahtar(ad)];

bool hafizasiOlur(String model) => switch (katalogda(model)?.tur) {
  CihazTuru.saat || CihazTuru.kulaklik => false,
  _ => true,
};

/// Üreticisinden doğrulanan modelde yalnızca gerçek seçenekler çıkar.
List<String> hafizalari(String model) => katalogda(model)?.hafizalar ?? genelHafizalar;
List<String> renkleri(String model) => katalogda(model)?.renkler ?? genelRenkler;

/// Büyük-küçük harf ve Türkçe harf farkı aramayı bozmaz.
String aramaBicimi(String s) {
  const es = {'İ': 'i', 'I': 'i', 'ı': 'i', 'ş': 's', 'Ş': 's', 'ğ': 'g', 'Ğ': 'g',
    'ü': 'u', 'Ü': 'u', 'ö': 'o', 'Ö': 'o', 'ç': 'c', 'Ç': 'c'}; //
  return s.split('').map((c) => es[c] ?? c).join().toLowerCase();
}

String _anahtar(String s) => aramaBicimi(s).replaceAll(' ', '');

/// "s23ultra", "S23 ultra" ve "samsung s23" aynı telefonu bulur.
List<KatalogModel> modelAra(String aranan) {
  final parcalar = aramaBicimi(aranan).split(' ').where((s) => s.isNotEmpty).toList();
  if (parcalar.isEmpty) return const [];
  final bitisik = parcalar.join();
  bool uyar(KatalogModel m) {
    final metin = aramaBicimi('${m.marka} ${m.ad}');
    return parcalar.every(metin.contains) || _anahtar(metin).contains(bitisik);
  }

  // "iPhone 13" yazınca önce iPhone 13, sonra 13 Pro ve 13 mini gelsin.
  int uzaklik(KatalogModel m) {
    final a = _anahtar(m.ad);
    return a == bitisik || a.endsWith(bitisik) ? 0 : 1;
  }

  final sonuc = katalog.where(uyar).toList();
  return [
    ...sonuc.where((m) => uzaklik(m) == 0),
    ...sonuc.where((m) => uzaklik(m) == 1),
  ];
}
