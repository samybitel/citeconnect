export interface NfcTicket {
  id: string;
  reference: string;
  status: string;
  ridesRemaining: number;
  product: { name: string };
}
export interface NfcSub {
  id: string;
  status: string;
  endDate: string;
  plan: { name: string; modes: string[] };
}
export interface Validation {
  id: string;
  mode: string;
  status: string;
  message: string;
  line: string;
  stop: string;
  createdAt: string;
  ticket: { reference: string; product: { name: string } } | null;
}

export type NfcMode = 'BUS' | 'TRAIN' | 'TRAM';
export type Phase = 'idle' | 'reading' | 'success' | 'failed';
export interface NfcResult {
  status: string;
  message: string;
}
