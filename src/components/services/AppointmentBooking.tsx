'use client';

import { useCallback, useEffect, useState, type FormEvent } from 'react';
import { useRouter } from 'next/navigation';
import { CalendarDays } from 'lucide-react';
import { AppointmentDatePicker } from './AppointmentDatePicker';
import { AppointmentDetailsFields } from './AppointmentDetailsFields';
import { AppointmentServicePicker } from './AppointmentServicePicker';
import { AppointmentSlotPicker } from './AppointmentSlotPicker';
import { AppointmentSummary } from './AppointmentSummary';
import { SERVICE_OPTIONS, ymd } from './appointmentBookingUtils';
import { Button } from '@/components/ui/Button';
import { FieldHint } from '@/components/ui/Input';
import { useToast } from '@/components/ui/Toast';
import { api, ClientApiError, errorMessage } from '@/lib/client';
import type { Slot } from '@/lib/slots';

export interface AppointmentData {
  id: string;
  service: string;
  serviceLabel: string;
  motif: string;
  date: string;
  durationMin: number;
  location: string;
  reference: string;
  status: string;
  isDemo: boolean;
}

export function AppointmentBooking({ existing, initialService, onDone }: { existing?: AppointmentData; initialService?: string; onDone?: () => void }) {
  const router = useRouter();
  const toast = useToast();
  const editing = !!existing;

  const defaultService = existing?.service ?? (initialService && SERVICE_OPTIONS.includes(initialService) ? initialService : 'ETAT_CIVIL');
  const [service, setService] = useState(defaultService);
  const initialDate = existing ? new Date(existing.date) : null;
  const [selectedDay, setSelectedDay] = useState<Date | null>(initialDate ? new Date(initialDate.getFullYear(), initialDate.getMonth(), initialDate.getDate()) : null);
  const [selectedSlot, setSelectedSlot] = useState<string | null>(existing?.date ?? null);
  const [slots, setSlots] = useState<Slot[] | null>(null);
  const [dayOpen, setDayOpen] = useState(true);
  const [loadingSlots, setLoadingSlots] = useState(false);
  const [motif, setMotif] = useState(existing?.motif ?? '');
  const [durationMin, setDurationMin] = useState(existing?.durationMin ?? 30);
  const [submitting, setSubmitting] = useState(false);
  const [error, setError] = useState<string | null>(null);
  const [issues, setIssues] = useState<Record<string, string>>({});

  const dayKey = selectedDay ? ymd(selectedDay) : null;

  const loadSlots = useCallback(async (svc: string, key: string) => {
    setLoadingSlots(true);
    try {
      const data = await api<{ open: boolean; slots: Slot[] }>(`/api/appointments/slots?service=${svc}&date=${key}`);
      setSlots(data.slots);
      setDayOpen(data.open);
    } catch (e) {
      setError(errorMessage(e));
      setSlots([]);
    } finally {
      setLoadingSlots(false);
    }
  }, []);

  useEffect(() => {
    if (!dayKey) {
      setSlots(null);
      return;
    }
    loadSlots(service, dayKey);
  }, [service, dayKey, loadSlots]);

  function changeService(svc: string) {
    setService(svc);
    setSelectedDay(null);
    setSelectedSlot(null);
    setSlots(null);
  }

  function pickDay(d: Date) {
    setSelectedDay(d);
    setSelectedSlot(null);
    setError(null);
  }

  const canSubmit = !!selectedSlot && motif.trim().length >= 3 && !submitting;

  async function onSubmit(e: FormEvent) {
    e.preventDefault();
    if (!selectedSlot) return;
    setError(null);
    setIssues({});
    setSubmitting(true);
    try {
      if (editing && existing) {
        await api(`/api/appointments/${existing.id}`, { method: 'PATCH', body: JSON.stringify({ motif: motif.trim(), date: selectedSlot, durationMin }) });
        toast.success('Rendez-vous modifié', 'Votre nouveau créneau est confirmé.');
      } else {
        await api('/api/appointments', { method: 'POST', body: JSON.stringify({ service, motif: motif.trim(), date: selectedSlot, durationMin }) });
        toast.success('Rendez-vous confirmé', 'Un e-mail de confirmation vous a été envoyé (simulation).');
      }
      if (onDone) onDone();
      else {
        router.push('/services/appointments');
        router.refresh();
      }
    } catch (err) {
      if (err instanceof ClientApiError && err.issues) setIssues(err.issues);
      else setError(errorMessage(err));
      if (dayKey) loadSlots(service, dayKey);
      setSubmitting(false);
    }
  }

  return (
    <form onSubmit={onSubmit} className="space-y-6" noValidate>
      {error && <div className="rounded-xl border border-red-200 bg-red-50 px-4 py-3 text-sm text-red-700 dark:border-red-900 dark:bg-red-950/50 dark:text-red-300">{error}</div>}

      <AppointmentServicePicker service={service} editing={editing} onSelect={changeService} />

      <AppointmentDatePicker service={service} selectedDay={selectedDay} initialDate={initialDate} onPickDay={pickDay} />

      <AppointmentSlotPicker
        selectedDay={selectedDay}
        loadingSlots={loadingSlots}
        dayOpen={dayOpen}
        slots={slots}
        selectedSlot={selectedSlot}
        onSelectSlot={setSelectedSlot}
      />

      <AppointmentDetailsFields motif={motif} durationMin={durationMin} issues={issues} onMotifChange={setMotif} onDurationChange={setDurationMin} />

      <AppointmentSummary slotIso={selectedSlot} service={service} durationMin={durationMin} />

      <FieldHint>La prise de rendez-vous est immédiate et gratuite. Vous pourrez l’annuler ou le modifier depuis votre espace.</FieldHint>
      <Button type="submit" disabled={!canSubmit} loading={submitting} className="w-full sm:w-auto">
        <CalendarDays className="h-4 w-4" /> {editing ? 'Enregistrer les modifications' : 'Confirmer le rendez-vous'}
      </Button>
    </form>
  );
}
