# Telefoncum yol haritası

Güncelleme: 25 Aralık 2026. **Durum: Uygulama yazılıyor. Örnek dükkân çalışıyor, Firebase bağlı değil.**

Kullanıcı 25 Aralık'ta "başlayalım" ve "uygulamayı yap" dedi. Telefoncu görüşmeleri henüz yapılmadı; ayrı bir web örneği yerine uygulamanın Örnek dükkânı gösterilecek. Görüşmelerden çıkan düzeltmeler uygulamaya işlenecek.

Bu dosya sırayı ve kararları tutar. Ayrıntılar burada tekrar edilmez:

| Dosya | Ne yazar? |
|---|---|
| [CLAUDE.md](CLAUDE.md) | Claude'un uyacağı kurallar |
| [specs/01-urun.md](specs/01-urun.md) | Her özellik ve kabul kriteri |
| [specs/02-veri-ve-sinirlar.md](specs/02-veri-ve-sinirlar.md) | Kayıtlar, hesap kuralları, sınırlar, kota |
| [specs/03-guvenlik.md](specs/03-guvenlik.md) | Güvenlik kuralları, riskler, KVKK |
| [specs/04-tasarim.md](specs/04-tasarim.md) | Renkler, ekranlar, yasaklar |
| [specs/05-testler.md](specs/05-testler.md) | Testler ve yayın kapısı |

## 1. Uygulama tek cümlede ne yapacak?

**Telefoncu, ikinci el telefonu bir dakikada alır, belgesini imzalatır, vitrine koyar ve sattığında gerçek kârını görür.**

Bir özellik bu cümleye hizmet etmiyorsa ilk sürüme girmez.

## 2. Pazarın bugünkü hali

2026'da çok sayıda yeni rakip çıktı. Yalnızca App Store aramasında, Nisan 2026'dan sonra yayımlanmış 13 telefoncu uygulaması bulundu (oyunlar hariç).

| Uygulama | Nerede | Fiyat | Dükkân vitrini |
|---|---|---|---|
| TelefonStok | iPhone, web. Play aramasında çıkmadı | Bulunamadı | Var, bayiler arası havuz da var |
| Cep Borsası | Android (500+ indirme), iPhone | Uygulama içi satış görünmüyor | Var |
| GSMcim | Android (50+), iPhone | Temel özellikler ücretsiz | "Yakında" yazıyor |
| TelefonPro | Android (50+), iPhone, web, Windows | 430 TL/ay, 5.000 TL/yıl | Tanıtımında görülmedi |
| Elde | iPhone. Play aramasında çıkmadı | 299 TL/ay, 2.999 TL/yıl | Tanıtımında görülmedi |
| Cepiko | iPhone. Play aramasında çıkmadı | 249,99 TL/ay, 2.999,99 TL/yıl | Tanıtımında görülmedi |
| Stokly | iPhone. Play aramasında çıkmadı | 399,99 TL/ay, 3.999,99 TL/yıl | Tanıtımında görülmedi |

Bundan çıkan sonuçlar:

- Vitrin tek başına fark yaratmaz, artık başkalarında da var.
- 2.990 TL yıllık fiyat pazarın ortalaması. Ucuzlukla öne çıkamayız.
- Çoğu yeni uygulama iPhone'da. Android'le başlamak doğru görünüyor.
- Hiçbirinde güçlü bir kullanıcı sayısı görünmüyor. Pazar daha kimsenin değil, ama kalabalık.

## 3. Kullanıcı yorumlarından çıkan dersler

Hindistan, Endonezya, Bangladeş, Meksika ve Türkiye'deki benzer uygulamaların Play yorumları okundu.

| Kullanıcı ne diyor? | Biz ne yapacağız? |
|---|---|
| "Para ödedim, kimse cevap vermiyor" (en sık şikâyet) | Uygulamada WhatsApp destek düğmesi olacak, aynı gün cevap verilecek |
| "Her gün güncelleme istiyor" | Zorunlu güncelleme yalnızca ciddi hatada |
| "Kendi kendine çıkış yapıyor", "açılışta takılıyor" | İnternet yokken de açılıp çalışacak |
| "Mobilde kayıtlarım gitti" | Otomatik yedek ilk sürümde olacak |
| "Arayüz çok zor, sade istiyorum" | Beş ana ekran, büyük düğmeler |
| "Kimin ne kadar borcu var, artık bakınca görüyorum" (övgü) | Veresiye ilk sürümde olacak |
| "Fişte logom olsun" | Belgelerde dükkânın adı ve logosu olacak |

