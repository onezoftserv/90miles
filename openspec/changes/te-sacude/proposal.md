## Why

Two merges of the same night met here. With `el-sueno-cunde` a night asleep goes by twenty times faster, about fifteen seconds. With the companions worth taking along, more runs have one walking beside the player. A companion with nothing left to drink loses 0.5 health a second of the clock: from full health it is dead in 200 s, two thirds of a night, and ten seconds of the player's evening.

All of that happens behind closed eyes. The badges are under them, the companion's calls are said over a head nobody sees, and nothing wakes the player: the sleeper's own thirst does, a dying fire does, a companion's thirst does not. You lie down beside Marisol and get up beside a body, with nothing said in between.

## What Changes

- While the whole party sleeps, a companion on the island who runs dry (thirst 0, its flask empty) wakes everybody, and they read who and what: "Marisol te sacude: ni una gota en el pomo. Sin agua no llega a mañana."
- One close to dying of thirst or hunger (the health at which its badge says "'Tá mal") wakes them once more.
- One who dies while everybody sleeps is told at once, and by name.
- Each is told once. Whoever lies down again knowing it sleeps on: the bed is never refused.

No number moves: what a companion drinks, eats and loses is as it was.

## Capabilities

### New Capabilities

### Modified Capabilities
- `survival-meters`: a new requirement beside "Sleeping the night", "A companion in trouble wakes the sleepers".

## Impact

- `game/scripts/world/rest_keeper.gd` (three notes, who the line is about), `game/scripts/npc/companion_keeper.gd` (`trouble_of`), three lines in `game/resources/hud_text.tres`.
- Tests: `test_te_sacude_solo.gd` (one player, offline), one more in `test_rest_and_sleep_net.gd`.
