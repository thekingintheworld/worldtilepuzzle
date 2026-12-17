# Word Tile Puzzle: How the Game Works

Team CoreFive, Institute of Technology of Cambodia
IT Project Management, I5, Semester 1 (2026–2027)
Written for task T40, "Identify Game Rules & Features"
Last updated: 12 December 2026

Suggested place in the repo: `docs/GAME_LOGIC.md`

---

## Before you start

This document explains our game from top to bottom. The first half is written so that anyone can follow it, even someone who has never seen the project: a classmate, a teacher, a younger student. Read Parts 1 to 6 and you'll know how to play and why the game stays interesting after the first few levels.

The second half (Parts 7 to 12) is for us, the people building it. It explains where each piece of logic lives in our repo (Vue 3 + Pinia on the frontend, NestJS + PostgreSQL on the backend), what the data looks like, and the small algorithms that keep the game fair.

---

## Part 1. What is this game?

You have probably seen Mahjong Solitaire. A pile of tiles is stacked into a shape, and you remove matching tiles two at a time until the pile is gone.

Word Tile Puzzle works the same way with one twist. In normal Mahjong you match two identical pictures. In our game you match **two pieces of a Khmer word**. Each tile shows part of a word: a syllable, a consonant, a subscript consonant (ជើង), or a vowel ending. When you pick two tiles that join into a real Khmer word, both tiles leave the board, and you learn that word and its meaning.

- `សា` + `លា` makes **សាលា** (school)
- `ប្រ` + `មូល` makes **ប្រមូល** (to collect)
- `ក` + `◌ាត់` makes **កាត់** (to cut)

We made it for pupils, students and anyone learning Khmer. Every word you match is saved in your own collection so you can review it later.

---

## Part 2. How to play

### The short version

1. Find tiles you're allowed to touch. They're bright; locked tiles are grey.
2. Tap one tile, then another.
3. If the two pieces make a real Khmer word, both tiles disappear.
4. Clear every tile before the clock runs out to win.

### Which tiles can I touch?

Tiles are stacked in layers like bricks. A tile is **open** only when both of these are true:

- **Nothing is sitting on top of it.** If another tile rests on it, even partly, it's locked.
- **At least one side is free.** Picture sliding the tile out sideways. If tiles press against both its left and right sides, it can't slide out. If one side is clear, it can.

Open tiles are bright white or blue. Locked tiles are grey, and tapping one just makes it wiggle. Removing tiles frees up the ones underneath and beside them, so the real skill is choosing which pair to take first.

### Does the order I tap in matter?

No. `មូល` then `ប្រ` still gives **ប្រមូល**. The game checks both ways.

### What about tiles with a dotted circle?

Some pieces can't stand alone in Khmer: vowel endings like `◌ាប់` and subscript consonants like `◌្រ`. The dotted circle `◌` tells you something goes in front of it, so these tiles always form the end of a word. The circle is only for display. It's never part of the word itself.

### What happens when I pick two tiles?

**A real word.** A green card shows the word, how to say it, its English meaning and the points you earned. Both tiles disappear and the word joins your Vocabulary collection.

**Not a word.** A red card shows the two pieces you tried. Nothing is removed, but you lose 3 seconds from the clock and your combo resets. That small cost is there to stop people tapping randomly until something works.

**A real word that would ruin the board.** Rare, but possible. Sometimes two pieces make a real word, but using them together would leave tiles that can never be paired again. The game tells you: "That's a real word! But these tiles are needed elsewhere. Try a different partner." Nothing is removed and nothing is lost.

### Help when you're stuck

- **Hint** (usually 3 per level). Lights up two tiles that make a word. Costs 20 points, and it can cost you a star (see Part 4).
- **Shuffle** (usually 2 per level). Re-deals the writing on the remaining tiles. The tiles stay in place. The game makes sure the new deal can still be finished.
- **Pause.** Stops the clock. From the pause menu you can resume, restart, open settings or exit.

