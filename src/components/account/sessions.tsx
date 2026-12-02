import { Laptop, Monitor, Smartphone } from 'lucide-react';

export interface SessionInfo {
  id: string;
  current: boolean;
  createdAt: string;
  expiresAt: string;
  userAgent: string | null;
  ip: string | null;
}

export function deviceLabel(ua: string | null) {
  if (!ua) return { label: 'Appareil inconnu', icon: <Monitor className="h-4 w-4" /> };
  const mobile = /Mobile|Android|iPhone|iPad/i.test(ua);
  let browser = 'Navigateur';
  if (/Edg\//i.test(ua)) browser = 'Edge';
  else if (/OPR\//i.test(ua)) browser = 'Opera';
  else if (/Chrome\//i.test(ua)) browser = 'Chrome';
  else if (/Firefox\//i.test(ua)) browser = 'Firefox';
  else if (/Safari\//i.test(ua)) browser = 'Safari';
  let os = '';
  if (/Windows/i.test(ua)) os = 'Windows';
  else if (/Android/i.test(ua)) os = 'Android';
  else if (/iPhone|iPad|iOS/i.test(ua)) os = 'iOS';
  else if (/Mac OS X/i.test(ua)) os = 'macOS';
  else if (/Linux/i.test(ua)) os = 'Linux';
  return {
    label: os ? `${browser} · ${os}` : browser,
    icon: mobile ? <Smartphone className="h-4 w-4" /> : <Laptop className="h-4 w-4" />,
  };
}
