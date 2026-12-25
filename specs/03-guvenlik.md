# 03 · Güvenlik ve kişisel veri

## 1. Kurallar (G)

| Kod | Kural | Kabul kriteri | Durum |
|---|---|---|---|
| G-1 | Her dükkân yalnızca kendi verisini görür | Başka hesapla ve girişsiz okuma, yazma, listeleme reddedilir. Her yol için ayrı test vardır | ✅ |
| G-2 | Kapalı başlar | Kuralların sonunda her şeyi reddeden satır bulunur. Yeni koleksiyon kuralsız çalışmaz | ✅ |
| G-3 | Kurallar da alanları denetler | Fazla alan, yanlış tür, sınır dışı değer sunucuda reddedilir. Uygulamanın denetimine güvenilmez | ✅ |
| G-4 | Vitrinde yalnızca izinli alanlar | `ilanlar` belgesinde izin listesi dışında alan varsa yazma reddedilir. IMEI ve alış fiyatı bu yolla da giremez | ⬜ |
| G-5 | Vitrin yazma yetkisi | İlanı yalnızca vitrinin sahibi yazar. Başkasının vitrin adresi alınamaz | ⬜ |
| G-6 | Toplu çekme zorlaştırılır | Vitrin sorgusu en çok 20 belge döndürür. Bütün vitrinler listelenemez | ⬜ |
| G-7 | Sınırlar aşılamaz | Sayaç artırılmadan eklenen kayıt reddedilir (02, bölüm 4) | ✅ |
| G-8 | Yalnızca bizim uygulamamız | App Check: Android'de Play Integrity, web'de reCAPTCHA. Önce izlenir, sonra zorunlu yapılır | ⬜ |
| G-9 | Satılan cihaz iki kez satılmaz | Satış yalnızca `stokta` durumundan yapılır. İkinci telefondan gelen satış reddedilir ve telefoncuya gösterilir | 🟡 |
| G-10 | Hassas bilgi buluta gitmez | T.C. kimlik no, kimlik fotoğrafı ve imza hiçbir istekte bulunmaz | ✅ |
| G-11 | Günlüklerde kişisel bilgi yok | Hata raporunda ad, telefon, IMEI, fiyat bulunmaz | ⬜ |
| G-12 | Telefon yedeğine sızmaz | Android'in otomatik yedeği kapalıdır. Tutanaklar uygulamanın özel klasöründedir | 🟡 |
| G-13 | Yedek dosyası şifrelidir | Şifre olmadan açılmaz. Unutulan şifre kurtarılamaz, bu yazarken söylenir | ✅ |
| G-14 | Güvenli bağlantı | Yalnızca `https` açılır. Vitrin sayfasında içerik güvenlik başlıkları vardır, yazılar HTML olarak yorumlanmaz | ⬜ |
| G-15 | Sırlar depoya girmez | Anahtar, şifre, `key.properties` ve servis hesabı dosyası Git'e girmez. Her commit öncesi denetlenir | ✅ |
| G-16 | Hesap silme yarım kalmaz | Silinemeyen kayıt varsa hesap silinmez, kullanıcıya söylenir | ⬜ |
| G-17 | Fotoğrafta gizli bilgi kalmaz | Seçilen görsel baştan JPEG yazılır; konum ve telefon bilgisi silinir, fotoğraf olmayan dosya reddedilir. Kameranın ve galerinin önbellekte bıraktığı asıl dosya silinir | 🟡 |

G-1, G-2, G-3, G-7 ve G-9 öykünücüde denendi, henüz hiçbir Firebase projesine yüklenmedi. G-9'da reddedilen satışın telefoncuya gösterilmesi Firebase bağlanınca yapılacak. G-17 testlerle ve öykünücüde denendi, gerçek telefonda denenmedi. G-12'de otomatik yedek kapatıldı, gerçek telefonda denenmedi. G-13 testlerle ve öykünücüde denendi; gerçek telefonda ve Google Drive'a kaydederek denenmedi.

Sayaç belgesi (`sayac/`) hesap silinince de kalır: silinebilseydi sınır sıfırlanırdı. İçinde kayıt sayısı ve rastgele bir belge kimliği vardır, kişisel bilgi yoktur.

Kurallar masraf satırlarının içini tek tek denetleyemez (Firestore kurallarında döngü yok); satır sayısını denetler.

`google-services.json` içindeki Firebase anahtarı gizli değildir. Koruyan şey kurallar ve App Check'tir.

## 2. İki ayrı Firebase projesi

- `telefoncum-test`: geliştirme ve denemeler. Gerçek müşteri verisi girmez.
- `telefoncum`: yayın. Kural değişikliği testler geçmeden buraya yüklenmez.

## 3. Bilinen ve şimdilik kabul edilen riskler

| Risk | Neden var? | Ne yapıyoruz? |
|---|---|---|
| Ücretsiz sınır ve abonelik kandırılabilir | Sunucuda doğrulama kartlı plan istiyor | Vakit harcamıyoruz. Ödeyen dükkân 10'u geçince sunucuya taşınır |
| Biri vitrini sürekli açıp günlük kotayı bitirebilir | Kota ortak | App Check, 20 ilan sınırı. Kota bitse de uygulama telefondaki kayıtla çalışır, gönderim ertesi güne kalır. Bu durum denenir |
| Google tarafında düzenli yedek yok | Firestore yedeği kartlı plan istiyor | 30 günlük çöp kutusu, telefondaki kopya, şifreli yedek dosyası |
| Telefon kaybolursa tutanaklar gider | Hassas bilgi buluta konmuyor | Ayda bir yedek hatırlatması |
| Kilidi açık telefonu alan her şeyi görür | Telefon tezgâhta duruyor | Uygulama kilidi ve "Müşteri yanımda" |

## 4. KVKK

- Müşteri bilgisinde veri sorumlusu dükkândır; biz onun adına saklayan tarafız. Üyelik bilgisinde sorumlu biziz. _(Hukukçu onayı bekliyor.)_
- En az veri: satıcı için ad ve telefon yeter. Kimlik bilgisi isteğe bağlıdır.
- Bir ihlal öğrenilirse Kurul'a en geç 72 saatte bildirilir.
- **Yayını durduran açık konu:** Firebase'e kayıt göndermek yurt dışına aktarımdır. Kurul hiçbir ülkeyi yeterli ilan etmedi. Açık rıza yalnızca seyrek aktarımlarda geçerli, bizimki sürekli. Geçerli yollardan biri standart sözleşme; imzadan sonra 5 iş günü içinde Kurum'a bildirilir. Bunu Google ile nasıl yapacağımız bilinmiyor, hukukçuya sorulacak.
- Çözülemezse ikinci yol: ad ve telefon da yalnızca telefonda durur, buluta cihaz ve tutar gider.

## 5. Tutanak

Ekrana atılan imza resimdir, güvenli elektronik imza değildir. Uygulama "hukuken geçerlidir" demez. Metin yayından önce hukukçuya gösterilir.
