# Telraf: çalışma kuralları

Türkiye'deki telefoncular için alış, satış, veresiye ve vitrin uygulaması. Telefon Flutter (Android), web paneli React (`panel/`), ortak sunucu Firebase. Kullanıcıyla Türkçe, kısa ve sade konuş.

## Başlamadan önce

1. `YOL_HARITASI.md` içindeki "buradayız" işaretine bak. Yalnızca o aşamanın işini yap.
2. Kullanıcı 25.12.2026'da kodlamayı başlattı. Aşama 0 görüşmeleri bitmeden yayına gitme, eksikse söyle.
3. Yapacağın işin satırını `specs/01-urun.md` veya `specs/03-guvenlik.md` içinde bul ve kabul kriterini oku. Arayüz işiyse `specs/04-tasarim.md`, kayıt işiyse `specs/02-veri-ve-sinirlar.md` dosyasını da oku.

## Her işte sıra

1. **Söz:** Satır yoksa veya değişecekse önce `specs/` güncellenir.
2. **Test:** Kabul kriterini sınayan test yazılır.
3. **Kod:** Testi geçiren en sade çözüm yazılır.
4. **Kontrol:** `flutter analyze`, testler, arayüz değiştiyse ekran görüntüsüne bakılır.
5. **Kayıt:** Satırın durumu güncellenir ve commit atılır: `S-4: takasta yeni cihaz stoğa girer`.

Yalnızca denenen iş ✅ olur. Kodu yazılıp denenmeyen iş 🟡 kalır ve kullanıcıya söylenir.

## Değişmez kurallar

- **Paket adı** `com.fatalsoft.telefon_defteri`. Değiştirme.
- **Para** kuruş cinsinden tam sayıdır. `double` ile para hesabı yapma.
- **Kâr ve kalan borç** tek işlevle hesaplanır, kayda yazılmaz. Telefonda ve panelde birer tane vardır; biri değişirse diğeri de değişir ve iki tarafın testi çalıştırılır.
- **Vitrine** yalnızca izin listesindeki alanlar gider. IMEI, alış fiyatı, masraf ve kişi bilgisi asla gitmez.
- **T.C. kimlik no, kimlik fotoğrafı ve imza** telefondan çıkmaz.
- **Her yeni koleksiyon** kuralı ve reddetme testiyle birlikte gelir.
- **Kayıt sessizce kaybolmaz.** Hata yutma; kullanıcıya ne olduğunu ve ne yapacağını göster.
- **İnternetsiz çalışmayan özellik** ekleme. Vitrin sayfası, giriş ve abonelik bunun dışındadır. Yazmada toplu yazma kullan, `transaction` kullanma.
- **Alan ve hesap sınırları** `lib/core/kurallar/` ile `firestore.rules` içinde aynıdır. Birini değiştirirsen ikisini ve testini değiştir.
- **Kota:** Bütün listeyi sunucudan yeniden okuyan sorgu yazma, yalnızca değişenleri iste.
- **Sır yok:** Anahtar, şifre, servis hesabı ve gerçek müşteri verisi depoya, teste ve günlüğe girmez.

## Dosya düzeni

```
lib/core/          kurallar, para ve tarih yazımı, tema
lib/domain/        kayıt türleri, kâr ve borç hesabı (Flutter ve Firebase bilmez)
lib/data/          Firestore, telefondaki dosyalar, yedek
lib/presentation/  ekranlar ve ortak parçalar
panel/             web paneli (React); komutları panel/README.md içinde
vitrin/            dükkân web sayfası
firestore.rules    test/kurallar/ ile birlikte değişir
specs/             sözler ve ortak örnekler
test/goruntu/      ana ekranların kayıtlı görüntüsü
```

Hesap ve denetim ekran dosyasına yazılmaz. Yeni paket eklemeden önce var olanla yapılabiliyor mu bak; ekleyeceksen lisansını, bakımını ve 16 KB desteğini kontrol et.

## Arayüz

- Renk, boşluk ve yazı boyu yalnızca temadan gelir.
- Beş hâl (boş, yükleniyor, dolu, internet yok, hata) birlikte yapılır.
- Kullanıcı eksikleri tek tek saymak istemiyor. İlgili bütün ekranlara bak, yarım kalan ayrıntıyı kendin tamamla, kapsam dışına çıkma.
- Ekranda uydurma sayı, yorum, reklam dili, süs emojisi ve uzun çizgi olmaz.
- Yazılar "siz" diliyle, telefoncunun günlük sözleriyle yazılır: "alış", "veresiye", "masraf".

## Önce kullanıcıya sor

- Yayın projesinde kayıt silme veya toplu değiştirme
- Yayın projesine kural yükleme, mağazaya paket gönderme, anahtar sıfırlama
- Para gerektiren her şey (Firebase kartlı plan dahil)
- Yol haritasındaki kararı değiştirme, ilk sürüme özellik ekleme
- GitHub'a gönderme. Commit için sormana gerek yok; kullanıcı bir kez "hep gönder" derse bu satırı güncelle

## Kullanıcıyla konuşma

- Kendi görüşünü söyle. Görüşü yeni bilgi değiştirir, kullanıcının o anki havası değil.
- Yapılmayanı ve denenmeyeni açıkça yaz. Emin değilsen "bilmiyorum" de.
- Yanlış bilgi verdiysen ilk fırsatta düzelt.

## Komutlar

Flutter `C:\src\flutter`, JDK `C:\src\jdk-21`. Bu bilgisayarda `gh` yok. Bellek dar (16 GB, başka oturumlar da derleme yapıyor): `flutter test` her zaman `-j 1` ile, ağır işler sırayla.

```
flutter analyze
flutter test -j 1
flutter test -j 1 --update-goldens test/goruntu_test.dart     arayüz bilerek değişince
firebase emulators:exec --only firestore --project demo-telefoncum "cd test/kurallar && node --test"
flutter build apk --release --split-per-abi                   telefona kurmak için
```

Kural testlerinden önce bir kez `cd test/kurallar && npm install`. Öykünücü: `telefoncum_api35` (başka oturumun öykünücüsünü kapatma).
