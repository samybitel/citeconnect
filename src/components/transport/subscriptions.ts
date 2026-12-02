export interface Plan {
  id: string;
  name: string;
  description: string;
  priceCents: number;
  durationDays: number;
  modes: string[];
  popular: boolean;
}
export interface Subscription {
  id: string;
  planId: string;
  status: string;
  startDate: string;
  endDate: string;
  autoRenew: boolean;
  reference: string;
  isDemo: boolean;
  plan: Plan;
}
