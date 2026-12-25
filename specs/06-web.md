# 06 · Web sürümü

Kullanıcı 25 Aralık 2026'da istedi ve React ile yazılmasına karar verdi. Kod `panel/` klasöründe. Durum: örnek dükkânla çalışıyor, Firebase bağlı değil.

## 1. Neden ve ne için?

Rakiplerin en az dokuzunda web paneli var, yani web bizi öne çıkarmaz, geride kalmamızı önler. Telefon ve bilgisayar aynı işi iki kez yapmaz:

| Telefonda | Bilgisayarda |
|---|---|
| IMEI okutma, fotoğraf, imza, hızlı satış, müşteriye gösterme | Stok tablosu, toplu giriş, Excel'den alma, etiket ve A4 yazdırma, aylık rapor |

## 2. Gereksinimler (W)

| Kod | Gereksinim | Kabul kriteri | Durum |
|---|---|---|---|
| W-1 | Aynı hesap, aynı kayıt | Telefonda girilen alış, internet varken bilgisayarda en geç 10 saniyede görünür. Tersi de doğrudur | ⬜ |
| W-2 | Bilgisayar düzeni | 1.100 pikselin üstünde sol menü, ortada tablo, sağda seçilen cihaz. Dar pencerede telefon düzenine döner | ✅ |
| W-3 | Stok tablosu | Sütuna göre sıralanır, süzülür, aranır. 5.000 cihazda takılmaz | ✅ |
| W-4 | Klavye ve barkod okuyucu | USB okuyucu klavye gibi yazar; okutulan IMEI cihazı açar, yoksa alış başlatır. Enter sonraki kutu, Ctrl+Enter kaydet, F2 arama | 🟡 |
| W-5 | Excel'den alma | Dosya önce önizlenir, hatalı satır nedeniyle gösterilir, onaysız hiçbir şey yazılmaz. Aynı IMEI ikinci kez eklenmez | ✅ |
| W-6 | Yazdırma | A4 alım belgesi, cihaz etiketi ve aylık özet tarayıcıdan yazdırılır | 🟡 |
| W-7 | Eşitleme görünür | "Son eşitleme" ve bekleyen kayıt sayısı iki tarafta da yazar (H-4'ün eşi) | ⬜ |
| W-8 | Ortak bilgisayar | Girişte "Bu bilgisayar dükkânın" sorulur. Hayır denirse kayıt bilgisayarda tutulmaz, çıkışta hiçbir şey kalmaz | ⬜ |
| W-9 | Müşteri yanımda | H-5 bilgisayarda da aynı şeyleri gizler | ✅ |

## 3. İmza ve kimlik bilgisi

Kural değişmez: T.C. kimlik no, kimlik fotoğrafı ve imza buluta gitmez (G-10). Bilgisayarda iki yol vardır:

1. Alış bilgisayarda başlar, "imza bekliyor" olarak telefona düşer, müşteri telefonda imzalar.
2. Belge A4 yazdırılır, müşteri kalemle imzalar. Yazılan kimlik no yazdırılınca unutulur.

Bir rakip (Telefoncu PRO) bu bilgiyi telefonda şifreleyip sunucuda şifreli tuttuğunu yazıyor. Daha rahat bir yol ama unutulan şifre geri gelmez ve KVKK yükü artar; ilk sürümde yok.

## 4. Nasıl yapıldı?

React, TypeScript ve Vite. Telefondaki uygulama Flutter kaldı.

| Konu | Karar | Neden? |
|---|---|---|
| Hesap | Kâr, borç ve denetimler panelde yeniden yazıldı | Dil farklı. Ayrılmamaları için iki taraf aynı örnek dosyasından geçer, sınırlar ve cihaz listesi Dart dosyasıyla testte karşılaştırılır |
| Kayıt biçimi | Alan adları telefondaki JSON ile aynı, test Firestore kuralına karşı denetler | Firebase bağlanınca iki taraf aynı kaydı okur |
| Kayıt yeri | Örnek dükkân tarayıcıda. Gerçek kayıtlar Firestore'da, tarayıcı önbelleği yalnızca W-8'de evet denirse | Tarayıcı deposu silinebilir, tek kopya orada durmamalı |
| Okuma | Önce stoktakiler, satılanlar ay ay | Her açılışta 5.000 kayıt okunursa ortak günlük 50.000 okuma 10 açılışta biter |
| Fotoğraf | Panelde ilk sürümde yok | Fotoğraflar telefonda duruyor. Vitrinle birlikte kapağın küçüğü gelir |
| Boyut | İlk açılış yaklaşık 0,3 MB | Flutter denemesinde yaklaşık 4 MB'tı |
| Vitrin | Ayrı ve düz HTML | Müşteri hızlı açsın, Google bulsun |

**Risk:** Firebase Hosting'de ayda 10 GB ücretsiz; aşılırsa site ay başına kadar kapanır. Panel küçük olduğu için yaklaşık 30.000 ilk açılış eder. %60'ta kullanıcıya haber verilir.

### Yarım olanlarda ne eksik?

- **W-4:** Gerçek USB okuyucuyla denenmedi, klavyeyle taklit edildi.
- **W-6:** Yazdırma penceresine giden sayfaya bakıldı; gerçek A4 ve etiket yazıcısında denenmedi. Kimlik no ve adres yalnızca kâğıda basılır, kaydedilmez. Metin hukukçuya gösterilmedi.

## 5. Sıra

1. ~~Bilgisayar düzeni, barkod, Excel, yazdırma; örnek dükkânla (W-2 - W-6, W-9).~~ Yapıldı.
2. Firebase girişi ve eşitleme, telefonla birlikte (H-1, W-1, W-7, W-8).

## Kaynaklar

[Hosting sınırları](https://firebase.google.com/docs/hosting/usage-quotas-pricing), [Firestore ücretsiz kota](https://firebase.google.com/docs/firestore/quotas), [tarayıcıda internetsiz çalışma](https://firebase.google.com/docs/firestore/manage-data/enable-offline)
