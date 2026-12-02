# Déployer CiteConnect (site + appli)

Ce guide explique comment mettre CiteConnect en ligne toi-même. Le projet est déjà prêt :
il contient un `Dockerfile`, un `docker-compose.yml` et un fichier `.env.production.example`.

> « Site » et « appli » : CiteConnect est une **web app responsive**. Le même site s'utilise
> sur ordinateur et sur mobile (barre de navigation en bas sur téléphone). Sur mobile, tu peux
> l'« installer » via le menu du navigateur → « Ajouter à l'écran d'accueil ». Pas besoin de
> publier une appli native sur les stores pour ce projet.

---

## 1. Ce qu'il faut comprendre avant de choisir un hébergeur

CiteConnect a besoin de **deux choses** que tous les hébergeurs ne donnent pas :

1. **Une base PostgreSQL** (comptes, rendez-vous, dossiers, tickets, notifications…).
2. **Un disque persistant** pour les documents privés (`storage/` : CNI, passeports, avatars).
   Ces fichiers ne doivent **jamais** être publics et doivent survivre aux redémarrages.

Conséquence :

- ✅ **VPS + Docker** (recommandé) : tu as la main sur tout, PostgreSQL + disque persistant, pas cher.
- ✅ **Hébergeur « managed » qui lit un Dockerfile** (Render, Railway) : moins de technique, mais il faut ajouter une base Postgres et un disque persistant.
- ❌ **Hébergement PHP mutualisé classique** (OVH « Perso », o2switch, Hostinger web…) : fait pour PHP/WordPress, **ne fait pas tourner Node.js ni PostgreSQL**. Impossible sans tout réécrire.
- ❌ **Vercel / Netlify « serverless »** : pas de disque persistant pour les documents privés et pas de Postgres durable inclus. Il faudrait refactoriser le stockage vers un objet storage (S3…) et une base externe. Pas adapté en l'état.
- ⚠️ **Wasmer Edge** : possible depuis que Prisma utilise son **moteur WASM + le driver `pg`**
  (plus aucun binaire natif) — mais le runtime Node de Wasmer est encore jeune, la base
  managée et le volume persistant sont payants, et rien ne remplace un vrai serveur Node.
  À garder comme option, pas comme chemin principal.
  **Piège constaté (nov. 2026)** : Wasmer applique les motifs de `.wasmerignore` **aussi au
  résultat du build**, pas seulement aux sources téléversées. Un motif **sans slash initial**
  matche à tous les niveaux : `node_modules` supprimait `.next-bundle/node_modules` et `.next`
  supprimait `.next-bundle/functions/index.func/.next`. Résultat : le serveur démarre, les
  pages prerendues s'affichent, mais les pages dynamiques renvoient
  `500 Cannot find module 'next/dist/compiled/next-server/server.runtime.prod.js'`, puis
  `Could not find a production build`. Les motifs de dossiers du `.wasmerignore` de ce dépôt
  sont donc **ancrés à la racine** (`/node_modules`, `/.next`, `/storage`…) : ne retire pas
  ces slash.
  Il reste une lacune côté Next : `next build` ne trace pas les deux runtimes que le lanceur
  charge au démarrage. `scripts/fix-wasmer-trace.mjs` (lancé par `postbuild`) les ajoute à
  `.next/next-server.js.nft.json` pour qu'ils soient copiés dans le paquet.
- ❌ **Hébergement 100 % statique** (GitHub Pages, Netlify sans fonction, dossier `out/`) :
  aucun ne fait tourner Node. Un déploiement statique de CiteConnect **échoue** — pas de
  base, pas de login, pas de documents.

### Ma recommandation

**Un petit VPS sous Linux avec Docker Compose.** Compte ~4 à 5 €/mois :

- **Hetzner** (CX22, ~4,5 €/mois, Allemagne/Finlande) — excellent rapport prix/perf.
- **OVH** (VPS Starter, ~4 €/mois, France) — datacenter en France, pratique pour un projet municipal.
- **Scaleway** (DEV1-S, ~5 €/mois, France) — autre option française.

