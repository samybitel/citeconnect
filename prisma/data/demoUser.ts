import type { Prisma } from '@prisma/client';
import { DEMO_ACCOUNT } from '../../src/lib/constants';
import { addDays, atTime, nextWeekday } from '../helpers';

export const DEMO_AVATAR_INITIALS = 'CM';

export const DEMO_USER: Omit<Prisma.UserUncheckedCreateInput, 'passwordHash'> = {
  email: DEMO_ACCOUNT.email,
  username: DEMO_ACCOUNT.username,
  firstName: DEMO_ACCOUNT.firstName,
  lastName: DEMO_ACCOUNT.lastName,
  birthDate: new Date('1998-04-12T00:00:00'),
  phone: '06 12 34 56 78',
  role: 'CITIZEN',
  isDemo: true,
  address: {
    create: { street: '12 rue des Lilas', postalCode: '31000', city: 'Toulouse', country: 'France' },
  },
};

export const DEMO_DOC_FILES = [
  { name: 'demo-cni', text: 'CiteConnect — Document de démonstration — CNI' },
  { name: 'demo-passport', text: 'CiteConnect — Document de démonstration — Passeport' },
];

export type DemoDates = { now: Date; subStart: Date; subEnd: Date; rdv1: Date; rdv2: Date };

export function demoDates(now: Date): DemoDates {
  const subStart = addDays(now, -10);
  return {
    now,
    subStart,
    subEnd: addDays(subStart, 30),
    rdv1: atTime(nextWeekday(now, 3), 10, 0),
    rdv2: atTime(nextWeekday(now, 7), 14, 0),
  };
}

export function demoDocuments(userId: string, storedNames: string[]): Prisma.DocumentCreateManyInput[] {
  return [
    { userId, type: 'CNI', label: 'Carte nationale d’identité', fileName: 'cni-camille-martin.png', storedName: storedNames[0], mimeType: 'image/png', size: 4096, status: 'VERIFIED', documentNumber: '123456789012', expiresAt: new Date('2030-01-01'), isDemo: true },
    { userId, type: 'PASSPORT', label: 'Passeport', fileName: 'passeport-camille-martin.png', storedName: storedNames[1], mimeType: 'image/png', size: 4096, status: 'PENDING', documentNumber: '987654321', expiresAt: new Date('2029-06-01'), isDemo: true },
  ];
}

// Abonnement actif
export function demoSubscription(userId: string, d: DemoDates): Prisma.SubscriptionUncheckedCreateInput {
  return { userId, planId: 'mensuel', status: 'ACTIVE', startDate: d.subStart, endDate: d.subEnd, autoRenew: true, reference: 'ABO-DEMO-0001', isDemo: true };
}

// Tickets
export function demoTickets(userId: string, d: DemoDates): Prisma.TicketUncheckedCreateInput[] {
  return [
    { userId, productId: 'carnet10', reference: 'TCK-DEMO-0001', code: '1234567890123456', status: 'VALID', ridesRemaining: 7, purchasedAt: addDays(d.now, -5), isDemo: true },
    { userId, productId: 'unitaire', reference: 'TCK-DEMO-0002', code: '2345678901234567', status: 'USED', ridesRemaining: 0, purchasedAt: addDays(d.now, -12), activatedAt: addDays(d.now, -12), isDemo: true },
    { userId, productId: 'journee', reference: 'TCK-DEMO-0003', code: '3456789012345678', status: 'VALID', ridesRemaining: 99, purchasedAt: addDays(d.now, -1), isDemo: true },
  ];
}

// Historique NFC
export function demoValidations(userId: string, ticketId: string, d: DemoDates): Prisma.NfcValidationCreateManyInput[] {
  return [
    { userId, ticketId, mode: 'BUS', status: 'SUCCESS', message: 'Validation réussie', line: 'Ligne 12', stop: 'Gare centrale', isDemo: true, createdAt: addDays(d.now, -1) },
    { userId, ticketId, mode: 'TRAM', status: 'SUCCESS', message: 'Validation réussie', line: 'T1', stop: 'Université', isDemo: true, createdAt: addDays(d.now, -2) },
    { userId, ticketId, mode: 'BUS', status: 'FAILED', message: 'Ticket non valide', line: 'Ligne 4', stop: 'Hôtel de ville', isDemo: true, createdAt: addDays(d.now, -3) },
    { userId, ticketId, mode: 'TRAIN', status: 'SUCCESS', message: 'Validation réussie', line: 'Ligne R1', stop: 'Gare centrale', isDemo: true, createdAt: addDays(d.now, -4) },
  ];
}