On a computer: **H** for hint, **R** to shuffle, **Esc** to pause.

### How a level ends

| What happened | Screen | What you can do |
|---|---|---|
| Every tile cleared | **Level Complete!** Score, time used, words learned, stars, a quick review question | Next level, or replay |
| No open tiles can make a word | **No Moves Left** | Shuffle (if any left), retry, or go home |
| The clock reached 00:00 | **Time's Up** | Retry, or go home |

Words you matched before losing still go into your collection. Losing a round never takes away what you learned.

---

## Part 3. A full example, step by step

A tiny board with six tiles:

```
Top layer:              [F]
Bottom layer:   [A] [B] [C] [D] [E]
```

Tile F sits on top of B and C, half on each.

| Tile | A | B | C | D | E | F |
|---|---|---|---|---|---|---|
| Shows | ប្រ | មូល | សា | លា | ប្រ | ◌ាប់ |

Three words are hidden here: **ប្រាប់**, **ប្រមូល** and **សាលា**.

**Which tiles are open at the start?**
F is on top with nothing beside it, so it's open. A is at the left end, so its left side is free and it's open. E is at the right end, so it's open too. B and C have F on top of them. D has C on its left and E on its right. Those three are locked.

So you can choose from A (ប្រ), E (ប្រ) and F (◌ាប់). Both A and E join with F to make **ប្រាប់**, and this is where your choice matters.

**Path 1: use E with F.** ប្រាប់ is removed. The row is now A B C D. A is open (left end) and D is open (right end). B and C are squeezed on both sides. The only open tiles are ប្រ and លា, and those don't make a word. **No Moves Left.**

**Path 2: use A with F.** ប្រាប់ is removed. The row is now B C D E. B is open (left end) and E is open (right end), and មូល + ប្រ makes **ប្រមូល**. Remove them. C and D are both open now, and សា + លា makes **សាលា**. **Board cleared!**

That's the whole game in miniature: look at what's open, think one step ahead, and choose the pair that frees up the next one.

---

## Part 4. Points and stars

### Points

| What you did | Points |
|---|---|
| Matched a word | 40 |
| Matched again within 5 seconds | 40 × combo (x2, then x3, never more than x3) |
| Used a gold tile in the match | Double the points for that match |
| Wrong pair | No points, combo resets, −3 seconds |
| Used a hint | −20 |
| Finished the level | +5 for every second left |
| Answered the review question correctly | +100 |
| Finished the Daily Challenge | +50 |

**Example.** You match a word (40). Three seconds later you match another (combo x2 = 80). You think for 8 seconds, so the combo is gone (40). You finish with 30 seconds left (30 × 5 = 150) and get the review question right (100).
Total: 40 + 80 + 40 + 150 + 100 = **410 points**.

### Stars and missions

Every level shows two **missions** on its card before you start, for example "Reach a x3 combo" and "Finish without using a hint". Stars work like this:

- **1 star** for clearing the level.
- **+1 star** for each mission you complete.

So 3 stars means you cleared the level and did both missions. Missions change from level to level (Part 6 lists them), so each level asks you to play a bit differently. The game always keeps your best result.

---

## Part 5. What keeps the game from getting boring

A matching game gets dull fast if every level feels the same. We use six ideas so that each level adds something new and the player has a reason to replay.

### 1. Words that share pieces (traps)

Many pieces fit more than one word. `ទឹក` goes with `ដោះ` (milk), `ស្អាត` (clean water) and `ភ្លៀង` (rainwater). `សា` can start **សាលា** or end **ភាសា**. `ឈើ` ends both **ផ្លែឈើ** and **ដើមឈើ**. Part 3 showed how this creates real choices: the "obvious" pair can block you later. Early levels have few shared pieces. Later levels pick word groups with many on purpose.

### 2. Special tiles, introduced one at a time

