# Proposal: parajes-del-arrecife

## Why

`los-parajes` filled the empty far side of the two handmade islands, and recorded the reefs (islands 3-6) as already covered by `brazos-lejanos`. Measured the same way (land reached on foot farther than 10 steps from anything standing), they are not: over run seeds 1-20 the reefs as generated leave 30%, 38%, 38% and 41% of their land empty on islands 3, 4, 5 and 6, against 41% and 48% on the handmade islands before `los-parajes`. `brazos-lejanos` laid a few hicaco and dry grass on the far halves of islands 5 and 6 only; nothing a player can see from afar stands out there. The owner's complaint ("the island is bigger but the new part is almost empty") will come back on the first late reef they reach, and the coordinator's brief for this thread asked for every island type.

## What Changes

- **Every generated reef is dressed once it is generated**, from the run seed, with the same `ParajeDresser` the handmade islands use: the chain names its rules (`ChainData.parajes`), and the parajes that name the chain (`ParajeData.chain_ids`) are laid on its emptiest ground. Everything the generator stood stays where it is (landings, raft site, palms, pick-ups, shade, POI anchors and centres, and the ground within 5 tiles of each), so the walk bands, routes and POIs the generator checked still hold. Seed 0 keeps the reef as generated; the generator's own island (and every test that reads it) is unchanged.
- **A bigger reef gets more parajes** (`ParajeRulesData.land_per_zone`): the land reached on foot over 900 cells, or one more, within 2-5. Islands 3 to 6 get 2-3, 2-4, 3-5 and 4-5.
- **Five parajes on reefs.** Three from `los-parajes` now also name the reef: the camp of the ones who left, the dogtooth rock (ironshore with tide pools) and the thicket (its hutía). Two are new and reef-only, with new art: **la luz muerta**, a dead light tower whose plate reads «LUZ AUTOMÁTICA. FUERA DE SERVICIO.» with «como to' allá» scratched under it, gull eggs at its foot and its rope; and **el palo de los nombres**, a driftwood pole in a cairn where every raft that came through cut its names and tied its rags (cloth, rope). The raft for sale stays off reefs (a reef's driftwood is exact: raft and mends), and so does the stranded boat (the wreck route's launch already lies on the shore).
- **The island text carries the dressing.** `IslandLayoutWriter` writes what a dressing stood (tide pools, decor, signs, creatures and the shelter's shade) in lines of its own after the rest, and reads them back; an island as generated writes none, so its text and hash stay as they were. A dressed reef's hash is that text's SHA-256 (also its art key), sent like any reef's; a mismatched client asks for the text once, as before.
- Measured over seeds 1-20, empty ground on islands 3-6 drops to 14%, 19%, 18% and 23%. Dressing takes 0.3-1.1 s and runs on the worker thread that already generates the next reef.

## Solo

Dressing is generation: the same for one player and four, offline, with no teammate and no network. `test_parajes_del_arrecife.gd` lands a solo run on a dressed reef and checks what stands there.

## Capabilities

- Modified: `island-generation` (ADDED "Generated reefs dressed from the run seed", "A bigger reef gets more parajes", "Reef parajes", "A dressed reef's text").

## Impact

`chain_data.gd` (`parajes`), `paraje_data.gd` (`chain_ids`), `paraje_rules_data.gd` (`land_per_zone`), `paraje_dresser.gd` (`generated`, chain-aware pool, kept POI cells, land-scaled count), `island_layout_writer.gd` (dressing lines, alphabet), `paraje_text.gd` (its text helpers public), `island_source.gd` (`reef_island`, dressing in `generated_island` and on the thread), `reef_traps.tres` (rules), parajes `campamento`, `diente_de_perro`, `monte` (`chain_ids`) and new `faro_muerto`, `palo_de_los_nombres`; art `faro_muerto.png`, `palo_de_los_nombres.png` and their looks in `decor_art.tres`; tests that compared a travelled reef with the generator's island now compare it with the dressed one (`ReefSamples.dressed`); new `test_parajes_del_arrecife.gd`.
