# Khmer Word Mahjong: How the Game Works

Team CoreFive, Institute of Technology of Cambodia
IT Project Management, I5, Semester 1 (2026–2027)
Written for task T40, "Identify Game Rules & Features"
Last updated: 29 December 2026 (guest progress is now saved on the phone)

---

## Before you start

This document explains our game from top to bottom. The first half is written so that anyone can follow it, even someone who has never seen the project: a classmate, a teacher, a younger student. Read Parts 1 to 6 and you'll know how to play and why the game stays interesting after the first few levels.

The second half (Parts 7 to 12) is for us, the people building it. It explains where each piece of logic lives in our repo (Flutter + GetX mobile app, Vue 3 admin web, NestJS + PostgreSQL backend), how guests, users and admins differ, what the data looks like, and the small algorithms that keep the game fair.

---

## Part 1. What is this game?

You have probably seen Mahjong Solitaire. A pile of tiles is stacked into a shape, and you remove matching tiles two at a time until the pile is gone.

Khmer Word Mahjong works the same way with one twist. In normal Mahjong you match two identical pictures. In our game you match **two pieces of a Khmer word**. Each tile shows part of a word: a syllable, a consonant, a subscript consonant (ជើង), or a vowel ending. When you pick two tiles that join into a real Khmer word, both tiles leave the board, and you learn that word and its meaning.

- `សា` + `លា` makes **សាលា** (school)
- `ប្រ` + `មូល` makes **ប្រមូល** (to collect)
- `ក` + `◌ាត់` makes **កាត់** (to cut)

We made it for pupils, students and anyone learning Khmer. It's a mobile app. You can play right away as a **guest**, and your progress is kept on your phone. If you **create an account** (email or phone number), every word you match is saved in your own collection so you can review it later, your stars are kept, and you appear on the leaderboard.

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

If you leave the app in the middle of a level (a phone call, the home button), the game pauses by itself.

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

The project has three apps that talk through one API (`/api`):

| App | Folder | Who uses it |
|---|---|---|
| **Mobile game** (Flutter + GetX) | `mobile/` | Players: guests and users |
| **Admin web** (Vue 3 + Vite) | `admin/` | Admins: manage words, levels, users |
| **Backend** (NestJS + TypeORM + PostgreSQL) | `backend/` | Both apps |

### The three roles

| Role | Where | What they can do | What is saved |
|---|---|---|---|
| **Guest** | Mobile | Play every unlocked level, Daily Challenge, Quick Play. Can view the leaderboard but is not on it. | Everything, on **this phone only** (`shared_preferences`). Kept when the app closes, lost if the app is deleted or the phone changes. |
| **User** | Mobile | Same as guest, plus appears on the leaderboard. Registers / logs in with **email or phone number** + password (no OTP for now). | Everything (stars, best scores, words, achievements, streak) on the **server**. On the **first** login, the guest progress from that moment is copied into the account. |
| **Admin** | Admin web | Add / edit / delete words and levels, see players and their progress. | n/a |

### Mobile (`mobile/lib/`)

We use the GetX CLI layout (see `mobile/README.md`). The game rules live in their own folder, `app/game/`, in **plain Dart with no Flutter or GetX imports**.