| Tile | What it does | First appears |
|---|---|---|
| **Gold tile** | A match that uses it scores double. Some missions ask for gold matches. | Level 5 |
| **Clock tile** | A match that uses it adds +10 seconds to the clock. | Level 6 |
| **Ice tile** | Frozen. You can't pick it until you've made 2 more valid matches anywhere on the board. Each match cracks the ice a little. | Level 7 |
| **Fog** | Locked tiles show "?" instead of their writing. You only see a piece once its tile opens, so you can't plan the whole board from the start. | Level 10 |

Each new tile gets a one-line tip the first time it appears ("Ice tiles melt after two matches!"). If the only possible moves are all stuck under ice, the ice melts straight away, so ice can never trap you.

### 3. Missions instead of fixed star rules

As Part 4 explained, the two missions change per level: finish fast, no hints, a big combo, few mistakes, or gold matches. A player who got 3 stars by rushing on Level 3 has to play carefully for Level 4's "1 wrong pair or fewer".

### 4. Every replay is a new board

Each level has a list of words and one or more board shapes, and a new board is built every time you play. The theme stays the same, but the board changes. Going back for a missing star is a fresh puzzle, not a memory test.

### 5. Wrong guesses cost time

The 3-second penalty is small, but it means a player who looks before tapping does better than one who taps everything.

### 6. Reasons to come back

- **Review question.** On the Level Complete screen: "What does សៀវភៅ mean?" with four choices, worth +100 points. It makes players read the meanings and not just match shapes.
- **Daily Challenge.** One board a day, the same for everyone, with a +50 bonus. Playing on days in a row builds a streak.
- **Quick Play.** A random board from words you've already unlocked, for a short round with no pressure.
- **Ranks.** You go up one rank every 12 words learned (Beginner → Syllable Spotter → Word Finder → Khmer Explorer → …).
- **Achievements.** First 25 Words, Word Collector (100 words), Speed Matcher (clear a board in under 60 seconds), On Fire (x3 combo), Flawless (no wrong pairs and no hints), Every Day (7-day streak), Star Master (all 36 stars).

---

## Part 6. The levels

There are 12 levels in three groups. Each level has 3 stars, so 36 in total.

| Lv | Title | Pairs | Layers | Clock | New idea | Missions |
|---|---|---|---|---|---|---|
| 1 | Daily Greetings | 4 | 1 | 2:00 | The side rule | 50% time left · no hints |
| 2 | School & Study | 5 | 1 | 2:00 | — | 50% time left · ≤ 2 wrong pairs |
| 3 | Food & Drink | 6 | 2 | 2:00 | Stacking, shared pieces | x2 combo · no hints |
| 4 | Home & Friends | 6 | 2 | 2:00 | More traps (`ប្រ` words) | ≤ 1 wrong pair · 40% time left |
| 5 | City & Travel | 10 | 2 | 3:00 | Gold tiles | 1 gold match · x2 combo |
| 6 | Technology | 10 | 2 | 2:30 | Clock tiles, shorter clock | 40% time left · 2 gold matches |
| 7 | Nature & Weather | 10 | 2 | 3:00 | Ice tiles, pairs placed far apart | x3 combo · ≤ 1 wrong pair |
| 8 | Culture & Arts | 12 | 3 | 3:00 | Three layers, more ice | 2 gold matches · no hints |
| 9 | Literature I | 12 | 3 | 4:00 | All special tiles mixed | 40% time left · x3 combo |
| 10 | Literature II | 14 | 3 | 4:00 | Fog | ≤ 2 wrong pairs · 2 gold matches |
| 11 | Literature III | 14 | 3 | 4:00 | Fog, only 1 shuffle | x3 combo · no hints |
| 12 | Master of Words | 16 | 3–4 | 4:30 | Everything, 2 hints, 1 shuffle | 30% time left · ≤ 1 wrong pair |

