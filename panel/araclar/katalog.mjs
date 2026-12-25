// Cihaz listesinin tek kaynağı lib/core/katalog.dart. Bu araç onu panelin
// okuyacağı JSON'a çevirir: npm run katalog. İkisi ayrışırsa test hata verir.
import { readFileSync, writeFileSync } from 'node:fs';
import { fileURLToPath } from 'node:url';

export function katalogOku() {
  const s = readFileSync(new URL('../../lib/core/katalog.dart', import.meta.url), 'utf8').replaceAll('\r\n', '\n');
  const liste = (ad) => {
    const m = s.match(new RegExp(`const ${ad} = \\[([\\s\\S]*?)\\];`));
    return [...m[1].matchAll(/'([^']*)'/g)].map((x) => x[1]);
  };
  const iphone = s.match(/const _iphone = '''\n([\s\S]*?)'''/)[1].trim().split('\n').map((l) => {
    const [ad, h, r] = l.split('|');
    return {
      ad,
      hafizalar: h.split(',').map((x) => (x.endsWith('T') ? `${x[0]} TB` : `${x} GB`)),
      renkler: r.split(','),
    };
  });
  const harita = s.match(/const _digerleri = <String, List<String>>\{\n([\s\S]*?)\n\};/)[1]
    .replace(/'\s*\n\s*'/g, ''); // Dart yan yana yazılan metinleri birleştirir.
  const markalar = [...harita.matchAll(/'([^']+)': \[([\s\S]*?)\],/g)].map(([, ad, ic]) => {
    const g = [...ic.matchAll(/'([^']*)'/g)].map((x) => x[1].split(', ').filter(Boolean));
    if (g.length !== 4) throw new Error(`${ad}: 4 tür bekleniyordu, ${g.length} bulundu`);
    return { ad, turler: g };
  });
  return { hafizalar: liste('genelHafizalar'), renkler: liste('genelRenkler'), iphone, markalar };
}

if (process.argv[1] === fileURLToPath(import.meta.url)) {
  const k = katalogOku();
  writeFileSync(new URL('../src/cekirdek/katalog.json', import.meta.url), `${JSON.stringify(k, null, 1)}\n`);
  console.log(`${k.markalar.length} marka yazıldı`);
}
