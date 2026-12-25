# Telraf yol haritası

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
| [specs/06-web.md](specs/06-web.md) | Web sürümü |

## 1. Uygulama tek cümlede ne yapacak?

**Telefoncu, ikinci el telefonu bir dakikada alır, belgesini imzalatır, vitrine koyar ve sattığında gerçek kârını görür.**

Bir özellik bu cümleye hizmet etmiyorsa ilk sürüme girmez.

## 2. Pazarın bugünkü hali

2026'da çok sayıda yeni rakip çıktı. Yalnızca App Store aramasında, Nisan 2026'dan sonra yayımlanmış 13 telefoncu uygulaması bulundu (oyunlar hariç).

25 Aralık'ta ikinci ve daha geniş tarama yapıldı. Özellik ve fiyatlar satıcıların kendi sözü, indirme sayıları mağazadan. Hiçbiri denenmedi.

| Uygulama | Nerede | Fiyat | Kullanım izi |
|---|---|---|---|
| VantaPhone | Android, iPhone. Web doğrulanamadı | Bulunamadı | 4.800 indirme, 2022'den beri. Görünen en çok kullanılan |
| Cep Borsası | Android, iPhone, web sitesi | İlan ücretsiz | 709 indirme, sitede 521 ilan |
| GSMcim | Android, iPhone, web | Ücretsiz | 73 indirme |
| TelefonPro | Android, iPhone, web, Windows | 430 TL/ay, 5.000 TL/yıl | 52 indirme |
| TelefonStok | iPhone, web. Android "yakında" | 15.000 TL + KDV/yıl | 4 puan |
| BenimTEL | Android, web | 450 TL/ay, 4.050 TL/yıl | 3 indirme |
| Telefoncu PRO | iPhone, web | Ayda 5 belge ücretsiz | 0 puan |
| CepPanel | iPhone, web | 350 TL/ay, 3.500 TL/yıl | 1 puan |
| Telefoncu POS | Web, Windows | 299 - 999 TL/ay | Bulunamadı |
| Cepiko | Android, iPhone | 250 TL/ay, 3.000 TL/yıl | 4 indirme |
| Elde | iPhone. Site Android de diyor | Sitede ücretsiz, mağazada 299 TL/ay | 2 puan |

Ayrıca Havya, Devasa POS, eTelefonBayi, OmniGSM, İkizSoft, Genix, Stokly var.

Bundan çıkan sonuçlar:

- **Pazar düşündüğümüzden kalabalık.** En az dokuz rakipte web paneli var. Web de vitrin de tek başına fark yaratmaz.
- **"Rakiplerin çoğu iPhone'da" artık doğru değil.** Cepiko, BenimTEL, Havya, Devasa ve TelefonPro Android'e geldi.
- **Ama neredeyse kimse müşteri bulamamış.** Çoğu 2-75 indirmede. Asıl zorluk özellik değil, dükkâna ulaşmak. Bu bizim için de geçerli.
- 2.990 TL yıllık fiyat ortalamanın biraz altında. Ucuzlukla öne çıkamayız.
- Kullanan çok olan tek örnekte (VantaPhone) şikâyet, güncellemeden sonra açılmayan uygulama, giriş ve bozulan IMEI kamerası. Sağlam çalışmak hâlâ boş bir yer.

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
| Ad ve logo | Telraf (tel + raf). Logo `tasarim/logo.svg`: rafta üç telefon. Paket adı değişmez | Kullanıcı seçti (25.12.2026). Marka tescili (TÜRKPATENT) yayından önce aranacak |
| Mağaza | "Telefon Defteri" kaydı Telraf adıyla güncellenir, silinmez. Paket adı `com.fatalsoft.telefon_defteri` | Hesapta duruyor, yorumları kalır |
| Kod | Baştan yazılır. `fthapaydin/telefoncum` deposunda `v2` dalı | Eski kod ölü sunucuya bağlı |
| Platform | Telefon Flutter (Android, iPhone sonra). Web paneli React, `panel/` klasöründe | Kullanıcı kararı (25.12.2026). Panel tarayıcıda çok daha hafif açılıyor |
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