Prends **Ubuntu 24.04** (ou 22.04), 2 vCPU / 2–4 Go de RAM suffisent largement.

Si tu ne veux **pas** gérer un serveur : **Render** ou **Railway** (section 6).

---

## 2. Préparer le serveur (VPS)

Connecte-toi en SSH à ton VPS, puis installe Docker :

```bash
# Installer Docker + le plugin Compose (script officiel)
curl -fsSL https://get.docker.com | sh

# Vérifier
docker --version
docker compose version
```

> Pas besoin d'installer Node.js ni PostgreSQL sur le serveur : **Docker s'en occupe** dans les conteneurs.

---

## 3. Envoyer le projet sur le serveur

Tu dois envoyer le **code source**, pas les binaires de dev Windows. Le dossier `tools/`
(Node + PostgreSQL portables, ~plusieurs centaines de Mo) est **inutile** sur le serveur.

Deux méthodes :

**A. Avec Git (le plus simple si ton code est sur un dépôt) :**

```bash
git clone <URL_DE_TON_DEPOT> citeconnect
cd citeconnect
```

**B. Avec SCP depuis ton PC Windows (Git Bash) :**

```bash
# Envoie le projet sans tools/ ni node_modules/ ni storage/
scp -r src prisma scripts package.json package-lock.json \
  next.config.mjs postcss.config.mjs tailwind.config.ts tsconfig.json \
  next-env.d.ts Dockerfile docker-compose.yml docker-entrypoint.sh \
  .dockerignore .env.production.example \
  utilisateur@IP_DU_VPS:/home/utilisateur/citeconnect/
```

> Les fichiers `Dockerfile`, `docker-compose.yml`, `docker-entrypoint.sh`, `.dockerignore`
> et `.env.production.example` sont **indispensables** : c'est eux qui construisent le site.

---

## 4. Configurer puis lancer

Sur le serveur, dans le dossier du projet :

```bash
# 1. Créer le fichier de configuration
cp .env.production.example .env

# 2. Générer un mot de passe fort pour la base
openssl rand -hex 24
```

Ouvre `.env` (avec `nano .env`) et renseigne :

- `POSTGRES_PASSWORD=` le mot de passe généré ci-dessus (**obligatoire**, le modèle est vide
  exprès : sans lui, `docker compose up` refuse de démarrer avec un message clair).
- `APP_URL=` l'URL publique :
  - pour un premier test sans domaine : `http://IP_DU_VPS:3000`
  - avec un nom de domaine en HTTPS : `https://citeconnect.mondomaine.fr`
- `DEMO_MODE=true` pour garder les badges « Fictif » et le compte de démo (projet hackathon).
- `DEMO_PASSWORD=` / `TEST_PASSWORD=` : les mots de passe des deux comptes de démonstration.
  Laisse-les vides et ces comptes ne sont pas créés. Dès qu'ils sont renseignés, le site installe
  le catalogue et crée les comptes **tout seul au démarrage suivant**.
- `SEED_ON_START=false` pour ne pas écraser les comptes à chaque redémarrage (`true` relance le
  seed complet, qui supprime puis recrée le compte de démo).

Puis construis et démarre :

```bash
docker compose up -d --build
```

La première fois, Docker télécharge les images et compile le site (2–5 min). Suivre les logs :

```bash
docker compose logs -f app
```

Tu dois voir `[entrypoint] … Démarrage de Next.js` puis `✓ Ready`.

### Créer les comptes de démo / test

Normalement, **rien à faire** : dès que `DEMO_PASSWORD` est renseigné, le site installe le
catalogue (démarches, forfaits, billets) puis crée le compte de démonstration au premier
démarrage — et le compte de test si `TEST_PASSWORD` est renseigné lui aussi. Les journaux
l'affichent :

```
Compte de démonstration prêt : demo@citeconnect.fr
```

Si tu veux repartir de zéro (le seed supprime puis recrée le compte de démo avec ses données
fictives), relance-le à la main :

