import type { TransportMode } from '@prisma/client';

export const ALL_MODES: TransportMode[] = ['BUS', 'TRAIN', 'TRAM'];

export type SeedTransportPlan = {
  id: string;
  name: string;
  description: string;
  priceCents: number;
  durationDays: number;
  modes: TransportMode[];
  popular: boolean;
};

export const SEED_TRANSPORT_PLANS: SeedTransportPlan[] = [
  { id: 'mensuel', name: 'Mensuel', description: 'Voyages illimités pendant 30 jours sur tout le réseau.', priceCents: 4500, durationDays: 30, modes: ALL_MODES, popular: true },
  { id: 'annuel', name: 'Annuel', description: 'Voyages illimités pendant 12 mois, le plus économique.', priceCents: 45000, durationDays: 365, modes: ALL_MODES, popular: false },
  { id: 'etudiant', name: 'Étudiant', description: 'Tarif réduit pour les étudiants de moins de 26 ans.', priceCents: 2500, durationDays: 30, modes: ALL_MODES, popular: false },
  { id: 'semaine', name: 'Semaine', description: 'Voyages illimités pendant 7 jours.', priceCents: 1200, durationDays: 7, modes: ALL_MODES, popular: false },
  { id: 'senior', name: 'Senior', description: 'Tarif réduit pour les plus de 65 ans.', priceCents: 2000, durationDays: 30, modes: ALL_MODES, popular: false },
];

export type SeedTicketProduct = {
  id: string;
  name: string;
  description: string;
  priceCents: number;
  rides: number;
  validityMinutes: number;
  modes: TransportMode[];
};

export const SEED_TICKET_PRODUCTS: SeedTicketProduct[] = [
  { id: 'unitaire', name: 'Ticket unitaire', description: 'Un voyage sur tout le réseau, valable 1 h après validation.', priceCents: 180, rides: 1, validityMinutes: 60, modes: ALL_MODES },
  { id: 'carnet10', name: 'Carnet de 10', description: '10 voyages à tarif réduit, valables 1 h 30 après validation.', priceCents: 1500, rides: 10, validityMinutes: 90, modes: ALL_MODES },
  { id: 'journee', name: 'Pass journée', description: 'Voyages illimités pendant 24 h.', priceCents: 600, rides: 99, validityMinutes: 1440, modes: ALL_MODES },
];
