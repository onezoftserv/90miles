# Proposal: primera-vez

## Why

A fresh adversarial playthrough of main (13c42f3, 2026-12-12) looked at the game as a first-time player: the real shell on a first launch, under xvfb, wandering and pressing interact, with a shot and every visible HUD line logged every 6 s (`tests/manual/capture_newcomer.tscn`), plus the run bot's per-island timings. Eight findings, ranked in project memory (`newcomer-review`). The three worst are cheap to fix:

1. **The clock reads as the time of day.** At dawn the row says "☾14h Amanecer": fourteen hours *to dark*, but a newcomer reads two in the afternoon, at dawn, counting down.
2. **Speech bubbles cover each other.** At the first coast guard pass the player's thought ("La lancha. Agáchate y no respires.") sat on the loudhailer's line, and neither could be read. A bubble keeps clear of its own player's prompt and tag, never of another speaker's bubble.
3. **Nothing says how to play.** No key for walking, running, hiding or picking up is shown anywhere in a run; only the title's Controles page has them, and "[E] Recoger" appears only once you stand on something. Swimming costs 3 energy a second (walking costs none) and nothing says so.

## What Changes

- **The clock says "en 14h"** ("in 14h"): the time left keeps its moon or sun mark and gains the word, in hours or minutes. The clock row keeps its 228 px: the day strip narrows from 54 to 48 px (15 s of the day a pixel), the gaps from 4 to 1 px, and the time left gets a fixed 55 px so the row no longer changes width as the hours tick.
- **A newer speech bubble moves up, clear of any older one it would cover**, 2 px apart; the older stays over its speaker. Applies to every bubble (players, signs, the coast guard).
- **A "Cómo se juega" page** follows the promise on the libreta card for a profile's first two runs (`Perfil.runs` < 2), naming the bound keys: walk (WASD), run, crouch and hide, pick up / open / work, use what you hold, and "Nadar cansa." Gamepad names when a gamepad is plugged in. Like every page it leaves after its reading time or on an interact press, never pauses, and shows on this peer only.
- Tooling: `tests/manual/capture_newcomer.tscn`, the review's capture.

## Solo

All three work with exactly 1 player, offline. `test_primera_vez.gd`: the clock line, the how-to-play line fits and names the keys, a solo first run shows the page after the promise, a third run does not, and two bubbles over two speakers stay apart.

## Capabilities

- Modified: `ui-shell` (MODIFIED "Time left before dark"), `libreta` (ADDED "How to play on the first runs"), `art-pass` (ADDED "Speech bubbles keep clear of each other").

## Impact

- `resources/hud_text.tres` (two clock words, two lines), `scripts/ui/hud_text.gd` (LINES), `scenes/ui/run_hud.tscn` (clock row spacing), `scripts/ui/day_strip.gd` (STRIP_PX 48), `scenes/ui/speech_bubble.gd`, `scripts/run/libreta_keeper.gd`.
- Tests re-pinned: `test_day_strip.gd`, `test_hud_clarity_clock.gd`, `test_hud_clarity_net.gd` ("en 6h"), `test_libreta_run.gd` (a first run's second page).
