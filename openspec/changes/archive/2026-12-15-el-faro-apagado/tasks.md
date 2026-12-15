# Tasks

## 1. Chain variants

- [x] 1.1 `ChainVariantData` (`game/scripts/data/chain_variant_data.gd`: id, weight, names and descriptions, `absent_npc_ids`, `broken_poi_ids`, landing lines) and `ChainData.variants`; `variant_weight` and the class comment reworded (D1); verify: `test_el_faro_apagado.gd` loads the chain's variant list and `test_data_classes.gd` still passes
- [x] 1.2 `ChainVariants` (`game/scripts/levels/generation/chain_variants.gd`): `pick` (run seed 0 the standard, the raffle on its own dice), `apply` (meta, names, hash and art key), `variant_id`, `variant_of`, `absent_npc_ids`, `broken_poi_ids`, `layout_on(session)`, `pin` / `unpin_all` (clear the island cache); `IslandSource.reef_island` applies it after the dressing (D2); verify: unit cases for the same draw twice and after a cache clear, seed 0, the weights over seeds 1–400 (20%–32%), a weight of 0 never drawn, the pin, and the ground unchanged against the island with no variant
- [x] 1.3 `IslandLayoutWriter`: `variant <id>` after `chain` only with a variant, read back by `parse` (refused when the chain does not list it, or twice), `_dress` takes the variant's names (D3); verify: round trip of a dark lighthouse text with the same hash, a standard island's text with no line and its old hash, a made-up variant refused; `test_island_layout_writer`, `test_el_faro`, `test_parajes_del_arrecife` pass
- [x] 1.4 Import twice, smoke run, the generation tests touched; verify: clean

## 2. The dark lighthouse

- [x] 2.1 `chains/lighthouse_caridad.tres` lists variant `apagado` (weight 0.35, "El faro a oscuras" / "The dark lighthouse" with its description, absent `caridad`, broken `lighthouse_well`, the landing line in Spanish and English); verify: the contents case reads it, and the speech checks pass on the line (contractions, no digits)
- [x] 2.2 `NpcKeeper._place_all` skips the variant's absent NPCs (D4); verify: a unit case through the keeper places nobody named absent and places Caridad on the standard
- [x] 2.3 `Well`: `broken`, the fix hold (6 s, divided by `CompanionSkill.repair_factor_at`), the prompts `fix_well` / `well_no_rope` in `hud_text.tres`, the host's fix taking 1 rope, `receive_fixed` to every peer and to a joiner before the bucket; `PoiFittings.furnish` takes the broken ids (D5, D6); verify: unit cases for the broken well's prompts and holds, no rope no fix, the fix spending the rope, Papo's 3 s, and the client's copy
- [x] 2.4 Art: the broken frame (third 24×24 frame of `pozo_faro.png` in the art fixes folder: the pulley and a frayed rope end, no bucket), built into `game/assets/art`, `well_frames.tres` animation `broken`, both licence files; verify: the art checks and art unit tests pass and the well draws `broken` until fixed
- [x] 2.5 Seeds: the variant at island 4 for every run seed a shipped test uses there (la-farera, la-leccion, el-faro solo, test_run_bot) and the tests that need Caridad pinned to the standard; verify: those tests pass on this tree
- [x] 2.6 `test_el_faro_apagado_solo.gd` (1 player, offline, through the shell, pinned dark: no Caridad, the house's rope, the well refuses water, the prompts, the fix with the rope, the cup, a minute of the island with no error; and pinned standard: Caridad stands) and `test_el_faro_apagado_net.gd` (host and client: the same variant and hash, no Caridad on either, the client's fix seen by both, a joiner after the fix); verify: both pass
- [x] 2.7 Import twice, smoke run, the lighthouse and endings tests (el_faro x2, la_farera x2, la_leccion x2, el_trato, npc keeper); verify: clean

## 3. Telling and the run bot

- [x] 3.1 `VariantWatch` on the run HUD (D7): the landing line once in this peer's bubble or on the notice row, a joiner hears it at bind, nothing on a standard island; verify: solo test reads the line once on the dark lighthouse and none on the standard; a dead player's notice row shows it
- [x] 3.2 Run bot: `well_fix` when it knows a broken well and carries a rope and would draw (D8), `--variant=<chain>:<id>` in the table; verify: in the bands' careful lanes the bot fixes the dark well on every seed where it draws from the standard one, and `test_run_bot.gd` passes
- [x] 3.3 Bands: the first 40 run seeds whose island 4 offers the lighthouse, solo (careful, no-still, veteran, novice), and the first 20 for four, with the lighthouse heading pinned dark against pinned standard; record in design.md, tune only the fix (hold, rope) if out of band
- [x] 3.4 Docs: `docs/ISLANDS.md` "Chain variants" (built as, the weight, the well's fix), `TASKS.md`; verify: they name what shipped
- [x] 3.5 Import twice, smoke run, the affected unit tests, the art tests and `openspec validate el-faro-apagado`; verify: all clean

## Workflow follow-up

- Tell the coordinator when it merges, so the endings thread lays Caridad's list, lamp and letter (and Alfredo, if they want him) on `ChainVariants.variant_id(layout) == &"apagado"`.
- Archive after merge with `/opsx:archive el-faro-apagado`.