```
mobile/lib/
  main.dart
  app/
    game/                 ← all game rules, plain Dart (no Flutter / GetX)
      models.dart         Tile, Slot, Layout, WordEntry, LevelConfig, Mission ...
      khmer.dart          clean text, dependent pieces, dotted-circle display
      dictionary.dart     findWord, pairUp (can the leftovers still be paired?)
      board.dart          overlaps, isOpen, buildSlots
      random.dart         seeded random (mulberry32), dailySeed
      generator.dart      build a board that can always be finished, special tiles
      scoring.dart        points, combo, missions, stars, ranks, achievements
      review.dart         the "what does this word mean?" question
      engine.dart         GameEngine: one round (tap, hint, shuffle, tick, pause)
      game_factory.dart   startLevel(), startDaily(), startQuickPlay()
    data/
      content/            ← bundled game content (fallback when the API is down)
        words.dart  levels.dart  layouts.dart
      models/             API models: user.dart, player_progress.dart ...
      providers/
        api_provider.dart already exists (Dio, JWT interceptor)
    service/
      storage_service.dart  already exists (token in secure storage)
      auth_service.dart     current user, role, isGuest, login / register / logout
      progress_service.dart progress saved on the phone (everyone), synced to the server (user)
      content_service.dart  loads words + levels from the API, falls back to data/content/
    modules/              one folder per screen: bindings / controllers / views
      splash/  onboarding/  login/  register/  home/  level_select/
      play/               + widgets/: tile_widget, board_widget, match_card, overlays
      vocabulary/  profile/  leaderboard/  daily/  settings/  how_to_play/
    routes/               app_routes.dart, app_pages.dart
mobile/test/
  game/                   khmer_test, dictionary_test, board_test, generator_test,
                          scoring_test, engine_test, content_test
```

**Why keep `game/` free of Flutter?** So we can test the rules with `flutter test` in seconds, without an emulator, and so a bug in a widget can't break the rules. Views only call controller methods and read the controller's state.

### Backend (`backend/src/`) and admin (`admin/src/`)

Suggested modules. The owners (see PLAN.md) can change names.

```
backend/src/
  auth/          POST /api/auth/register, POST /api/auth/login (JWT), roles guard
  users/         User entity; GET /api/users (admin), GET /api/users/:id (admin)
  words/         Word entity; GET /api/words; POST/PATCH/DELETE (admin)
  levels/        Level entity; GET /api/levels, GET /api/levels/:id; POST/PATCH (admin)
  progress/      GET /api/progress/me, POST /api/progress/result, POST /api/progress/import
  leaderboard/   GET /api/leaderboard (users only, sorted by total stars, then total score)

admin/src/views/ LoginView, DashboardView, WordsView, LevelsView, UsersView
```

### Routes (`mobile/lib/app/routes/`)

Each route matches a screen in `docs/design/mobile/`.

| Route | Module | Design |
|---|---|---|
| `/splash` | splash | M1 |
| `/onboarding` | onboarding (3 pages in one PageView) | M2 (1/3, 2/3, 3/3) |
| `/login`, `/register` | login, register | M3 |
| `/home` | home | M4 (user / guest) |
| `/levels` | level_select | M5 |
| `/play` | play (argument: level, daily or quick) | M6 |
| `/vocabulary` | vocabulary | M11 (user / guest) |
| `/profile` | profile | M12 (user / guest) |
| `/leaderboard` | leaderboard | M13 (user / guest) |
| `/daily` | daily | M14 |
| `/settings` | settings | M15 |
| `/how-to-play` | how_to_play | M16 |

Match feedback cards (M7), Pause (M8), Level Complete (M9), No Moves Left and Time's Up (M10) are **overlays inside the play screen**, not routes. That way the board stays underneath and the timer state isn't lost.

Guest versions are **not separate routes**. The same view checks `AuthService.isGuest` and shows the guest layout (for example "Log in to join the leaderboard").

### Where the content lives (two steps)

**Sprint 2.** Words, levels 1–4 and layouts are Dart files in `mobile/lib/app/data/content/`. The game works with the backend switched off, which also covers the "local demo" item in our risk table.

**Sprint 3.** Words and levels move to PostgreSQL and are managed from the admin web:
- `words` table: `id, word, part1, part2, meaning, roman, tier`
- `levels` table: the `LevelConfig` fields, with `words`, `layouts`, `specials` and `missions` as JSON columns

`ContentService` loads them with `GET /api/words` and `GET /api/levels` when the app starts and keeps the bundled files as a fallback if the API is down. Layouts stay in the app because they're code, not content.

---

## Part 8. The data

### A word

