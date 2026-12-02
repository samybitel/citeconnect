import { db } from './db';
import {
  demoAppointments,
  demoAuditLogs,
  demoDossiers,
  demoNotifications,
  demoSubscription,
  demoTickets,
  demoValidations,
  type DemoDates,
} from '../data/demoUser';

// Abonnement actif
async function seedDemoSubscription(userId: string, d: DemoDates) {
  await db.subscription.create({ data: demoSubscription(userId, d) });
}

// Tickets
async function seedDemoTickets(userId: string, d: DemoDates) {
  const ticketIds: string[] = [];
  for (const data of demoTickets(userId, d)) {
    const ticket = await db.ticket.create({ data });
    ticketIds.push(ticket.id);
  }
  return ticketIds;
}

// Historique NFC
async function seedDemoValidations(userId: string, ticketIds: string[], d: DemoDates) {
  await db.nfcValidation.createMany({ data: demoValidations(userId, ticketIds[0], d) });
}

// Rendez-vous
async function seedDemoAppointments(userId: string, d: DemoDates) {
  await db.appointment.createMany({ data: demoAppointments(userId, d) });
}

// Dossiers / démarches
async function seedDemoDossiers(userId: string, d: DemoDates) {
  for (const data of demoDossiers(userId, d)) {
    await db.dossier.create({ data });
  }
}

// Notifications
async function seedDemoNotifications(userId: string, d: DemoDates) {
  await db.notification.createMany({ data: demoNotifications(userId, d) });
}

async function seedDemoAudit(userId: string) {
  await db.auditLog.createMany({ data: demoAuditLogs(userId) });
}

export async function seedDemoActivity(userId: string, d: DemoDates) {
  await seedDemoSubscription(userId, d);
  const ticketIds = await seedDemoTickets(userId, d);
  await seedDemoValidations(userId, ticketIds, d);
  await seedDemoAppointments(userId, d);
  await seedDemoDossiers(userId, d);
  await seedDemoNotifications(userId, d);
  await seedDemoAudit(userId);
}
