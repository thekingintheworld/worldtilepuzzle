# Project plan: Word Tile Puzzle

CoreFive · Final Year Project Team · IT Project Management (I5, 2026-2027 Semester 1)

Keep this file at the root of the repository (or in `docs/`) and update it every week: the weekly progress check compares it with the code. Tick a task when it is done (`- [x]`), and change the dates, the owners and the tasks when the plan changes; write why under "Changes to the plan".

## Team

| Member | Role | Area |
|---|---|---|
| SOEURY SREYNO | Project manager | Mobile app (screens & UI) |
| SOEUN SEREYVATH | Developer, technical lead | Mobile app (game engine + progress screens) |
| SOPHAL MENGCHHIV | Developer | Admin web |
| THOU THEARO | Developer | Backend + game content |
| THOUNG SOKET | Developer | Backend |

| Area | Tech | Folder | Owners |
|---|---|---|---|
| Mobile app (players) | Flutter + GetX | `mobile/` | SOEUN SEREYVATH, SOEURY SREYNO |
| Admin web (words & levels) | Vue 3 | `admin/` | SOPHAL MENGCHHIV |
| Backend API + database | NestJS + PostgreSQL | `backend/` | THOUNG SOKET, THOU THEARO |
| Game content (words & levels) | data / seed files | `backend/` seeds | THOU THEARO, THOUNG SOKET |

Game rules and features are described in [GAME_LOGIC.md](GAME_LOGIC.md). Each task below is one `feature/` branch and one pull request into `dev` (see [CONTRIBUTING.md](CONTRIBUTING.md)).

## Milestones

| Milestone | Date |
|---|---|
| Proposal approved | 2026-11-13 |
| Sprint 1 Design Review | 2026-11-30 |
| Sprint 2 Completion Milestone | 2027-01-08 |
| Sprint 3 Review Milestone | 2027-01-14 |
| Release | 2027-01-20 |
| Final presentation | 2027-01-27 |

## 1. Start (weeks 1–2, 2026-11-06 to 2026-11-13)

- [x] Meet up, pick roles, set up code folder & task board · 2026-11-06 to 2026-11-10 · SOEURY SREYNO, SOEUN SEREYVATH, SOPHAL MENGCHHIV, THOU THEARO, THOUNG SOKET
- [x] Define Project Scope & Requirements · 2026-11-11 to 2026-11-13 · SOEURY SREYNO, SOEUN SEREYVATH
- [x] Research Similar Word Puzzle Games · 2026-11-06 · THOU THEARO
- [x] Identify Game Rules & Features · 2026-11-06 · SOPHAL MENGCHHIV
- [x] **Milestone: Proposal approved** · 2026-11-13

## 2. Sprint 1: Design & Preparation (weeks 3–6, 2026-11-17 to 2026-12-12)

- [x] UI/UX Design & Wireframes · 2026-11-17 to 2026-11-26 · SOEURY SREYNO, THOUNG SOKET
- [x] Design Game Interface & Layout · 2026-11-27 to 2026-11-30 · SOEURY SREYNO, THOUNG SOKET
- [x] **Milestone: Sprint 1 Design Review** · 2026-11-30
- [x] Design Game Flow & System Architecture ([GAME_LOGIC.md](GAME_LOGIC.md)) · 2026-12-01 to 2026-12-12 · SOPHAL MENGCHHIV
- [x] Set Up Development Environment (Flutter mobile + Vue admin + NestJS + PostgreSQL, branch protection, team workflow) · 2026-12-10 to 2026-12-12 · SOEUN SEREYVATH

## 3. Before Sprint 2 (week 7, 2026-12-14 to 2026-12-20)

Light week (other school project). Only small setup so everyone can start on 12-21.

- [ ] Clone the repo and run all three apps locally (see README) · 2026-12-14 to 2026-12-20 · SOEURY SREYNO, SOPHAL MENGCHHIV, THOU THEARO, THOUNG SOKET
- [x] Update GAME_LOGIC.md Parts 7–12 for Flutter/Dart and the 3 roles (where code lives, guest vs user progress) · 2026-12-14 to 2026-12-20 · SOEUN SEREYVATH

## 4. Sprint 2: Core Game (weeks 8–10, 2026-12-21 to 2027-01-08)

Goal: a real, playable game for levels 1–4 (layers, traps, combos, hints, shuffle, stars), words and levels in the database, login with roles in the backend, and an admin page for words.

