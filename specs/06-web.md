# 06 · Web sürümü

Kullanıcı 25 Aralık 2026'da istedi. Durum: denendi, projeye henüz alınmadı.

## 1. Neden ve ne için?

Rakiplerin en az dokuzunda web paneli var, yani web bizi öne çıkarmaz, geride kalmamızı önler. Telefon ve bilgisayar aynı işi iki kez yapmaz:

| Telefonda | Bilgisayarda |
|---|---|
| IMEI okutma, fotoğraf, imza, hızlı satış, müşteriye gösterme | Stok tablosu, toplu giriş, Excel'den alma, etiket ve A4 yazdırma, aylık rapor |

## 2. Gereksinimler (W)

| Kod | Gereksinim | Kabul kriteri | Durum |
|---|---|---|---|
| W-1 | Aynı hesap, aynı kayıt | Telefonda girilen alış, internet varken bilgisayarda en geç 10 saniyede görünür. Tersi de doğrudur | ⬜ |
| W-2 | Bilgisayar düzeni | 1.000 piksel ve üstünde sol menü, ortada tablo, sağda seçilen cihaz. Formlar en çok 560 piksel genişlikte. Dar pencerede telefon düzenine döner | ⬜ |
| W-3 | Stok tablosu | Sütuna göre sıralanır, süzülür, aranır. 5.000 cihazda takılmaz | ⬜ |
| W-4 | Klavye ve barkod okuyucu | USB okuyucu klavye gibi yazar; okutulan IMEI cihazı açar, yoksa alış başlatır. Alış ve satış fareye dokunmadan bitirilir | ⬜ |
| W-5 | Excel'den alma | Dosya önce önizlenir, hatalı satır nedeniyle gösterilir, onaysız hiçbir şey yazılmaz. Aynı IMEI ikinci kez eklenmez | ⬜ |
| W-6 | Yazdırma | A4 alım belgesi, cihaz etiketi ve aylık özet tarayıcıdan yazdırılır | ⬜ |
| W-7 | Eşitleme görünür | "Son eşitleme" ve bekleyen kayıt sayısı iki tarafta da yazar (H-4'ün eşi) | ⬜ |
| W-8 | Ortak bilgisayar | Girişte "Bu bilgisayar dükkânın" sorulur. Hayır denirse kayıt bilgisayarda tutulmaz, çıkışta hiçbir şey kalmaz | ⬜ |
| W-9 | Müşteri yanımda | H-5 bilgisayarda da aynı şeyleri gizler | ⬜ |

## 3. İmza ve kimlik bilgisi

Kural değişmez: T.C. kimlik no, kimlik fotoğrafı ve imza buluta gitmez (G-10). Bilgisayarda iki yol vardır:

1. Alış bilgisayarda başlar, "imza bekliyor" olarak telefona düşer, müşteri telefonda imzalar.
2. Belge A4 yazdırılır, müşteri kalemle imzalar. Yazılan kimlik no yazdırılınca unutulur.

Bir rakip (Telefoncu PRO) bu bilgiyi telefonda şifreleyip sunucuda şifreli tuttuğunu yazıyor. Daha rahat bir yol ama unutulan şifre geri gelmez ve KVKK yükü artar; ilk sürümde yok.

## 4. Nasıl yapılır?

**Aynı Flutter kodu.** 25 Aralık'ta bir kopyada denendi: kâr, borç, form ve katalog kodu değişmeden tarayıcıda çalıştı. Ayrı bir web programı yazmak hesapları iki kez yazmak demek, seçilmedi.

| Konu | Karar | Neden? |
|---|---|---|
| Çizim motoru | Kendi sitemizden sunulur (`--no-web-resources-cdn`) | Denemede Google'ın sunucusundan 13 saniyede geldi, sayfa beyaz kaldı |
| Açılış | Motor inerken düz HTML ile "Açılıyor" yazar | İlk açılış yaklaşık 4 MB, sonrakiler önbellekten |
| Kayıt yeri | Telefonda SQLite, tarayıcıda Firestore'un kendi önbelleği (yalnızca W-8'de evet denirse) | Tarayıcı deposu silinebilir, tek kopya orada durmamalı |
| Okuma | Önce stoktakiler, satılanlar ay ay | Her açılışta 5.000 kayıt okunursa ortak günlük 50.000 okuma 10 açılışta biter |
| Fotoğraf | Bilgisayarda ilk sürümde yok | Fotoğraflar telefonda duruyor. Vitrinle birlikte kapağın küçüğü gelir |
| Vitrin | Flutter değil, düz HTML | Müşteri hızlı açsın, Google bulsun. Flutter'ın kendi belgesi de bunu öneriyor |

**Risk:** Firebase Hosting'de ayda 10 GB ücretsiz; aşılırsa site ay başına kadar kapanır. Yaklaşık 2.500 ilk açılış eder. %60'ta kullanıcıya haber verilir.

## 5. Sıra

1. Bilgisayar düzeni, örnek dükkânla (W-2, W-3, W-9). Firebase gerektirmez.
2. Firebase girişi ve eşitleme, telefonla birlikte (H-1, W-1, W-7, W-8).
3. Barkod, Excel, yazdırma (W-4, W-5, W-6).

## Kaynaklar

[Hosting sınırları](https://firebase.google.com/docs/hosting/usage-quotas-pricing), [Firestore ücretsiz kota](https://firebase.google.com/docs/firestore/quotas), [tarayıcıda internetsiz çalışma](https://firebase.google.com/docs/firestore/manage-data/enable-offline), [Flutter web soruları](https://docs.flutter.dev/platform-integration/web/faq)
