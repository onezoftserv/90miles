# Tasks

Built on 2026-12-10 in the shared wave checkout. Calls made without the owner are in proposal.md.

## 1. Data

- [x] 1.1 `BackgroundData.mania_es`, `mania_en`, `meter_drain_per_min`, `mania_for`, `factor`; `RecipeData.backgrounds`, `is_oficio`, `open_to`, and the reference check. Verified by `test_data_classes.gd` (15/15), `test_recetas_de_oficio.gd`.
- [x] 1.2 `backgrounds/pescador.tres`, `mecanico.tres`, `musico.tres`, `ex_militar.tres`; the manías of `maestro.tres` and `medico.tres`.
- [x] 1.3 Six recipes (`pescado_salao`, `raft_calafateo`, `suero_casero`, `agua_de_sereno`, `maracas`, `pala_de_campana`) and four items (`suero_casero`, `pescado_salao`, `maracas`, `receta_calafateo`) with hand-drawn icons built through `tools/art/items.py`'s rules (`tools/art/fixes/items/`, `item_icons.json`).
- [x] 1.4 `hud_text.tres`: "Enseña: %s", "Aprendiste: %s".

## 2. The gate

- [x] 2.1 `Oficio` (knows, learn, choose, the two RPCs, the manía); `Crafter.known_recipes`, `recipe_for`, `knows`, `start`, `recipe_time`, `advance`. Verified by `test_recetas_de_oficio.gd` and the existing `test_crafter.gd`, `test_crafting_net.gd`, `test_raft_mend.gd`, `test_build_stages.gd`.
- [x] 2.2 Every recipe needed to win is open to every background. Verified by `test_recetas_de_oficio.gd` and `test_recetas_de_oficio_solo.gd`.
- [x] 2.3 The crafting list announces a learned recipe. Verified by `test_recetas_de_oficio_solo.gd`, `test_recetas_de_oficio_net.gd`.

## 3. Learning in the run

- [x] 3.1 `EffectApplier` TEACH_RECIPE and `EffectLine`. Verified by `test_effect_line.gd` (12/12), `test_recetas_de_oficio.gd`.
- [x] 3.2 Ramón's reward and line. Re-pinned: `test_first_voices.gd` (rewards, the favour's lines), `test_first_voices_solo.gd` (the favour's lines).
- [x] 3.3 `FoundPage`, `FoundPageTable`, `FoundPages`, `found_pages.tres`, attached in `GameShell._build_run`.

## 4. Choosing

- [x] 4.1 `GameSettings.background_id`; `OficioScreen`; the row in `SettingsScreen`; `GameShell` sends the choice on spawn and rebind. Verified by `test_recetas_de_oficio_solo.gd`, `test_recetas_de_oficio_net.gd`, `test_game_shell.gd`, `test_display_settings.gd`, `test_settings_volume.gd`, `test_title_screen.gd`.
- [x] 4.2 Re-pinned `test_crafting_solo.gd`: a background's recipe is completed by a solo player of that background, for the longer of the recipe's and the player's time.

## 5. Not done

- [ ] 5.1 A background row in the lobby, and the background on the HUD or the summary.
- [ ] 5.2 Read Shattered Pixel Dungeon, Brogue CE and DCSS in `reference/` and name files and functions in design.md.
- [ ] 5.3 Starting items and skill levels for the four new backgrounds (`docs/GAME_DESIGN.md` §10).
- [x] 5.4 An NPC or text that teaches the other four recipes (the study asks for every one; two ship). Done by `cabos-sueltos`: four found pages.
- [ ] 5.5 `docs/GAME_DESIGN.md` §10 and `docs/CHARACTERS.md`: the recipes and manías.
