> v2. The third of the ten changes of the challenges (`docs/v2/README.md` has the order). After `las-medidas`, which it is a file of. Written on 2026-12-23 against main at `7106203d`; check the file names again before starting.

## Why

Everybody eats crab in this game: raw, roast, by night with a net, by day with a kick at the nest. Nobody has asked the crab. This medida is his complaint.

Bigger waves were the first idea, and they change nothing: two crabs or nine, the answer is to stand in the sea for a minute and a half. What a raid really costs is that minute and a half, in water one does not drink. So the medida brings raids to nearly every night, the first one included, and with them the one thing a complaint office always has: a way to settle. Leave him his ration at the nest before dark, two bites of food a head, and that night nobody comes out. He gets his in full. It is more than most people can say.

## What Changes

- **Raids from the first night**, on the first island too, with more crabs in each wave, and with less time given to whoever lands at night: 45 seconds and not 150.
- **La cuota.** By day, anyone with food in hand can leave it at the nest: two pieces for each living player on the island, and one more for each night it has grown. Any food will do, spoiled or raw or a crab; sea grapes go three for one. Paid, no wave comes out until the next night is over.
- **With a late fee:** while the wave stands in line at the nest, he still takes it, for one piece more.
- **Kicking the nest in** still pays a raw crab and still does not stop that night's raid; and a nest that was kicked in takes no ration that day. Either you hit it or you pay it, and whoever kicks it in is named to the rest.
- **It is asked for** at dusk and, to whoever lands by night, on stepping ashore: how much, and which way the nest lies. And the nest asks for it all day: a crab waits at its door like a clerk at a window, with an empty plate before him for each piece he takes.
- **They stand in line.** The wave that used to crowd round the nest waits its turn, one behind the other, and the first one has the complaint in his claw.
- **What stops a crab is what stops it today:** the water, the beached raft, a fire, a torch, walking away, a tied bundle.
- **Solo:** two pieces, one person, offline.

## Capabilities

### Modified Capabilities

- `medidas`: ADDED "La venganza del cangrejo", "La cuota", "The ration is asked for".

## Impact

- New: `game/resources/medidas/cangrejo.tres`, `game/resources/cuota_tuning.tres` and its class, three sheets of drawings (the nest's clerk and its shut door, the plates, the crab with the complaint: `docs/v2/art/la-venganza-del-cangrejo.md`) and a small node that lays the plates.
- Changed: `scripts/ai/nest.gd` (a paid nest, what it is owed), `scripts/ai/raid_director.gd` (no wave out of one, the line they stand in), `scripts/ai/feeding.gd` and `resources/creatures/crab_nest.tres` (one counter more, which counts only with the rule on), `scenes/creatures/creature_handle.gd` (its prompt and its count), `scenes/creatures/creature.gd` (two numbers synced, on the nest alone, and its handle on in every state), `scenes/creatures/creature_look.gd` (the clerk, the shut nest, how high it stands, the first in line), `scenes/ui/interact_prompt.gd` (how high the nest's words hang), `scripts/apuntes/apuntes_keeper.gd` (one scrap for the whole line), `scenes/ui/raid_warning.gd` (rows over the warning), `scripts/run/run_save_keeper.gd`, `scripts/run/run_save.gd` and `scripts/run/party_save_keeper.gd` (the nest kept with the run), `scripts/animo/cangrejos.gd` and `scenes/ui/anima_control.gd`, where a dead friend walks as a crab, `resources/hud_text.tres`, `tests/helpers/run_bot.gd`.
- Values over held files: `first_raid_index`, `wave_token`, `wave_base`, `landing_grace_s` and the two warning lines of `resources/threat_tuning.tres`.
- A run without this medida changes in nothing.
- Documents: `docs/BESTIARY.md` "La cangrejera", `docs/GAME_DESIGN.md` §9 and §14, `docs/CONTENT_MANIFEST.md`, `docs/JOKES.md`.
- About 760 lines: 220 of code, 370 of tests, 170 of texts, data and documents. One pull request.
