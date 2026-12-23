## Why

People no longer say the same thing in every run, but the player's own character does. On reaching the sunken freighter they say the sentence they said last time, and the same goes for every shape of reef, the lighthouse, the storm key, the last sandbar. The norte has one sentence a level, the last tide one a step, a squall one for each case, and a run has three or four squalls. These are the lines a player is surest to read, because they show over their own head with nobody else talking, and on the fifth run they know them by heart.

## What Changes

- Everything the player says on their own on every run has two or three other ways: the kinds of island, the norte's three levels, the last tide's three steps on the sandbar and on the buoy, the squall, the breeze, the heat dome and the fog as they start, lightning that falls near, the hurricane's three moments, the red tide and the king tide. A squall felt coming has nine ways, not six.
- The first time in a profile each is said the way it always was. After that comes one this player has not said, in this run or an earlier one, and once all were said, the one said longest ago.
- Every way says the same: what is there, which way it lies, what stops working and what to do.
- 85 lines in Spanish and English, in the tone of `reirse-de-to`.

## Capabilities

### New Capabilities

### Modified Capabilities
- `ui-shell`: "The same news in other words" added.
- `weather-daynight`: "Squall forecast" holds up to nine lines.

## Impact

`game/scripts/run/otros_ojos.gd` (new), `game/resources/dialogue/voz_propia.tres` (new), the seven HUD watches that speak for the player, `recuerdos_keeper.gd`, `chain_variants.gd`, `tide_keeper.gd` and `squall_pressure.tres`. Words only: the sky, the tide, the islands and the run do not change, and nothing is sent.
