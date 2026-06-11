# 🪙 LeNouveauCoin

> **Le clone français, libre et souverain de LeBonCoin.**
> Petites annonces C2C avec recherche full-text, dépôt/gestion d'annonces,
> et un chat assistant (mocké pour le MVP, branchable sur un vrai LLM plus tard).

<p align="left">
  <img alt="Flutter" src="https://img.shields.io/badge/Flutter-3.32-02569B?logo=flutter&logoColor=white" />
  <img alt="Dart" src="https://img.shields.io/badge/Dart-3.8-0175C2?logo=dart&logoColor=white" />
  <img alt="Go" src="https://img.shields.io/badge/Go-1.24-00ADD8?logo=go&logoColor=white" />
  <img alt="PostgreSQL" src="https://img.shields.io/badge/PostgreSQL-16-336791?logo=postgresql&logoColor=white" />
  <img alt="License" src="https://img.shields.io/badge/license-MIT-blue" />
</p>

---

## 🇫🇷 Pourquoi ce projet ?

LeBonCoin a été racheté par un groupe américain. Ce projet est une alternative **française, souveraine, open-source** aux petites annonces C2C — sans intermédiaire, sans algorithme, sans revente de données.

---

## ✨ Fonctionnalités (MVP)

| ✓ | Côté | Description |
|---|---|---|
| ✅ | **Auth** | Inscription / connexion par e-mail, JWT, bcrypt |
| ✅ | **Annonces** | Créer, lister, chercher, supprimer (propriétaire only) |
| ✅ | **Recherche FR** | Full-text search PostgreSQL (`unaccent` + `french` config + trigger) |
| ✅ | **Catégories** | 10 catégories LeBonCoin-style seedées automatiquement |
| ✅ | **Upload images** | Multipart, stockage local, validation mime + taille |
| ✅ | **Chat assistant** | Endpoint mocké (contrat JSON préservé pour brancher un vrai LLM) |
| ✅ | **UI** | Design ThreadWeave (indigo + cream + serif Crimson Pro) |
| ⏳ | | Vrai LLM sur `/api/chat` |
| ⏳ | | Filtres avancés (slider prix, localité) |
| ⏳ | | Messagerie C2C |

---

## 🛠️ Stack technique

| Couche | Choix | Pourquoi |
|---|---|---|
| **Frontend** | Flutter 3.32 (Web / mobile) | Un seul code, cibles multiples, hot reload |
| **State** | Riverpod 2 | Moderne, type-safe, testable |
| **Routing** | go_router | Officiel, deep-link, auth-guards |
| **HTTP** | Dio + interceptors JWT | Interceptors parfaits pour injecter le JWT |
| **Storage** | flutter_secure_storage | Token chiffré (Keychain / Keystore) |
| **Typography** | Crimson Pro (serif) + Inter (sans) via google_fonts | Voix éditoriale / utilitaire |
| **Backend** | Go 1.24 + Gin | Mature, rapide, écosystème riche |
| **ORM** | GORM | Productivité, migrations auto |
| **Database** | PostgreSQL 16 | FTS français natif, robuste |
| **Auth** | JWT (HS256) + bcrypt | Stateless, standard |
| **Search** | PostgreSQL FTS (`unaccent` + `french` + trigger) | Zéro service à déployer |
| **LLM** | Mock (contrat stable) | Brancher Ollama / OpenAI plus tard |

---

## 📐 Design

Système visuel : **ThreadWeave** (forum / editorial) — indigo primary, cream canvas, white cards, **Crimson Pro** serif headlines + Inter sans body.

Voir [`threadweave-DESIGN.md`](./threadweave-DESIGN.md) pour les tokens.

Autres systèmes explorés (archives) :
- [`bmw-DESIGN.md`](./bmw-DESIGN.md) — corporate automotive (premier essai)
- [`aa-DESIGN.md`](./aa-DESIGN.md) — Artificial Analysis dark/purple (deuxième essai)

