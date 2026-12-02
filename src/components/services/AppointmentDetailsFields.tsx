'use client';

import { FieldError, Input, Label } from '@/components/ui/Input';
import { Select } from '@/components/ui/Select';

export function AppointmentDetailsFields({ motif, durationMin, issues, onMotifChange, onDurationChange }: {
  motif: string;
  durationMin: number;
  issues: Record<string, string>;
  onMotifChange: (value: string) => void;
  onDurationChange: (value: number) => void;
}) {
  // Motif + durée
  return (
    <div className="grid grid-cols-1 gap-4 sm:grid-cols-3">
      <div className="sm:col-span-2">
        <Label htmlFor="appt-motif">Motif du rendez-vous</Label>
        <Input id="appt-motif" value={motif} onChange={(e) => onMotifChange(e.target.value)} placeholder="Ex. retrait d’un acte de naissance" invalid={!!issues.motif} maxLength={200} />
        <FieldError>{issues.motif}</FieldError>
      </div>
      <div>
        <Label htmlFor="appt-duration">Durée</Label>
        <Select id="appt-duration" value={durationMin} onChange={(e) => onDurationChange(Number(e.target.value))}>
          <option value={30}>30 minutes</option>
          <option value={45}>45 minutes</option>
          <option value={60}>1 heure</option>
        </Select>
      </div>
    </div>
  );
}
