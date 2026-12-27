> v2. The sixth of the ten changes of the challenges (`docs/v2/README.md` has the order). After `las-medidas`, which it is a file of. Written on 2026-12-23 against main at `7106203d`; check the file names again before starting.

## Why

In a neighborhood with no gas and one match, nobody goes without coffee: somebody lights the stove, and the rest come with a stick. This medida is that street. You may light nothing by yourself. Every fire has to come from another fire.

Taking fire away and stopping there was tried and is hardly a challenge: the careful bot landed the same nine runs of ten without it. It only loses sleep, light and hot food, three things that stop working with nothing to do about it. What makes it a game was already in the game, half used: now and then somebody lights a fire on the far point of a cay and leaves, and its smoke brings the guard. Here there is one on nearly every island. So the evening has an errand: there with a stick, back with a flame that lasts ten seconds a stick, a fire of one's own at home, and the guard on the way to the other one.

## What Changes

- **No match, no lighter, no flint works.** A fire, a lamp, a torch or the raft's stove catches only within two steps of a flame that is already burning, and then at once.
- **Somebody else's fire on every island it fits**, the first included: the sandbar, the coast cay, the mangrove, the reef and the rocky key. As ever it is on the far point, comes half a minute to a minute and a half after the landing, and brings the guard: at once where a boat sails already. It burns through the first night, nobody can put it out, the rain can and then it is lit again once, and whoever lit it left a cup of boiled water beside it for each of you. A boat that came only for the smoke leaves afterwards.
- **A stick of driftwood carries the flame.** Held to a fire it catches and burns ten seconds in the hand, by day too, and then the next stick of the stack. Deep water puts it out, shallows do not, and in the rain it burns three times as fast. An oar, an axe or a nap do not: it stands planted beside you and burns on. Two friends make a relay of it.
- **A flame of one's own can be kept:** feed the fire, cross with a torch lit in the hand, or hang the lamp on the raft beside one and never knock on a door again.
- **Nothing says to light a fire without saying whose:** the rest, the raid, the trap and the fishing boat have other words while it lasts.
- **Solo:** the errand is for one, offline.

## Capabilities

### Modified Capabilities

- `medidas`: ADDED "Ni un fósforo", "Fire comes from fire", "The neighbor's fire".

## Impact

- New: `game/resources/medidas/fosforo.tres`, `game/resources/candela_ajena.tres` (the reach of a flame, the stick) and its class.
- Changed: `scripts/light/light_keeper.gd` (what is lit in a hand and on the ground, a flame near), the thing that lies on the ground (`WorldItem.lit`), `scripts/crafting/crafter.gd`, `scenes/structures/fire.gd` and `scenes/structures/raft_stove.gd` (they ask for one), `scripts/world/humareda.gd` (more than once a run), `scripts/npc/informer_keeper.gd` and `scripts/ai/creature_spawner.gd` (the boat that came for the smoke goes), `scripts/world/rest_keeper.gd` and `resources/hud_text.tres` (words), `tests/helpers/run_bot.gd`.
- What is seen of it (`docs/v2/art/ni-un-fosforo.md`): `scripts/light/held_light.gd`, `scripts/light/laid_light.gd`, `scripts/player/body_look.gd`, `scenes/art/player_look.gd`, `scenes/art/structure_look.gd`, `scenes/art/raft_fittings_look.gd`, `scenes/items/world_item_look.gd`, the bag's slots, `tools/art/gestures.txt`.
- At sea: `scenes/structures/raft.gd` (the lamp's job asks for a flame) and `scenes/crossing/crossing.gd` (what burns in a hand goes on burning aboard and as one lands).
- Values over held files: `chance` and `min_island` of `resources/set_pieces/others_fire.tres`, `burn_s` of `resources/humareda_tuning.tres`, the raid's line of `resources/threat_tuning.tres`, the cards of the flint, the lighter, the newspaper and the raft's stove.
- A run without this medida changes in nothing.
- Documents: `docs/GAME_DESIGN.md` §6 and §14, `docs/ISLANDS.md`, `docs/CONTENT_MANIFEST.md`, `docs/JOKES.md`.
- About 970 lines: 310 of code, 460 of tests, 200 of texts, data and documents; what is seen of it is apart (task 2.3). One pull request.
