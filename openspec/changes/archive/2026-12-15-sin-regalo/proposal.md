# Proposal: sin-regalo

## Why

The harsh review of 2026-12-12 (main 8edb713, Incoherent 5; systems-and-meta finding 5) found that Experiencia's island extras break the promise `docs/GAME_DESIGN.md` §14 makes for them: "enough to feel the game meet you halfway, not enough to remove the pressure."

- **The extras are flat, and the late islands are thin on purpose.** A level adds one coconut and one driftwood to every island, after the party and stage maths. On today's main a lone player's sandbar holds 7 coconuts and island 6 holds 1. At level 8 those become 15 and 9: about twice the sandbar, nine times island 6. The thirst work tunes exactly those late groves, so from about level 3 its tuning stops holding.
- **They are per island, not per head.** A party of four at level 8 gets the same 8 a lone player gets: under a third more on its sandbar (28 become 36), against twice for one player.
- **The page does not say what the level does.** The Recuerdos page shows "Experiencia 3 de 8. Ya sabes dónde 'tá el agua." and nothing else. It reads as mastery, and it falls by two when you win.

## What Changes

- **The extras grow with the island.** Each level adds a quarter of what the island lays of its coconuts and driftwood, for this party at this stage, rounded to the nearest unit. Before, it added one of each. The pick-ups and the palms grow by their own share. At the top level every island lays three times its own:
  - a lone player's sandbar: 7 coconuts become 21 (were 15);
  - island 6: 1 becomes 3 (was 9);
  - a party of four's sandbar: 28 become 84 (were 36).

  The late islands stay thinner than the early ones at every level. Data: `experiencia_tuning.tres` `island_share_per_level` (`coco` and `driftwood` 0.25) replaces `island_extra_items`.
- **The Recuerdos page says what the level does.** Under the level and its line, in the tuning's own numbers: "Sed y hambre −9%, coco y madera +75% por isla, la guardia tarda 30 s más en volver y, si caes, aguantas 15 s más. Perder sube un nivel; llegar baja dos niveles." At level 0 it says that the sea eases nothing yet, and how a run moves the level.
- **Unchanged:** the drains (×0.97 a level), the patrol (+10 s), the downed time (+5 s), the +1 and −2 steps, the cap of 8 and the secret cay rule.

## Solo

Works with exactly 1 player, offline: the lone player's islands grow by the share of their own stock, and the page is the same for everyone. 1-player tests in `test_la_experiencia.gd`. The party's share is tested with four bodies on one offline session.

## Capabilities

- Modified: `endings-progression` ("Experiencia levels (world easing)").

## Impact

- Data: `experiencia_tuning.tres` (`island_share_per_level`).
- Code: `Experiencia.island_extras(level, stock)`, `extra_units`, `island_share`; `SandbarIsland._grow_party` and `stock_of`; `RecuerdosScreen.easing_text`.
- Docs: `docs/GAME_DESIGN.md` §14.
- Balance: only a run above level 0 changes, so every number measured at level 0 holds. At level 8, solo with everything carried, on main with `la-sequia` (#203), the run bot's novice wins 11 of 20 (13 with the flat rule, 4 with an eighth) and the careful explorer 9 of 10; `design.md` has the tables and why a quarter.