```bash
docker compose exec app tsx prisma/seed.ts
```

Cela crée :

| Rôle | Email | Mot de passe |
|---|---|---|
| Démo (données fictives) | `demo@citeconnect.fr` | ton `DEMO_PASSWORD` |
| Test (compte vierge) | `test@citeconnect.fr` | ton `TEST_PASSWORD` |

> ⚠️ Ces deux mots de passe vivent uniquement dans `.env` (jamais commité) et sont hachés en
> base. En vraie production publique, laisse-les vides — les comptes ne sont pas créés — ou mets
> `DEMO_MODE=false`. Ici c'est un projet de démonstration.

### Accéder au site

- Sans domaine : `http://IP_DU_VPS:3000`
- Le port 3000 doit être ouvert dans le firewall du VPS (voir section 8).

---

## 5. Mettre un nom de domaine + HTTPS (recommandé)

Le plus simple : **Caddy** comme reverse proxy. Il obtient et renouvelle le certificat HTTPS
tout seul (Let's Encrypt).

1. Fais pointer ton domaine (enregistrement **A**) vers l'IP du VPS.
2. Installe Caddy sur le serveur :

```bash
sudo apt install -y debian-keyring debian-archive-keyring apt-transport-https curl
curl -1sLf 'https://dl.cloudsmith.io/public/caddy/stable/gpg.key' | sudo gpg --dearmor -o /usr/share/keyrings/caddy-stable-archive-keyring.gpg
curl -1sLf 'https://dl.cloudsmith.io/public/caddy/stable/debian.deb.txt' | sudo tee /etc/apt/sources.list.d/caddy-stable.list
sudo apt update && sudo apt install caddy
```

3. Édite `/etc/caddy/Caddyfile` :

```
citeconnect.mondomaine.fr {
    reverse_proxy 127.0.0.1:3000
}
```

4. Recharge Caddy :

```bash
sudo systemctl reload caddy
```

5. Dans `.env`, mets `APP_URL=https://citeconnect.mondomaine.fr` puis :

```bash
docker compose up -d
```

> **Important :** le cookie de session devient automatiquement « secure » quand `APP_URL`
> commence par `https://`. C'est voulu : en HTTPS le cookie est protégé, en HTTP simple il
> reste utilisable pour tes tests. Ne mets donc `https://` que quand le HTTPS est vraiment en place.

Pour que le site ne soit accessible **que** via Caddy (pas en direct sur le port 3000),
tu peux remplacer dans `docker-compose.yml` la ligne des ports de `app` :

```yaml
    ports:
      - "127.0.0.1:3000:3000"
```

---

## 6. Alternative sans serveur à gérer : Render / Railway

Ces plateformes lisent directement le `Dockerfile`.

**Render :**

1. Crée un **Web Service** depuis ton dépôt Git → Render détecte le Dockerfile.
2. Ajoute une base **PostgreSQL** (Render Postgres) et copie son `Internal Database URL`.
3. Ajoute un **Disk** persistant monté sur `/app/storage` (sinon les documents sont perdus à chaque déploiement).
4. Variables d'environnement à mettre :
   - `DATABASE_URL` = l'URL Postgres interne
   - `APP_URL` = `https://ton-service.onrender.com`
   - `STORAGE_DIR` = `/app/storage`
   - `DEMO_MODE`, `SESSION_TTL_DAYS`, `BCRYPT_ROUNDS` (voir `.env.production.example`)
5. Déploie. Le schéma est appliqué automatiquement au démarrage (`prisma db push`).
6. Seed une fois via le **Shell** Render : `tsx prisma/seed.ts`.

**Railway :** même principe (service depuis Dockerfile + plugin PostgreSQL + volume monté sur `/app/storage`).

> Limites : l'offre gratuite Render « s'endort » après inactivité (premier accès lent) et le
> disque persistant est payant. Pour un projet durable et pas cher, le VPS reste le meilleur choix.

---

## 7. Déployer n'importe où, sans Docker : le paquet `deploy/`

Si l'hébergeur ne sait pas lire un Dockerfile mais sait lancer **Node.js** (interface
d'upload d'un hébergeur, petit VPS sans Docker, serveur de la mairie, Wasmer Edge…), il existe
un paquet autonome. Il se construit sur **ton** ordinateur et s'envoie tel quel :