```dart
class WordEntry {
  final String id;      // 'w004'
  final String word;    // 'សាលា'
  final String part1;   // 'សា'
  final String part2;   // 'លា'   part1 + part2 must equal word exactly
  final String meaning; // 'school'
  final String roman;   // 'saa-laa'
  final int tier;       // 1, 2 or 3

  const WordEntry({required this.id, required this.word, required this.part1,
      required this.part2, required this.meaning, required this.roman,
      required this.tier});

  factory WordEntry.fromJson(Map<String, dynamic> j) => WordEntry(
        id: j['id'], word: j['word'], part1: j['part1'], part2: j['part2'],
        meaning: j['meaning'], roman: j['roman'], tier: j['tier']);
}
```

Target: about **120 words**, matching "of 120" on the Vocabulary screen. Choose word groups that **share pieces** (Part 5, idea 1). That's what makes boards interesting. A unit test (`content_test.dart`) must check every entry: `part1 + part2 == word`. One typo here breaks matching, and it's very hard to spot by eye in Khmer. Someone strong in Khmer should check every split and meaning before release. The admin web does the same check live in the Add / Edit word form (design A3).

### A board shape

Positions use half-tile units: every tile is 2 wide and 2 tall, so a tile can sit halfway across two tiles below it.

```dart
class Slot {
  final int x, y, z; // z = layer, 0 = bottom
  const Slot(this.x, this.y, this.z);
}

class Layout {
  final String id;
  final List<Slot> slots; // slot count = pairs × 2
  const Layout(this.id, this.slots);
}
```

Writing slots by hand is slow, so build them from blocks:

```dart
// 'stack-12': a 4×2 base with a 2×2 block on top → 12 slots, 6 pairs
final stack12 = Layout('stack-12', buildSlots([
  const Block(cols: 4, rows: 2, z: 0),
  const Block(cols: 2, rows: 2, z: 1, offsetX: 2),
]));
```

### A level

```dart
enum LevelGroup { beginner, intermediate, advanced }
enum Spread { near, any, far } // how far apart pairs are placed (easier → harder)

class Specials {
  final int gold, clock, ice;
  const Specials({this.gold = 0, this.clock = 0, this.ice = 0});
}

class LevelConfig {
  final int level;
  final String title;
  final LevelGroup group;
  final List<String> layouts;   // one is picked at random each play
  final List<String> words;     // word ids the board can use
  final int timeLimitSec;
  final int hints;
  final int shuffles;
  final Specials specials;
  final bool fog;
  final Spread spread;
  final List<Mission> missions; // always 2
  final int? unlockAfterLevel;  // null = always open (Level 1)
  final int minStars;           // total stars needed (30 for levels 9–12)
  // const constructor + fromJson left out here
}

sealed class Mission {
  const Mission();
}
class TimeLeftMission extends Mission { final int percent; const TimeLeftMission(this.percent); }
class NoHintsMission extends Mission { const NoHintsMission(); }
class ComboMission extends Mission { final int reach; const ComboMission(this.reach); }
class MaxMistakesMission extends Mission { final int max; const MaxMistakesMission(this.max); }
class GoldMatchesMission extends Mission { final int count; const GoldMatchesMission(this.count); }
```

In JSON (API and database) a mission is `{ "kind": "combo", "reach": 3 }`, with `kind` one of `timeLeft`, `noHints`, `combo`, `maxMistakes`, `goldMatches`. Because `Mission` is `sealed`, a `switch` over it must handle every kind, so the compiler tells us if we forget one.

The number of pairs on the board comes from the layout (slots ÷ 2). If `words` has more ids than that, the generator picks some at random, so replays use different words.

Example, Level 7:

```dart
const level7 = LevelConfig(
  level: 7, title: 'Nature & Weather', group: LevelGroup.intermediate,
  layouts: ['stack-20', 'wide-20'],
  words: ['w028', 'w029', 'w030', 'w031', 'w032', 'w033',
          'w034', 'w035', 'w012', 'w011', 'w013', 'w036'],
  timeLimitSec: 180, hints: 3, shuffles: 2, spread: Spread.far,
  specials: Specials(ice: 2, clock: 2), fog: false,
  missions: [ComboMission(3), MaxMistakesMission(1)],
  unlockAfterLevel: 6, minStars: 0,
);
```