### Geliştirme önerileri (kullanıcı onayı bekliyor)

Kanıtı güçlü olandan zayıfa sıralıdır.

| Sıra | Özellik | Kanıt |
|---|---|---|
| 1 | Belgeye satıcının adresi ve ilk faturası; satışta alıcı için de belge | İstanbul Valiliği duyurusu: ikinci el cep telefonunda satanın ve alanın kimlik ve adresiyle belge isteniyor. Diğer iller ve bugünkü uygulama teyit edilmeli |
| 2 | Kayıtları istediği an Excel olarak alma, yedeği ücretsiz tutma | Yurt içi ve dışında en çok şikâyetlerden biri kaybolan kayıt ve geri gelmeyen yedek |
| 3 | Taksitli veresiye: tarih tarih ödeme, günü gelince uyarı | Bir yabancı uygulamanın yorumlarında yaklaşık 10 kişi istemiş |
| 4 | Alışta cihaz kontrol listesi (ekran, kamera, şarj, Face ID, hesap kilidi), alıcıya rapor | Yurt dışında iki büyük programda var, alıcılar test ve pile bakıyor |
| 5 | Etiket yazdırma | Rakiplerin çoğunda var, yorumlarda övülüyor. Web ile gelir (W-6) |
| 6 | Kendi geçmişinden alış fiyatı önerisi | Yalnızca satıcılar anlatıyor. Kayıt birikince anlamlı |

Yapılmayacaklar: e-fatura, pazar yeri bağlantısı, şube, konsinye, yapay zekâ. Kanıt zayıf ya da tek kişiyle destek verilemez.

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

### Aşama 2b: Web sürümü (W) ← kullanıcı istedi
- [x] React ile panel yazıldı, örnek dükkânla çalışıyor: stok tablosu, alış, satış, veresiye, özet.
- [x] Barkod okuyucu, Excel'den alma, yazdırma. Gerçek okuyucu ve yazıcıda denenecek.
- [ ] Firebase ile telefon ve bilgisayar eşitlemesi.

**Bitti sayılır:** Telefonda girilen alış 10 saniyede bilgisayarda görünür, 50 satırlık Excel hatasız içeri alınır.

### Aşama 3: Alış, satış, kâr, veresiye (A, S, V, O-1, G-9, G-17)
- [x] IMEI okutma, alış, imza, tutanak. Barkod gerçek telefonda denenecek.
- [x] Marka ve model listesi, cihaz fotoğrafları. Kamera ve galeri gerçek telefonda denenecek.
- [x] Masraf, satış, takas, iade, veresiye, aylık özet.

**Bitti sayılır:** `kar_ornekleri.json` içindeki bütün örnekler tutar. Gerçek bir telefon alıştan satışa kadar girilir.

### Aşama 4: Vitrin (T, G-4 – G-6, G-8, G-14)
- [ ] Dükkân sayfası, karekod çıktısı, WhatsApp düğmesi, ilan bildirme.

**Bitti sayılır:** Satılan telefon 1 dakikada kalkar. Sayfanın verisinde gizli bilgi yoktur.

### Aşama 5: Yayına hazırlık (H-6 – H-8, O-2 – O-6, G-13, G-16)
- [x] Yedek, geri yükleme, aylık tablo. Eşitleme bağlanınca geri yüklenen kayıtlar gönderme sırasına da girmeli; şu an yalnızca telefona yazılıyor.
- [ ] Uygulama kilidi, hesap silme, abonelik.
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
| Küçük dükkân YÜBİS'e tam olarak ne kaydetmeli? Küçük dükkâna muafiyet bulunamadı | Ticaret İl Müdürlüğü | Tutanak alanlarını |
| İkinci el belgesinde kimlik ve adres hangi illerde zorunlu? | Hukukçu, telefoncular | A-7'de kimliğin isteğe bağlı olmasını |
| Şahıstan telefon alırken gider pusulası gerekiyor mu? | Mali müşavir | Tutanak metnini |
| Şirketsiz satış için gelir vergisi istisnası size uyuyor mu? | Mali müşavir | Ücretli paketi |
| Masaüstü ve web sürümünün veritabanı yedeği var mı? | Siz | Yalnızca eski kayıtları taşımayı |

