# Devir notu (26.12.2026)

Telefon tarafı iki sohbette yazılıyordu, bundan sonra tek sohbette sürüyor. Bu nottakiler ilgili belgelere geçince dosya silinir.

## Bitti

Son commit: `e60c086`. 99 test geçti.

- Alış, stok, satış, takas, veresiye, marka ve model listesi, cihaz fotoğrafları, müşteri görünümü
- Yeni ad ve logo (Telraf)
- Şifreli yedek, geri yükleme, aylık Excel tablosu (O-2, O-3, O-4, G-13)

Yedek öykünücüde denendi: yedek al, dükkânı boşalt, yanlış şifre, geri yükle, uygulamayı kapatıp aç, ikinci kez yükle, tabloyu paylaş.

## Denenmedi

- Gerçek telefonda hiçbir şey: barkod, kimlik fotoğrafı, e-Devlet, WhatsApp, kamera, galeri
- Yedeği Google Drive'a kaydetme, çok fotoğraflı büyük yedek
- Tabloyu gerçek Excel'de açma (yalnızca yazım biçimi test edildi)

## Eşitleme bağlanmadan önce düzeltilecek

Bugün sorun değil. Gönderilmeyi bekleyen kayıtlar ayrı bir tabloya geçince ikisi de sessiz kayıp olur:

1. `yedekYaz` kayıtları `depo.yukle()` ile doğrudan `kayit` tablosundan okuyor. Bekleyenler yedeğe girmez. Kayıtlar `Defter`'deki birleşik hâlden alınmalı, çöp kutusu dahil.
2. Geri yükleme `GeriYazici.kayit` ile doğrudan tabloya yazıyor. Geri gelenler sunucuya gitmez, sıraya da girmeli. Hareketlerin "zaten var mı" denetimi yalnızca tabloya bakıyor, bekleyenlere de bakmalı.

Hepsi tek işlemde yazılmaya devam etmeli: yarıda kalan yüklemede hiçbir şey eklenmez (O-3). İki durumun da testi yazılmalı. Kimlik bilgisi, imza ve fotoğraf sıraya girmez.

## Kullanıcının istekleri

- Kısa ve sade Türkçe. Kendi görüşünü söyle, onun sözüne göre fikir değiştirme.
- Bütçe yok. Önce Android, web paneli React. Flutter web yeniden önerilmez.
- Az ama çok iyi yapılmış özellik, güzel arayüz.
- Müşteriye dükkân dükkân gezerek değil uzaktan ulaşmak istiyor.
- Mağazadaki uygulama silinmeden aynı kayıttan güncellenecek.

GitHub'a gönderme: 25.12.2026'da "her şeyi de gite atalım" dedi. Sonraki commit'ler için ayrıca sorulmadı, `v2` dalı GitHub'dan ileride.

## Açık işler

- Aylık yedek hatırlatması (specs/03, açık riskler): gerçek dükkân açılınca
- Uygulama kilidi (H-6), destek (H-8), vitrin, hesap silme, abonelik
- Kullanıcıda: Firebase'de Google girişini açmak, TÜRKPATENT'te ad araması, gerçek telefonda deneme, 5 telefoncuyla görüşme (`GORUSME.md`), hukuki soru
