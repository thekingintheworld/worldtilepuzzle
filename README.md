# World Tile Puzzle

A web puzzle game.

| Part | Tech | Folder | Dev URL |
|---|---|---|---|
| Frontend | Vue 3 + Vite + Vue Router + Pinia + Axios (TypeScript) | `frontend/` | http://localhost:5173 |
| Backend | NestJS + TypeORM (TypeScript) | `backend/` | http://localhost:3000/api |
| Database | PostgreSQL 17 (Docker) | `docker-compose.yml` | localhost:5432 |

## Requirements

- Node.js 22 (version in `.nvmrc`; Vue tooling needs **22.18+**)
- Docker Desktop (for PostgreSQL)
- Git

## First-time setup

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

## Run the project (3 terminals)

```bash
docker compose up -d                 # database
cd backend  && npm run start:dev     # API on :3000
cd frontend && npm run dev           # web on :5173
```

Open http://localhost:5173. The home page should show:

- **Backend connected ✅**
- **Database: connected ✅**

## How frontend and backend talk

- Every backend route starts with `/api` (set in `backend/src/main.ts`).
- The frontend calls `/api/...` through the shared Axios instance in `frontend/src/services/api.ts`.
- In development, Vite forwards `/api` to `http://localhost:3000` (proxy in `frontend/vite.config.ts`).
- CORS in the backend allows `FRONTEND_URL` (default `http://localhost:5173`).
- Health check: `GET /api/health` returns `{ "status": "ok", "database": "connected" }`.

## Database

- Connection settings are in `backend/.env` (`DB_HOST`, `DB_PORT`, `DB_USERNAME`, `DB_PASSWORD`, `DB_NAME`).
- TypeORM `synchronize` is **off**. Change the schema with migrations so everyone's database stays the same.
- Never commit `.env`. Only `.env.example` goes in Git.

## Team workflow

- `main`: stable code only
- `dev`: integration branch
- `feature/<name>`: one branch per feature, merged into `dev` by pull request after review

Full rules are in [CONTRIBUTING.md](CONTRIBUTING.md).
