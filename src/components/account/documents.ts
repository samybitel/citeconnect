export interface Doc {
  id: string;
  type: string;
  label: string;
  fileName: string;
  mimeType: string;
  size: number;
  status: string;
  documentNumber: string | null;
  expiresAt: string | null;
  isDemo: boolean;
  createdAt: string;
}

export function fmtSize(bytes: number) {
  if (bytes < 1024) return `${bytes} o`;
  if (bytes < 1024 * 1024) return `${(bytes / 1024).toFixed(0)} Ko`;
  return `${(bytes / (1024 * 1024)).toFixed(1)} Mo`;
}