---

## 📁 Structure

```
LeNouveauCoin/
├── backend/                        # API Go
│   ├── cmd/server/main.go         # entrypoint
│   ├── internal/
│   │   ├── config/                # env-driven config
│   │   ├── database/              # GORM + Postgres + seed
│   │   ├── models/                # User, Category, Listing, Image, FTS
│   │   ├── handlers/              # Gin handlers (auth, listings, chat, …)
│   │   ├── middleware/            # CORS, logger
│   │   ├── services/              # business logic (à venir)
│   │   └── repositories/          # data access (à venir)
│   ├── pkg/logger/                # slog wrapper
│   ├── uploads/                   # uploaded images
│   ├── .env.example
│   └── go.mod
├── frontend/                       # App Flutter
│   ├── lib/
│   │   ├── main.dart
│   │   ├── app/                   # app shell, theme, router
│   │   ├── core/                  # API client, storage, errors, widgets
│   │   ├── features/              # auth, home, listings, post, chat
│   │   └── shared/                # models, theme
│   ├── pubspec.yaml
│   └── web/                       # web build config
├── docker-compose.yml              # Postgres 16
├── Makefile                        # commandes pratiques
├── README.md
├── bmw-DESIGN.md
├── aa-DESIGN.md
└── threadweave-DESIGN.md
```

---

## 🚀 Démarrage rapide

### Prérequis

- **Go** ≥ 1.24
- **Flutter** ≥ 3.32
- **Docker** + Docker Compose

### Installation

```bash
# 1. Cloner
git clone https://github.com/Forbu/LeNouveauCoin.git
cd LeNouveauCoin

# 2. Lancer Postgres
make db-up
# (attend que le container soit "healthy")

# 3. Configurer le backend
cp backend/.env.example backend/.env
# ⚠️  Change JWT_SECRET en production !
```

### Lancer en dev

```bash
# Terminal 1 — Backend (http://localhost:8080)
make be-run

# Terminal 2 — Frontend (http://localhost:5173)
make fe-deps      # une seule fois
make fe-run       # flutter run -d web-server --web-port=5173
```

