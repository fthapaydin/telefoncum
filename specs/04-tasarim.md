# 04 · Tasarım

## 1. Fikir: tezgâh ve fiyat etiketi

Telefoncu ayakta, müşteri karşısında, tek elle kullanıyor. Ekran bir muhasebe programı gibi değil, düzenli bir tezgâh gibi durur. Akılda kalacak tek öğe **sarı fiyat etiketi**: her telefonun fiyatı aynı etikette yazar; uygulamada, vitrinde ve camdaki karekod çıktısında aynıdır.

## 2. Renkler

Ekranlar yalnızca bu adları kullanır, elle renk kodu yazılmaz.

| Ad | Kod | Nerede? |
|---|---|---|
| `zemin` | `#F3F5F4` | Sayfa arkası |
| `yuzey` | `#FFFFFF` | Kart, form |
| `cizgi` | `#DCE2DF` | Ayraç, kart kenarı |
| `cizgiGuclu` | `#7C8A84` | Yazı kutusu kenarı |
| `murekkep` | `#14211D` | Ana yazı |
| `ikincil` | `#52605A` | Yardımcı yazı |
| `ana` | `#0B6B57` | Ana düğme, seçili sekme, kâr |
| `etiket` | `#F2C230` | Yalnızca fiyat etiketi |
| `hata` | `#B3261E` | Hata, zarar, silme |

Ölçülen okunurluk oranları: ana yazı 15,2; ikincil yazı 6,0; yeşil düğmede beyaz 6,5; etikette koyu yazı 9,9; kırmızı 6,5. Yazı için alt sınır 4,5. Kâr ve zarar yalnızca renkle anlatılmaz, `+` ve `−` de yazar.

## 3. Yazı ve ölçü

- Yazı tipi IBM Plex Sans (OFL). `ğ ş ı İ ₺` harfleri var, rakamları eşit genişlikte; denendi. Uygulamayla gelir, internetten inmez.
- Boylar: 13, 15, 17, 22, 30. Kâr ve fiyat 22 veya 30.
- Boşluklar: 4, 8, 12, 16, 24. Köşe: kart 12, düğme 10, etiket 4.
- Dokunma alanı en az 48×48. Ana düğme altta ve tam genişlikte.
- Telefonun yazı boyutu %200 yapılınca hiçbir düğme ve tutar kesilmez.

## 4. Ekranlar

Alt çubuk: **Özet · Stok · + Alış · Veresiye · Dükkânım**

```
ÖZET                           STOK
┌──────────────────────┐      ┌──────────────────────┐
│ Yıldız İletişim   👁 │      │ Ara: model, IMEI     │
│ Aralık net kâr       │      │ Tümü  Vitrinde  30+  │
│ +48.250 ₺            │      │ iPhone 13 128 GB     │
│ 14 satış · 6 alış    │      │ Pil %87 · 12 gün     │
│                      │      │          [ 24.900 ₺ ]│
│ Stokta   312.000 ₺   │      │ Galaxy A54           │
│ Alacak    27.500 ₺   │      │ 41 gündür bekliyor   │
│ 3 telefon 30+ gün    │      │          [ 11.750 ₺ ]│
└──────────────────────┘      └──────────────────────┘

ALIŞ 1/3               ALIŞ 2/3               ALIŞ 3/3
┌────────────────┐     ┌────────────────┐     ┌────────────────┐
│ [ kamera ]     │     │ Alış fiyatı    │     │ Tutanak özeti  │
│ IMEI okutun    │     │ 9.500 ₺        │     │                │
│ Elle yaz       │     │ Satıcı adı     │     │ İmza alanı     │
│ Model          │     │ Telefonu       │     │                │
│ [ Devam ]      │     │ [ Devam ]      │     │ [ Kaydet ]     │
│                │     │                │     │ İmzasız kaydet │
└────────────────┘     └────────────────┘     └────────────────┘
```

Ekranların bugünkü hâli `test/goruntu/` klasöründedir. Buradaki sayılar örnektir. Göz simgesi "Müşteri yanımda" düğmesidir (H-5); çizimde emoji, uygulamada çizgi simgedir.

- **Cihaz sayfası:** üstte etiket, altında alış, masraflar, kâr; en altta "Sat" düğmesi. Vitrin anahtarı aynı sayfada.
- **Alış 1. adım:** model kutusu, altında marka ve model listesi. Model seçilince o modelin hafıza ve renkleri çıkar, en altta fotoğraf vardır.
- **Alış 3. adım:** kimlik bilgisi (isteğe bağlı) üstte, imza en altta; imza son iştir. Eksik uyarısı düğmenin hemen üstünde çıkar.
- **Stok:** bir cihazda bile fotoğraf varsa bütün satırlarda kare yer ayrılır, yazılar aynı hizada başlar. Hiçbirinde yoksa boş kare gösterilmez.
- **Satış:** tek sayfa. Fiyat yazılırken kâr altında canlı değişir. Takas ve veresiye kapalı gelir, dokununca açılır.
- **Veresiye:** kişi, kalan borç, gün. Kişiye dokununca hareketleri görünür.
- **Dükkânım:** vitrin, karekod, yedek, abonelik, destek, ayarlar.
- **Vitrin sayfası (web):** üstte dükkân adı ve ilçesi, altında etiketli telefonlar, sabit WhatsApp düğmesi. Telefonda ilk açılış 3 saniyenin altında.

## 5. Her ekranın beş hâli

Boş, yükleniyor, dolu, internet yok, hata. Beşi de çizilmeden ekran bitmiş sayılmaz.

- Boş ekran ne yapılacağını söyler ve düğmesini gösterir: "Stokta telefon yok. İlk alışı ekleyin."
- İnternet yokken ekran kilitlenmez, üstte ince bir satır çıkar: "İnternet yok. 3 kayıt bekliyor."
- Hata ne olduğunu ve ne yapılacağını söyler: "Bu IMEI stokta kayıtlı. Kaydı aç."

## 6. Yasaklar

- Mor ve neon renk geçişi, cam efekti, parlayan gölge, süs amaçlı simge ve emoji.
- İç içe kart, aynı ekranda birden fazla ana düğme.
- "Akıllı", "güçlü", "hayatınızı kolaylaştırır" gibi reklam dili. Uzun çizgi.
- Uygulamada olmayan özelliği, uydurma kullanıcı sayısını veya yorumu göstermek.

## 7. Hareket

Yalnızca iş anlatan hareket: kâr sayısı değişirken kısa sayma, satılan telefonun listeden kayması, kaydedilince kısa titreşim. En çok 250 ms. Telefonda hareket azaltma açıksa hiçbiri çalışmaz.
