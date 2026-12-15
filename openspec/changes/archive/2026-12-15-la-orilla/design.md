# Design: la-orilla

## The rule

`PlayerBody._update_winded` runs at the start of each movement step (host and a predicting client alike, from the replicated energy): in the water, not on a crossing, energy at 0 sets `winded`; reaching the breather's cap (25, never above the starving cap) or any land clears it. While winded the step takes a hands-off intent, so the movement model floats the body on the current, and the meter context marks it `still` and `winded`, so the breather runs at `winded_energy_per_s` (1.5) after its usual 5 s wait. Empty to 25 takes about 22 s.

Before this, a float got its breath back only with hands off ("A float keeps its breather"), and the movement model ignores strokes at 0 energy anyway, so a player holding the arrows floated with no energy coming back, for as long as they held them.

## Decisions

- **D1. Float and recover, not wash ashore.** DST washes a drowning player up on shore with a penalty; here the sea around an island is part of the stealth game (the coast guard, the shallows), so a free teleport to the beach would be both a punishment and an escape. Floating keeps the player where the current takes them and gives them back enough to swim about 25 tiles.
- **D2. Strokes ignored until 25.** If any energy let the player swim, a held arrow would spend each trickle at once and restart the wait (5 s), crawling forward a pixel at a time. Ignoring strokes until the breather's cap gives one clear pause and then a real swim.
- **D3. 1.5 a second.** The breather's 0.5 would mean 55 s afloat; 1.5 makes the pause about 22 s, long enough to matter (thirst runs, the boat may pass) and short enough not to be dead time.
- **D4. Lines, not a HUD hint.** The game already speaks meter states through the player's mouth (meter voices); the swim and winded lines use the same bubble and the same quiet rules, in the Cuban voice.
- **D5. No drink spots on the reefs.** Thirst ends most runs (careful solo: every loss in the measure below is thirst, mostly on island 6, after 700-1000 s there). Reefs carry coconuts (5 falling to 2 by island 6) and rain cups, and the meter voices already say where water comes from ("de coco, de lluvia, de pozo"). Thirst as the late reefs' pressure is the design (the drought of DST's summer); a drink spot would push careful runs past the 35-55% target the rebalance set.
- **D6. Islands 3-5 keep their length.** The run bot stays 20-100 s on them because it arrives with the raft and enough rope to mend at once; it never explores. A person exploring takes the reefs' tours (about 130-160 s on islands 3-5, measured by test_reef_growth) and finds their routes, creatures and pick-ups. Forcing a stay (worse raft damage, fewer carried materials) is a balance change across the whole run and belongs with the redesign thread's pacing work.
- **D7. The name box stays a modal window**; it only darkens the menu behind it more (60%).

## Reference games

- **Don't Starve Together** (wiki pages "Drowning", "Ocean"): out of the boat, a player who stays in the ocean drowns and washes ashore with health, sanity and item losses. Borrowed: running out in the water is a setback with a price (here, time adrift and thirst), never a soft lock. Rejected: the wash-up (D1).
- **Brogue CE** `src/brogue/Time.c`, `applyGradualTileEffectsToCreature`: deep water makes a swimmer drop items and drift, and they keep swimming. Borrowed: the water pushes you around while you are weak.
- **DCSS** `crawl-ref/source/player.cc`, `player::slow_in_water`: a non-swimmer is slowed in water rather than stopped. Borrowed: being weak in water slows you, it does not freeze you forever.
- **Shattered Pixel Dungeon** `actors/hero/Hero.java`, `rest` and the resting regeneration: resting is a deliberate pause that gives health back faster than moving. Borrowed: a pause that gives back faster than the normal trickle.

## Measured (run bot, seeds 1-20, wins of 20, careful = attentive --sight=11)

| | careful solo | careful four | novice solo | novice four |
| --- | --- | --- | --- | --- |
| main c0db7a9, without this change | 8 | - | - | - |
| with la-orilla | 8 | 7 | 1 | 0 |

No measurable effect on the bot (it rarely runs dry at sea). Careful solo was 11-12 before main took the new routes and the stove at sea (#168, #171); 8 of 20 (40%) is still inside the 35-55% target, and every careful loss is thirst. Logs: project files `rebalance/orilla-logs/`.