## 4. Kesinleşen kararlar

| Konu | Karar | Neden? |
|---|---|---|
| Mağaza | "Telefon Defteri" kaydı güncellenir, silinmez. Paket adı `com.fatalsoft.telefon_defteri` | Hesapta duruyor, yorumları kalır |
| Kod | Baştan yazılır. `fthapaydin/telefoncum` deposunda `v2` dalı | Eski kod ölü sunucuya bağlı |
| Platform | Flutter, önce yalnızca Android | Rakiplerin çoğu iPhone'da |
| Altyapı | Firebase, kart istemeyen plan. Deneme ve yayın için iki ayrı proje | Bütçe sıfır |
| Giriş | Yalnızca Google hesabı | Şifre unutma ve şifre çalma derdi yok. SMS ile giriş kartlı plan istiyor |
| Fotoğraf | Telefonda cihaz başına 6. Vitrinde ilan başına bir küçük fotoğraf, veritabanında | Firebase'in dosya deposu kart istiyor |
| Kimlik bilgisi | Yalnızca telefonda | Sızarsa en çok zarar verecek bilgi |
| Çalışma biçimi | Önce yazılı söz (`specs/`), sonra kod, sonra test | Kontak ve Kareli'de işleyen düzen |

Eski kullanıcı verisi, sunucunun yedeği bulunmazsa taşınamaz.

## 5. İlk sürüm

Alış · imzalı tutanak · stok, satış, takas ve kâr · veresiye · vitrin ve karekod · aylık özet ve yedek.

Kapsam dışı olanlar [01-urun.md](specs/01-urun.md) bölüm 7'de. Yeni fikir geldiğinde soru şudur: bölüm 1'deki cümleye hizmet ediyor mu, ödeyen dükkân istiyor mu?

Üç özellik bizi ayıracak:

1. **Müşteri yanımda (H-5):** Tezgâhta ekranı gösterirken alış fiyatı ve kâr gizlenir.
2. **Kayıt kaybetmeme (H-3, H-4, O-2):** İnternetsiz çalışır, gitmeyen kaydı söyler, yedeği telefoncunun elindedir. Rakiplerde en çok şikâyet edilen konulardan biri.
3. **Aynı gün cevap (H-8):** WhatsApp desteği.

## 6. Aşamalar

Bir aşama bitmeden sonrakine geçilmez. Kodlar [01-urun.md](specs/01-urun.md) ve [03-guvenlik.md](specs/03-guvenlik.md) dosyasındadır.

### Aşama 0: Telefoncularla görüşme (yazılımla birlikte sürüyor)
- [x] Play hesabına bakıldı (24.12.2026). Uygulamayı Google kaldırmamış, ayardan yayından alınmış.
- [x] Yükleme anahtarı arandı. Bilgisayardaki yedeklerin en eskisi Temmuz 2024'te oluşturulmuş, uygulama ise Nisan 2024'te yayındaydı; yani hiçbiri değil. Konsolda "Sıfırlama talep edin" düğmesi var.
- [x] Ürün, veri, güvenlik, tasarım ve test tarifleri yazıldı.
- [ ] 5 telefoncuya sorulur: "Şu an neyle tutuyorsun?", "Son ne zaman kayıt yüzünden para kaybettin?", "Bunun için para ödüyor musun?"
- [ ] Ulaşılabilen eski kullanıcıya sorulur: "Neden bıraktın?"
- [ ] Cep Borsası ve GSMcim Android'de denenir, sinir bozan yerleri yazılır.

**Yayın şartı:** 5 telefoncudan en az 3'ü bugün yaşadığı somut bir sorunu anlatır. Anlatmazlarsa kapsam yeniden düşünülür. Görüşme soruları: [GORUSME.md](GORUSME.md)

