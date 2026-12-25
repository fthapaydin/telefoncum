# 01 · Ürün

Her satır bir sözdür. Önce buraya yazılır, sonra kodu ve testi yazılır. Commit mesajı kodu taşır (`A-3: ...`).

Durum: ⬜ yapılmadı · 🟡 kodu var, denenmedi · ✅ yapıldı ve testi geçti

## 1. Hesap ve dükkân (H)

| Kod | Gereksinim | Kabul kriteri | Durum |
|---|---|---|---|
| H-1 | Google hesabıyla giriş | Şifre yok. Girişten sonra dükkân adı ve telefonu yazılınca uygulama açılır, başka soru sorulmaz | ⬜ |
| H-2 | Örnek dükkân | Girişsiz açılır, hazır kayıtlarla her ekran gezilir. Kayıtlar telefondan çıkmaz, "ÖRNEK" yazar. Google incelemesi de bununla yapılır | ✅ |
| H-3 | İnternetsiz çalışma | Uçak modunda alış, satış, masraf ve tahsilat girilir. İnternet gelince kendiliğinden gönderilir | ⬜ |
| H-4 | Gönderim durumu | Bekleyen kayıt sayısı görünür. Reddedilen kayıt sessizce kaybolmaz, nedeni ve "Düzelt" düğmesiyle listede kalır | ⬜ |
| H-5 | Müşteri yanımda | Tek dokunuşla alış fiyatı, masraf, kâr, veresiye ve stokta bekleme süresi bütün ekranlarda gizlenir. Ekran neyin gizlendiğini yazmaz, müşteri de okuyabilir. Uygulama yeniden açılınca seçim korunur | ✅ |
| H-6 | Uygulama kilidi | İsteğe bağlı. Telefonun kendi parmak izi veya ekran kilidi kullanılır | ⬜ |
| H-7 | Hesap silme | Uygulamadan ve web sayfasından istenebilir. Bütün kayıtlar ve vitrin silindiği doğrulanmadan hesap silinmez | ⬜ |
| H-8 | Destek | WhatsApp düğmesi hazır mesajla açılır. Mesajda yalnızca sürüm ve telefon modeli olur | ⬜ |

## 2. Alış (A)

| Kod | Gereksinim | Kabul kriteri | Durum |
|---|---|---|---|
| A-1 | IMEI okutma | Kutudaki ve `*#06#` ekranındaki barkod okunur. Okunmazsa elle yazılır. Denetim basamağı yanlışsa kaydedilmez | 🟡 |
| A-2 | Çift kayıt uyarısı | Aynı IMEI stoktaysa yeni kayıt açılmaz, var olan gösterilir. Daha önce satılmışsa geri alım olarak açılır ve geçmişi görünür | ✅ |
| A-3 | IMEI sorgusu | Düğme resmî IMEI sorgulama sayfasını açar, numara kopyalanır. Sonucu telefoncu işaretler; uygulama "temiz" demez | 🟡 |
| A-4 | Hızlı form | Zorunlu alanlar: IMEI, model, alış fiyatı. Diğerleri sonra eklenebilir. Son kullanılan modeller üstte çıkar | ✅ |
| A-5 | IMEI'siz cihaz | Tablet, saat ve kulaklık seri numarasıyla kaydedilir | ✅ |
| A-6 | Alım tutanağı | Satıcı ekranda imzalar. Dükkân adı, logosu, cihaz, IMEI, fiyat, tarih ve satıcı bilgisiyle PDF çıkar, paylaşılır | 🟡 |
| A-7 | Kimlik bilgisi | T.C. kimlik no ve kimlik fotoğrafı isteğe bağlıdır, yalnızca telefonda durur. Ekranda bunu söyleyen tek cümle vardır | 🟡 |
| A-8 | Yarım kalan alış | Telefon çalar veya uygulama kapanırsa form kaldığı yerden açılır | ✅ |
| A-9 | Listeden cihaz seçme | Önce marka, sonra model, hafıza ve renk seçilir; arama bütün markalarda çalışır. Listede olmayan model, hafıza ve renk elle yazılır. Liste telefonla gelir, internet istemez. Alış, takas ve düzeltmede aynıdır | ✅ |
| A-10 | Cihaz fotoğrafı | Alışta ve cihaz sayfasında kamerayla veya galeriden en çok 6 fotoğraf eklenir. İlki kapaktır, stok listesinde görünür. Müşteri görünümünde bakılır, eklenip silinemez. Yarım kalan alışta fotoğraf da korunur | 🟡 |

## 3. Stok, satış ve kâr (S)

| Kod | Gereksinim | Kabul kriteri | Durum |
|---|---|---|---|
| S-1 | Stok listesi | Model, fiyat, kaç gündür stokta. Model ve IMEI'nin son 4 hanesiyle aranır. 30 günü geçen cihaz işaretlenir | ✅ |
| S-2 | Masraf | Cihaza ekran, batarya, kargo, komisyon gibi masraf eklenir, kâr hemen değişir | ✅ |
| S-3 | Satış | Fiyat ve ödeme (nakit, kart, havale, veresiye) girilir. Kaydetmeden önce kâr görünür | ✅ |
| S-4 | Takas | Verilen telefon aynı işlemde stoğa girer, alış fiyatı takas bedelidir | ✅ |
| S-5 | İade | Satış iptal edilir, cihaz stoğa döner, borç kapanır. Satış kaydı silinmez, "iade" olarak kalır | ✅ |
| S-6 | Kâr hesabı | `ornekler/kar_ornekleri.json` içindeki bütün örnekler kuruşu kuruşuna çıkar | ✅ |
| S-7 | Geri alma | Silinen kayıt 30 gün çöp kutusunda durur ve geri alınır | ✅ |