```bash
npm run build                    # compile l'application
npm run pack                     # fabrique deploy/ (~65 Mo, dépendances incluses)
zip -r citeconnect-deploy.zip deploy    # sur Windows : clic droit sur deploy → « Envoyer vers
#                                        > Dossier compressé » (ou Compress-Archive en PowerShell)
```

Le dossier `deploy/` fait **65 Mo** décompressé, **19 Mo zippé**. Il contient tout ce qu'il
faut pour démarrer : le serveur (`server.js`),
les dépendances déjà résolues, le moteur Prisma en **WASM** (aucun binaire à télécharger au
démarrage), les fichiers statiques, le schéma de base et un `DEMARRAGE.txt`. Ni `node_modules`
de développement, ni `tools/`, ni cache de build.

**Une seule chose manque : le CLI Prisma** (il pèserait ~40 Mo de plus). Il sert uniquement à
créer les tables, une fois. Deux façons de faire :

- si le serveur a Internet : `npx prisma@6 db push --skip-generate`, depuis `deploy/` ;
- sinon, depuis **ton** ordinateur : mets l'accès de la base en ligne dans le `.env` du projet
  (`DB_HOST`, `DB_PORT`, `DB_NAME`, `DB_USERNAME`, `DB_PASSWORD`), puis `npm run db:push`.
  La base est distante, donc le CLI n'a pas besoin d'être sur le serveur.

Les **données** n'ont plus besoin de ce CLI : si `DEMO_MODE=true` et que `DEMO_PASSWORD` est
déclaré, le site installe le catalogue et crée le compte de démonstration dès son premier
démarrage. `npm run db:seed` ne sert plus qu'à réinitialiser ces comptes.

Sur le serveur, il ne reste qu'une commande :

```bash
cd deploy
read -s -p "Mot de passe de la base : " DB_PASSWORD && echo
export DB_HOST="hote" DB_PORT="5432" DB_NAME="db" DB_USERNAME="user" DB_PASSWORD
export APP_URL="https://mon-domaine.fr" STORAGE_DIR="./storage"
node server.js
```

`read -s` demande le mot de passe **sans l'afficher** : taper le mot de passe dans la commande,
à l'intérieur d'une URL de connexion, le laisse visible dans l'historique du shell
(`~/.bash_history`) et dans la liste des processus. Si ton hébergeur sait
déjà poser des variables d'environnement, de simples `DB_HOST/DB_PORT/DB_NAME/DB_USERNAME/
DB_PASSWORD` suffisent — aucune URL à assembler, l'app la construit elle-même.

Conditions chez l'hébergeur : **Node.js 18 ou plus récent**, un **port libre** (variable
`PORT`, 3000 par défaut) et un **dossier persistant** pour `STORAGE_DIR`. C'est tout — ni
Docker, ni npm, ni PostgreSQL installé sur la machine (la base peut être 100 % extérieure).

> ⚠️ Le paquet doit être **reconstruit** à chaque modification du code : il contient le site
> compilé, pas les sources.

---

## 8. Firewall, sauvegardes, mises à jour

**Ouvrir les ports (VPS, avec ufw) :**

```bash
sudo ufw allow OpenSSH
sudo ufw allow 80/tcp
sudo ufw allow 443/tcp
# Port 3000 seulement si tu accèdes en direct sans domaine :
sudo ufw allow 3000/tcp
sudo ufw enable
```

> N'expose **jamais** le port 5432 (PostgreSQL) sur internet : la base reste sur le réseau interne Docker.

**Sauvegarder la base :**

```bash
docker compose exec db pg_dump -U citeconnect citeconnect > sauvegarde-$(date +%F).sql
```

**Sauvegarder les documents privés :** ils sont dans le volume Docker `storage`.

```bash
docker run --rm -v citeconnect_storage:/data -v "$PWD":/backup alpine \
  tar czf /backup/storage-$(date +%F).tar.gz -C /data .
