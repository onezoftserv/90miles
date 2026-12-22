# cada-uno-en-su-lao: the reefs' people and places stand apart

## Why

48 reefs of 16 runs toured whole (2026-12-22), everything that stands on them timed and measured:

- The two crews of balseros both camp by a palm, the first and the last. A reef's palms are one grove, so on every reef where both camp (6 of 48) they stand within two tiles: eight figures, two piles and two names over each other, and each crew says it is alone.
- On 7 of the 16 fifth reefs a crew camps on Fefa's doorstep, in the same grove.
- Garrido, on his days, stands on the cell beside Ramón's, and the two prompts take turns under one step.
- Tito and Yoyo stand one or two tiles apart on every fifth reef, both at the flotsam line, beside the raft's site. The fifth has five people of its own and the fourth has one.
- The wrecked raft, a place to mourn, may stand on a reef that already has its empty raft: two rafts with nobody, a screen apart, one with a rite and a weight on the Ánimo and one with neither.

## What Changes

- The balseros' camps are stood after everybody else, twelve tiles or more from anyone, on the nearest free sand to their palm. Their hail no longer says "by the palm".
- Garrido stands three tiles off Ramón, still by the traps.
- Yoyo waits on the fourth island's reef, not the fifth's.
- On a reef, the wrecked raft is the empty raft: the rite is held there, and it weighs there. A raft that the coast guard marked as rescued is no place to mourn, and there the wreck stands on its own.

## Capabilities

### New Requirements

- `npcs-dialogue`: "Camps keep apart".

### Modified Requirements

- `npcs-dialogue`: "The other balseros' camp".
- `island-generation`: "Places with an aura".

## Impact

- `game/scripts/data/npc_spawn_rule_data.gd` (`apart_tiles`), `game/scripts/npc/npc_placement.gd`, `npc_keeper.gd`; `los_del_motor.tres`, `otros_balseros.tres`, `garrido.tres`, `yoyo.tres`, `otros_balseros_talk.tres`.
- `game/scripts/data/set_piece_data.gd` (`stands_at_poi_id`), `game/scripts/animo/animo_places.gd`, `animo_place.gd`, `balsa_rota.tres`.
- The host chooses the cells, as before, and every peer works the wrecked raft out from the island, as before.
