# Proposal: en-la-mala

## Why

The harsh review of 2026-12-12 (finding 4, "The HUD fails at exactly the moment it is needed") staged the worst case: solo at midday, bleeding, stung, soaked, sunstroke, low Ánimo. At that moment the player saw a row reading "Visione 80" that no longer said it was their morale, the meter voice and the squall warning blurred out under the sunstroke shader while the "[F] Beber" prompt stayed sharp, and "Le vas cogiendo la vuelta: Construcción 2" sitting on the notice row where a warning or a refusal belonged. The Picao row had no icon, and cae-mal has since added two more rows without one.

## What Changes

- The Ánimo row's label always reads "Ánimo". The tier's word, the visions word or the mourning word is said once on the notice row as news when it comes ("Ánimo: Bajón"), and the veil keeps showing the tier on the screen.
- The notice row ranks its lines: a refusal (the answer to the player's own press) over an alert (a raid, a squall, a found route's hint, a capture, a broken raft, the boatman leaving) over news (a level-up, a recipe learned, the promise, the domino, Ánimo's word). A line below the one on show waits in one slot and shows when the row comes free; a line at or above it shows at once, and a lower line it covers waits instead. A line waits at most 8 s. The island's raid warning keeps news behind it for as long as the wave stands gathered.
- The sunstroke blur leaves the speech bubbles on screen sharp (up to eight at once): the voices that explain the crisis are readable during it.
- Picao, Envenenao and Quemao get 7×7 icons drawn from pixels in their rows' colours, the way Mojao's drop is.

## Solo

Everything here is one player's HUD and works the same with exactly 1 player, offline; every test in `test_en_la_mala.gd` is a 1-player test. Nothing is sent to any peer.

## Capabilities

- Modified: `ui-shell` ("Ánimo mark").
- Added: `inventory-hud` ("The notice row ranks its lines").
- Added: `survival-meters` ("Speech stays sharp under the sunstroke blur", "Every status row has an icon").

## Impact

- Code: `scenes/ui/hud_notice.gd`, `animo_veil.gd`, `meters_hud.gd`, `sunstroke_blur.gdshader`, `run_hud.gd`, `raid_warning.gd`, `route_words.gd`, `craft_list.gd`, `promise_mark.gd`, `capture_stage.gd`, `squall_forecast.gd`, `scripts/npc/domino_keeper.gd`, `boatman_keeper.gd`, new `scripts/ui/status_icons.gd`.
- Data: `resources/hud_text.tres` (`animo_mark`).
- Tests: new `test_en_la_mala.gd`; `test_animo_solo.gd` reads the kept label.