### Khmer text

1. **Clean every string** when loading and before comparing: trim it and remove zero-width characters (U+200B, U+200C, U+200D, U+FEFF). Khmer keyboards often insert U+200B between words, and you can't see it.
2. **Normalization.** Two strings can look identical but be stored in a different order. Dart has no built-in `normalize()`, so we fix this at the source: the backend runs `text.normalize('NFC')` (Node) on every word before saving, and `content_test.dart` checks the bundled words. If we ever need it inside the app, use the `unorm_dart` package.
3. **Dependent pieces** start with a vowel sign or mark (U+17B6–U+17D3, which includes COENG `្`, the start of every subscript consonant). They get `◌` in front **only when drawn**, and they can never be the first half of a word.
4. **Font:** bundle **Kantumruy Pro** in `mobile/assets/fonts/` and set it in the app theme (colors and sizes are in `docs/design/mobile/DESIGN_SYSTEM.md`). Test on a real phone early: stacked letters like `ស្អ` and `ប្រ` break on mobile first.

```dart
// game/khmer.dart
final _invisible = RegExp('[\u200B\u200C\u200D\uFEFF]');

String clean(String s) => s.replaceAll(_invisible, '').trim();

bool startsWithDependent(String s) {
  if (s.isEmpty) return false;
  final c = s.runes.first;
  return c >= 0x17B6 && c <= 0x17D3;
}

String display(String piece) => startsWithDependent(piece) ? '◌$piece' : piece;
```

### Player progress

The same shape is used for guests (on the phone) and users (on the phone and the server). `PlayerProgress.toJson()` writes it:

```json
{
  "levels": { "1": { "stars": 3, "bestScore": 1240 } },
  "vocabulary": { "w004": { "firstFound": "2026-12-19T10:05:00Z", "timesMatched": 3, "favourite": true } },
  "achievements": { "first25Words": "2026-12-19T10:20:00Z" },
  "daily": { "lastPlayed": "2026-12-19", "streak": 5, "bestScore": 680 }
}
```

Total stars, rank, words learned and unlocked levels are **calculated** from this, not saved separately.

| | Guest | User |
|---|---|---|
| Where | on the phone (`progress:guest`) | Server (`/api/progress`), also saved on the phone (`progress:<contact>`) |
| After a level | save on the phone | save on the phone, then `POST /api/progress/result` (`level, stars, score, wordIds`). The server keeps the best stars and score. |
| App closed | loaded again from the phone | loaded from the phone, then `GET /api/progress/me`; keep the best of both |
| First login | the current guest progress is sent once with `POST /api/progress/import` | n/a |

**Settings are not progress.** Language, music, sounds, vibration, large Khmer text, high contrast and "onboarding seen" are kept on the phone for everyone, guests too (see Part 11).

---

## Part 9. The rules in code

Dart, in `mobile/lib/app/game/`. Each piece is short.

### 9.1 Is a tile open? (`game/board.dart`)

```dart
bool overlaps(Slot a, Slot b) => (a.x - b.x).abs() < 2 && (a.y - b.y).abs() < 2;

bool isOpen(Tile tile, List<Tile> tiles) {
  if (tile.removed) return false;
  var leftTaken = false;
  var rightTaken = false;
  for (final t in tiles) {
    if (identical(t, tile) || t.removed) continue;
    final a = t.slot, b = tile.slot;
    if (a.z == b.z + 1 && overlaps(a, b)) return false;   // something on top
    if (a.z == b.z && (a.y - b.y).abs() < 2) {            // same layer, same row
      if (a.x == b.x - 2) leftTaken = true;
      if (a.x == b.x + 2) rightTaken = true;
    }
  }
  return !leftTaken || !rightTaken;
}
```

A tile can be **picked** when `isOpen(tile, tiles) && tile.ice == 0`.

### 9.2 Do two pieces make a word? (`game/dictionary.dart`)

