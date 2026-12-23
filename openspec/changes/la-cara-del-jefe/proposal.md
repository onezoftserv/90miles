## Why

The owner asked for a full pass over the art and the HUD, "looking at each thing by itself" (2026-12-22). The bosses' bars and the hurricane's were the last pieces of the HUD with no window of their own:

- A name, a line 6 px tall and a sentence stood straight on the world: white letters over foam and pale sand, in the fight where they matter most.
- The bar sat 94 px down, a third of the screen, over the ground the player was about to step on, to leave room for a card of the libreta that is up a few seconds a run.
- "About to bite" and "circling the cay" looked the same but for the colour of a sentence, and nobody reads a sentence with a shark on top of them.
- The hurricane's bar was red like a boss's health, though it is time running out.

## What Changes

- **A window of the HUD's own**, with **the boss's face** in its corner, its name, the bar and the line: `BossPlate`, one for both.
- **The face tells the moment before the words do**: calm, about to hurt (jaws open) or out of the fight (el Viejo asleep, el Tigre's fin going away). While a blow is coming the window's edge turns red too.
- **A mark on the bar** where a boss gets furious (el Tigre, at half her health).
- **The hurricane has its own picture**, a palm bent over the beach, with the sea on top of it while it comes up; its bar is blue, because it is time and not health.
- **It sits right under the HUD's rows**, and goes under a card or a note only while one is there. It is as wide from the first as its longest line, so it never jumps.
- The words of a teammate's mark no longer land on what the player is saying.

## Impact

- Specs: `ui-shell`, `creatures-ai`.
- Code: `BossPlate` (new), `BossBar`, `StormBar`, `PartyMarks._beside`; `CreatureData.bar_face`, `HurricaneTuning.bar_face`.
- Art: `boss_*.png`, drawn by the new `tools/art/bosses.py`; `window_warned.png` in the window kit.
- No rule, number or message changes. One English line is shorter, so that the window keeps clear of its neighbours.
