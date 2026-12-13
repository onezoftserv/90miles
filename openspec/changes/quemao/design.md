# Design: quemao

## Context

- Heat (`SurvivalRules.next_heat`): +0.75/s in direct sun between 10:00 and 16:00 (times the weather's heat factor, ×2 in scorching calm), −0.75/s anywhere else, 0 at night. At 100 sunstroke starts (blur, speed ×0.6, forced visions) and holds until heat falls under 60. `MeterContext.in_direct_sun()` is the day phase, not shaded, not in the water; a rider on a deck is not in the water, and a toldo shades the deck.
- `SUNBURN` exists (`DataEnums.Status`): `cae-mal` gave it a row ("Quemao", a full bar) and a source, the guao's touch, through `SurvivalMeters.start_draining_status(SUNBURN, 20, -10)`: a timed status with a drain of health that never goes under the bleeding floor. Sábila's use ends it (`aloe.tres`, APPLY_STATUS off) and refuses when there is nothing to cure ("No 'tás quemao.").
- `empapao` set the pattern this change follows: a status that shapes Calor (a rise is the soak factor of itself, a fall is untouched) and a synced number for its bar (`wetness`). Bleeding's time reaches every peer as `bleeding_left_s`.
- Today `set_status(active)` restarts a timed status at its tuned time, and `start_draining_status` sets the time and the drain rate together: a drain lasts as long as the status does.

## Decisions

### D1. The source: Calor 100 in direct sun
The host burns a player in the tick where their Calor stands at the sunstroke mark while they are in direct sun (`in_direct_sun()`), on land or on a deck. While that holds, the burn's time stays at full. Shade, water and night cannot burn, and they cannot reach 100 either. Reasons: TASKS.md's own suggestion ("reaching sunstroke in direct sun"); one cause the player can see coming on the Calor bar and avoid; nothing new to tune.
Rejected: a hidden sun dose that builds over the day (a second, unseen heat meter), and burning at any sunstroke (a player can carry sunstroke into shade; the burn is the sun's, not the heat's).

### D2. A day long: 720 s
The sun's burn lasts `sunburn_s` = 720 s, one full day of the game's clock, then ends by itself. A noon's burn carries into the next noon, which is when it matters. Sábila ends it at once. Rejected: half a day (360 s), which ends before the next midday and so never changes anything after the first sunstroke; until cured, which turns one bad noon into a whole run's tax for a player with no sábila.

### D3. The effect shapes Calor: a rise ×1.5
While burnt, a rise in Calor is `sunburn_heat_rise_factor` (1.5) times what it would have been; a fall is unchanged. With soaked clothes both factors apply (0.5 × 1.5). From 0, noon sunstroke comes after 89 s instead of 133 s (44 s instead of 67 s in scorching calm). Heat never costs health (GAME_DESIGN §4), so neither does the burn. Rejected: a health drain (it would make the sun a damage source, against §4); slower cooling in shade (invisible: the Calor bar reads the same either way); a morale cost (the burn is about the sun, and Ánimo already has its own sources).

### D4. One status, two sources
The guao's burn and the sun's burn are the same `SUNBURN`, one row, one cure. Each applies D3 while it lasts. Rejected: a second status for the sun. Two rows that both read "Quemao" and one sábila for both would only confuse.

### D5. A drain runs for its own time; a restart keeps the longer time
`start_draining_status` now records how long its drain lasts (`_status_drain_left_s`) and stops the drain when that runs out, even if the status goes on. Any timed status started again keeps the longer of what it has left and the new time (`_prolong`). So a guao touch on a sunburnt player drains its 10 health over its 20 s and leaves the sun's day in place; a sun burn on a player touched by the guao holds the day and does not stretch the guao's drain to 720 s. Bad food's poison and an oyster's cut, whose times are always equal, behave as before. Rejected: special-casing the sun in `set_status` (the same double-source problem would come back with the next source).

### D6. The time on every peer
`SurvivalMeters.burn_left_s` is written with the status's time and synced (player synchronizer property, spawn and on change) like `bleeding_left_s`. The "Quemao" row's bar is `burn_left_s / sunburn_s`, so a guao burn shows a short bar (20 of 720) that empties in 20 s: honest about how long it lasts. A client never sets it.

### D7. Said once per burn
When a player's `SUNBURN` bit turns on, `MeterVoices` (every peer, from the synced flags) puts that player's `burnt` line over their head once, in the quick-chat bubble, unless the player cannot speak now (the same `_quiet` rule as the other lines). A burn that is still on says nothing more; a new burn after it ended speaks again. Two handwritten lines in Cuban speech with English. Feedback only.

### D8. Companions do not burn
Their simplified meters have no heat (`papo` D6). Unchanged.

## Reference games

- **Shattered Pixel Dungeon:** `Buff.prolong` (actors/buffs/Buff.java) postpones an active flavour buff to at least the new duration instead of adding a second one, and `FlavourBuff` shows its turns left. Borrowed: D5's longer-time rule and D6's time on show.
- **Brogue CE:** `player.maxStatus[...] = max(player.maxStatus[...], player.status[...])` (Combat.c) keeps the longer of two doses of a status, and the sidebar draws a status as a bar of `status / maxStatus`. Borrowed: D5 and the bar. Rejected: a sidebar per status with its own name per monster.
- **DCSS:** durations (`duration-data.h`, e.g. `DUR_POISONING`) end by themselves and print a message as they start and end. Borrowed: D7's line as the burn starts. Rejected: messages at the end (the row going away and the existing "Sin quemadura" float already say it).
- **DST:** wiki page *Overheating*: a warning before the harm, and clothing that divides the rate instead of blocking it (a hat buys time, not immunity). Borrowed: the burn as a rate, not a wall, and the hat left as it is (it already divides the heat that leads to the burn). Rejected: damage from heat. No numbers or text from DST.

## Risks / Trade-offs

- The run bot's careful policy steps into shade at Calor 80 at midday; burnt, it climbs from 80 to 100 in 18 s instead of 27 s, so it may reach sunstroke on its way to shade more often. Measured in tasks 4.x against la-medida's bands; heat costs no health, so the expected effect is small.
- A player who joins mid-run or rejoins starts with no burn (the status rides the body; a rejoin keeps its meters).
- The guao now also makes the sun worse for its 20 s. Small, and it reads as the same burnt skin.
