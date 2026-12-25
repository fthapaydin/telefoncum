# 02 · Veri ve sınırlar

## 1. Kayıtların yeri

| Yol | İçerik | Kim okur? |
|---|---|---|
| `dukkanlar/{uid}` | Ad, telefon, adres, logo, vitrin adresi | Sahibi |
| `dukkanlar/{uid}/cihazlar/{id}` | IMEI, model, alış, masraflar, satış, durum, satıcının adı ve telefonu | Sahibi |
| `dukkanlar/{uid}/kisiler/{id}` | Ad, telefon, not | Sahibi |
| `dukkanlar/{uid}/hareketler/{id}` | Borç, tahsilat, ters kayıt | Sahibi |
| `dukkanlar/{uid}/sayac/toplam` | Kayıt sayıları, sınır denetimi için | Sahibi |
| `vitrin/{adres}` | Dükkânın adı, ilçesi, WhatsApp numarası, açık mı | Herkes |
| `vitrin/{adres}/ilanlar/{cihazId}` | Model, hafıza, renk, durum, pil, fiyat, küçük fotoğraf | Herkes |
| Yalnızca telefon (şimdilik) | Cihaz fotoğrafları. Vitrin yapılınca yalnızca kapağın küçüğü yayımlanır | Telefonu kullanan |
| Yalnızca telefon | T.C. kimlik no, kimlik fotoğrafı, imza, tutanak PDF'i | Telefonu kullanan |

## 2. Hesap kuralları

1. Para **kuruş cinsinden tam sayıdır**. Ondalıklı sayı kullanılmaz. Ekranda `12.500 ₺`, kuruş varsa `12.500,50 ₺`.
2. Kâr = satış − alış − masraflar. Takas bedeli satışın içindedir. İade edilen satışın kârı 0'dır.
3. Kâr satış günü yazılır. Veresiyenin tahsil edilmeyen kısmı ayrıca "alacak" olarak görünür.
4. Kalan borç hareketlerden hesaplanır, ayrı bir alana elle yazılmaz.
5. Kâr da kayda yazılmaz, her yerde aynı işlevle hesaplanır.
6. KDV hesaplanmaz; uygulama vergi hesabı yaptığını söylemez.

## 3. Alan sınırları

Tek kaynak `lib/core/kurallar/`. Aynı sınır Firestore kurallarında da vardır, ikisi aynı örneklerle sınanır.

| Alan | Sınır |
|---|---|
| IMEI | 15 rakam, denetim basamağı doğru |
| Seri no | 4-20, harf ve rakam |
| Model | 2-60 |
| Kişi ve dükkân adı | 2-60 |
| Telefon | Türkiye cep veya sabit, `+90` ile saklanır |
| Fiyat ve masraf | 1 ₺ - 1.000.000 ₺ |
| Pil sağlığı | 1-100 veya boş |
| Not | 500 |
| Masraf satırı | Cihaz başına 30 |
| İade satırı | Cihaz başına 20 |
| Tarih | En çok 24 saat ileri, 5 yıl geri |
| Vitrin adresi | 3-30, küçük harf, rakam, tire. Yasaklı adlar listesi var |
| Cihaz fotoğrafı | Cihaz başına 6, uzun kenar 1280, liste için ayrıca 320. JPEG |
| Vitrin fotoğrafı | İlan başına 1, hedef 80 KB, en çok 100 KB, yalnızca JPEG, konum bilgisi silinmiş |
| Logo | En çok 50 KB |

Görünmeyen denetim karakterleri silinir. Tek satırlık alanda satır sonu boşluğa döner.

## 4. Hesap başına sınırlar

| Tür | En çok | Kim denetler? |
|---|---|---|
| Cihaz (satılanlar dahil) | 5.000 | Uygulama ve Firestore kuralları |
| Kişi | 2.000 | Uygulama ve Firestore kuralları |
| Veresiye hareketi | 20.000 | Uygulama ve Firestore kuralları |
| Vitrindeki ilan | 50 | Uygulama ve Firestore kuralları |
| Ücretsiz pakette stoktaki cihaz | 15 | Yalnızca uygulama (bkz. 03, açık riskler) |

Sınır dolunca yeni kayıt eklenmez, ekranda hangi sınır olduğu yazar. Eski kayıtlar görülmeye ve düzenlenmeye devam eder.

