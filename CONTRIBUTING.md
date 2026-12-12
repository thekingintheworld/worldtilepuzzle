# Contributing to World Tile Puzzle

Read this before you start working on the project.

## Branches

```
main         ← stable code only. Only the project lead merges into it.
 └── dev     ← integration branch. All pull requests go here.
      ├── feature/<name>
      ├── fix/<name>
      └── chore/<name>
```

- **Never push directly to `main` or `dev`.** Always use a pull request.
- One branch per task. Delete it after it is merged.

### Branch names

| Prefix | Use for | Example |
|---|---|---|
| `feature/` | New feature | `feature/tile-board` |
| `fix/` | Bug fix | `fix/login-error` |
| `chore/` | Setup, cleanup, docs | `chore/update-readme` |

## First-time setup

```bash
git clone https://github.com/thekingintheworld/worldtilepuzzle.git
cd worldtilepuzzle
git checkout dev
```

Then follow the **First-time setup** section in [README.md](README.md).

## Workflow for every task

```bash
# 1. Get the latest dev
git checkout dev
git pull origin dev

# 2. Create your branch
git checkout -b feature/your-task-name

# 3. Work, then commit
git add .
git commit -m "feat: short description of what you did"

# 4. Push your branch
git push -u origin feature/your-task-name
```

5. On GitHub, open a **Pull Request** from your branch into **`dev`**.
6. Fill in the PR checklist and link the issue (`Closes #12`).
7. Wait for a review. Fix any comments by pushing more commits to the same branch.
8. After approval, the PR is merged and the branch is deleted.

### If `dev` changed while you were working

```bash
git checkout dev
git pull origin dev
git checkout feature/your-task-name
git merge dev
# fix any conflicts, then:
git add .
git commit
git push
```

Ask the project lead for help if you get stuck on a conflict.

## Commit messages

Format: `type: short description`

| Type | When |
|---|---|
| `feat` | New feature |
| `fix` | Bug fix |
| `chore` | Setup, config, cleanup |
| `docs` | Documentation only |
| `refactor` | Code change that doesn't change behaviour |
| `test` | Adding or fixing tests |

Examples: `feat: add leaderboard page`, `fix: score not saving after level complete`.

## Rules

**Always**

- Pull `dev` before starting new work.
- Make sure the app runs before opening a PR.
- Mobile (Flutter) changes: run `flutter analyze` and `flutter test` in `mobile/`.
- Admin (Vue) changes: run `npm run type-check` in `admin/`.
- Keep PRs small and focused on one task.
- Link the GitHub issue you are working on.

**Never**

- Commit `.env` files, passwords or secrets (only `.env.example`).
- Commit `node_modules/`, `dist/`, or Flutter `build/` / `.dart_tool/`.
- Push to `main` or `dev` directly.
- Change the database schema without a migration (TypeORM `synchronize` is off).

## Tasks

All tasks are GitHub **Issues** on the project board. Pick an issue assigned to you, move it to **In progress**, and move it to **Review** when your PR is open.

## Releases (project lead)

When `dev` is stable for a milestone, the lead merges `dev` → `main` and tags it (`v0.1.0`, `v0.2.0`, ...).
