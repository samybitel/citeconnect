import { db } from './db';
import { SEED_PROCEDURES } from '../data/procedures';
import { SEED_TICKET_PRODUCTS, SEED_TRANSPORT_PLANS } from '../data/transport';

async function seedProcedures() {
  for (const p of SEED_PROCEDURES) {
    await db.procedure.upsert({ where: { id: p.id }, update: p, create: p });
  }
}

async function seedTransportPlans() {
  for (const p of SEED_TRANSPORT_PLANS) {
    await db.transportPlan.upsert({ where: { id: p.id }, update: p, create: p });
  }
}

async function seedTicketProducts() {
  for (const p of SEED_TICKET_PRODUCTS) {
    await db.ticketProduct.upsert({ where: { id: p.id }, update: p, create: p });
  }
}

export async function seedCatalog() {
  await seedProcedures();
  await seedTransportPlans();
  await seedTicketProducts();
}
