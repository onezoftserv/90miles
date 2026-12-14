# Tasks

## 1. A variant's own generation

- [x] 1.1 `ChainVariantData.signature_poi_id` and `poi_walk_s` (in a Generation group, `pois` in the reference fields) and `ChainVariants.generating(chain, variant)` (the chain itself for null or no signature; otherwise a copy keeping the id, with the signature and a fresh merged band dictionary) (D1); verify: a unit case reads the copy's signature and bands and finds the chain untouched
- [x] 1.2 `IslandGenerator.generate` takes an optional variant and applies `generating` between growth and shape; `IslandSource.reef_island` picks first and passes it (D2, D3); verify: unit cases: a pinned variant with a signature generates it, every standard rocky key and lighthouse key over seeds 1 to 40 has the same text and hash as with no variant passed
- [x] 1.3 Import twice, smoke run, the generation and variant tests (island_seeds, island_generator, el_faro_apagado, la_piedra); verify: clean

## 2. The quarry and its pit

- [x] 2.1 `pois/cantera.tres` (water category, INTERIOR on rock, 10 tiles apart, stands, a row behind, rain cups, capacity 20, no refill, no time per cup, its frames, Spanish and English name and description) and `chains/rock_colony.tres` lists variant `cantera` (weight 0.5, signature `cantera`, band 6 to 30 s, "La cantera" / "The quarry", description, landing line) (D4); verify: the contents tests read both and the speech checks pass on the new lines
- [x] 2.2 `PoiData.is_drawn_water`, `PoiFittings.is_well` and `PoiPlacer` (a standing POI with a capacity is a fitting; the cave keeps its stack) (D5); verify: a unit case lists the shipped POIs drawn as water (the lighthouse well, the quarry) and the cave's stack still lies on reef islands
- [x] 2.3 `Well`: `capacity`, `cups_left`, `dry`, no wait when the POI has no time per cup, the cups left in `receive_bucket` and the join state, `PoiData.fitting_frames`, the `dry` look, the prompts `well_dry` and the target `draw_water.cantera` in `hud_text.tres` (D6); verify: unit cases: 20 draws then dry, a full inventory takes nothing, the lighthouse well unchanged (endless, 20 s)
- [x] 2.4 Art: the quarry sheet (cut-stone rim round a water square: `up`, `down` and `dry` frames) hand-drawn to the master palette in the art fixes folder, built into `game/assets/art/structures`, its SpriteFrames, both licence files; verify: the art checks and art unit tests pass and the pit draws `dry` when dry
- [x] 2.5 Generation over seeds: 200 run seeds at island 4 with the quarry pinned, no fallback, the walk band held; the variant's share over seeds 1 to 400; the rocky key tests that need the colony pin the standard (D10); verify: `test_la_cantera.gd` and the rocky key tests pass
- [x] 2.6 Import twice, smoke run, the quarry, rocky key, lighthouse well and POI tests; verify: clean

## 3. The scorpion

- [x] 3.1 `CreatureBrain.shows` (true) and `StaticHazard`: HIDDEN shows only while it bristles, `on_struck` brings a hidden one out for its retreat time (D7, D8); verify: unit cases on a scorpion: hidden at start, out after a sting and after a blow that leaves it alive, hidden again after 15 s, the urchins unchanged
- [x] 3.2 `creatures/alacran.tres` (static hazard, HIDDEN, health 10, damage 15, contact effect energy −30, reach 0.55, out 15 s, no counter, sounds, Spanish and English names, sight line under 70 characters, description, hint), its apunte row in `apuntes.tres` with SET as an away state, and the scorpion's post row at the end of `creature_posts.tres` (D7); verify: the album, apunte, creature data and swear checks pass, and a unit case finds the other rules' posts unchanged on seeds 1 to 20
- [x] 3.3 Art: the scorpion sheet (`idle` a loose flat stone with a tail tip now and then, `bristle` the scorpion out with its tail up) hand-drawn to the master palette, built into `game/assets/art/creatures`, its SpriteFrames and the art tools' sheet list; verify: the art checks and `tools/art` tests pass
- [x] 3.4 `AlbumKeeper` skips a creature that does not show (D8); verify: a unit case: a hidden scorpion within sight is not kept, it is once it comes out
- [x] 3.5 Import twice, smoke run, the creature, album, apuntes and posts tests; verify: clean

## 4. Through the game, the bot, the bands

- [x] 4.1 `test_la_cantera_solo.gd` (1 player, offline, through the shell, the quarry pinned: the name, the landing line once, the pit's 20 cups and dry, a sting with sandals on, the album line once it is out, the note after 10 s watched, two fists break one, no error over a minute on the island; the standard pinned: the colony stands, no scorpion)
- [x] 4.2 `test_la_cantera_net.gd` (host and client: the same quarry text; the client's draw taken by the host and the pit's cups seen by both; a scorpion out on both after a sting on the client's player; a joiner reads a dry pit)
- [x] 4.3 Run bot: draws from the pit and stops when dry, keeps clear of a stone once its scorpion has come out (D9); verify: a careful lane on a quarry seed draws pit cups (the water line counts them) and `test_run_bot.gd` passes
- [x] 4.4 Bands: the careful lane on the first 40 rocky-key seeds, heading `rock_colony+main`, the quarry pinned against the standard pinned, frozen worktree and paired compare (D11); record in design.md; tune only the scorpion's numbers if out of band
- [x] 4.5 Docs: `docs/ISLANDS.md` "Chain variants" (the quarry built as, a variant's own signature), `docs/BESTIARY.md` row 33 (as built), `TASKS.md` (the follow-up struck, the entry); verify: they name what shipped
- [x] 4.6 Import twice, smoke run, the affected unit tests, the art tests and `openspec validate la-cantera`; verify: all clean

## Workflow follow-up

- PR after the libreta marks merge (one PR at a time), then archive with `/opsx:archive la-cantera`.
- Tell the coordinator when it merges: the rocky key may be the quarry (no colony, no gulls on the rock); scorpions are this change's.
