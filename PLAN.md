# Project plan: Word Tile Puzzle

CoreFive · Final Year Project Team · IT Project Management (I5, 2026-2027 Semester 1)

Keep this file at the root of the repository (or in `docs/`) and update it every week: the weekly progress check compares it with the code. Tick a task when it is done (`- [x]`), and change the dates, the owners and the tasks when the plan changes; write why under "Changes to the plan".

## Team

| Member | Role |
|---|---|
| SOEURY SREYNO | Project manager |
| SOEUN SEREYVATH | Developer |
| SOPHAL MENGCHHIV | Developer |
| THOU THEARO | Developer |
| THOUNG SOKET | Developer |

## Milestones

| Milestone | Date |
|---|---|
| Proposal approved | 2026-11-06 |
| Design reviewed | 2026-11-17 |
| Sprint 1 review | 2026-12-04 |
| Midterm demo | 2026-12-18 |
| Sprint 3 review | 2027-01-05 |
| Release | 2027-01-20 |
| Final presentation | 2027-01-27 |

## 1. Start (week 1, 2026-11-02 to 2026-11-06)

- [ ] Kick-off: roles, repository, task board · 2026-11-02 to 2026-11-03 · SOEURY SREYNO, SOEUN SEREYVATH, SOPHAL MENGCHHIV, THOU THEARO, THOUNG SOKET
- [ ] Define Project Scope & Requirements · 2026-11-04 to 2026-11-06 · SOEURY SREYNO
- [ ] Research Similar Word Puzzle Games
- [ ] Identify Game Rules & Features
- [ ] **Milestone: Proposal approved** · 2026-11-06

## 2. Design (weeks 2–3, 2026-11-10 to 2026-11-17)

- [ ] UI/UX Design & Wireframes · 2026-11-10 to 2026-11-17 · SOEUN SEREYVATH
- [ ] Design Game Interface & Layout · 2026-11-10 to 2026-11-17 · SOPHAL MENGCHHIV
- [ ] Design Game Flow & System Architecture · 2026-11-10 to 2026-11-12 · THOU THEARO
- [ ] Prepare Characters, Words & Game Data
- [ ] **Milestone: Design reviewed** · 2026-11-17

## 3. Sprint 1: Game Development (weeks 3–5, 2026-11-18 to 2026-12-04)

- [ ] Set Up Development Environment · 2026-11-18 · THOUNG SOKET
- [ ] Develop Main Game Interface · 2026-11-19 to 2026-12-04 · SOEURY SREYNO
- [ ] Implement Character Tile Generation · 2026-11-19 to 2026-12-04 · SOEUN SEREYVATH
- [ ] Implement Word Matching Logic
- [ ] Implement Tile Removal Mechanism
- [ ] Implement Game Rules & Win Condition
- [ ] Implement Score & Game Progress
- [ ] **Milestone: Sprint 1 review** · 2026-12-04

## 4. Sprint 2: Integration & Improvement (weeks 6–7, 2026-12-07 to 2026-12-18)

- [ ] Integrate All Game Components · 2026-12-07 to 2026-12-18 · SOPHAL MENGCHHIV
- [ ] Improve Game UI & User Experience · 2026-12-07 to 2026-12-18 · THOU THEARO
- [ ] Add Sound Effects & Animations
- [ ] **Milestone: Midterm demo** · 2026-12-18

## 5. Sprint 3 (weeks 8–10, 2026-12-21 to 2027-01-05)

- [ ] Remaining use cases · 2026-12-21 to 2027-01-05 · THOUNG SOKET
- [ ] Search, reports and polish · 2026-12-21 to 2027-01-05 · SOEURY SREYNO
- [ ] **Milestone: Sprint 3 review** · 2027-01-05

## 6. Testing and release (weeks 10–12, 2027-01-06 to 2027-01-20)

- [ ] Perform Game Functionality Testing · 2027-01-06 to 2027-01-20 · SOEUN SEREYVATH
- [ ] Fix Bugs & Improve Performance · 2027-01-06 to 2027-01-13 · SOPHAL MENGCHHIV
- [ ] Conduct Final User Testing
- [ ] User guide · 2027-01-06 to 2027-01-13 · THOU THEARO
- [ ] **Milestone: Release** · 2027-01-20

## 7. Closing (weeks 12–13, 2027-01-21 to 2027-01-27)

- [ ] Final report · 2027-01-21 to 2027-01-27 · THOUNG SOKET
- [ ] Slides and rehearsal · 2027-01-21 to 2027-01-27 · SOEURY SREYNO
- [ ] **Milestone: Final presentation** · 2027-01-27

## Risks

| Risk | Chance | Impact | What we do |
|---|---|---|---|
| A member is ill or leaves the team | Medium | High | Two members know each part; the code is pushed every day |
| The features take longer than planned | High | Medium | Core use cases first; the rest moves to Sprint 3 |
| The demo server or a service we use is down | Low | High | A local demo is ready too |

## Changes to the plan

| Date | Change | Why |
|---|---|---|
| 2026-11-02 | First plan | |
| 2026-12-10 | Player app is now a Flutter mobile app (`mobile/`); the Vue app becomes the admin web page (`admin/`, was `frontend/`). Backend stays NestJS. | Teacher chose a mobile app with Flutter + NestJS; admin page stays web and can use Vue |