**Roles**

| Role | Where | Can do |
|---|---|---|
| Guest | Mobile | Play without an account. Progress is saved on this phone only (lost if the app is deleted). Can view the leaderboard but is not on it. |
| User | Mobile | Register / log in with **email or phone number** + password. Progress (stars, best scores, words learned) is saved on the server. On the **first** login, the guest progress from that moment is copied into the account. Appears on the leaderboard. |
| Admin | Admin web | Log in, manage words, levels and users. |

**Mobile – game engine (SOEUN SEREYVATH)**
- [x] Khmer text, dictionary and open-tile rules (`khmer.dart`, `dictionary.dart`, `board.dart`) + unit tests · 2026-12-21 to 2026-12-26 · SOEUN SEREYVATH
- [x] Board generator (always solvable, seeded random) and scoring (points, combo, stars, missions) + unit tests · 2026-12-27 to 2027-01-01 · SOEUN SEREYVATH
- [x] M1 Splash screen (Kbach frame, Khmer tiles, gold loading bar, opens Home) + widget tests · 2026-12-26 to 2026-12-27 · SOEUN SEREYVATH
- [x] Game engine: tap, hint, shuffle, timer, pause, win / no moves / time's up · 2027-01-02 to 2027-01-05 · SOEUN SEREYVATH
- [x] Session progress (stars, best score, unlocking, words learned; saved on the phone, guests too) + Level Select screen · 2027-01-06 to 2027-01-08 · SOEUN SEREYVATH

**Mobile – screens & UI (SOEURY SREYNO)**
- [ ] Khmer font (Kantumruy Pro), app theme, Tile and Board widgets (layers, open/locked, selected), tested with the 6-tile board from GAME_LOGIC Part 3 · 2026-12-21 to 2026-12-28 · SOEURY SREYNO
- [x] Play screen: header (score, timer, pairs), hint/shuffle/pause buttons, match feedback card · 2026-12-29 to 2027-01-03 · SOEUN SEREYVATH
- [x] Overlays: Pause, Level Complete, No Moves Left, Time's Up · 2027-01-04 to 2027-01-06 · SOEUN SEREYVATH
- [x] Home screen + navigation (Home → Level Select → Play) · 2027-01-06 to 2027-01-08 · SOEUN SEREYVATH

**Backend (THOUNG SOKET, THOU THEARO)**
- [ ] Migration setup (`data-source.ts`, `migration:run`, seed script) · 2026-12-21 to 2026-12-22 · THOUNG SOKET
- [ ] Auth: users table (email or phone, password hash, role `admin` / `user`), register, login with email or phone, JWT, role guard, seed one admin account · 2026-12-23 to 2026-12-30 · THOUNG SOKET
- [ ] Progress API: save / load a user's stars, best scores and words learned; import guest progress on first login; users list for admin; leaderboard endpoint (top users by stars, then score) · 2027-01-02 to 2027-01-08 · THOUNG SOKET
- [ ] Prepare Characters, Words & Game Data: ~120 Khmer words (word, 2 pieces, meaning, romanization, tier), groups that share pieces · 2026-12-21 to 2026-12-27 · THOU THEARO
- [ ] Words module: entity, migration, seed, `GET /api/words` + admin add/edit/delete endpoints · 2026-12-28 to 2027-01-02 · THOU THEARO
- [ ] Levels module: entity (JSON columns), migration, `GET /api/levels`, `GET /api/levels/:id`, seed levels 1–4 · 2027-01-03 to 2027-01-08 · THOU THEARO

**Admin web (SOPHAL MENGCHHIV)**
- [ ] Admin layout (sidebar, routing) + Words page UI (table, search, add/edit/delete form) with sample data · 2026-12-21 to 2026-12-31 · SOPHAL MENGCHHIV
- [ ] Login page + protect admin routes (admin role only) · 2027-01-02 to 2027-01-04 · SOPHAL MENGCHHIV
- [ ] Connect Words page to the API · 2027-01-04 to 2027-01-08 · SOPHAL MENGCHHIV

- [ ] **Milestone: Sprint 2 Completion Milestone** · 2027-01-08

## 5. Sprint 3: Full Game & Integration (weeks 10–11, 2027-01-08 to 2027-01-14)

Goal: every feature in GAME_LOGIC.md, all 12 levels, user accounts working on mobile, and mobile + admin + backend connected.

