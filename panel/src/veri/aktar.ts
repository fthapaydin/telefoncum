// Excel'den alma ve tablo olarak verme (W-5, O-4).
import { gunKodu, paraCoz, paraYalin } from '../cekirdek/bicim';
import { rakamlar, temizle } from '../cekirdek/denetim';
import { kar, masrafToplam } from '../cekirdek/hesap';
import { aramaBicimi, katalogda } from '../cekirdek/katalog';
import { kimlikOf, odemeler, type Cihaz } from '../cekirdek/kayitlar';
import { alisHatalari, bosAlis, type AlisGirdi, type Defter } from './defter';

export type Hucre = string | number | boolean | Date | null | undefined;

const basliklar = {
  kimlik: ['imei', 'imei no', 'imei numarasi', 'imei 1', 'imei1', 'seri', 'seri no', 'imei / seri no', 'imei/seri', 'seri numarasi'],
  marka: ['marka'],
  model: ['model', 'cihaz', 'urun', 'urun adi', 'cihaz adi', 'marka model', 'marka / model'],
  hafiza: ['hafiza', 'gb', 'kapasite', 'depolama'],
  renk: ['renk'],
  pil: ['pil', 'pil sagligi', 'pil %', 'batarya', 'pil sagligi (%)'],
  alis: ['alis', 'alis fiyati', 'alis fiyat', 'maliyet', 'gelis', 'gelis fiyati'],
  etiket: ['etiket', 'etiket fiyati', 'satis', 'satis fiyati', 'fiyat'],
  tarih: ['tarih', 'alis tarihi'],
  saticiAd: ['satan', 'satan kisi', 'satici', 'satici adi', 'kimden'],
  saticiTel: ['satan telefonu', 'satici telefonu', 'telefon', 'telefon no', 'telefonu'],
  aciklama: ['not', 'aciklama', 'notlar'],
} as const;
type Alan = keyof typeof basliklar;

export interface Satir { no: number; girdi: AlisGirdi; hatalar: string[] }
export interface Onizleme { satirlar: Satir[]; eksik: string[] }

const metin = (h: Hucre) => (h === null || h === undefined ? '' : h instanceof Date ? gunKodu(h.getTime()) : String(h).trim());

/** Tutar kutuya yazılır gibi çevrilir. Anlaşılmayan yazı olduğu gibi kalır ki hata versin. */
export function tutarMetni(h: Hucre): string {
  if (typeof h === 'number') return h > 0 ? paraYalin(Math.round(h * 100)) : String(h);
  const s = metin(h).replace(/\s|₺|tl/gi, '');
  // 12500.5 ve 12,500.50 yabancı yazım; 12.500 ise on iki bin beş yüzdür.
  if (/^\d+\.\d{1,2}$/.test(s) || /^\d{1,3}(,\d{3})+(\.\d{1,2})?$/.test(s)) return paraYalin(Math.round(Number(s.replaceAll(',', '')) * 100));
  const k = paraCoz(s);
  return k === null ? s : paraYalin(k);
}

function tarihCoz(h: Hucre): number | undefined | null {
  if (h instanceof Date) return new Date(h.getUTCFullYear(), h.getUTCMonth(), h.getUTCDate(), 12).getTime();
  const s = metin(h);
  if (!s) return undefined;
  const tr = /^(\d{1,2})[./-](\d{1,2})[./-](\d{4})/.exec(s);
  const iso = /^(\d{4})-(\d{2})-(\d{2})/.exec(s);
  const [y, a, g] = tr ? [tr[3], tr[2], tr[1]].map(Number) : iso ? iso.slice(1).map(Number) : [];
  if (!y || !a || !g) return null;
  const t = new Date(y, a - 1, g, 12);
  return t.getMonth() === a - 1 && t.getDate() === g ? t.getTime() : null;
}

