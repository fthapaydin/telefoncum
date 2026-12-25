import type { KeyboardEvent } from 'react';

/**
 * W-4: Enter sonraki kutuya geçer, Ctrl+Enter kaydeder. Barkod okuyucu numaradan
 * sonra Enter gönderdiği için form yanlışlıkla kaydedilmez.
 */
export function enterSonraki(e: KeyboardEvent<HTMLFormElement>) {
  if (e.key !== 'Enter' || e.defaultPrevented) return;
  if (e.ctrlKey || e.metaKey) { e.preventDefault(); e.currentTarget.requestSubmit(); return; }
  const h = e.target as HTMLElement;
  if (!(h instanceof HTMLInputElement)) return;
  e.preventDefault();
  const l = [...e.currentTarget.querySelectorAll<HTMLElement>('input:not([type=radio]):not([type=checkbox]):not(:disabled), textarea, button[type=submit]')];
  l[l.indexOf(h) + 1]?.focus();
}

/** Kaydedilemeyince ilk hatalı kutuya gider; ekran dışında kalan hata görünür olur. */
export const ilkHataya = (f: HTMLFormElement | null) =>
  requestAnimationFrame(() => f?.querySelector<HTMLElement>('[aria-invalid=true]')?.focus());
