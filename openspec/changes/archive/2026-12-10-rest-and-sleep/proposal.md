# Proposal: rest-and-sleep

## Why

Two gaps the DST study (`docs/REFERENCE_DST.md`, the engagement review's "La siesta" and "Sleep fade") names:

- **Energy has one source.** Energía comes back only from a meal (+10). A player who swam or built all morning has nothing to do about it at midday but eat the food the crossing needs.
- **`SurvivalMeters.sleep_night()` has no caller.** The survival spec has had "a full night in shelter: +50 energy" since the first meters change, and nothing in the game can sleep. The night is 300 s of waiting by the fire whether or not anything comes.

Both are the same act, lying down, and both are a gamble against what the island sends: thieves by day, the raid and the patrols by night.

## What Changes

- **A rest button** (`rest`: R on the keyboard, RS on a gamepad, on the Controles card as "Descansar, dormir"). Pressing it asks the host to lay this peer's player down where they stand. It works on the ground on every island, the reefs included: no bench, no item.
- **La siesta.** Between 12:00 and 15:00, on land, on a shaded cell (a palm's shade, the hut). While it lasts: +0.4 energy per second (never past the starving cap) and 0.1 thirst per second on top of the ordinary drain; the shade cools as it always does. The player's eyes are closed: their screen is covered (the wave-1 `ScreenFade`), so they see no thief, no patrol and no prompt; sound still reaches them. It ends at once on any press of their own, on a hit (a loss of more than 0.25 health in one host step: a pinch, a sting; a slow drain such as bleeding is no hit), when thirst runs out, and at 15:00.
- **Sleeping the night.** At night, on land, within 5 tiles of a lit fire or on a hut cell (a roof), the same button lies the player down to sleep. While **every living player on the island** sleeps, the host's whole simulation runs 6 times faster: the clock, the weather, the raid's countdown, the patrols, the fires' burn and every meter run on the same faster time, so the night goes by in about 50 s and nothing is skipped or moved. A raid's warning or march, or a patrol squad landing, wakes every sleeper at once (and nobody can lie down while one is under way); a hit, an empty thirst, the fire going out (with no roof) or their own press wakes one. At dawn every sleeper gets up, and whoever slept at least 150 s of that night's clock gets `sleep_night()`: +50 energy.
- **On every peer.** The host tells each peer who rests and the party count; each peer closes its own player's eyes (warm dark for a siesta, night blue for sleep), reads "Durmiendo…", "2 de 3 durmiendo" and "Cualquier tecla pa' levantarte" over them, and draws a small "z z" over every resting body. A refusal or a waking reason is one line on that player's screen ("Sin candela ni techo no se duerme.", "¡Arriba to' el mundo, que viene algo!"). Where a rest is possible the player sees the standing hint "[R] Echar una siesta" or "[R] Acostarte a dormir".

## The gamble

- **Siesta:** energy now against thirst and against whatever walks up while you cannot see. A crab at your stash is heard, not seen.
- **Night:** a fogatica burns 150 s and the night is 300 s, so sleeping a whole night by one costs a feed (the fire going out wakes you) or the bench's 360 s fire, and where there are patrols the smoke is still smoke. The raid's delay is rolled as before and counts down on the same faster clock: asleep, the warning comes sooner in real time and wakes everyone with the warning's full length still ahead. Staying up keeps the fire and the stash watched; sleeping buys +50 energy for the crossing and a short night.

## Solo

Everything here is a one-player action. A lone player is the whole party: lying down by their own fire at night is "everyone asleep", so the night runs faster for them at once, with no count shown. A lone player takes a siesta alone. `test_rest_and_sleep_solo.gd` runs with exactly 1 player, offline (no hosting, no port, no second peer); `test_rest_and_sleep_net.gd` runs a host and one client.

## Numbers (provisional, all in `game/resources/rest_tuning.tres`)

| What | Value | Field |
| --- | --- | --- |
| Siesta hours | 12:00 to 15:00 (180 s to 270 s since dawn) | `siesta_start_s`, `siesta_end_s` |
| Siesta energy | +0.4 per second (a whole siesta: +36) | `siesta_energy_per_s` |
| Siesta thirst | 0.1 per second on top of the drain (a whole siesta: 9 more) | `siesta_thirst_per_s` |
| Fire reach for sleep | 5 tiles | `sleep_fire_radius_tiles` |
| Faster night | 6 times | `sleep_rate` |
| A full night | 150 s of the night's clock asleep | `full_night_s` |
| A hit | more than 0.25 health in one host step | `hit_epsilon` |
| Eyes | close 0.6 s, open 0.25 s | `close_eyes_s`, `open_eyes_s` |

`sleep_energy` (50) stays where it was, in `survival_tuning.tres`.

## Calls made without the owner (review after playing)

1. **One switch for time: the engine's time scale on the host**, set to 6 only while everyone on the island sleeps and back to 1 the moment anyone is up. It is the only way every host timer (clock, weather, raid, patrol lap, fire burn, meters, crafting) stays on one clock with no edit to any of them. Nobody is acting while it is on, by the rule that turns it on.
2. **A button, not an interactable.** Rest needs no target; a new action keeps the interact press for pick-ups and fires.
3. **Sleep gives its energy at dawn, all or nothing** (150 s slept), through the existing `sleep_night()`, rather than a trickle. Being woken by a raid and going back to sleep keeps the seconds already slept.
4. **A roof is the layout's hut cells.** The raft's toldo is at sea and is not a bed. Reefs have no hut: a fire is the only bed there.
5. **A downed, captive or disconnected teammate counts as awake**, so the night never runs faster over someone's downed timer.
6. **No sleep at sea, no health from sleep** (the DST note's "sleep heals but costs hunger" is a later survival change).
7. **No new sound.** The fade is silent; raid and patrol cues play as they did, which is how a sleeper learns of them.
8. **No lying-down pose.** The body stands still with a "z z" over it; a pose belongs to the player look.
