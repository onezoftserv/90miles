> v2. The sixth of the ten changes of the challenges (`docs/v2/README.md` has the order). After `las-medidas`, which it is a file of. Written on 2026-12-23 against main at `7106203d`; check the file names again before starting.

## Why

In a neighborhood with no gas and one match, nobody goes without coffee: somebody lights the stove, and the rest come with a stick. This medida is that street. You may light nothing by yourself. Every fire has to come from another fire.

Taking fire away and stopping there was tried and is hardly a challenge: the careful bot landed the same nine runs of ten without it. It only loses sleep, light and hot food, three things that stop working with nothing to do about it. What makes it a game was already in the game, half used: now and then somebody lights a fire on the far point of a cay and leaves, and its smoke brings the guard. Here there is one on nearly every island. So the evening has an errand: there with a stick, back with a flame that lasts ten seconds a stick, a fire of one's own at home, and the guard on the way to the other one.

## What Changes

- **No match, no lighter, no flint works.** A fire, a lamp, a torch or the raft's stove catches only within two steps of a flame that is already burning, and then at once.
- **Somebody else's fire on every island it fits**, the first included: the sandbar, the coast cay, the mangrove, the reef and the rocky key. As ever it is on the far point, comes half a minute to a minute and a half after the landing, and after a while brings the guard. It burns through the first night, nobody can put it out, and whoever lit it left a cup of boiled water beside it for each of you. A boat that came only for the smoke leaves afterwards.
- **A stick of driftwood carries the flame.** Held to a fire it catches and burns ten seconds in the hand, by day too, and then the next stick of the stack. Water puts it out, and in the rain it burns three times as fast. Two friends make a relay of it.
- **A flame of one's own can be kept:** feed the fire, or hang the lamp on the raft beside one, and it goes along to the next island, unless a squall puts it out on the way.
- **Nothing says to light a fire without saying whose:** the rest, the raid, the trap and the fishing boat have other words while it lasts.
- **Solo:** the errand is for one, offline.

## Capabilities

### Modified Capabilities

- `medidas`: ADDED "Ni un fósforo", "Fire comes from fire", "The neighbor's fire".

## Impact

- New: `game/resources/medidas/fosforo.tres`, `game/resources/candela_ajena.tres` (the reach of a flame, the stick) and its class.
- Changed: `scripts/light/light_keeper.gd` (what is lit in a hand and on the ground, a flame near), the thing that lies on the ground (`WorldItem.lit`), `scripts/crafting/crafter.gd`, `scenes/structures/fire.gd` and `scenes/structures/raft_stove.gd` (they ask for one), `scripts/world/humareda.gd` (more than once a run), `scripts/npc/informer_keeper.gd` and `scripts/ai/creature_spawner.gd` (the boat that came for the smoke goes), `scripts/world/rest_keeper.gd` and `resources/hud_text.tres` (words), `tests/helpers/run_bot.gd`.
- The raft's lamp, lit or out, goes to sea and back as the stove does: `scenes/structures/raft.gd`, `scripts/routes/island_routes.gd`, `scenes/shell/game_shell.gd`, `scenes/crossing/crossing.gd` with its snapshot and its result, `scripts/levels/island_travel.gd`, `scripts/run/run_save_keeper.gd` and `scripts/run/run_save.gd` (it copies what the island had key by key).
- Values over held files: `chance` and `min_island` of `resources/set_pieces/others_fire.tres`, `burn_s` of `resources/humareda_tuning.tres`, the raid's line of `resources/threat_tuning.tres`.
- A run without this medida changes in nothing.
- Documents: `docs/GAME_DESIGN.md` §6 and §14, `docs/ISLANDS.md`, `docs/CONTENT_MANIFEST.md`, `docs/JOKES.md`.
- About 1,150 lines: 430 of code, 530 of tests, 190 of texts, data and documents. One pull request.
