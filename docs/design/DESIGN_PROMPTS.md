# UI/UX design prompts – Khmer Word Mahjong

For: Google Stitch (stitch.withgoogle.com)

How to use:
1. Start a **Mobile** project in Stitch. Paste **Prompt 0** first (the style). Then paste the mobile screen prompts **one at a time** (M1, M2, ...). After each screen, check it, then ask for fixes if needed.
2. Start a separate **Web** project. Paste **Prompt 0** again, then the admin prompts (A1, A2, ...).
3. If a screen drifts from the style, add: "Keep exactly the same style, colors, fonts and tile design as the previous screens."
4. Export to Figma when done, and save PNGs in `docs/design/`.

---

## Prompt 0 – Project and design style (paste first)

```
I am designing a mobile game called "Khmer Word Mahjong" (Khmer: ល្បែងផ្គុំពាក្យខ្មែរ). It is a Mahjong-solitaire style tile-matching game for learning the Khmer language. Each tile shows a piece of a Khmer word (a syllable, a consonant, a subscript consonant, or a vowel ending). The player taps two open tiles that join into a real Khmer word, for example សា + លា = សាលា (school). Matched tiles disappear and the word is saved to the player's vocabulary. Tiles are stacked in layers like Mahjong; a tile is "open" only when nothing is on top and at least one side (left or right) is free.

Users: pupils, students and anyone learning Khmer, age 10 and up. Labels are in English with Khmer where it helps.

Design style: Khmer cultural, elegant and warm, but clean and easy to read (not cluttered).
- Colors: deep Angkor red #8B1E1E (primary), temple gold #C9A227 (accent, stars, highlights), cream/parchment #F8F1E3 (background), dark brown #3B2A1A (text), jade green #2E7D5B (success), soft red #C0392B (error), muted grey #9E9488 (locked/disabled).
- Decoration: subtle Khmer kbach (traditional ornament) patterns on borders, headers and cards; lotus and Angkor-temple silhouettes used lightly in backgrounds. Decoration must never make Khmer text hard to read.
- Font: Kantumruy Pro for both Khmer and Latin text. Khmer text must be large and clear, because stacked letters like ស្អ and ប្រ must be readable.
- Tiles: look like ivory Mahjong tiles with a thin gold edge and a soft 3D shadow, rounded corners, Khmer text centered in dark brown.
  - Open tile: bright ivory.
  - Locked tile: greyed and slightly darker, no glow.
  - Selected tile: gold glow outline and slightly raised.
  - Dependent pieces (vowel endings, subscripts) show a dotted circle ◌ before the text, e.g. ◌ាប់.
  - Special tiles: Gold tile (gold surface, double points), Clock tile (small clock icon, +10 seconds), Ice tile (frosted blue ice layer with crack marks), Fog tile (shows "?" until it opens).
- Buttons: rounded, primary buttons deep red with cream text, secondary buttons outlined in gold.
- Stars: gold, 3 per level.
- Roles: Guest (plays without account, nothing is saved), User (logged in with email or phone, progress saved, on the leaderboard), Admin (uses a separate admin website).

Platform: Android phone, portrait, 360 x 800.

Please confirm the style and create the first screen I ask for next. Keep this exact style for every screen.
```

---

## Mobile screens (paste one at a time)

### M1 – Splash
```
Splash screen: game logo "Khmer Word Mahjong" with a few stacked ivory Khmer tiles (showing ក, សា, លា) and a soft Angkor temple silhouette in gold behind. Cream background with a kbach pattern frame. Small loading bar in gold at the bottom.
```

### M2 – Onboarding (3 pages)
```
Onboarding, 3 swipeable pages with dots and Skip / Next buttons:
1. "Match pieces to make Khmer words" – two tiles សា + លា joining into the word សាលា with its meaning "school".
2. "Only open tiles can be picked" – a small tile stack where open tiles are bright and locked tiles are grey, with a hint arrow.
3. "Learn words, earn stars" – 3 gold stars, a vocabulary book icon and a combo badge "x3".
Last page button: "Start Playing".
```