### Aşama 1: Örnek ekranlar
- [x] Ekranların tıklanabilir örneği: uygulamanın Örnek dükkânı.
- [ ] Aynı telefonculara gösterilir, takıldıkları yer düzeltilir, dosya güncellenir.

**Bitti sayılır:** Telefoncu yardım almadan bir alışı bir dakikada girer.

### Aşama 2: Sağlam temel (H-1 – H-5, G-1 – G-3, G-7, G-10 – G-12, G-15) ← buradayız
- [x] Yeni proje ve örnek dükkân.
- [ ] İki Firebase projesi ve giriş. Firebase hesabını kullanıcı açar.
- [x] Güvenlik kuralları ve testleri.
- [ ] İnternetsiz kayıt, gönderim durumu, okuma kotası ölçümü.

**Bitti sayılır:** Başka hesap hiçbir yoldan veri okuyamaz. Uçak modunda girilen 20 kayıt eksiksiz gider. 5.000 cihazlı hesapta liste 1 saniyede açılır.

### Aşama 3: Alış, satış, kâr, veresiye (A, S, V, O-1, G-9, G-17)
- [x] IMEI okutma, alış, imza, tutanak. Barkod gerçek telefonda denenecek.
- [x] Marka ve model listesi, cihaz fotoğrafları. Kamera ve galeri gerçek telefonda denenecek.
- [x] Masraf, satış, takas, iade, veresiye, aylık özet.

**Bitti sayılır:** `kar_ornekleri.json` içindeki bütün örnekler tutar. Gerçek bir telefon alıştan satışa kadar girilir.

### Aşama 4: Vitrin (T, G-4 – G-6, G-8, G-14)
- [ ] Dükkân sayfası, karekod çıktısı, WhatsApp düğmesi, ilan bildirme.

**Bitti sayılır:** Satılan telefon 1 dakikada kalkar. Sayfanın verisinde gizli bilgi yoktur.

### Aşama 5: Yayına hazırlık (H-6 – H-8, O-2 – O-6, G-13, G-16)
- [ ] Uygulama kilidi, yedek, geri yükleme, tablo, hesap silme, abonelik.
- [ ] Gizlilik politikası, KVKK metni, hesap silme sayfası.
- [ ] Barkod okuyucu (Google ML Kit) kamera görüntüsünü telefonda işler ama Google'a kullanım ölçümü gönderebilir. Play'in veri güvenliği formuna yazılır veya kapatılır.
- [ ] Yükleme anahtarı sıfırlanır, yenisi iki ayrı yerde saklanır.
- [ ] 5-10 telefoncuyla kapalı deneme. Uygulama daha önce yayında olduğu için 12 kişilik 14 gün şartı beklenmiyor; konsol yine de isterse uyulur.
- [ ] Mağaza metni ve görselleri.

**Bitti sayılır:** [05-testler.md](specs/05-testler.md) dosyasındaki yayın kapısında boş kutu kalmaz.

### Aşama 6: 30 günlük deneme
- [ ] 100 kayıt
- [ ] Düzenli kullanan 30 dükkân
- [ ] **Ödeyen 10 dükkân**

| Sonuç | Karar |
|---|---|
| 10 veya daha fazla ödeyen | Devam. En çok istenen özelliğe geçilir |
| Kullanan çok, ödeyen az | Fiyat ve paket bir kez değiştirilir, 30 gün daha bakılır |
| Kullanan da yok | Bırakılır |

## 7. Fiyat (ilk öneri)

- **Ücretsiz:** Aynı anda 15 cihaz, vitrin ve karekod dahil.
- **Sınırsız:** 299 TL/ay ya da 2.990 TL/yıl.
- Kapalı denemeye katılanlara bir yıl ücretsiz.

## 8. Reklam parası olmadan duyurma

1. Eski kullanıcılar ve denemeye katılanlar
2. Vitrin sayfalarının altındaki bağlantı
3. Play aramasına uygun başlık ve açıklama
4. Haftada iki kısa video (metni hazır verilir, çekimi sizde)
5. Arkadaşını getirene 3 ay ücretsiz