function modelBirlestir(marka: string, model: string): string {
  if (!marka || !model || katalogda(model)) return model;
  const tam = `${marka} ${model}`;
  if (aramaBicimi(model).startsWith(aramaBicimi(marka))) return model;
  return katalogda(tam)?.ad ?? tam;
}

/** Tabloyu okur, hiçbir şey yazmaz. İlk satır sütun adlarıdır. */
export function onizle(tablo: Hucre[][], d: Defter): Onizleme {
  const ilk = tablo.findIndex((s) => s.some((h) => metin(h)));
  const adlar = (tablo[ilk] ?? []).map((h) => aramaBicimi(temizle(metin(h))));
  const sutun = {} as Record<Alan, number>;
  for (const [alan, l] of Object.entries(basliklar) as [Alan, readonly string[]][]) sutun[alan] = adlar.findIndex((a) => l.includes(a));
  const eksik = [
    ...(sutun.kimlik < 0 ? ['IMEI'] : []), ...(sutun.model < 0 ? ['Model'] : []), ...(sutun.alis < 0 ? ['Alış fiyatı'] : []),
  ];
  if (eksik.length) return { satirlar: [], eksik };

  const gorulen = new Map<string, number>();
  const satirlar: Satir[] = [];
  tablo.forEach((s, i) => {
    if (i <= ilk || !s.some((h) => metin(h))) return;
    const al = (a: Alan) => (sutun[a] < 0 ? undefined : s[sutun[a]]);
    const yazi = (a: Alan) => temizle(metin(al(a)));
    const ham = yazi('kimlik').replace(/^="(.*)"$/, '$1').replace(/[\s-]/g, '').toUpperCase();
    const rakam = rakamlar(ham);
    const seriIle = !!ham && rakam !== ham;
    const pil = yazi('pil').replace('%', '').trim();
    const tarih = tarihCoz(al('tarih'));
    const hafiza = yazi('hafiza');
    const girdi: AlisGirdi = {
      ...bosAlis(),
      seriIle, kimlik: ham,
      model: modelBirlestir(yazi('marka'), yazi('model')),
      hafiza: /^\d+$/.test(hafiza) ? `${hafiza} GB` : hafiza.replace(/^(\d+)\s*(gb|tb)$/i, (_, n, b) => `${n} ${b.toUpperCase()}`),
      renk: yazi('renk'),
      // Excel yüzde biçimli hücreyi 0,87 olarak verir.
      pil: typeof al('pil') === 'number' && Number(al('pil')) <= 1 ? String(Math.round(Number(al('pil')) * 100)) : pil,
      alis: tutarMetni(al('alis')), etiket: tutarMetni(al('etiket')),
      saticiAd: yazi('saticiAd'), saticiTel: yazi('saticiTel'), aciklama: metin(al('aciklama')),
      tarih: tarih ?? undefined,
    };
    const hatalar = Object.values(alisHatalari(girdi, d.saat()));
    if (/^\d[.,]\d+E\+?\d+$/i.test(ham)) {
      hatalar.unshift('Excel IMEI\'yi yuvarlamış. Sütunu "Metin" yapıp numarayı yeniden yazın.');
    } else if (d.stoktaki(ham)) hatalar.push(`Bu ${seriIle ? 'seri no' : 'IMEI'} stokta kayıtlı.`);
    if (tarih === null) hatalar.push('Tarih 25.12.2026 gibi yazılmalı.');
    const once = gorulen.get(ham);
    if (ham && once) hatalar.push(`${once}. satırla aynı numara.`);
    else gorulen.set(ham, i + 1);
    satirlar.push({ no: i + 1, girdi, hatalar });
  });
  return { satirlar, eksik: [] };
}