### M3 – Login and Register
```
Login screen: logo at top, title "Welcome back". One input "Email or phone number", one "Password" input with show/hide icon, primary button "Log in", link "Create an account". Below a divider "or", a secondary button "Play as guest" with small text: "Guest progress is not saved".
Also create the Register screen: inputs "Email or phone number", "Password", "Confirm password", primary button "Create account", link "I already have an account". Small note: "Your current guest progress will be saved to your new account."
Show input error states (e.g. "Wrong password").
```

### M4 – Home
```
Home screen. Top bar: player avatar, name (or "Guest"), rank title (e.g. "Syllable Spotter"), total stars and settings icon.
For guests, show a gold-outlined banner: "Playing as guest – log in to save your progress" with a "Log in" button.
Main card: "Continue – Level 5: City & Travel" with a big play button.
Grid of buttons: "Levels", "Daily Challenge" (with streak flame "5 days"), "Quick Play", "Leaderboard", "Vocabulary" (shows "42 of 120 words"), "Profile".
Bottom navigation: Home, Levels, Vocabulary, Profile.
```

### M5 – Level Select
```
Level Select screen: 12 levels in 3 groups with headers: Beginner (1–4), Intermediate (5–8), Advanced (9–12). Each level card shows: number, title (e.g. "Daily Greetings", "School & Study", "Food & Drink", "Home & Friends", "City & Travel", "Technology", "Nature & Weather", "Culture & Arts", "Literature I", "Literature II", "Literature III", "Master of Words"), 0–3 gold stars, and two small mission chips (e.g. "No hints", "x3 combo").
Locked levels are greyed with a lock icon. Levels 9–12 show "Needs 30 ★". Top shows total stars "18 / 36 ★".
```

### M6 – Gameplay board
```
Gameplay screen (the most important screen). Top bar: pause button, level title, timer "02:15" (turns red under 10 seconds), score "480", pairs "4 / 10", combo badge "x2".
Center: the tile board – about 20 ivory Khmer tiles stacked in 2 layers like Mahjong solitaire, with a soft shadow showing depth. Show open tiles bright, locked tiles grey, one selected tile with gold glow, one gold tile, one clock tile and one ice tile with a crack counter. Example tile texts: ប្រ, មូល, សា, លា, ◌ាប់, ផ្លែ, ឈើ, ទឹក, ដោះ, ភាសា.
Bottom action bar: "Hint (3)", "Shuffle (2)" buttons with counters. Board background: cream with faint kbach pattern, tiles must be large enough to tap.
```

### M7 – Match feedback cards
```
Three small feedback cards that slide up over the gameplay board:
1. Success (green accent): big Khmer word "សាលា", romanization "saa-laa", meaning "school", "+40" points, combo "x2".
2. Wrong pair (red accent): the two pieces tried "ប្រ + លា", text "Not a word · −3 seconds", combo reset.
3. Needed elsewhere (amber/gold accent): "That's a real word! But these tiles are needed elsewhere. Try a different partner."
```

### M8 – Pause
```
Pause overlay over a blurred gameplay board: title "Paused", buttons "Resume" (primary), "Restart", "Settings", "Exit to Home". Show the current level and time left.
```

### M9 – Level Complete
```
Level Complete screen: kbach-decorated card, title "Level Complete!", 3 large gold stars (animated feel), score "1,240", time used "01:42", words learned "6".
Mission list with check marks: "✓ Reach x3 combo", "✗ Finish without hints".
Review question: "What does សៀវភៅ mean?" with 4 answer buttons (book, school, water, tree) and "+100" bonus.
Buttons: "Next Level" (primary), "Replay", "Home".
For guests, a small banner: "Log in to keep your stars".
```

### M10 – No Moves Left and Time's Up
```
Two end-of-round cards in the same style:
1. "No Moves Left" – text "No open tiles can make a word", buttons "Shuffle (1 left)", "Retry", "Home".
2. "Time's Up" – clock icon, text "The clock reached 00:00", words matched this round, buttons "Retry", "Home".
Both note: "Words you matched are still saved to your vocabulary" (for users).
```

### M11 – Vocabulary
```
Vocabulary screen: header "My Words – 42 of 120", progress bar in gold. Search bar and filter chips: All, Favourites, Tier 1, Tier 2, Tier 3.
List of word cards: Khmer word large (e.g. ប្រមូល), its two pieces as mini tiles (ប្រ + មូល), romanization, English meaning, a heart icon for favourite, and "matched 3 times".
Guest version: empty state "Log in to build your word collection".
```