Toplu mail, SMS ve tanıtım araması yapılmaz. Esnafa bile önce İleti Yönetim Sistemi (İYS) kaydı gerekiyor.

## 9. Kim ne yapar, ne kadar sürer?

- **Claude:** Tasarım, kod, testler, mağaza metinleri, video metinleri.
- **Siz:** Telefoncularla konuşma, gerçek dükkânda deneme, destek mesajları, Play hesabı, hukukçu ve mali müşavir soruları.

Kodu yazmak ve denemek birkaç saatlik iştir. Takvimi insanlar belirler: Aşama 0 görüşmeleri, hukuk cevabı, dükkânlarda deneme, Google'ın genellikle 7 güne kadar süren incelemesi ve 30 günlük deneme.

## 10. Cevap bekleyen sorular

| Soru | Kim cevaplar? | Neyi durdurur? |
|---|---|---|
| Müşteri verisini yurt dışındaki Firebase'de tutmak için ne gerekiyor? | Hukukçu | Yayını |
| Tutanak metni yeterli mi, satıcının kimlik numarası şart mı? | Hukukçu | Yayını |
| Küçük dükkân YÜBİS'e tam olarak ne kaydetmeli? | Ticaret İl Müdürlüğü | Tutanak alanlarını |
| Şirketsiz satış için gelir vergisi istisnası size uyuyor mu? | Mali müşavir | Ücretli paketi |
| Masaüstü ve web sürümünün veritabanı yedeği var mı? | Siz | Yalnızca eski kayıtları taşımayı |

## Kaynaklar

- Firebase: [Firestore sınırları](https://firebase.google.com/docs/firestore/quotas), [Cloud Storage için Blaze şartı](https://firebase.google.com/docs/storage/faqs-storage-changes-announced-sept-2024), [plan karşılaştırması](https://firebase.google.com/pricing), [yedekler](https://firebase.google.com/docs/firestore/backups), [internetsiz çalışma](https://firebase.google.com/docs/firestore/manage-data/enable-offline), [kural testleri](https://firebase.google.com/docs/firestore/security/test-rules-emulator)
- Play: [kapalı test şartı](https://support.google.com/googleplay/android-developer/answer/14151465), [hedef Android sürümü](https://support.google.com/googleplay/android-developer/answer/11926878), [hesap silme](https://support.google.com/googleplay/android-developer/answer/13327111), [gizlilik politikası](https://support.google.com/googleplay/android-developer/answer/9859455), [anahtar sıfırlama](https://support.google.com/googleplay/android-developer/answer/9842756)
- Rakipler: [TelefonStok](https://apps.apple.com/tr/app/id6820272386), [Cep Borsası](https://play.google.com/store/apps/details?id=com.cepborsasi.cep_borsasi&hl=tr), [GSMcim](https://play.google.com/store/apps/details?id=com.gsmcim.com&hl=tr), [TelefonPro](https://telefonpro.com/fiyatlar.html), [Elde](https://apps.apple.com/tr/app/id6824882415), [Cepiko](https://apps.apple.com/tr/app/id6831347832), [Stokly](https://apps.apple.com/tr/app/id6761373249)
- Yorumlar: [Repairing Shop Manager](https://play.google.com/store/apps/details?id=com.msolution.shopmanagment), [MobiBiller](https://play.google.com/store/apps/details?id=com.mobibiller.app), [Online Teknik Servis Takip](https://play.google.com/store/apps/details?id=com.akillibilisim.onlineservistakip)
- Mevzuat: [Yenilenmiş Ürünler Hakkında Yönetmelik](https://www.resmigazete.gov.tr/eskiler/2026/06/20260627-5.htm), madde 16/3, [KVKK yurt dışına aktarım](https://www.kvkk.gov.tr/Icerik/2053/Yurtdisina-Aktarim), [aktarım rehberi (PDF)](https://www.kvkk.gov.tr/SharedFolderServer/CMSFiles/13711235-abb6-4b17-9a6b-0a68c1ad86c5.pdf), [ihlal bildirimi](https://www.kvkk.gov.tr/Icerik/5362/Veri-Ihlali-Bildirimi)