Firestore kuralı sayı saymaz. Bu yüzden her ekleme, `sayac` belgesini aynı toplu yazmada tam 1 artırmak zorundadır; kural bunu `getAfter()` ile denetler. Toplu yazma internetsiz de çalışır, `transaction` çalışmaz; bu işlerde `transaction` kullanılmaz.

### Cihaz listesi

`lib/core/katalog.dart` içindedir. Apple adları, hafıza ve renkleri support.apple.com sayfalarından; diğer markaların adları Google Play'in herkese açık cihaz listesinden alındı (Aralık 2026). Diğer markalarda hafıza ve renk genel seçeneklerdir, modele göre doğrulanmadı. Yeni model çıktıkça satır eklenir; eklenmese de elle yazılabildiği için alış durmaz.

### Telefondaki kayıt

Kayıtlar telefonda SQLite'ta durur (`lib/data/depo.dart`) ve açılışta belleğe alınır. Bir işlem (örneğin takaslı satış) tek seferde yazılır: ya hepsi ya hiçbiri. T.C. kimlik no, kimlik fotoğrafı ve imza ayrı bir tablodadır; ileride yazılacak gönderim kodu o tabloyu görmez.

Firestore'un kendi kopyası yerine SQLite seçildi, çünkü reddedilen kaydı saklayıp telefoncuya göstermek (H-4) ancak kayıt bizim elimizdeyken güvenilir oluyor. Bilgisayarda 5.000 cihaz bir saniyenin altında açılıyor, telefonda ölçülmedi.

### Yedek dosyası

`.telraf` uzantılı tek dosyadır (`lib/data/yedek.dart`). İçinde bütün kayıtlar, kimlik bilgisi, imza ve cihaz fotoğrafları vardır; tutanak PDF'i bunlardan yeniden üretilir. Yarım kalan alış yedeğe girmez.

- **Şifre:** 8-64 karakter. Anahtar şifreden Argon2id ile (19 MiB, 2 tur) üretilir, dosya ChaCha20-Poly1305 ile şifrelenir. Dosya kesilir, değiştirilir veya parçaları yer değiştirirse açılmaz.
- **Şifresiz görünen tek şey** dosyanın Telraf yedeği olduğu ve biçim numarasıdır. Dükkânın adı ve tarih de şifrelidir.

Geri yüklerken:

| Durum | Ne olur? |
|---|---|
| Aynı kayıt telefonda var | Telefondaki kalır |
| Aynı IMEI telefonda başka kayıtla stokta | Yedekteki alınmaz, hangisi olduğu yazılır |
| Kayıt var ama kimlik bilgisi veya imza yok | Yedekten tamamlanır |
| Cihazın telefonda hiç fotoğrafı yok | Yedekteki fotoğraflar eklenir |
| Toplam, hesap sınırını aşıyor | Hiçbir şey yüklenmez |
| Örnek dükkânın yedeği gerçek dükkânda (veya tersi) | Yüklenmez |

## 5. Ücretsiz kotaya sığma

Kota bütün dükkânların ortak malıdır: günde 50.000 okuma, 20.000 yazma, toplam 1 GiB, ayda 10 GiB çıkış.

| Kural | Hedef |
|---|---|
| Liste telefondaki kopyadan açılır, sunucudan yalnızca `guncellendi > sonEsitleme` olanlar istenir | Dükkân başına günde en çok 100 okuma |
| Silme önce işaretlemedir, böylece diğer telefon da silindiğini öğrenir | Kayıp kayıt yok |
| Vitrin sayfası 20 ilan getirir, fazlası düğmeyle | Ziyaret başına en çok 21 okuma |
| Fotoğraf alanı dizinden çıkarılır | Boşa yer tutmaz |
| Telefondaki kopyanın boyut sınırı kaldırılır | Eski kayıt telefondan silinmez |

- 50 ilanlı bir vitrin yaklaşık 4 MB tutar. 1 GiB, böyle yaklaşık 250 dolu vitrin demektir.
- Kotanın %60'ına gelince kullanıcıya haber verilir, ücretli plan konuşulur.
- **Gerçek telefonda ölçülecek:** 5.000 cihazlı hesapta liste 1 saniyede açılmalı.