### M12 – Profile
```
Profile screen: avatar, name, email or phone, rank title "Word Finder" with a progress bar to the next rank ("8 more words to Khmer Explorer").
Stats cards: total stars, words learned, best combo, daily streak, levels cleared.
Achievements grid with badge icons (earned in gold, locked in grey): "First 25 Words", "Word Collector", "Speed Matcher", "On Fire", "Flawless", "Every Day", "Star Master".
Button "Log out". Guest version: "Create an account to get a profile".
```

### M13 – Leaderboard
```
Leaderboard screen: title "Leaderboard" with a trophy. Top 3 players on a podium (gold, silver, bronze) with avatars, names, stars and points. Below, a ranked list (4–50) with rank, avatar, name, stars, points.
The current user's row is highlighted in gold and pinned at the bottom: "You · #15 · 12 ★ · 1,050 pts".
Guest version: the list is visible, and the pinned bar says "Log in to join the leaderboard" with a "Log in" button.
```

### M14 – Daily Challenge and Quick Play
```
Daily Challenge intro screen: date, title "Daily Challenge", streak flame "5-day streak", same board for everyone today, bonus "+50", best score today, button "Play".
Quick Play card: "Random board from your learned words", button "Play".
```

### M15 – Settings
```
Settings screen with grouped list: Language (English / ខ្មែរ), Music, Sound effects, Vibration (toggles), Large Khmer text, High contrast (toggles), Account section (Log in / Log out, shows email or phone), About, How to Play.
```

### M16 – How to Play and special tile tips
```
How to Play screen with short illustrated sections: matching two pieces into a word, open vs locked tiles, dotted circle ◌ pieces, points and combo, stars and missions, hint and shuffle.
Also design the small first-time tip popups for special tiles: "Gold tile – double points!", "Clock tile – +10 seconds!", "Ice tile – melts after 2 matches!", "Fog – tiles show ? until they open".
```

---

## Admin web (new Web project in Stitch)

### A0 – Admin style (paste after Prompt 0)
```
Now design the ADMIN WEBSITE for the same game, for desktop (1440 x 900). It is used by admins to manage Khmer words, levels and players. Use the same colors, font (Kantumruy Pro) and a light kbach accent, but cleaner and more neutral than the game: cream background, white cards, deep red primary buttons, gold accents. Left sidebar with: Dashboard, Words, Levels, Users, Log out. Top bar with admin name.
```

### A1 – Admin login
```
Admin login page: centered card with logo, title "Admin Login", inputs "Email or phone number" and "Password", button "Log in", error state "You do not have admin access".
```

### A2 – Dashboard
```
Dashboard page: 4 stat cards (Total words 120, Levels 12, Players 86, Active today 14). A table "Recently added words" and a small chart "New players this week". Quick actions: "Add word", "Add level".
```

### A3 – Words
```
Words page: table with columns Khmer word, Piece 1, Piece 2, Meaning, Romanization, Tier, Actions (edit, delete). Search bar, filter by tier, "Add word" button, pagination.
Add/Edit word modal: inputs Khmer word, Piece 1, Piece 2, Meaning (English), Romanization, Tier (1/2/3). Live preview of the two pieces as ivory game tiles joining into the word, with a warning if Piece 1 + Piece 2 does not equal the word. Delete confirmation dialog.
```

### A4 – Levels
```
Levels page: list of 12 levels as rows (number, title, group, pairs, time limit, hints, shuffles, special tiles, status).
Edit Level page: title, group (Beginner/Intermediate/Advanced), board layout picker (small previews), time limit, hints, shuffles, pair spread (near / any / far), special tiles counts (gold, clock, ice), fog on/off, two mission pickers (type + value), unlock rule (after level X, minimum stars), and a word picker (searchable list with checkboxes and selected word chips). Save / Cancel buttons.
```

### A5 – Users
```
Users page: table of players with avatar, name, email or phone, total stars, words learned, levels cleared, last active, and role (User/Admin). Search and sort.
User detail panel: progress per level (stars), list of learned words, achievements, daily streak.
```
