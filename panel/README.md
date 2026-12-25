# Web paneli

Telefoncunun bilgisayardan kullandığı panel. React, TypeScript, Vite. Tarifi: [specs/06-web.md](../specs/06-web.md)

```
npm install
npm run dev       http://127.0.0.1:5178, örnek dükkânla açılır
npm test          hesap, kayıt, Excel ve ekran testleri
npm run build     dist/ klasörüne çıkarır
npm run katalog   lib/core/katalog.dart değişince cihaz listesini yeniler
```

| Klasör | Ne var? |
|---|---|
| `src/cekirdek/` | Kâr, borç, denetim, cihaz listesi. Ekran bilmez |
| `src/veri/` | Kayıtlar ve işlemler, örnek dükkân, Excel |
| `src/ekran/` | Ekranlar ve yazdırma |
| `src/marka.ts` | Uygulamanın adı, tek yer |

**Hesap iki yerde yazılı** (`lib/domain/hesap.dart` ve `src/cekirdek/hesap.ts`). Ayrılmamaları için testler ortak dosyaları okur: `specs/ornekler/kar_ornekleri.json`, `lib/core/kurallar/sinirlar.dart`, `lib/core/katalog.dart` ve `firestore.rules`. Birini değiştirince `npm test` de çalıştırılır.
