export const NAV = [
  { href: '/dashboard', label: 'Tableau de bord', short: 'Accueil', icon: 'dashboard' },
  { href: '/account', label: 'Mon compte', short: 'Compte', icon: 'user' },
  { href: '/services', label: 'Service public', short: 'Services', icon: 'scroll' },
  { href: '/transport', label: 'Transport', short: 'Transport', icon: 'bus' },
];

export function isActive(pathname: string, href: string) {
  return pathname === href || pathname.startsWith(href + '/');
}
