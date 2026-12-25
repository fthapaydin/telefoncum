# 05 · Testler ve yayın kapısı

Testi olmayan gereksinim ✅ olmaz.

## 1. Test türleri

| Tür | Ne sınanır? | Ne zaman? |
|---|---|---|
| Hesap | Kâr, borç, takas, iade, IMEI, para yazımı (`ornekler/` dosyasından) | Her commit |
| Güvenlik kuralları | G-1'den G-9'a kadar her kural için izin verilen ve reddedilen örnek, Firestore öykünücüsünde | Her commit |
| Ekran | Beş hâl, %200 yazı, dar ekran (320), "Müşteri yanımda" | Her commit |
| Görüntü | Ana ekranların kayıtlı görüntüyle karşılaştırılması | Arayüz değişince |
| Uçtan uca | Alış → masraf → takaslı satış → tahsilat → vitrinden düşme | Her aşama sonunda, öykünücüde |
| Gerçek telefon | Barkod, kamera, imza, WhatsApp, yazdırma | Her aşama sonunda |

Birbirinden bağımsız testler aynı anda çalıştırılır.

## 2. Mutlaka denenecek zor durumlar

1. Uçak modunda 20 kayıt gir, uygulamayı zorla kapat, interneti aç: 20'si de gider, hiçbiri iki kez olmaz.
2. Aynı telefonu iki cihazdan internetsiz sat: biri kalır, diğeri nedeniyle gösterilir.
3. İki cihazdan aynı kişiye tahsilat gir: ikisi de durur.
4. Günlük kota dolmuş gibi yap: uygulama çalışır, kayıtlar bekler.
5. Alış ortasında telefon çalsın, uygulama kapansın: form geri gelir.
6. Telefonun saati yanlışken kayıt gir: uyarı çıkar.
7. 5.000 cihazlı hesapta liste ve arama akıcıdır.
8. Yedeği al, uygulamayı sil, yeniden kur, geri yükle: kayıt ve kâr toplamı aynıdır.
9. Hesap silme yarıda kesilsin: tekrar denenebilir, sahipsiz vitrin kalmaz.
10. Vitrin sayfasının indirdiği veride IMEI, alış ve satıcı aranır: bulunmaz.
11. Gerçek bir telefoncu, yardım almadan 1 dakikada alış yapar.

## 3. Yayın kapısı

Biri bile eksikse mağazaya gönderilmez.

- [ ] `flutter analyze` temiz, bütün testler geçiyor
- [ ] Bölüm 2'deki 11 durum denendi, sonucu yazıldı
- [ ] En az iki gerçek telefonda denendi (biri Samsung veya Xiaomi)
- [ ] Android 16 (API 36) hedefleniyor, 16 KB bellek sayfası destekleniyor
- [ ] Paket adı `com.fatalsoft.telefon_defteri`, sürüm kodu mağazadakinden büyük
- [ ] Paket yükleme anahtarıyla imzalı, deneme anahtarıyla değil
- [ ] Gizlilik politikası ve hesap silme sayfası girişsiz açılıyor, uygulamanın gerçekten yaptığını anlatıyor
- [ ] Play veri güvenliği formu gizlilik politikasıyla aynı
- [ ] KVKK açık konusu kapandı (03, bölüm 4)
- [ ] App Check zorunlu, yayın projesindeki kurallar depodakiyle aynı
- [ ] İnceleme ekibi için "Örnek dükkân" çalışıyor
