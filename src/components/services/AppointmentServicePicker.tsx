'use client';

import { Label } from '@/components/ui/Input';
import { Select } from '@/components/ui/Select';
import { SERVICE_LABELS } from '@/lib/constants';
import { SERVICE_OPTIONS } from './appointmentBookingUtils';

export function AppointmentServicePicker({ service, editing, onSelect }: { service: string; editing: boolean; onSelect: (svc: string) => void }) {
  // Service
  return (
    <div>
      <Label htmlFor="appt-service">Service concerné</Label>
      {editing ? (
        <div className="flex h-11 items-center rounded-xl border border-slate-200 bg-slate-50 px-3.5 text-sm font-medium text-slate-700 dark:border-[#24304a] dark:bg-[#0d1526] dark:text-slate-200">
          {SERVICE_LABELS[service as keyof typeof SERVICE_LABELS] ?? service}
        </div>
      ) : (
        <Select id="appt-service" value={service} onChange={(e) => onSelect(e.target.value)}>
          {SERVICE_OPTIONS.map((s) => (
            <option key={s} value={s}>{SERVICE_LABELS[s as keyof typeof SERVICE_LABELS]}</option>
          ))}
        </Select>
      )}
    </div>
  );
}