**Unlocking.** Level 1 is always open. Each level unlocks when you clear the one before it. Levels 9 to 12 also need **30 stars** in total, so players have to do some missions before the hardest levels open.

**Why this order.** The first two levels are flat, so new players learn the side rule without stacking. Each later level adds one idea, never two at once. By the time fog arrives in Level 10, the player already knows every other rule.

---

## Part 7. How this fits our repo

Our repo is a Vue 3 + Pinia frontend and a NestJS + TypeORM + PostgreSQL backend, connected through `/api`. Here is where each part of the game should live.

```
frontend/src/
  game/                 ← all game rules, plain TypeScript, no Vue imports
    types.ts            Tile, WordEntry, LevelConfig, Mission ...
    khmer.ts            normalize text, dotted-circle display
    dictionary.ts       findWord, pairUp, canAllBePaired
    board.ts            overlaps, isOpen, layout builder
    random.ts           seeded random, dailySeed
    generator.ts        build a board that can always be finished, special tiles
    scoring.ts          points, combo, missions, stars, ranks
    review.ts           the "what does this word mean?" question
    progress.ts         save data helpers, achievements
    engine.ts           GameEngine: one round (tap, hint, shuffle, tick, pause)
    index.ts            startLevel(), startDaily(), startQuickPlay()
  data/                 ← game content for the midterm (moves to the API later)
    words.ts  levels.ts  layouts.ts
  stores/
    game.ts             Pinia: holds the engine, runs the timer, exposes a snapshot
    progress.ts         Pinia: stars, vocabulary, settings; the only code touching localStorage
  components/           Tile.vue, Board.vue, MatchFeedback.vue, MissionList.vue ...
  views/                one per Stitch screen (list below)
  services/api.ts       already exists (Axios, baseURL /api)

backend/src/            ← Sprint 3
  words/                Word entity, GET /api/words
  levels/               Level entity, GET /api/levels, GET /api/levels/:id
```

**Why keep `game/` free of Vue?** So we can test the rules with plain unit tests, no browser needed, and so a bug in a component can't break the rules. Components only call store actions and read the snapshot.

### Routes (`frontend/src/router/index.ts`)

| Path | View | Stitch screen |
|---|---|---|
| `/intro` | IntroView | 02a–c Onboarding |
| `/` | HomeView | 03 Home / Desktop 01 |
| `/levels` | LevelSelectView | 04 / Desktop 03 |
| `/play/:level` | PlayView (level 1–12) | 05 / Desktop 02 |
| `/play/daily`, `/play/quick` | PlayView | 05 |
| `/words` | VocabularyView | 10 |
| `/profile` | ProfileView | 11 |
| `/settings` | SettingsView | 12 / Desktop 07 |
| `/how-to-play` | HowToPlayView | 13 / Desktop 08 |

Pause, Match Feedback, Level Complete, No Moves and Time's Up are **overlays inside PlayView**, not separate routes. That way the board stays underneath and the timer state isn't lost.

### Where the data lives (two steps)

**Midterm (18 Dec).** Words, levels and layouts are TypeScript files in `frontend/src/data/`. The game works with the backend switched off, which also covers the "local demo" item in our risk table.

**Sprint 3.** Words and levels move to PostgreSQL:
- `words` table: `id, word, part1, part2, meaning, roman, tier`
- `levels` table: the `LevelConfig` fields, with `words`, `layouts`, `specials` and `missions` as JSON columns

The frontend loads them through `api.get('/levels')` and keeps the bundled files as a fallback if the API is down. Layouts can stay in the frontend because they're code, not content. Player progress stays in the browser (guest mode, as the Settings design says), so we don't need accounts.

---

## Part 8. The data

### A word

```ts
interface WordEntry {
  id: string            // 'w004'
  word: string          // 'សាលា'
  parts: [string, string] // ['សា', 'លា'], must join back into `word` exactly
  meaning: string       // 'school'
  roman: string         // 'saa-laa'
  tier: 1 | 2 | 3
}
```