```dart
WordEntry? findWord(String a, String b) => _lookup(a, b) ?? _lookup(b, a); // either tap order

WordEntry? _lookup(String first, String second) {
  if (startsWithDependent(first)) return null;   // ◌ាប់ can't start a word
  return _byWord[clean(first + second)];
}
```

`_byWord` is a `Map<String, WordEntry>` built once from the word list, keyed by the cleaned word.

### 9.3 Can the leftovers still be paired? (`game/dictionary.dart`)

This powers the "needed elsewhere" card (design M7). It ignores positions and asks whether the remaining pieces can be split into dictionary words. It's a small recursive search with a cache, and instant for boards up to about 40 tiles.

**The shape matters too** (`canClearShape` in `game/board.dart`). Pieces that pair up are not enough: if the last 2 tiles are stacked on top of each other, the bottom one never opens and no shuffle can help. So a match is also refused ("needed elsewhere") when the tiles left could not all be removed two open tiles at a time, in any order. Hints use the same check, so a hint never leads into a dead board.

```dart
final _cache = <String, List<(String, String)>?>{};

List<(String, String)>? pairUp(List<String> pieces) {
  if (pieces.isEmpty) return [];
  final sorted = [...pieces]..sort();
  final key = sorted.join('|');
  if (_cache.containsKey(key)) return _cache[key];

  final first = sorted.first;
  final rest = sorted.sublist(1);
  List<(String, String)>? result;
  for (var i = 0; i < rest.length && result == null; i++) {
    if (findWord(first, rest[i]) == null) continue;
    final sub = pairUp([...rest.sublist(0, i), ...rest.sublist(i + 1)]);
    if (sub != null) result = [(first, rest[i]), ...sub];
  }
  _cache[key] = result;
  return result;
}
```

`pairUp` returns the actual pairs as well as yes/no. Shuffle needs those pairs.

### 9.4 Building a board that can always be finished (`game/generator.dart`)

We **play the game backwards** on an empty shape. Each step picks two slots that would be open right now, writes one word's pieces on them, and pretends to remove them. Whatever order we removed them in is a real way to finish, so a solution always exists. If we get stuck, we try again with different random choices.

```dart
List<String>? placePairs(List<Slot> slots, List<(String, String)> pairs, Rng rng,
    {Spread spread = Spread.any}) {
  for (var attempt = 0; attempt < 60; attempt++) {
    final virtual = [for (var i = 0; i < slots.length; i++) Tile.empty(i, slots[i])];
    final faces = List.filled(slots.length, '');
    var stuck = false;

    for (final (p1, p2) in rng.shuffled(pairs)) {
      final open = virtual.where((t) => isOpen(t, virtual)).toList();
      if (open.length < 2) { stuck = true; break; }
      final (s1, s2) = pickTwo(open, rng, spread); // far = pick slots far apart = harder
      faces[s1.index] = p1;
      faces[s2.index] = p2;
      s1.removed = true;                           // pretend the player took them
      s2.removed = true;
    }
    if (!stuck) return faces;
  }
  return null;                                     // the shape itself is broken
}
```

After placing pieces, `assignSpecials()` marks random tiles as gold, clock or ice, at most one special per tile. Use our own **seeded random generator** (mulberry32 in `random.dart`), not `dart:math` `Random(seed)`, whose sequence isn't promised to stay the same between Dart versions. The same seed always gives the same board, which is how the Daily Challenge works (`seed = 20261219`, today's date) and how we reproduce a bug from a screenshot.

### 9.5 One round: the engine (`game/engine.dart`)

The engine holds one round and has five actions. It knows nothing about Flutter.

```dart
enum GameStatus { playing, paused, won, noMoves, timeUp }
enum TapResult { blocked, frozen, selected, deselected, invalid, neededElsewhere, matched }

class GameEngine {
  List<Tile> tiles;  GameStatus status;
  int score, combo, bestCombo, mistakes, hintsUsed, goldMatches, timeLeftMs; // ...

  TapResult tap(int tileId, DateTime now);
  Move? hint();
  bool shuffle();
  void tick(int deltaMs);      // called by PlayController every 100 ms
  void pause();  void resume();
  GameSnapshot snapshot();     // plain data for the screen
}
```

