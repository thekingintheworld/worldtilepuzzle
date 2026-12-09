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
- **Platform:** Mobile Application

---

## 🌱 Project Vision

To make Khmer language learning more accessible and enjoyable through interactive technology while encouraging the younger generation to appreciate and preserve the Khmer language.

---

## 🛠️ Tech Stack

| Part | Tech | Folder | Dev URL |
|---|---|---|---|
| Frontend | Vue 3 + Vite + Vue Router + Pinia + Axios (TypeScript) | `frontend/` | http://localhost:5173 |
| Backend | NestJS + TypeORM (TypeScript) | `backend/` | http://localhost:3000/api |
| Database | PostgreSQL 17 (Docker) | `docker-compose.yml` | localhost:5432 |

---

## 🚀 Getting Started (Developers)

### Requirements

- Node.js 22 (version in `.nvmrc`; Vue tooling needs **22.18+**)
- Docker Desktop (for PostgreSQL)
- Git

### First-time setup

```bash
# 1. Start PostgreSQL
docker compose up -d

# 2. Backend
cd backend
cp .env.example .env      # then edit values if needed
npm install

# 3. Frontend
cd ../frontend
npm install
```

### Run the project (3 terminals)

```bash
docker compose up -d                 # database
cd backend  && npm run start:dev     # API on :3000
cd frontend && npm run dev           # web on :5173
```

Open http://localhost:5173. The home page should show **Backend connected ✅** and **Database: connected ✅**.

### How frontend and backend talk

- Every backend route starts with `/api` (set in `backend/src/main.ts`).
- The frontend calls `/api/...` through the shared Axios instance in `frontend/src/services/api.ts`.
- In development, Vite forwards `/api` to `http://localhost:3000` (proxy in `frontend/vite.config.ts`).
- CORS in the backend allows `FRONTEND_URL` (default `http://localhost:5173`).
- Health check: `GET /api/health` returns `{ "status": "ok", "database": "connected" }`.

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