# Proposal: yusnavy

## Why

Papo, Dayana and El Chino are built (`papo`, `dayana`, `el-chino`). `docs/CHARACTERS.md` lists Yusnavy next: 31, a left-handed pitcher who had a tryout with a Dominican academy and never got the visa, found on the rocky key throwing stones at gulls. His skill is his arm (thrown weapons do 3x damage; he throws a rope to a swimmer 10 tiles out), and his need is the same arm: swimming more than 20 tiles injures it until he has rested a night. With him the lot holds three companions, so a run meets one to three, and the run as a whole is now capped at three with Papo's wreck counted.

## What Changes

- **Yusnavy is content** (`resources/npcs/yusnavy.tres`, `dialogue/yusnavy_talk.tres`, `dialogue/yusnavy_libreta.tres`, `scenes/npc/looks/yusnavy.tres`). His rule stands him on the rocks (terrain ROCK) of a reef cay, island 4 or 5, chance 0.35, through the lot. His block holds company, THROWN_DAMAGE x3, a stone range of 6 tiles (1 damage, one every 2.5 s), ROPE_THROW within 10 tiles (one every 10 s), and the status `brazo` (skills off, cured by a night's rest), which a swim crossing longer than 20 tiles gives him. His look is composed from the people parts: the cap, and an orange ballplayer's ramp.
- **New pure fields**: `CompanionData.stone_range_tiles`, `stone_damage`, `stone_period_s`, `rope_cooldown_s`, `swim_injury_tiles`, `swim_injury_status_id`. The existing `abilities` (`ROPE_THROW`), `ability_range_tiles`, `CompanionStatusData.cured_by_night_rest` and the `THROWN_DAMAGE` stat get their first reader.
- **`CompanionThrow`**: a pure helper for his stones (the nearest creature on to someone within range), his rope (the nearest winded or chased swimmer within range) and the arm (a crossing's swim length against his line).
- **The keeper**: each host step a companion with a stone range throws at its target on its wait, and one with ROPE_THROW hauls its target ashore onto the free dry cell beside it; both call out a line over its head on every peer (`call_out`). A swim crossing longer than its line gives it its injury status on landing. A companion ashore with the party from nightfall to dawn loses its statuses cured by a night's rest. A talk while it waits for that rest plays its `rest_needed` lines.
- **The badge**: a new need, REST ("Necesita una noche" / "Needs a night's rest"), after CURE.
- **The run cap**: a companion new to the run stands only while fewer than three have stood (Papo included).
- **The ending**: `ending_todos.tres` gains an `inning` slot before El Chino's credits: Yusnavy throws a stone out to sea and calls the end of the ninth. Lost, his patched ball lies on the empty chair in *Los que llegamos*.

## Solo

One offline player meets him on the rocks of his reef cay, keeps him, sees him stone a crab that comes for them, is hauled ashore by his rope when they run out of breath in the water, swims a crossing with him and finds his arm sore (no stones, no rope, "Necesita una noche") until a whole night ashore, rafts on with him and lands: *Todos*, with his ninth inning. `test_yusnavy_solo.gd` plays it through the real shell on a real reef cay, plus his death and his being left behind. `test_yusnavy.gd` holds the pure rules and the lot with three companions. `test_yusnavy_net.gd` checks a client's talk, his stone and rope decided on the host and seen on the client, the client's own body hauled ashore, his sore arm on the client's badge, and a joiner.

## Out of scope

- A rocky key chain (none is built; see design.md).
- Thrown weapons for players (no thrown item exists yet), and the *Pelota firmada* keepsake.
- Creatures turning on companions (none target a non-player in v1).
- AI lines (handwritten in v1).