## Kaynaklar

- Firebase: [Firestore sınırları](https://firebase.google.com/docs/firestore/quotas), [Cloud Storage için Blaze şartı](https://firebase.google.com/docs/storage/faqs-storage-changes-announced-sept-2024), [plan karşılaştırması](https://firebase.google.com/pricing), [yedekler](https://firebase.google.com/docs/firestore/backups), [internetsiz çalışma](https://firebase.google.com/docs/firestore/manage-data/enable-offline), [kural testleri](https://firebase.google.com/docs/firestore/security/test-rules-emulator)
- Play: [kapalı test şartı](https://support.google.com/googleplay/android-developer/answer/14151465), [hedef Android sürümü](https://support.google.com/googleplay/android-developer/answer/11926878), [hesap silme](https://support.google.com/googleplay/android-developer/answer/13327111), [gizlilik politikası](https://support.google.com/googleplay/android-developer/answer/9859455), [anahtar sıfırlama](https://support.google.com/googleplay/android-developer/answer/9842756)
- Rakipler: [TelefonStok](https://apps.apple.com/tr/app/id6820272386), [Cep Borsası](https://play.google.com/store/apps/details?id=com.cepborsasi.cep_borsasi&hl=tr), [GSMcim](https://play.google.com/store/apps/details?id=com.gsmcim.com&hl=tr), [TelefonPro](https://telefonpro.com/fiyatlar.html), [Elde](https://apps.apple.com/tr/app/id6824882415), [Cepiko](https://apps.apple.com/tr/app/id6831347832), [Stokly](https://apps.apple.com/tr/app/id6761373249)
- İkinci tarama: [VantaPhone](https://play.google.com/store/apps/details?id=com.luhmann.northmobile), [TelefonStok](https://www.telefonstok.com.tr/), [BenimTEL](https://benimtel.com/), [Telefoncu PRO](https://telefoncu.pro/), [CepPanel](https://ceppanel.com.tr/), [Telefoncu POS](https://st.org.tr/), [Mercado Phone](https://mercadophone.ia.br/), [RepairDesk yorumları](https://www.trustpilot.com/review/repairdesk.co), [SlickCell](https://slickcell.com/)
- Yorumlar: [Repairing Shop Manager](https://play.google.com/store/apps/details?id=com.msolution.shopmanagment), [MobiBiller](https://play.google.com/store/apps/details?id=com.mobibiller.app), [Online Teknik Servis Takip](https://play.google.com/store/apps/details?id=com.akillibilisim.onlineservistakip)
- Mevzuat: [Yenilenmiş Ürünler Hakkında Yönetmelik](https://www.resmigazete.gov.tr/eskiler/2026/06/20260627-5.htm), madde 16/3, [İstanbul Valiliği ikinci el duyurusu](https://www.istanbul.gov.tr/hurda-ve-ikinci-el-malzeme-alim-satimlarina-iliskin-duyuru), [KVKK yurt dışına aktarım](https://www.kvkk.gov.tr/Icerik/2053/Yurtdisina-Aktarim), [aktarım rehberi (PDF)](https://www.kvkk.gov.tr/SharedFolderServer/CMSFiles/13711235-abb6-4b17-9a6b-0a68c1ad86c5.pdf), [ihlal bildirimi](https://www.kvkk.gov.tr/Icerik/5362/Veri-Ihlali-Bildirimi)