Target: about **120 words**, matching "of 120" on the Vocabulary screen. Choose word groups that **share pieces** (Part 5, idea 1). That's what makes boards interesting. A unit test must check every entry: `parts[0] + parts[1]` normalized equals `word`. One typo here breaks matching, and it's very hard to spot by eye in Khmer. Someone strong in Khmer should check every split and meaning before release.

### A board shape

Positions use half-tile units: every tile is 2 wide and 2 tall, so a tile can sit halfway across two tiles below it.

```ts
interface Slot { x: number; y: number; z: number } // z = layer, 0 = bottom
interface Layout { id: string; slots: Slot[] }      // slot count = pairs × 2
```

Writing slots by hand is slow, so build them from blocks:

```ts
// 'stack-12': a 4×2 base with a 2×2 block on top → 12 slots, 6 pairs
buildSlots([
  { cols: 4, rows: 2, z: 0 },
  { cols: 2, rows: 2, z: 1, offsetX: 2 },
])
```

### A level

```ts
interface LevelConfig {
  level: number
  title: string
  group: 'beginner' | 'intermediate' | 'advanced'
  layouts: string[]          // one is picked at random each play
  words: string[]            // word ids the board is built from
  timeLimitSec: number
  hints: number
  shuffles: number
  specials?: { golden?: number; clock?: number; ice?: number }
  fog?: boolean
  spread?: 'near' | 'any' | 'far' // how far apart pairs are placed (easier → harder)
  missions: [Mission, Mission]
  unlock: { afterLevel: number | null; minStars: number }
}

type Mission =
  | { kind: 'timeLeft'; percent: number }
  | { kind: 'noHints' }
  | { kind: 'combo'; reach: number }
  | { kind: 'maxMistakes'; max: number }
  | { kind: 'goldenWords'; count: number }
```

Example, Level 7:

```ts
{
  level: 7, title: 'Nature & Weather', group: 'intermediate',
  layouts: ['stack-20', 'wide-20'],
  words: ['w028', 'w029', 'w030', 'w031', 'w032', 'w012', 'w011'],
  timeLimitSec: 180, hints: 3, shuffles: 2, spread: 'far',
  specials: { ice: 2, clock: 2 },
  missions: [{ kind: 'combo', reach: 3 }, { kind: 'maxMistakes', max: 1 }],
  unlock: { afterLevel: 6, minStars: 0 },
}
```

### Khmer text