**Mobile**
- [x] Special tiles (gold, clock, ice) and fog · 2027-01-08 to 2027-01-11 · SOEUN SEREYVATH
- [x] Vocabulary screen (learned words, meanings, favourites) + Profile screen (ranks, achievements) · 2027-01-11 to 2027-01-13 · SOEUN SEREYVATH
- [x] Daily Challenge + Quick Play · 2027-01-13 to 2027-01-14 · SOEUN SEREYVATH
- [ ] Missions on level cards + review question on Level Complete · 2027-01-08 to 2027-01-10 · SOEURY SREYNO
- [x] Settings + How to Play screens · 2027-01-10 to 2027-01-12 · SOEUN SEREYVATH
- [x] Improve Game UI & User Experience (onboarding, first-time tips for special tiles) · 2027-01-12 to 2027-01-14 · SOEUN SEREYVATH
- [ ] Login / Register screens (email or phone), "Play as guest" button, keep the token in secure storage, log out · 2027-01-08 to 2027-01-10 · THOUNG SOKET
- [ ] Load words and levels from the API (bundled data as fallback); save progress to the server for users; send guest progress on first login · 2027-01-10 to 2027-01-12 · THOUNG SOKET
- [x] Leaderboard screen (top players, your own rank highlighted, "log in to join" for guests) · 2027-01-10 to 2027-01-12 · SOEUN SEREYVATH
- [ ] Add Sound Effects & Animations · 2027-01-12 to 2027-01-14 · THOU THEARO

**Backend**
- [ ] Level configs 5–12 (words, layouts, specials, missions, unlock rules) + seed · 2027-01-08 to 2027-01-10 · THOU THEARO
- [ ] Levels admin endpoints (create/edit/delete) · 2027-01-08 to 2027-01-10 · THOU THEARO
- [ ] Integrate All Game Components: run mobile + admin + backend together, fix API mismatches · 2027-01-12 to 2027-01-14 · THOUNG SOKET, SOEUN SEREYVATH

**Admin web**
- [ ] Levels page (list, create/edit: pick words, time, hints, specials, missions) · 2027-01-08 to 2027-01-12 · SOPHAL MENGCHHIV
- [ ] Users page (list players, see their progress) + dashboard counts (words, levels, users) · 2027-01-12 to 2027-01-14 · SOPHAL MENGCHHIV

- [ ] **Milestone: Sprint 3 Review Milestone** · 2027-01-14

## 6. Testing and release (weeks 11–12, 2027-01-14 to 2027-01-20)

- [ ] Perform Game Functionality Testing (GAME_LOGIC checklist, 500+ random boards per level all solvable) · 2027-01-14 to 2027-01-15 · THOUNG SOKET
- [ ] Check every Khmer word split and meaning · 2027-01-14 to 2027-01-15 · THOU THEARO
- [ ] Conduct Final User Testing · 2027-01-14 to 2027-01-15 · SOEURY SREYNO
- [ ] Fix Bugs & Improve Performance · 2027-01-15 to 2027-01-20 · SOEUN SEREYVATH, SOPHAL MENGCHHIV, THOU THEARO
- [ ] Release build: Android APK + admin and backend demo setup · 2027-01-19 to 2027-01-20 · SOEUN SEREYVATH
- [ ] User guide · 2027-01-19 to 2027-01-20 · SOEURY SREYNO
- [ ] **Milestone: Release** · 2027-01-20

## 7. Closing (weeks 12–13, 2027-01-21 to 2027-01-27)

- [ ] Final report · 2027-01-21 to 2027-01-26 · THOUNG SOKET
- [ ] Slides and rehearsal · 2027-01-21 to 2027-01-27 · SOEURY SREYNO, SOEUN SEREYVATH, SOPHAL MENGCHHIV, THOU THEARO, THOUNG SOKET
- [ ] **Milestone: Final presentation** · 2027-01-27

## Future plan (not in this semester)

- OTP check for phone number login (SMS code)
- Email verification for email login

## Risks

| Risk | Chance | Impact | What we do |
|---|---|---|---|
| A member is ill or leaves the team | Medium | High | Two members know each part; the code is pushed every day |
| The features take longer than planned | High | Medium | Core game first (Sprint 2); special tiles, daily challenge and achievements come after, on top of a working game |
| Another school project at the same time | High | Medium | Week 7 is kept light; tasks are small (one branch each) so work can continue in short sessions |
| Mobile has the most work for 2 people | Medium | High | Game rules are plain Dart with no UI, so a backend member can help write or test them |
| Wrong Khmer word splits break matching | Medium | High | Unit test checks every word; THOU THEARO reviews all words before release |
| The demo server or a service we use is down | Low | High | The mobile app keeps bundled words and levels, so a local demo still works |