/** Excel'den kopyalanan hücreler sekmeyle, CSV noktalı virgül veya virgülle ayrılır. */
export function metinTablosu(s: string): string[][] {
  const satir1 = s.slice(0, s.indexOf('\n') < 0 ? undefined : s.indexOf('\n'));
  const ayrac = ['\t', ';', ','].find((a) => satir1.includes(a)) ?? '\t';
  const sonuc: string[][] = [[]];
  let hucre = '';
  let tirnak = false;
  const metinS = s.replace(/^\uFEFF/, '').replaceAll('\r\n', '\n');
  for (let i = 0; i < metinS.length; i++) {
    const c = metinS[i]!;
    if (tirnak) {
      if (c === '"' && metinS[i + 1] === '"') { hucre += '"'; i++; }
      else if (c === '"') tirnak = false;
      else hucre += c;
    } else if (c === '"' && hucre === '') tirnak = true;
    else if (c === ayrac) { sonuc.at(-1)!.push(hucre); hucre = ''; }
    else if (c === '\n') { sonuc.at(-1)!.push(hucre); hucre = ''; sonuc.push([]); }
    else hucre += c;
  }
  sonuc.at(-1)!.push(hucre);
  return sonuc;
}

/** Türkçe Excel'in eski CSV'si UTF-8 değildir. */
export function csvMetni(b: ArrayBuffer): string {
  try {
    return new TextDecoder('utf-8', { fatal: true }).decode(b);
  } catch {
    return new TextDecoder('windows-1254').decode(b);
  }
}

export async function dosyaOku(f: File): Promise<Hucre[][]> {
  if (/\.xlsx$/i.test(f.name)) {
    const { readSheet } = await import('read-excel-file/browser');
    return (await readSheet(f)) as Hucre[][];
  }
  return metinTablosu(csvMetni(await f.arrayBuffer()));
}

/** Türkçe Excel çift tıklayınca doğru açsın diye noktalı virgül ve BOM. */
export function csvYaz(satirlar: (string | number)[][]): string {
  const h = (x: string | number) => {
    let s = String(x);
    // Excel 15 rakamı sayı sanıp yuvarlamasın diye formül içinde metin yazılır.
    if (/^\d{12,}$/.test(s)) return `"=""${s}"""`;
    // "=..." ile başlayan yazı Excel'de formül gibi çalışmasın.
    if (typeof x === 'string' && /^[=+\-@\t\r]/.test(s) && !/^-?[\d.,]+$/.test(s)) s = `'${s}`;
    return /[;"\n\r]/.test(s) ? `"${s.replaceAll('"', '""')}"` : s;
  };
  return `\uFEFF${satirlar.map((r) => r.map(h).join(';')).join('\r\n')}\r\n`;
}

const tl = (kurus: number | undefined) =>
  kurus === undefined ? '' : `${kurus < 0 ? '-' : ''}${Math.trunc(Math.abs(kurus) / 100)},${String(Math.abs(kurus) % 100).padStart(2, '0')}`;

export function cihazTablosu(l: Cihaz[]): (string | number)[][] {
  return [
    ['IMEI', 'Model', 'Hafıza', 'Renk', 'Pil', 'Alış tarihi', 'Alış fiyatı', 'Masraf', 'Etiket', 'Satış tarihi', 'Satış fiyatı', 'Ödeme', 'Kâr', 'Not'],
    ...l.map((c) => [
      kimlikOf(c), c.model, c.hafiza ?? '', c.renk ?? '', c.pil ?? '', gunKodu(c.alisTarih), tl(c.alis), tl(masrafToplam(c)), tl(c.etiket),
      c.satis ? gunKodu(c.satis.tarih) : '', tl(c.satis?.fiyat), c.satis ? odemeler[c.satis.odeme] : '', c.satis ? tl(kar(c)) : '', c.aciklama,
    ]),
  ];
}

export function indir(ad: string, icerik: string) {
  const u = URL.createObjectURL(new Blob([icerik], { type: 'text/csv;charset=utf-8' }));
  const a = document.createElement('a');
  a.href = u;
  a.download = ad;
  a.click();
  URL.revokeObjectURL(u);
}