1. **Normalize every string** with `text.normalize('NFC')` when loading and before comparing. Two strings can look identical but be stored differently.
2. **Dependent pieces** start with a vowel sign or mark (U+17B6–U+17D3, which includes COENG `្`, the start of every subscript consonant). They get `◌` in front **only when drawn**, and they can never be the first half of a word.
3. **Font:** load Kantumruy Pro (it's in the README) and test on a real phone early. Stacked letters like `ស្អ` and `ប្រ` break on mobile first.

### Saved progress (`localStorage`, key `wtp.save.v1`)

```json
{
  "version": 1,
  "introSeen": true,
  "levels": { "1": { "stars": 3, "bestScore": 1240, "cleared": true } },
  "vocabulary": { "w004": { "firstFound": "2026-12-12T10:05:00Z", "timesMatched": 3, "favourite": true } },
  "achievements": { "first25Words": "2026-12-12T10:20:00Z" },
  "daily": { "lastPlayed": "2026-12-12", "streak": 5, "bestScore": 680 },
  "settings": { "language": "en", "music": true, "sounds": true, "vibration": true,
                "keyboardShortcuts": true, "largeKhmerText": false, "highContrast": true }
}
```

Total stars, rank and words learned are calculated from this, not saved separately.

---

## Part 9. The rules in code

TypeScript, matching our frontend. Each piece is short.

### 9.1 Is a tile open? (`game/board.ts`)

```ts
export function overlaps(a: Slot, b: Slot): boolean {
  return Math.abs(a.x - b.x) < 2 && Math.abs(a.y - b.y) < 2
}

export function isOpen(tile: Tile, tiles: readonly Tile[]): boolean {
  if (tile.removed) return false
  let leftTaken = false
  let rightTaken = false
  for (const t of tiles) {
    if (t === tile || t.removed) continue
    if (t.z === tile.z + 1 && overlaps(t, tile)) return false          // something on top
    if (t.z === tile.z && Math.abs(t.y - tile.y) < 2) {                // same layer, same row
      if (t.x === tile.x - 2) leftTaken = true
      if (t.x === tile.x + 2) rightTaken = true
    }
  }
  return !leftTaken || !rightTaken
}
```

A tile can be **picked** when `isOpen(tile) && tile.ice === 0`.

### 9.2 Do two pieces make a word? (`game/dictionary.ts`)

```ts
findWord(a: string, b: string): WordEntry | null {
  return this.lookup(a, b) ?? this.lookup(b, a)       // either tap order
}
private lookup(first: string, second: string): WordEntry | null {
  if (startsWithDependent(first)) return null        // ◌ាប់ can't start a word
  return this.byWord.get(normalize(first + second)) ?? null
}
```

### 9.3 Can the leftovers still be paired? (`game/dictionary.ts`)

This powers the "needed elsewhere" message. It ignores positions and asks whether the remaining pieces can be split into dictionary words. It's a small recursive search with a cache, and instant for boards up to about 40 tiles.

```ts
pairUp(pieces: string[]): Array<[string, string]> | null {
  if (pieces.length === 0) return []
  const sorted = [...pieces].sort()
  const key = sorted.join('|')
  if (this.cache.has(key)) return this.cache.get(key)!

  const [first, ...rest] = sorted
  let result: Array<[string, string]> | null = null
  for (let i = 0; i < rest.length && !result; i++) {
    if (!this.findWord(first, rest[i])) continue
    const sub = this.pairUp(rest.filter((_, k) => k !== i))
    if (sub) result = [[first, rest[i]], ...sub]
  }
  this.cache.set(key, result)
  return result
}
```

`pairUp` returns the actual pairs as well as yes/no. Shuffle needs those pairs.

### 9.4 Building a board that can always be finished (`game/generator.ts`)

We **play the game backwards** on an empty shape. Each step picks two slots that would be open right now, writes one word's pieces on them, and pretends to remove them. Whatever order we removed them in is a real way to finish, so a solution always exists. If we get stuck, we try again with different random choices.

```ts
export function placePairs(slots: Slot[], pairs: [string, string][], rng: Rng,
                           spread: 'near' | 'any' | 'far' = 'any'): string[] | null {
  for (let attempt = 0; attempt < 60; attempt++) {
    const virtual = slots.map((s, index) => ({ ...s, index, removed: false }))
    const faces: string[] = new Array(slots.length).fill('')
    let stuck = false

    for (const [p1, p2] of shuffle([...pairs], rng)) {
      const open = virtual.filter((s) => isOpen(s, virtual))
      if (open.length < 2) { stuck = true; break }
      const [s1, s2] = pickTwo(open, rng, spread)   // 'far' = pick slots far apart = harder
      faces[s1.index] = p1
      faces[s2.index] = p2
      s1.removed = s2.removed = true                // pretend the player took them
    }
    if (!stuck) return faces
  }
  return null                                       // the shape itself is broken
}
```

After placing pieces, `assignSpecials()` marks random tiles as gold, clock or ice, at most one special per tile. Use a **seeded random generator** (mulberry32). The same seed always gives the same board, which is how the Daily Challenge works (`seed = 20261212`) and how we reproduce a bug from a screenshot.

### 9.5 One round: the engine (`game/engine.ts`)

The engine holds one round and has five actions. It knows nothing about Vue.

```ts
class GameEngine {
  tiles: Tile[]; status: 'playing' | 'paused' | 'won' | 'noMoves' | 'timeUp'
  score; combo; bestCombo; mistakes; hintsUsed; goldenMatches; timeLeftMs; ...

  tap(tileId, now): TapResult   // 'blocked' | 'frozen' | 'selected' | 'deselected'
                                // | 'invalid' | 'neededElsewhere' | 'matched'
  hint(): Move | null
  shuffle(): boolean
  tick(deltaMs): void           // called by the store every 100 ms
  pause(); resume()
  snapshot(): GameSnapshot      // plain data for the screens
}
```

What `tap` does with a second tile:

```
findWord(first, second)?
  no  → mistakes++, combo = 0, time −3 s                  → 'invalid'
  yes → would the leftovers still pair up?
          no  →                                           → 'neededElsewhere'
          yes → combo = (within 5 s of last match) ? combo + 1 : 1
                points = 40 × min(combo, 3) × (gold ? 2 : 1)
                time += 10 s for each clock tile in the pair
                remove both, save the word
                every iced tile: ice − 1
                checkBoard()                              → 'matched'
```

`checkBoard()` runs after every match and shuffle:

```
no tiles left                     → 'won' (add time bonus, daily bonus, pick the review question)
some valid move exists            → keep playing
no move, but some tiles are iced  → melt all ice, check again
still no move                     → 'noMoves'
```

**Possible moves** means every pair of pickable tiles where `findWord` succeeds and the leftovers can still pair up. The Hint button picks one of them, and an empty list means No Moves Left.

### 9.6 The Pinia stores

**`stores/game.ts`** owns the engine. It starts a `setInterval` timer that calls `engine.tick()`, and after every action it copies `engine.snapshot()` into a `shallowRef` the screens read. It stops the timer on pause and on any end state. When a level is won, it passes the result to the progress store once.

**`stores/progress.ts`** loads and saves `wtp.save.v1`. It works out total stars, rank and which levels are unlocked, records best stars and score per level, adds words to the vocabulary, updates the daily streak and checks achievements. Words from a lost round are still saved when the player retries or quits.

---

## Part 10. Screen flow

```mermaid
stateDiagram-v2
    [*] --> Splash
    Splash --> Intro: first time
    Splash --> Home: played before
    Intro --> Home: finish or skip
    Home --> LevelSelect
    Home --> Playing: Continue / Quick Play / Daily
    LevelSelect --> Playing: unlocked level
    Playing --> Paused: pause or Esc
    Paused --> Playing: resume or restart
    Paused --> Home: exit
    Playing --> LevelComplete: board cleared
    Playing --> NoMoves: no valid pair
    Playing --> TimesUp: clock at 0
    NoMoves --> Playing: shuffle or retry
    NoMoves --> Home
    TimesUp --> Playing: retry
    TimesUp --> Home
    LevelComplete --> Playing: next level or replay
    LevelComplete --> Home
```

```mermaid
flowchart TD
    A[Tap a tile] --> B{Open?}
    B -- No --> B1[Wiggle]
    B -- Yes --> I{Iced?}
    I -- Yes --> I1[Show ice crack hint]
    I -- No --> C{Another tile selected?}
    C -- No --> C1[Select it]
    C -- "Same tile" --> C2[Unselect]
    C -- "Different tile" --> D{Makes a word?}
    D -- No --> D1[Red card · combo 0 · −3 s]
    D -- Yes --> E{Leftovers can still pair?}
    E -- No --> E1[Needed elsewhere message]
    E -- Yes --> F[Green card · points · remove · save word · crack ice]
    F --> G{Tiles left?}
    G -- No --> WIN[Level Complete + review question]
    G -- Yes --> H{Any move? melt ice if needed}
    H -- No --> NM[No Moves Left]
    H -- Yes --> K[Keep playing]
```

---

## Part 11. Decisions the team still needs to make

1. **"Needed elsewhere" message:** it has no design yet. Until it does, we show it on the red card with different text.
2. **Time's Up screen:** reuse the No Moves card with the title changed and without the Shuffle button.
3. **The "Finish" button** on the mobile gameplay screen has no defined behaviour. Remove it, or make it "give up and see results"?
4. **New UI pieces for Part 5 features:** a mission list on the level cards and the Level Complete screen, the look of gold, clock and ice tiles and the "?" fog face, the review question on Level Complete, and the first-time tips for each special tile.
5. **Wording:** use "Pairs Cleared" on both mobile and desktop, and "Time Used" on Level Complete.
6. **Shuffle count:** show it on the button, like Hint: "Shuffle (2)".
7. **Demo buttons** ("Complete Demo", "No Moves Demo") on the desktop mockup: leave them out, or hide them behind a debug flag.

Repo setup gaps that affect this work:
- `frontend/` has no test runner yet. Add Vitest so `game/` can be unit-tested.
- The backend has no migration setup (`data-source.ts`, `migration:run`), but `synchronize` is off. This is needed before the Sprint 3 `words` and `levels` tables.
- No Khmer font is loaded yet.
- The project name differs between files: "World", "Word" and "Khmer Word Mahjong". Pick one for players.

---

## Part 12. Plan and checklist

### Build order

| Step | Piece | Sprint |
|---|---|---|
| 1 | `data/words.ts` (start with ~50), `layouts.ts`, `levels.ts` 1–4 | Midterm |
| 2 | `game/khmer.ts`, `dictionary.ts`, `board.ts` + tests | Midterm |
| 3 | `game/generator.ts`, `scoring.ts`, `engine.ts` + tests | Midterm |
| 4 | `stores/game.ts`, PlayView with Board/Tile/MatchFeedback, pause and end overlays | Midterm |
| 5 | `stores/progress.ts`, Level Select, unlocking, stars | Midterm |
| 6 | Special tiles, missions, review question, fog, levels 5–12 | Sprint 3 |
| 7 | Daily Challenge, Quick Play, achievements, ranks, Vocabulary, Profile | Sprint 3 |
| 8 | Backend `words` and `levels` modules, migrations, frontend loads from API | Sprint 3 |

**For the 18 Dec demo**, steps 1–5 are enough: a real, playable game with layers, traps, combos, hints, shuffle, stars and saved progress. Part 5's special tiles come on top of that without changing the core. Following `CONTRIBUTING.md`, each step is its own `feature/` branch, for example `feature/game-engine` or `feature/play-view`.

Tip for day one: hard-code the six-tile board from Part 3 and get tapping working on screen. Once Path 1 gets stuck and Path 2 clears, the core rules are right.

### Checklist: how we know it works

- [ ] Every word passes the "pieces join into the word" test.
- [ ] A grey tile can't be picked. An iced tile can't be picked until 2 matches later.
- [ ] `ប្រ` + `មូល` works in either tap order. `◌ាប់` can never start a word.
- [ ] The Part 3 board plays exactly as described.
- [ ] For every level, 500+ boards built with random seeds can all be finished (automated test).
- [ ] The same seed always builds the same board.
- [ ] A hint always points at a pair that really works.
- [ ] No Moves Left appears only when no move truly exists (after melting ice).
- [ ] Shuffle never creates an unfinishable board.
- [ ] Gold doubles points, clock adds 10 s, a wrong pair costs 3 s, combo caps at x3.
- [ ] Stars = 1 + missions done. Best result is kept.
- [ ] Pausing stops the clock. Resuming continues from the same second.
- [ ] Progress, vocabulary and settings survive a page reload.
- [ ] Level 9 stays locked until Level 8 is cleared and the player has 30 stars.
