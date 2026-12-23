# Design: el-sueno-cunde

## What there is today

Main 1efef8f9 in a real window (`tools/net/two_windows.py`), alone, energy 20, asleep under the hut from nightfall: the pace was 6, the night took 49 s, energy read 20 all the way and 70 in the frame dawn broke. Under a small fire it read 20 to the end: the fire (150 s) died before the paid sleep (150 s) was whole.

A rest gave less the more it looked like one: standing still gives 15 an hour of the clock (up to 25), a siesta 12, a night's sleep 10 at best and usually 0.

## Decisions

- **D1. By the second, and kept.** `sleep_energy_per_s` 0.7: 21 an hour, an empty bar full in 143 s of the clock. A small fire burns 150, so one is enough, with a few seconds to spare for lying down. Nothing depends on a threshold any more, so no line has to explain one. This reverses `rest-and-sleep`'s "one award at dawn".
- **D2. More than before for a whole night (up to 100, not 50).** Sleep is the one rest that costs something (a fire that smokes, closed eyes, the hours), so it has to be the best one, and "your energy back" is what a player expects of it. Anyone who slept five hours was already told "descansas". Half a night gives about what the whole one did.
- **D3. Waiting rests too.** `la-espera` D2 gave the wait nothing so that it is never better than work. It still is not: 12 an hour, the siesta's, while thirst and hunger run. Before, lying down in the shade switched off the breather that standing there gives.
- **D4. 20 times, in steps of 0.1 s.** Godot's time scale does not add physics steps, it makes each one longer: 0.1 s at a pace of 6, the size every hit, walk and fire has been run at while asleep since the first version. At 20 they would be 0.33 s. So the world takes 200 steps a second while it runs that fast (`longest_step_s`), a little over three a frame, under the engine's limit of eight. A computer that cannot keep up sleeps slower and skips nothing.
- **D5. The table keeps 6.** The dominoes are watched, not slept through.
- **D6. Real seconds for people.** Everything that belongs to the world runs on the world's clock. What waits on a person or a cable does not: `LineWatch` (2 s of silence, a sign of life every 0.25 s), the 10 s to join, a dead friend's crab, a dropped player's time to come back, a speech bubble on a dead host's screen, the closing of the eyes, the "z" and the pulse of an almost empty bar, and the save every 3 s. `EarClock` already does this for what is heard.
- **D7. The bar is the HUD's.** Same picture, ramp and number, with the green arrow while the rest still gives more, so nobody has to learn it. It stands over the closed eyes because the cover hides the HUD.
- **D8. The night is not skipped.** The raid, the tide, the fire, thirst and hunger all go through the same seconds. Sleep stays a gamble.
- **D9. A run gone on with keeps the energy it had.** `la-pausa-larga` D2 gives back the lower of the landing's meters and the last ones, so that stopping never pays. After a night's sleep it charged the hours, the thirst and the hunger and took the energy away; found by closing the window in the play test. Energy cannot be slept back twice that way, because the clock does not go back. It can be eaten twice, because the island's food does come back: so a kept run counts what lying down gave (`SurvivalMeters.rested`) and only that is added to what the player landed with.
- **D10. A friend at sea holds the clock.** Whoever crosses alone is not one of the party that must sleep, so the ones ashore ran the whole host 20 times faster over a raft that somebody was steering: a crossing of 75 s in under 4. While somebody alive is out on a crossing the pace is the ordinary one, and the closed eyes say why ("Hay gente en la mar: el tiempo va a su paso").
- **D11. The hint promises what will be paid.** The night left is not enough: with no roof the sleep ends with the fire. The number counts the last fire's wood, so a dying fire says "+21" and not "+100". Hunger is left out: it empties slowly, and the closed eyes say so when it holds the bar down.
- **Solo.** One player is the whole party: every rule here is written and tested for one, offline.

## Reference games

- **Don't Starve Together** (wiki: *Tent*, *Siesta Lean-to*, *Straw Roll*, *Sleeping*; our note "Health, healing and sleep" in `docs/REFERENCE_DST.md`): a sleeper's meters rise bit by bit for as long as they lie there, and whoever gets up early keeps it. Borrowed now, after `rest-and-sleep` turned it down. Kept from before: the night runs faster only when everyone sleeps. Rejected: a tent to build and wear out.
- **Shattered Pixel Dungeon** (`Hero.rest`, `Hero.interrupt`): rest pays by the turn and an interruption takes back nothing. Borrowed.
- **Brogue CE** (`autoRest` in `Time.c`): resting many turns takes an instant and ends when there is nothing more to gain. Borrowed: the haste, and the line that says there is no more to gain. Rejected: getting up by itself, because the rest of the night still has to pass.
- **DCSS** (`player_regen` in `player.cc`, `interrupt_activity` in `delay.cc`): regeneration goes on whatever ends the rest. Borrowed as D1.

As the earlier changes about rest recorded them; their sources were not read again for this one.

## Measured

In a real window, alone: energy 21 to 100 while the clock raced; a small fire lit at 02:30 with energy 0, awake at dawn with 73 (this machine draws in software at 18 frames a second and reached about 15 times the pace, so the night took 19 s). With two windows, host and client: "1 de 2 durmiendo. Falta Balsero" at the ordinary pace, then both bars rise and both clocks race.

The run bot, careful (`--policies=attentive --party=1 --sight=11`), seeds 1 to 40, on main 3d263735 and on this change before its review: 27 of 40 landed on both, seed by seed the same end; 38 runs are the same run, and the two that differ slept in the family's bed. It says that nothing else moved. It does not say how much easier a player who sleeps has it, because this bot goes through a whole run without lying down by a fire: for that there are only the numbers under "Risks".

## Risks

- **Difficulty.** More energy in the morning. The final difficulty check should count it: +21 per hour slept instead of 50 at dawn after five.
- **`Engine.physics_ticks_per_second` is global**, as the time scale is. Both go back together when anyone gets up, when the island is left and when the run ends (the keeper's `_exit_tree`).
