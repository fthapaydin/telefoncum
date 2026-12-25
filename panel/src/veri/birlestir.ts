// İki cihazda değişen aynı kaydın birleştirilmesi (H-3, H-4, G-9).
// Telefondaki karşılığı lib/data/birlestir.dart; ikisi de aynı örneklerden
// geçer: specs/ornekler/birlestirme.json

export type Veri = Record<string, unknown>;
type Satirli = { id: string; iadeTarih?: number };

/** Gönderilemeyecek değişiklik; mesaj telefoncuya olduğu gibi gösterilir. */
export class Catisma extends Error {}

const satirlar = (v: unknown) => (v ?? []) as Satirli[];
const esit = (a: unknown, b: unknown): boolean => {
  if (a === b) return true;
  if (typeof a !== 'object' || typeof b !== 'object' || !a || !b) return false;
  const x = Object.keys(a), y = Object.keys(b);
  return x.length === y.length && x.every((k) => esit((a as Veri)[k], (b as Veri)[k]));
};
export const ayniVeri = esit;

/** `eski → yeni` değişikliğini sunucudaki son hâlin üstüne taşır. */
export function birlestir(eski: Veri | null, yeni: Veri, sunucu: Veri | null): Veri {
  // Sunucuda varsa daha önce gitmiş ama cevabı gelmemiştir; ikinci kez yazılmaz.
  if (!eski) return sunucu ?? yeni;
  if (!sunucu) throw new Catisma('Bu kayıt başka bir cihazdan silinmiş.');

  const son: Veri = { ...sunucu };
  for (const k of new Set([...Object.keys(eski), ...Object.keys(yeni)])) {
    if (k === 'satis' || k === 'iadeler' || k === 'masraflar' || esit(eski[k], yeni[k])) continue;
    if (yeni[k] === undefined) delete son[k];
    else son[k] = yeni[k];
  }

  const eskiSatis = eski.satis as Satirli | undefined;
  const yeniSatis = yeni.satis as Satirli | undefined;
  const satis = sunucu.satis as Satirli | undefined;
  const iadeler = satirlar(sunucu.iadeler);
  if (eskiSatis && eskiSatis.id !== yeniSatis?.id) {
    const iade = satirlar(yeni.iadeler).find((i) => i.id === eskiSatis.id);
    if (satis?.id === eskiSatis.id) {
      delete son.satis;
      son.iadeler = [...iadeler, ...(iade ? [iade] : [])];
    } else if (!iadeler.some((i) => i.id === iade?.id && i.iadeTarih === iade.iadeTarih)) {
      throw new Catisma('Bu satış başka bir cihazdan iade alınmış.');
    }
  }
  if (yeniSatis && yeniSatis.id !== eskiSatis?.id) {
    if (satis && satis.id !== yeniSatis.id) throw new Catisma('Bu telefon başka bir cihazdan satılmış.');
    if (sunucu.silindi !== undefined) throw new Catisma('Bu telefon başka bir cihazdan silinmiş.');
    if (!iadeler.some((i) => i.id === yeniSatis.id)) son.satis = yeniSatis;
  }
  if (yeni.silindi !== undefined && eski.silindi === undefined && satis) {
    throw new Catisma('Bu telefon başka bir cihazdan satılmış, silinmedi.');
  }

  if (eski.masraflar || yeni.masraflar) {
    const once = new Set(satirlar(eski.masraflar).map((m) => m.id));
    const sonra = new Set(satirlar(yeni.masraflar).map((m) => m.id));
    const kalan = satirlar(sunucu.masraflar).filter((m) => !once.has(m.id) || sonra.has(m.id));
    const var_ = new Set(kalan.map((m) => m.id));
    son.masraflar = [...kalan, ...satirlar(yeni.masraflar).filter((m) => !once.has(m.id) && !var_.has(m.id))];
  }
  return son;
}