## 4. Veresiye (V)

| Kod | Gereksinim | Kabul kriteri | Durum |
|---|---|---|---|
| V-1 | Borç listesi | Kim, ne kadar, ne zaman ödeyecek. Günü geçenler üstte | ✅ |
| V-2 | Tahsilat | Kısmi ödeme girilir. Borçtan fazlası kaydedilmez | ✅ |
| V-3 | Değişmez hareketler | Borç ve tahsilat satırı sonradan değiştirilmez, yanlışsa ters kayıtla düzeltilir. İki telefondan aynı anda girilen iki tahsilatın ikisi de durur | 🟡 |
| V-4 | Hatırlatma | WhatsApp'ta hazır mesaj açılır, telefoncu kendisi gönderir. Uygulama kendiliğinden mesaj atmaz | 🟡 |

## 5. Vitrin (T)

| Kod | Gereksinim | Kabul kriteri | Durum |
|---|---|---|---|
| T-1 | Vitrine koyma | Cihaz tek dokunuşla eklenir. Vitrin kapalı başlar; açarken neyin herkese görüneceği yazılır | ⬜ |
| T-2 | Dükkân sayfası | Tarayıcıda uygulamasız açılır. Telefon, fiyat, durum, pil sağlığı, "WhatsApp'tan sor" düğmesi | ⬜ |
| T-3 | Satılınca kalkar | Satış internetliyken en geç 1 dakikada sayfadan düşer | ⬜ |
| T-4 | Karekod | Dükkân camı için A5 ve A6 çıktı alınır. Karekodun adresi sonradan değişmez | ⬜ |
| T-5 | Gizli bilgi yok | Sayfanın verisinde IMEI, alış fiyatı, masraf, satıcı ve müşteri bilgisi bulunmaz | ⬜ |
| T-6 | Bildirme | Sayfada "Bu ilanı bildir" bağlantısı vardır. Kötüye kullanılan vitrin kapatılabilir | ⬜ |
| T-7 | Bizim tanıtımımız | Altta küçük "Telraf ile hazırlandı" bağlantısı | ⬜ |

## 6. Özet, yedek ve ücret (O)

| Kod | Gereksinim | Kabul kriteri | Durum |
|---|---|---|---|
| O-1 | Aylık özet | Alış, satış, masraf, net kâr, stoktaki para, alacak. Her sayıya dokununca hangi kayıtlardan çıktığı görünür | ✅ |
| O-2 | Yedek dosyası | Bütün kayıtlar ve tutanaklar tek dosyada, kullanıcının seçtiği yere kaydedilir. Şifre istenir. Son yedeğin tarihi görünür | ✅ |
| O-3 | Geri yükleme | Yedek yeni telefonda açılır. Var olan kayıt ikinci kez eklenmez ve değişmez. Yüklemeden önce yedeğin dükkânı, tarihi ve kayıt sayısı görünür. Yarıda kalırsa hiçbir şey eklenmez | ✅ |
| O-4 | Tablo çıktısı | Seçilen ayın alış ve satışları CSV olarak alınır, muhasebeciye gönderilebilir. Türkçe Excel'de çift tıklayınca sütunlara ayrılır | ✅ |
| O-5 | Ücretsiz sınır | Stokta aynı anda 15 cihaz. Sınır dolunca eski kayıtlar görülür, düzenlenir ve satılır; yalnızca yeni alış durur | ⬜ |
| O-6 | Abonelik | Google Play ile alınır. Bitince hiçbir kayıt silinmez | ⬜ |

### Yarım olanlarda ne eksik?

- **A-1, A-7:** Kamera öykünücüde açılıyor. Gerçek barkod okutma ve kimlik fotoğrafı gerçek telefonda denenmedi.
- **A-3, V-4:** e-Devlet ve WhatsApp bağlantısı gerçek telefonda açılmadı. Örnek dükkânda WhatsApp bilerek açılmaz.
- **A-6:** Logo yok. Metin hukukçuya gösterilmedi.
- **A-10:** Eklenen fotoğraflar yalnızca telefonda durur; sunucuya ve yedeğe henüz gitmiyor. Kamera, galeri ve çekim sırasında kapanma öykünücüde denendi; gerçek telefonda denenmedi.
- **V-3:** İki telefondan aynı anda tahsilat, Firebase bağlanınca denenecek.

## 7. İlk sürümde yok

Şube, personel yetkisi, e-fatura, tamir takibi, iPhone, dükkânlar arası satış, pazar yeri, yapay zekâ, koyu tema, İngilizce.

Bunlardan biri ancak ödeyen dükkânlar isterse ve buraya kodlu satır olarak yazılırsa yapılır.
