> v2. The ninth of the ten changes of the challenges (`docs/v2/README.md` has the order). After `las-medidas`, which it is a file of, and after `felo-y-el-tareco`, whose deck, rope and landing it uses as they are. Written on 2026-12-23 against main at `7106203d`, its drawing tried in the running game on 2026-12-27 on `a826fdd9d`; check the file names again before starting.

## Why

Whoever leaves for Miami leaves with somebody else's parcel. There is always an aunt, there is always a cousin over there, and it is always "a little nothing". This medida is that parcel: a box that weighs like a stove, clucks now and then, and must not be opened. It is the only one of the eight with a question in it, and the answer is the prize: what was in the box is told on the last page and nowhere else.

The first sketch said "you carry a heavy package to land", and counted on today's code that is one drag: whatever rides on the raft lies by the raft again on the next beach. So the box needed something of its own that keeps it in the trip without making it a chore. What it has is that **you cannot lose it**. Leave it behind and it gets there before you, and waits at the other end of the island, clucking.

## What Changes

- **A box on the first beach**, a dozen steps from the raft, that you hear before you see. It is a heavy find: one person drags it, two carry it. The first time you take hold of it you read what it says: «Pa' tu primo. No la abras.»
- **It takes the raft's one place**: a drum, a battery or a motor stays on the beach. Only the thing Felo gives goes before it, because whoever dragged a barber's chair to the raft meant it.
- **At sea it is as Felo's thing**: loose, a swell or a squall takes it; one rope ties it down for that crossing and comes back to your bag on the sand; without a rope, in a swell, you hold the box or you hold the raft. On the last beach, for whoever has none, a rope lies beside it.
- **It always turns up.** If it did not ride with you, however that came about, it is on the next island you stand on, half a minute's drag from the raft, and it clucks so you can find it.
- **Leaving it on purpose weighs.** Whoever sails off with the box still on the sand lands with 10 Ánimo less, and every way off says so first. If the sea took it, or the cutter took you, nobody blames you.
- **There is something in it.** A white feather sticks out of a hole; now and then it goes in, and an eye looks out, sees you, and puts the feather back as if nobody were home. At night the eye shines.
- **It clucks as you drag it**, and the patrol boat hears it, if it is near. On the third crossing it lets slip something of what it is.
- **At the end you are told what was in it**: one of six things, by the trip's number, told in one of three ways: it came dry beside you, it came with you after going some way by itself, or you landed and it did not. Even then nobody loses it for good. It goes on by itself and gets somewhere.
- **The rubber stamp asks for the box.** Without it there is no «ENTREGADO».
- **Solo:** all of it, offline. One player drags it alone, and it never lies farther than they can manage.

## Capabilities

### Modified Capabilities

- `medidas`: ADDED "El encargo", "The box that gets there first", "The box at sea".
- `player-movement`: MODIFIED "Delivering a heavy find" (the box's place in the order, and its own way ashore).
- `endings-progression`: ADDED "What was in the box".
- `art-pass`: ADDED "The aunt's box, drawn".

## Impact

- New: `game/resources/medidas/encargo.tres`, `game/scripts/run/encargo.gd` (the box's keeper on the session, and `Encargo.inside`), `game/resources/encargo_tuning.tres` and its class, one row in `heavy_loads.tres`, `resources/npcs/tu_tia.tres` (never placed; it only carries the ending role, with a condition of its own), `resources/dialogue/tu_tia.tres` (the eighteen lines of the last page), three sheets of drawings (`docs/v2/art/el-encargo.md`) and the node that plays them.
- Changed: `scripts/interaction/heavy_loads.gd` (`cargo_for`: the box after Felo's thing and before the nearest; how far behind a find follows, by its row), `scripts/interaction/heavy_load.gd` and `scenes/art/heavy_look.gd` (a find with a picture that moves, and its string), `scripts/interaction/interactable.gd` (how high its prompt and the mark of it stand), `scripts/levels/island_travel.gd` (who rode, who was left; one name more in `SESSION_NODES`), `scenes/ui/interact_prompt.gd` (what every way off says, and those two heights), `scripts/run/libreta.gd` (one promise fewer), `resources/run_save_tuning.tres`, `scripts/crossing/crossing_tareco.gd` (of `felo-y-el-tareco`: it takes any row of its kind), `scenes/crossing/crossing_hazards.gd` (where the drop of the leak beside it hangs), `scenes/shell/game_shell.gd` (the stamp asks a flag), the sound bank (one cluck), `tests/helpers/run_bot.gd`.
- A run without this medida has no box and nothing of it changes.
- Documents: `docs/GAME_DESIGN.md` §14, `docs/CONTENT_MANIFEST.md`, `docs/JOKES.md`, `docs/v2/daily-seeds-challenges.md`.
- About 1,350 lines: 560 of code, 510 of tests, 280 of texts, data and documents. One pull request.
