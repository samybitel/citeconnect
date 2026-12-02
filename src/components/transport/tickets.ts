export interface Product {
  id: string;
  name: string;
  description: string;
  priceCents: number;
  rides: number;
  validityMinutes: number;
  modes: string[];
}
export interface Ticket {
  id: string;
  productId: string;
  reference: string;
  code: string;
  status: string;
  ridesRemaining: number;
  purchasedAt: string;
  activatedAt: string | null;
  expiresAt: string | null;
  isDemo: boolean;
  qrDataUrl: string;
  product: Product;
}

export function validityLabel(min: number): string {
  if (min >= 1440) {
    const days = Math.floor(min / 1440);
    const rem = min % 1440;
    return rem === 0 ? `${days} j` : `${days} j ${validityLabel(rem)}`;
  }
  if (min >= 60) {
    const hours = Math.floor(min / 60);
    const rem = min % 60;
    return rem === 0 ? `${hours} h` : `${hours} h ${rem}`;
  }
  return `${min} min`;
}
export function groupCode(code: string) {
  return code.replace(/(.{4})/g, '$1 ').trim();
}
