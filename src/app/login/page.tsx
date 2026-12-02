import { Suspense } from 'react';
import { LoginForm } from '@/components/auth/LoginForm';
import { PageLoader } from '@/components/ui/Spinner';
import { demoEmail } from '@/lib/demo';

export default function LoginPage() {
  // Seule l'adresse du compte de démo traverse vers le navigateur ; le mot de passe reste
  // côté serveur (variable DEMO_PASSWORD), sinon il serait lisible dans le HTML public.
  return (
    <Suspense fallback={<PageLoader />}>
      <LoginForm demo={demoEmail()} />
    </Suspense>
  );
}
