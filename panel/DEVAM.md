# Firebase bağlantısı: nerede kaldık (25.12.2026)

Bitince bu dosya silinir.

**Yapıldı**
- `telraf-test` projesi açıldı (ücretsiz plan), veritabanı Frankfurt'ta, `firestore.rules` yüklü. Web ve Android uygulaması kayıtlı, bilgisayardaki deneme imzasının SHA-1'i eklendi. Yayın projesi açılmadı.
- Çakışma örnekleri: `specs/ornekler/birlestirme.json` (panel ve telefon ortak).
- Panel için yazıldı, HENÜZ DENENMEDİ: `src/veri/birlestir.ts`, `yerel.ts`, `esitle.ts`, `firestore.ts`. Hiçbir ekrana bağlı değil; panel hâlâ örnek dükkânla açılıyor.

**Sırada**
1. Bu dört dosyanın testleri. Öykünücü: 127.0.0.1:8181, `connectFirestoreEmulator(..., {mockUserToken})`. `@firebase/rules-unit-testing` yeni firebase sürümüyle kurulmuyor.
2. `Defter`: `yaz` depodan dönen kayıtları işlesin, dışarıdan gelen değişikliği alsın (`EsitDepo.degisti`).
3. Panel: Google girişi, dükkân kurma (H-1), "Bu bilgisayar dükkânın" (W-8), eşitleme durumu ve reddedilenler (W-7, H-4).
4. Telefon: aynı motorun Dart hâli, SQLite'ta kuyruk, giriş ekranı. Örnek dükkân girişsiz açılmaya devam eder.
5. İki tarafı öykünücüde birlikte deneme.
6. Kullanıcı Firebase konsolunda Google ile girişi açar (Authentication > Sign-in method > Google); destek e-postası seçmek gerektiği için bunu o yapar.
