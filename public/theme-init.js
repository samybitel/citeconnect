// Applique le thème avant la première peinture : sans ça, la page s'affiche en clair
// puis bascule en sombre (flash). Fichier externe plutôt que script inline : la CSP
// l'autorise par 'script-src ''self''', sans nonce, et le HTML n'a plus besoin de
// dangerouslySetInnerHTML.
(function () {
  try {
    var t = localStorage.getItem('cc-theme');
    if (!t) t = window.matchMedia('(prefers-color-scheme: dark)').matches ? 'dark' : 'light';
    if (t === 'dark') document.documentElement.classList.add('dark');
    document.documentElement.style.colorScheme = t;
  } catch (e) {
    // localStorage coupé (mode privé) : on garde le thème du CSS.
  }
})();
