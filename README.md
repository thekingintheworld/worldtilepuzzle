# Khmer Word Mahjong – Word Tile Puzzle

A mobile word-puzzle game designed to help learners improve their Khmer vocabulary, spelling, and understanding of Khmer character combinations through fun and interactive gameplay.

Inspired by [Word Mahjong](https://play.google.com/store/apps/details?id=com.lunappstudio.wordmahjong&hl=en).

---

## 🎮 Gameplay Overview

Players are presented with a board of tiles containing Khmer consonants, vowels, subscript consonants (*Cheung*), and syllables.

### Core Gameplay
- Find and match pairs of Khmer characters or valid combinations that form words.
- Remove matched tiles from the board.
- Continue matching until all pairs have been cleared.

### Win Condition
Clear all matching pairs on the board to complete the level and progress to the next challenge.

---

## 🎯 Project Objectives

- Help learners improve their Khmer vocabulary.
- Practice Khmer spelling and character combinations.
- Make Khmer language learning more enjoyable through gaming.
- Promote Khmer language and culture through technology.

---

## 👥 Target Audience

- **Pupils and Students:** Practice Khmer spelling and vocabulary.
- **Language Learners:** Improve their understanding of Khmer characters and words.
- **Khmer Language Enthusiasts:** Explore and discover new Khmer words through gameplay.

---

## ✨ Planned Features

| Feature | Description |
|---|---|
| Multi-Level System | Multiple levels with increasing difficulty. |
| Khmer Character Tiles | Tiles containing consonants, vowels, and subscript consonants. |
| Word Matching System | Match valid Khmer character combinations to form words. |
| Tile Removal | Remove matched pairs from the board. |
| Hint System | Help players when they get stuck. |
| Shuffle System | Rearrange tiles to create new matching opportunities. |
| Score and Progress Tracking | Track player scores and completed levels. |
| Word Meaning | Display word meanings or explanations. |
| User-Friendly Interface | Simple mobile-friendly design with readable Khmer fonts, such as Kantumruy Pro. |

---

## 📚 Educational Value

Khmer Word Mahjong combines learning and entertainment. It encourages players to practice Khmer spelling, recognize character combinations, build vocabulary, and develop problem-solving skills.

---

## 📌 Project Information

- **Project Name:** Khmer Word Mahjong
- **Repository:** worldtilepuzzle
- **Project Type:** Final Year Group Project
- **Course:** IT Project Management
- **Academic Year:** 2026–2027
- **Semester:** 1
- **Platform:** Mobile application (players) + web admin page

---

## 🌱 Project Vision

To make Khmer language learning more accessible and enjoyable through interactive technology while encouraging the younger generation to appreciate and preserve the Khmer language.

---

## 🛠️ Tech Stack

| Part | Who uses it | Tech | Folder | Dev URL |
|---|---|---|---|---|
| Mobile app | Players | Flutter (Dart) + GetX + Dio | `mobile/` | Android emulator / phone |
| Admin web | Admins (manage words, levels, users) | Vue 3 + Vite + Vue Router + Pinia + Axios (TypeScript) | `admin/` | http://localhost:5173 |
| Backend API | Both apps | NestJS + TypeORM (TypeScript) | `backend/` | http://localhost:3000/api |
| Database | Backend | PostgreSQL 17 (Docker) | `docker-compose.yml` | localhost:5432 |

```
mobile (Flutter) ─┐
                  ├──> backend (NestJS, /api) ──> PostgreSQL
admin  (Vue)    ──┘
```

---

## 🚀 Getting Started (Developers)

### Requirements

- Node.js 22 (version in `.nvmrc`; Vue tooling needs **22.18+**)
- Flutter 3.38+ (stable) with Android Studio + an Android emulator (`flutter doctor` should show no errors for Android)
- Docker Desktop (for PostgreSQL)
- Git

You only need the tools for the part you work on, plus the backend and database to test against.

### First-time setup

```bash
# 1. Start PostgreSQL
docker compose up -d

# 2. Backend
cd backend
cp .env.example .env      # then edit values if needed
npm install

# 3. Admin web
cd ../admin
npm install

# 4. Mobile app
cd ../mobile
flutter pub get
```

### Run the project

```bash
docker compose up -d                 # database
cd backend && npm run start:dev      # API on :3000
cd admin   && npm run dev            # admin web on :5173
cd mobile  && flutter run            # mobile app (start an emulator first)
```

Both apps show **Backend connected ✅** and **Database: connected ✅** on the home screen when everything works.

### How the apps talk to the backend

- Every backend route starts with `/api` (set in `backend/src/main.ts`).
- Health check: `GET /api/health` returns `{ "status": "ok", "database": "connected" }`.

**Admin (Vue)**
- Calls `/api/...` through the shared Axios instance in `admin/src/services/api.ts`.
- In development, Vite forwards `/api` to `http://localhost:3000` (proxy in `admin/vite.config.ts`).
- CORS in the backend allows `FRONTEND_URL` (default `http://localhost:5173`, the admin web).

**Mobile (Flutter)**
- Built with **GetX** (routes, state, dependency injection) and **Dio**. Folder layout: [mobile/README.md](mobile/README.md).
- All backend calls go through one Dio client in `mobile/lib/app/data/providers/api_provider.dart`.
- The JWT token is kept in secure storage (`mobile/lib/app/service/storage_service.dart`) and sent with every request.
- The base URL (`ApiProvider.baseUrl`):
  - Android emulator: `http://10.0.2.2:3000/api` (the emulator's name for your computer's localhost)
  - iOS simulator: `http://localhost:3000/api`
  - Real phone on the same Wi-Fi: use your computer's IP, e.g.
    `flutter run --dart-define=API_URL=http://192.168.1.20:3000/api`
- Plain `http://` is allowed only in debug builds (Android) and for local network (iOS).

### Database

- Connection settings are in `backend/.env` (`DB_HOST`, `DB_PORT`, `DB_USERNAME`, `DB_PASSWORD`, `DB_NAME`).
- TypeORM `synchronize` is **off**. Change the schema with migrations so everyone's database stays the same.
- Never commit `.env`. Only `.env.example` goes in Git.

---

## 🤝 Team Workflow

- `main`: stable code only
- `dev`: integration branch
- `feature/<name>`: one branch per feature, merged into `dev` by pull request after review

Full rules are in [CONTRIBUTING.md](CONTRIBUTING.md). The schedule and task owners are in [PLAN.md](PLAN.md).

---

*Made with ❤️ to promote Khmer language learning through technology.*