Ouvrir [http://localhost:5173/](http://localhost:5173/) dans Chrome.

### Build de production (web)

```bash
cd frontend
flutter build web --release
# → build/web/  (servable par n'importe quel static server)
```

---

## 🔌 API

Base URL : `http://localhost:8080`

### Auth (public)
| Méthode | Endpoint | Body | Réponse |
|---|---|---|---|
| `POST` | `/api/auth/register` | `{email, password, name}` | `{access_token, user}` (201) |
| `POST` | `/api/auth/login` | `{email, password}` | `{access_token, user}` (200) |

### Utilisateur (auth requis — `Authorization: Bearer <jwt>`)
| Méthode | Endpoint | Description |
|---|---|---|
| `GET`  | `/api/users/me` | Profil courant |
| `GET`  | `/api/users/me/listings` | Mes annonces |

### Annonces
| Méthode | Endpoint | Auth | Description |
|---|---|---|---|
| `GET`    | `/api/listings` | public | Liste filtrable. Query : `q`, `category` (slug ou uuid), `city`, `min_price`, `max_price`, `page`, `limit` |
| `GET`    | `/api/listings/:id` | public | Détail |
| `POST`   | `/api/listings` | protégé | Créer (multipart, champ `images[]`) |
| `DELETE` | `/api/listings/:id` | protégé (owner) | Supprimer |

### Catégories & chat
| Méthode | Endpoint | Description |
|---|---|---|
| `GET`  | `/api/categories` | Liste des catégories top-level |
| `POST` | `/api/chat` | Mock LLM. Body : `{message}` → `{reply, suggestions[]}` |

### Fichiers
| Méthode | Endpoint | Description |
|---|---|---|
| `GET` | `/uploads/*filepath` | Image statique |

### Health
| Méthode | Endpoint | Description |
|---|---|---|
| `GET` | `/health` | Liveness |
| `GET` | `/health/ready` | Readiness (ping DB) |

---

## 🗃️ Modèle de données

```
users
  id (uuid) · email (unique) · password_hash · name · phone
  created_at · updated_at

categories
  id · name · slug (unique) · icon · parent_id · position

listings
  id · user_id (fk) · category_id (fk)
  title · description · price · currency
  city · postal_code · status (active|sold|archived)
  search_vector (tsvector, generated by trigger)
  created_at · updated_at

listing_images
  id · listing_id (fk) · url · position
```

Recherche : trigger Postgres qui maintient `search_vector = setweight(to_tsvector('french', unaccent(title)), 'A') || ...(description, 'B') || ...(city, 'C')` avec un index GIN.

---

## 🧪 Tests

```bash
# Backend
cd backend && go test ./...

# Frontend
cd frontend && flutter test
```

État actuel :
- Backend : pas de tests automatisés (les endpoints sont validés manuellement)
- Frontend : 1 smoke test (boots the app, verifies the wordmark renders)

---

## 🧰 Commandes utiles (Makefile)

```bash
make help         # liste toutes les commandes
make db-up        # démarre Postgres en Docker
make db-down      # arrête Postgres
make db-psql      # shell psql dans le container
make db-reset     # ⚠️  drop & recreate la DB
make be-deps      # go mod tidy
make be-run       # lance l'API Go
make be-build     # build le binaire
make be-test      # go test ./...
make fe-deps      # flutter pub get
make fe-run       # lance Flutter web (port 5173)
make fe-build-web # build web release
make fe-analyze   # flutter analyze
```

---

## 🗺️ Roadmap

- [x] Bootstrap monorepo (Go + Flutter + Docker)
- [x] Backend : auth (register / login / JWT)
- [x] Backend : listings (CRUD + upload + FTS FR)
- [x] Backend : chat mocké + seed catégories
- [x] Frontend : theme ThreadWeave + routing + Dio
- [x] Frontend : auth screens
- [x] Frontend : home + search + chat bar
- [x] Frontend : post + mes annonces
- [x] Frontend : détail annonce
- [ ] Upload d'images côté Flutter (image_picker)
- [ ] Branchement du vrai LLM (Ollama local / OpenAI)
- [ ] Filtres avancés (slider prix, localité)
- [ ] Messagerie C2C
- [ ] Tests Go (auth, FTS, RBAC owner-only)
- [ ] CI GitHub Actions (lint + test + build)
- [ ] Docker Compose full-stack (backend + DB + web)
- [ ] Notifications push
- [ ] App mobile (iOS / Android) builds

---

## 🤝 Contribuer

PRs bienvenues ! Quelques conventions :

- **Backend** : `gofmt`, `go vet`, commentaires sur les fonctions exportées
- **Frontend** : `dart format`, `flutter analyze` (0 issues), privilégie `const` partout
- **Commits** : conventional commits (`feat:`, `fix:`, `refactor:`, `docs:`, …)
- **Branches** : `feat/<scope>`, `fix/<scope>`, `chore/<scope>`

```bash
# Avant de push
make be-lint
cd frontend && flutter analyze && flutter test
```

---

## 📜 Licence

MIT — voir [`LICENSE`](./LICENSE) (à ajouter si pertinent).

---

## 🙏 Crédits

- Inspiré de [LeBonCoin](https://www.leboncoin.fr/) (avec respect, parce qu'on ne peut pas faire un clone sans admettre l'original).
- Design tokens explorés : BMW corporate, Artificial Analysis, ThreadWeave.
- Police : [Crimson Pro](https://fonts.google.com/specimen/Crimson+Pro) + [Inter](https://fonts.google.com/specimen/Inter) via Google Fonts.

---

<p align="center">
  <sub>Construit avec ❤️ en France — parce que nos données ne devraient pas traverser l'Atlantique pour vendre un vélo d'occasion.</sub>
</p>