## Changes to the plan

| Date | Change | Why |
|---|---|---|
| 2026-11-02 | First plan | |
| 2026-12-10 | Player app is now a Flutter mobile app (`mobile/`); the Vue app becomes the admin web page (`admin/`, was `frontend/`). Backend stays NestJS. | Teacher chose a mobile app with Flutter + NestJS; admin page stays web and can use Vue |
| 2026-12-12 | Ticked finished tasks (scope, proposal, interface design, design review, game flow & architecture). Set Up Development Environment done early (12-10 to 12-12). | These were finished but not ticked |
| 2026-12-12 | Split the team by area (mobile / backend / admin) and replaced the general Sprint 2–3 tasks with concrete tasks per area, based on GAME_LOGIC.md. Words & game data moved to the backend team. Week 7 kept light. | Tasks were too general and did not match the new stack; team also has another school project |
| 2026-12-12 | Added 3 roles: guest (plays, nothing saved), user (email or phone login, progress saved on the server, guest progress kept on first login), admin (admin web). New tasks: auth, progress API, mobile login/register, admin users page. Backend login moved earlier so the admin login page does not wait. | Team decided players can have accounts |
| 2026-12-12 | Added a leaderboard for users (backend endpoint: THOUNG SOKET, mobile screen: THOU THEARO). | Makes the game more interesting and gives players a reason to create an account |
| 2026-12-26 | Added the M1 Splash screen task (SOEUN SEREYVATH). Mobile screens are built first with bundled data, so they do not wait for the backend. | Splash had no owner in the plan; teacher asked the team to finish the mobile screens and gameplay faster |
| 2026-12-26 | Ticked the two engine tasks (done in PR #6 and PR #7). Built the M5 Level Select, M11 Vocabulary, M12 Profile and M14 Daily / Quick Play screens with bundled levels 1–12 and sample words + a demo player, plus the shared bottom navigation. Their tasks stay open until the Play buttons and saved progress work. | Teacher asked for the mobile screens first, without waiting for the backend |
| 2026-12-26 | Game engine done early (`engine.dart`, `game_factory.dart`) with special tiles and fog, so every level 1–12 is playable with the sample words. Play screen, overlays (Pause, Level Complete with review question, No Moves Left, Time's Up) and Home moved from SOEURY SREYNO to SOEUN SEREYVATH and are done; SOEURY SREYNO keeps the font + theme task. Also built the M2 How to Play and M3 Login / Register screens (UI only, no backend yet): the token, secure storage and API parts of THOUNG SOKET's task and the first-time tips of SOEURY SREYNO's task are still open. Finished rounds are recorded in memory (saving on the phone is still the Session progress task). | Teacher asked for all mobile screens and gameplay to work for the demo; teammates had not started yet |
| 2026-12-26 | Built the last 3 mobile screens: M13 Leaderboard (sample players until THOUNG SOKET's leaderboard endpoint), M15 Settings (kept in memory) and M16 How to Play + first-time special tile tips in the game. Moved those tasks from SOEURY SREYNO and THOU THEARO to SOEUN SEREYVATH. All 16 mobile screens are now built. | Teacher asked for every screen to work for the client demo |
| 2026-12-29 | Session progress done: stars, best scores, words, favourites, daily streak, settings, seen tips and who is logged in are saved on the phone (`shared_preferences`), for guests too. Also ticked GAME_LOGIC.md Parts 7–12 (done 12-19), Vocabulary + Profile and Daily + Quick Play (built 12-26, now playable and saved). Users still get server saving later (THOUNG SOKET). | Team decided players must not lose their progress when the app closes |
| 2026-12-29 | Draft word list by SOEUN SEREYVATH: 208 words (`mobile/lib/app/data/content/words.dart`) for levels 1–12 (13–20 words per level, tier by level group), spelling checked against the Chuon Nath dictionary. Replaces the 12 sample words. THOU THEARO's word task stays open to review the meanings / romanization and add more. Also fixed a game engine bug found with the new words: a match could leave the last 2 tiles stacked on each other, so the round could never be finished; the engine now refuses that match ("needed elsewhere"). | The game needed real words for the demo; the word task was late |