// Rendez-vous
export function demoAppointments(userId: string, d: DemoDates): Prisma.AppointmentCreateManyInput[] {
  return [
    { userId, service: 'ETAT_CIVIL', serviceLabel: 'État civil', motif: 'Retrait d’un acte de naissance', date: d.rdv1, durationMin: 30, status: 'CONFIRMED', location: 'Mairie centrale — Guichet État civil', reference: 'RDV-DEMO-0001', isDemo: true },
    { userId, service: 'SCOLAIRE', serviceLabel: 'Affaires scolaires', motif: 'Inscription à la cantine', date: d.rdv2, durationMin: 30, status: 'CONFIRMED', location: 'Mairie annexe — Affaires scolaires', reference: 'RDV-DEMO-0002', isDemo: true },
    { userId, service: 'URBANISME', serviceLabel: 'Urbanisme', motif: 'Dépôt de déclaration préalable', date: atTime(addDays(d.now, -10), 9, 30), durationMin: 30, status: 'COMPLETED', location: 'Mairie centrale — Service Urbanisme', reference: 'RDV-DEMO-0003', isDemo: true },
    { userId, service: 'LOGEMENT', serviceLabel: 'Logement', motif: 'Point sur la demande de logement', date: atTime(addDays(d.now, -20), 15, 0), durationMin: 30, status: 'CANCELLED', location: 'Maison des services — Pôle Logement', reference: 'RDV-DEMO-0004', isDemo: true },
  ];
}

// Dossiers / démarches
export function demoDossiers(userId: string, d: DemoDates): Prisma.DossierUncheckedCreateInput[] {
  return [
    {
      userId, procedureId: 'acte-naissance', reference: 'DOS-DEMO-0001', status: 'IN_REVIEW', isDemo: true,
      data: { type: 'Copie intégrale', nom: 'Martin', prenom: 'Camille', dateNaissance: '1998-04-12' },
      events: {
        create: [
          { label: 'Demande soumise', status: 'SUBMITTED', createdAt: addDays(d.now, -6) },
          { label: 'Dossier pris en charge par le service', status: 'IN_REVIEW', createdAt: addDays(d.now, -4) },
        ],
      },
    },
    {
      userId, procedureId: 'logement-social', reference: 'DOS-DEMO-0002', status: 'COMPLETED', isDemo: true,
      data: { type: 'Première demande', composition: '1 personne' },
      events: {
        create: [
          { label: 'Demande soumise', status: 'SUBMITTED', createdAt: addDays(d.now, -40) },
          { label: 'Numéro unique attribué', status: 'IN_REVIEW', createdAt: addDays(d.now, -35) },
          { label: 'Demande enregistrée', status: 'COMPLETED', createdAt: addDays(d.now, -30) },
        ],
      },
    },
  ];
}

// Notifications
export function demoNotifications(userId: string, d: DemoDates): Prisma.NotificationCreateManyInput[] {
  return [
    { userId, type: 'APPOINTMENT_CONFIRMED', title: 'Rendez-vous confirmé', body: `Votre rendez-vous État civil du ${d.rdv1.toLocaleDateString('fr-FR')} à 10:00 est confirmé.`, link: '/services/appointments', read: false, isDemo: true, createdAt: addDays(d.now, -1) },
    { userId, type: 'DOCUMENT_VERIFIED', title: 'Document vérifié', body: 'Votre carte nationale d’identité a été vérifiée par nos services.', link: '/account/documents', read: false, isDemo: true, createdAt: addDays(d.now, -2) },
    { userId, type: 'SUBSCRIPTION_EXPIRING', title: 'Abonnement bientôt expiré', body: `Votre abonnement Mensuel expire le ${d.subEnd.toLocaleDateString('fr-FR')}. Pensez à le renouveler.`, link: '/transport/subscriptions', read: false, isDemo: true, createdAt: addDays(d.now, -1) },
    { userId, type: 'DOSSIER_UPDATED', title: 'Dossier mis à jour', body: 'Votre demande d’acte de naissance est en cours d’instruction.', link: '/services/dossiers', read: true, isDemo: true, createdAt: addDays(d.now, -4) },
    { userId, type: 'TICKET_PURCHASED', title: 'Ticket acheté', body: 'Votre carnet de 10 tickets a été acheté avec succès.', link: '/transport/tickets', read: true, isDemo: true, createdAt: addDays(d.now, -5) },
    { userId, type: 'APPOINTMENT_REMINDER', title: 'Rendez-vous imminent', body: 'N’oubliez pas votre rendez-vous de demain.', link: '/services/appointments', read: true, isDemo: true, createdAt: addDays(d.now, -2) },
  ];
}

export function demoAuditLogs(userId: string): Prisma.AuditLogCreateManyInput[] {
  return [
    { userId, action: 'ACCOUNT_CREATED', entity: 'User', entityId: userId, metadata: { demo: true } },
    { userId, action: 'DOCUMENT_UPLOADED', entity: 'Document', metadata: { demo: true, type: 'CNI' } },
  ];
}