What `tap` does with a second tile:

```
findWord(first, second)?
  no  → mistakes++, combo = 0, time −3 s                  → invalid
  yes → would the leftovers still pair up, and can their shape still be cleared?
          no  →                                           → neededElsewhere
          yes → combo = (within 5 s of last match) ? combo + 1 : 1
                points = 40 × min(combo, 3) × (gold ? 2 : 1)
                time += 10 s for each clock tile in the pair
                remove both, save the word
                every iced tile: ice − 1
                checkBoard()                              → matched
```

`checkBoard()` runs after every match and shuffle:

```
no tiles left                     → won (add time bonus, daily bonus, pick the review question)
some valid move exists            → keep playing
no move, but some tiles are iced  → melt all ice, check again
still no move                     → noMoves
```

**Possible moves** means every pair of pickable tiles where `findWord` succeeds and the leftovers can still pair up. The Hint button picks one of them, and an empty list means No Moves Left.

### 9.6 The GetX layer

**`PlayController`** (`modules/play/controllers/`) owns one `GameEngine`.
- A `Timer.periodic(100 ms)` calls `engine.tick()`. Use a `Stopwatch` to measure the real time passed, because timers can drift.
- After every action it puts `engine.snapshot()` into an `Rx<GameSnapshot>`, and the view rebuilds with `Obx`.
- It stops the timer on pause and on any end state, and cancels it in `onClose()`.
- It **pauses the game when the app goes to the background** (phone call, home button), using `WidgetsBindingObserver`.
- When a level ends, it passes the result to `ProgressService` **once**.

**`ProgressService`** (a permanent `GetxService`) holds the player's progress (Part 8). It works out total stars, rank and unlocked levels, records best stars and score per level, adds words to the vocabulary, updates the daily streak and checks achievements. For users it also sends results to the server. Words from a lost round are still saved when the player retries or quits.

**`AuthService`** keeps the current user and role, saves the JWT with `StorageService`, and exposes `isGuest`. On the first login it asks `ProgressService` to import the guest progress.

**`ContentService`** loads words and levels from the API with the bundled files as fallback, and builds the `Dictionary` once.

---

## Part 10. Screen flow

```mermaid
stateDiagram-v2
    [*] --> Splash
    Splash --> Onboarding: first time on this phone
    Splash --> Home: logged in
    Splash --> Login: not logged in
    Onboarding --> Login: finish or skip
    Login --> Home: log in, or play as guest
    Login --> Register
    Register --> Home: account created
    Home --> LevelSelect
    Home --> Daily: Daily Challenge / Quick Play
    Home --> Playing: Continue
    LevelSelect --> Playing: unlocked level
    Daily --> Playing
    Playing --> Paused: pause button or app in background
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

From Home, the bottom navigation also opens **Vocabulary, Leaderboard and Profile**. Settings and How to Play open from the top bar. A guest who taps "Log in to join" on the Leaderboard or Profile goes to Login, and their progress is kept (Part 8).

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
    E -- No --> E1[Needed elsewhere card]
    E -- Yes --> F[Green card · points · remove · save word · crack ice]
    F --> G{Tiles left?}
    G -- No --> WIN[Level Complete + review question]
    G -- Yes --> H{Any move? melt ice if needed}
    H -- No --> NM[No Moves Left]
    H -- Yes --> K[Keep playing]
```

---

## Part 11. Decisions

### Already decided

