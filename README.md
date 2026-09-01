# Flip7 Card Counter

A compact Android card counter for **Flip 7** (Classic) and **Flip 7: With a Vengeance**.  
Tap every revealed card to track the deck in real-time, see exact bust odds, expected value, and get a one-line **GO / CONSIDER / STOP** recommendation for every seat.

**Language:** English / Turkish — toggle anytime from the ⋮ menu.  
**Made by Uqi.**

---

## Download

Friends — no Flutter needed. Just download the APK and sideload it:

**[releases/Flip7CardCounter.apk](releases/Flip7CardCounter.apk)**

On GitHub: open the file → **Download raw file**. Then follow [INSTALL.md](INSTALL.md) to allow unknown apps on Android.

---

## Game overview

Flip 7 is a press-your-luck card game. On your turn you flip face-up cards from the draw pile onto your own **line**. Number cards add to your score; but if you flip a number that is already in your line, you **bust** and score 0 for the round. You can **Stay** at any time to bank your points. First player to reach **200** wins.

**Flip 7 bonus:** collect 7 unique number cards (0–12 in Classic, 0–13 in Vengeance) and you score your total + **15 bonus points** immediately, ending the round.

---

## Classic vs Vengeance

| | Classic (94 cards) | Vengeance (108 cards) |
|---|---|---|
| Numbers | 0–12 (value = count in deck) | 0–13, same rule |
| Lucky 13 | — | Two 13s don't bust; three do |
| Unlucky 7 | — | Resets your line to zero (no bust) |
| Modifiers | +2 / +4 / ×2 | +2 / +4 / ×2 / ÷2 / −2 / −4 |
| Modifier rule | Always positive | Can go negative in Brutal Mode |
| Actions | Freeze, Flip Three, Just One More, Second Chance | + Flip Four, Steal, Swap, Discard |
| Modifier give | Keep it | **Must offer to any non-busted player** |
| Brutal Mode | — | Flip 7 winner can take +15 **or** subtract 15 from a rival |

---

## App features

### Multi-seat tracking
- Up to 8 players, named seats, configurable start seat.
- **Me / Active** toggle: see odds for yourself or for whoever is currently drawing.
- **Next / Back** to step through seats manually.
- **Dealer auto-advance**: after each card the view jumps to the next active seat.

### Heat pad
One tap per card. The grid shows every card type with `remaining / starting-count`.  
Colour coding:
- 🔴 **Red** — would bust the focused player right now
- 🟢 **Green** — safe new number (advances toward Flip 7)
- 🔵 **Blue** — modifier card (no bust, changes score)
- 🟠 **Orange** — action card (no bust, triggers an effect)
- ⬜ **Grey** — already gone from the deck

### Real-time statistics (all with (i) tooltips)

| Stat | What it tells you |
|---|---|
| **Recommendation** | GO / CONSIDER / STOP based on EV and bust risk |
| **EV (hit)** | Expected score if you draw one more card |
| **Stay score** | Points you'd bank right now |
| **EV edge** | EV(hit) − Stay score; positive = drawing is worth it |
| **Safe %** | Chance the next card doesn't bust you |
| **Bust %** | Chance the next card is a duplicate in your line |
| **Killer cards** | Which specific cards would bust you and how many remain |
| **Survive curve** | P(survive 1–6 more draws) — plotted as a bar chart |
| **Flip N survive** | Odds of surviving a forced Flip Three / Flip Four |
| **Unique / 7** | How many of the 7 needed numbers you hold |
| **Missing numbers** | Which faces you still need and how many copies remain |
| **P(Flip 7 next)** | Chance the very next draw completes Flip 7 |
| **P(Flip 7 keep hitting)** | Monte Carlo: odds of reaching Flip 7 if you never stop |
| **Flip 7 score now** | Your current line + 15 bonus if you hit Flip 7 now |
| **Action threat** | Per-card probability of each action type appearing next |
| **Deck average** | Mean value of a card left in the draw pile |
| **Expected safe face** | Average face value of a non-busting number draw |
| **Points needed** | How many more points to 200 |
| **Lead vs leader** | Your projected total vs the current leader |
| **Closest opponent** | Which rival is nearest to completing Flip 7 |
| **Most dangerous held** | Your card with the most killer copies remaining |
| **High card density** | Share of 10+ cards still in the deck |
| **Remaining deck** | Total cards left in the draw pile |

Every stat has a **(i)** button that opens a detail sheet explaining: what it is, why it matters, how it is calculated, the current value in plain language, and an example.

### Advice bar (always visible)
Shows the GO / CONSIDER / STOP call, Safe %, unique count, and EV(hit) vs Stay score for the focused seat. Colour-coded green / orange / red.

### Scoreboard
Running totals for every seat, ranked. Shows current-round points (not yet banked), cumulative score, points still needed to 200, and lead/deficit vs the top player.

### Round log
Every card draw and action is logged. Tap any line to undo the game state back to that exact moment.

### Undo / Redo
Full undo stack. Also accessible seat-by-seat through the log sheet.

### Action card dialogs
When an action card is drawn, a dialog prompts you to resolve it:
- **Freeze** → pick a target to force-stay
- **Flip Three / Flip Four** → pick a target for forced draws
- **Just One More** → pick a target for 1 forced draw then auto-stay
- **Second Chance** → keep or give away the extra
- **Steal / Swap / Discard** (Vengeance) → interactive card picker

### Reshuffle
When the draw pile runs out, the discard pile is reshuffled automatically. Cards currently in players' lines stay out. A ↺ indicator appears next to the deck count.

### Brutal Mode (Vengeance only)
Scores can go negative. When a player hits Flip 7, they choose between taking +15 or subtracting 15 from a rival's score.

### Settings (game start screen)
- Game mode: Classic / Vengeance
- Brutal Mode toggle
- 2–8 players with custom names
- "I am" seat (Me) and starting seat
- Dark / light theme
- Haptic feedback on taps
- Dealer auto-advance

### Quality of life
- Dark theme with teal accent, readable in dim light
- Haptic feedback on every card tap
- Compact single-screen layout — heat pad fills most of the screen
- Language toggleable mid-game (EN / TR) via the ⋮ menu

---

## Run from source

```bash
git clone <this-repo-url>
cd flipseven
flutter pub get
flutter test
flutter run          # mobile device
flutter run -d chrome  # web preview
```

Release APK: see [INSTALL.md](INSTALL.md).