```

> Le nom exact du volume peut varier (`docker volume ls` pour vérifier, souvent `citeconnect_storage`).

**Mettre à jour le site après une modification du code :**

```bash
git pull                      # ou renvoyer les fichiers modifiés
docker compose up -d --build
```

**Commandes utiles :**

```bash
docker compose ps             # état des conteneurs
docker compose logs -f app    # logs du site
docker compose restart app    # redémarrer le site
docker compose down           # tout arrêter (les données restent dans les volumes)
```

> `docker compose down -v` **efface** la base et les documents (destructif). À ne pas faire sauf volonté de tout réinitialiser.

---

## 9. Référence des variables d'environnement

| Variable | Rôle | Exemple |
|---|---|---|
| `POSTGRES_USER` | Utilisateur de la base | `citeconnect` |
| `POSTGRES_PASSWORD` | Mot de passe de la base (**à changer**) | `openssl rand -hex 24` |
| `POSTGRES_DB` | Nom de la base | `citeconnect` |
| `DB_HOST` / `DB_PORT` / `DB_NAME` | Où est la base | `db` / `5432` / `citeconnect` |
| `DB_USERNAME` / `DB_PASSWORD` | Compte de la base (lu dans `.env`, jamais commité) | `citeconnect` |
| `DB_TLS` | Vide = automatique (chiffré seulement si la base n'est pas sur la même machine). `verify`, `accept-invalid` (autorité privée, cas Wasmer) ou `disable` pour forcer | vide |
| `DATABASE_URL` | Optionnel : prend le pas sur `DB_*`. Recomposé tout seul par `npm run db:*` | — |
| `DEMO_PASSWORD` / `TEST_PASSWORD` | Mots de passe des comptes de démo ; vides = comptes non créés | — |
| `APP_URL` | URL publique ; pilote le cookie « secure » | `https://citeconnect.mondomaine.fr` |
| `APP_PORT` | Port publié sur l'hôte | `3000` |
| `STORAGE_DIR` | Dossier privé des documents (fixé dans l'image) | `/app/storage` |
| `DEMO_MODE` | Badges « Fictif » + compte de démo | `true` |
| `SEED_ON_START` | Re-seed à chaque démarrage (déconseillé en prod) | `false` |
| `SESSION_COOKIE_NAME` | Nom du cookie de session | `cc_session` |
| `SESSION_TTL_DAYS` | Durée de session (jours) | `7` |
| `BCRYPT_ROUNDS` | Coût du hachage des mots de passe | `12` |
| `PG_POOL_MAX` | Connexions PostgreSQL simultanées (pool `pg`) | `10` |

### Où vivent les secrets quand il n'y a pas de `.env` (Wasmer Edge)

Le dépôt ne contient **aucun** mot de passe : ni dans `.env` (jamais envoyé sur GitHub), ni
dans `app.yaml` (lui, il est envoyé). Sur Wasmer Edge, les valeurs sensibles se déclarent
**dans l'app**, pas dans un fichier.

**Depuis le site** : tableau de bord de l'app → **Settings** → onglet **Environment Vars** →
**Add variable** → nom + valeur → **Save and Redeploy**. Les valeurs sont masquées ; le petit
œil les affiche.

**Depuis la ligne de commande**, seulement si le CLI Wasmer est installé (`wasmer --version` répond
; sinon reste sur la méthode du dessus). Dans le dossier qui contient `app.yaml` (Wasmer devine
l'app, sinon ajoute `--app citeconnect`), et vérifie d'abord les noms exacts avec
`wasmer app --help` :

```bash
wasmer app secrets create DEMO_PASSWORD "le mot de passe que tu choisis"
wasmer app secrets list                # les noms, sans les valeurs
wasmer app secrets reveal DEMO_PASSWORD
wasmer app secrets update DEMO_PASSWORD "nouvelle valeur"
wasmer app secrets delete DEMO_PASSWORD --force
```

Les variables utiles en ligne sont donc : `APP_URL`, `SESSION_*`, `BCRYPT_ROUNDS`,
`STORAGE_DIR`, `DEMO_MODE`, `DB_TLS` (déjà écrites dans `app.yaml`, car non sensibles) +
`DEMO_PASSWORD`, `TEST_PASSWORD` (à créer comme secrets ci-dessus).

Wasmer ne donne **aucun accès shell** : impossible d'y lancer le seed. C'est donc le site qui
s'en charge. Dès que `DEMO_PASSWORD` existe, le prochain redémarrage installe le catalogue et
crée `demo@citeconnect.fr` avec ce mot de passe ; la page de connexion affiche alors l'astuce du
compte de démonstration. Sans `DEMO_PASSWORD`, rien n'est créé et la page n'affiche que
`Créer un compte`. Pour relancer l'opération, redéploie depuis le tableau de bord et regarde les
journaux de l'app : le mot de passe ne s'y affiche jamais, seuls le nom du compte et les étapes.

`DB_HOST`, `DB_PORT`, `DB_NAME`, `DB_USERNAME`, `DB_PASSWORD` : **rien à déclarer**, Wasmer
injecte ces cinq variables tout seul quand `capabilities.database` est activé.

**Le cas de `DB_TLS: "accept-invalid"`** (Wasmer uniquement). La connexion à la base reste
**chiffrée** (TLS actif) ; seul le contrôle de la signature du certificat est désactivé, parce
que Wasmer signe sa base managée avec une autorité de certification privée qu'il ne publie pas
— ni Node ni le driver `pg` ne peuvent donc la reconnaître (documenté sur
docs.wasmer.io → Edge → Databases). Ailleurs, `DB_TLS` reste vide : la connexion est chiffrée et
le certificat contrôlé dès que la base n'est pas sur la même machine, et le site affiche un
avertissement au démarrage si une base distante devait être jointe en clair. Dès que Wasmer
publiera son autorité racine, repasser `DB_TLS` à `verify` dans `app.yaml` suffit : aucun code
ne change.

---

## 10. Notes techniques (bon à savoir)

- **Police auto-hébergée :** le site n'appelle **pas** Google Fonts. La police Inter est
  incluse dans `src/fonts/` → le build fonctionne **même sans internet** et ne fuite pas
  l'IP des visiteurs vers un CDN tiers (mieux pour le RGPD).
- **Runtime :** l'image démarre le build Next en mode **standalone** (`node server.js`) avec
  un `node_modules` réduit au strict nécessaire, plus les CLI `prisma` et `tsx` installés une
  seule fois pour l'entrée point de démarrage. Prisma tourne sur son moteur **WASM** et le
  driver `pg` : aucun binaire natif n'est requis.
- **Taille :** l'application compilée tient dans ~65 Mo (voir le paquet `deploy/`, section 7).
  Ce qui pèse plus d'1 Go sur un poste de développement, c'est `node_modules/` et le dossier
  `tools/` — aucun des deux ne part sur le serveur.
- **Schéma de base :** appliqué automatiquement au démarrage via `prisma db push --skip-generate`.
  Pour un suivi de migrations plus fin en production, tu peux passer à `prisma migrate deploy`.
- **Client Prisma généré au build :** `npm run build` lance `prisma generate` avant `next build`,
  et le CLI `prisma` est une dépendance de production (pas de dev). Sinon, un hébergeur qui
  installe sans les paquets de dev — ou qui bloque les scripts d'installation — se retrouve
  avec un client Prisma vide et le build échoue sur les types (`ServiceCategory`, etc.).
- **Documents privés :** stockés dans le volume `storage`, servis uniquement par des routes
  authentifiées avec contrôle de propriété. Rien n'est accessible publiquement.
- **Simulations :** NFC Express, paiement et démarches restent simulés (aucune transaction
  réelle). Les points de branchement sont décrits dans le `README.md`.