| Question | Decision |
|---|---|
| Player app | Flutter mobile app. Admin page is Vue web. Backend NestJS. (2026-12-10) |
| Accounts | 3 roles: guest, user, admin. Email or phone + password, no OTP / email check for now (future plan). |
| Name for players | **Khmer Word Mahjong** (ល្បែងផ្គុំពាក្យខ្មែរ) |
| UI design | Done in Stitch (2026-12-15/16): `docs/design/mobile/` (M1–M16) and `docs/design/admin/` (A1–A5) |
| "Needed elsewhere" message | Has its own card in M7 |
| Time's Up | Has its own screen in M10, without the Shuffle button |
| "Finish" button | Removed in the new design |
| Missions, special tiles, fog "?", review question, tips | All designed (M5, M6, M9, M16) |
| Shuffle count | Shown on the button: "Shuffle (2)" |
| Tests for game rules | `flutter test` (no extra tool needed) |

### Still open

1. ~~**Settings for guests.**~~ Decided (2026-12-29): settings, "onboarding seen" and guest progress are saved on the phone with `shared_preferences`.
2. **Offline users.** If a user finishes a level with no internet, do we keep the result and send it later, or just lose it? Suggestion: keep a small "pending results" list and send it on the next start.
3. **Import when the account already has progress.** The import only runs on the **first** login. If a user logs in on a new phone after playing as a guest there, the guest progress is dropped. Is that OK?
4. **Leaderboard ties.** Stars, then score. If both are equal: who reached it first?
5. ~~**Daily Challenge for guests.**~~ Solved: guest progress is saved on the phone, so the streak lasts.

Repo setup gaps that affect this work:
- The backend has no migration setup yet (`data-source.ts`, `migration:run`), and `synchronize` is off. Needed before the `users`, `words`, `levels` and progress tables (SOKET, Sprint 2).
- Kantumruy Pro is not bundled in the mobile app yet (SREYNO, theme task).

---

## Part 12. Plan and checklist

### Build order

Dates and owners match PLAN.md.

| Step | Piece | When | Who |
|---|---|---|---|
| 1 | `data/content/words.dart` (start with ~50), `layouts.dart`, `levels.dart` 1–4 | Sprint 2 | THEARO (words), SEREYVATH |
| 2 | `game/khmer.dart`, `dictionary.dart`, `board.dart` + tests | 12-21 – 12-26 | SEREYVATH |
| 3 | `game/random.dart`, `generator.dart`, `scoring.dart` + tests | 12-27 – 01-01 | SEREYVATH |
| 4 | `game/engine.dart` + tests | 01-02 – 01-05 | SEREYVATH |
| 5 | Theme + tile widget, play screen, overlays, Home | 12-21 – 01-08 | SREYNO |
| 6 | `ProgressService` (in memory) + Level Select, unlocking, stars | 01-06 – 01-08 | SEREYVATH |
| 7 | Backend: migrations, auth with roles, words + levels modules, progress + leaderboard API | Sprint 2 | SOKET, THEARO |
| 8 | Special tiles, fog, missions, review question, levels 5–12 | Sprint 3 | SEREYVATH, SREYNO, THEARO |
| 9 | Login / Register, load content from the API, save progress for users, guest import | Sprint 3 | SOKET |
| 10 | Vocabulary, Profile, Daily Challenge, Quick Play, Leaderboard, Settings, How to Play | Sprint 3 | SEREYVATH, SREYNO, THEARO |

**For the Sprint 2 review (01-08)**, steps 1–6 give a real, playable game for levels 1–4 with layers, traps, combos, hints, shuffle and stars. Part 5's special tiles come on top of that without changing the core. Following `CONTRIBUTING.md`, each step is its own `feature/` branch, for example `feature/game-board` or `feature/play-screen`, with a PR into `dev`.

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
- [ ] Pausing stops the clock. Resuming continues from the same second. Leaving the app pauses the game.
- [ ] Khmer text shows correctly on a real Android phone (stacked letters, `◌`).
- [ ] Guest: progress is gone after closing the app. User: progress is back after logging in again, even on another phone.
- [ ] On the first login, the guest's stars and words appear in the new account.
- [ ] Guests can see the leaderboard but are never on it. A user account can't log in to the admin web (admins only).
- [ ] Level 9 stays locked until Level 8 is cleared and the player has 30 stars.
