# 90 Millas — Content Manifest

Every data resource to create, by folder. Each line is one `.tres` file. The resource scripts (`CreatureData`, `ItemData`, `NpcData`, `RecipeData`, `ChainData`, `SetPieceData`, `RouteData`, `TextData`, `KeepsakeData`, `BackgroundData`) are defined in the `project-skeleton` change. Creating content is data entry against the docs, so it can be done in batches by Claude Code with `/opsx:apply content-batch-<n>`.

Tick when the file exists and loads in Godot.

## game/resources/creatures/ (39 + 5 bosses) — `docs/BESTIARY.md`

- [x] reef_shark · moray_eel · barracuda_school · man_o_war · land_crab · seagull · mosquito_cloud · crocodile · fire_ants · manchineel_tree (shipped as: moray_eel `morena`, barracuda_school `picua`, man_o_war `aguaviva`, mosquito_cloud `mosquitos`, crocodile `cocodrilo`, fire_ants `hormigas`, manchineel_tree `manzanillo_arbol`)
- [x] bull_shark · stingray · urchin_field · lionfish · remora · jellyfish_bloom · needlefish · sea_snake · hammerhead · sperm_whale (the bull shark ships as `tiburon_toro`, `la-desembocadura`; the lionfish as `pez_leon`, `el-hoyo-azul`; the others as `raya`, `erizos`, `medusas`, `agujon`, `serpiente`, `cornuda` and `cachalote`)
- [x] hutia · iguana · feral_dogs · sand_fleas · boa · rats · pelican · scorpion (the feral dogs ship as `perro_jibaro`, `la-jauria`; the pelican as `ladrones-de-pesca`; the rats as `rata`, `los-ratones`; sand_fleas as `jejenes`, the scorpion as `alacran`)
- [x] patrol_boat · shore_soldier · jet_ski · smugglers (patrol_boat: guardacostas-stealth, with its squad, chase and mid-chain rule from guardacostas-capture; shore_soldier: guardacostas-capture; smugglers: los-lancheros, as a standing NPC, and the bale's owners `lancheros_del_fardo`, a second crew: el-fardo; jet_ski: la-moto)
- [x] birds (4, content-batch-12): galleguito · pajarito · pajaro_bobo · rabihorcado (rabihorcado: `ladrones-de-pesca`; pajarito and pajaro_bobo: `el-pajarito-y-el-bobo`; galleguito: `el-galleguito`, 2026-12-16)
- [x] boss_cutter · boss_old_crocodile · boss_tiger_shark · boss_hurricane (weather) · boss_straits (crossing script) (shipped as: the cutter by `cutter_tuning.tres`, `el_viejo`, `el_tigre`, `el_ciclon`, and the Strait by `estrecho_tuning.tres`)

## game/resources/items/ (159 files; the rows below are the ones first designed) — `docs/ITEMS.md`

- [x] water (10, all exist; `milordo` is `el-milordo`'s, the pool's cups are `el-hotel`'s, the can of beer is the floating cooler's, `la-nevera-a-la-deriva`): coco · rain_cup · still_cup · well_cup · seawater_cup · rum · milordo · agua_de_piscina · agua_hervida · cerveza
- [x] food (16; `toronja` and `bistec_toronja` ship with the fishing village, `el-caserio`; the coco plum is the plant `hicaco`; `iguana_raw` is the iguana's catch, `la-iguana`): crab_raw · crab_cooked · fish_raw · fish_cooked · lobster · oysters · conch · bird_eggs · sea_grapes · mango · hutia_cooked · iguana_raw · iguana_cooked · canned_food · toronja · bistec_toronja
- [x] plants (10; sábila ships as `aloe` and is always known): manzanillo · guao · jaguey · uva_caleta_unripe · hicaco · guanabana · noni · aloe · hongo_playa · tabaco_silvestre
- [x] tools (19; all exist; `conch_horn` is the conch's shell, content-batch-4): knife · machete · broken_bottle · spear · fishing_line · lure · net · snare · pliers · binoculars · compass · charts · mirror · lighter · flint_steel · shovel_oar · conch_horn · tabla_surf · tabla_vela
- [x] materials (17; all exist; `bidon_combustible` ships as `bidon`; `azucar` ships with `el-milordo`; `camara_bici` ships with the fishing village, `el-caserio`): driftwood · hardwood · inner_tube · plastic_jug · rope · line_spool · tarp · nails · resin · dry_grass · cloth · tire · tanque_55 · propela · bidon_combustible · azucar · camara_bici
- [x] wearables (9): straw_hat · life_vest · wetsuit_top · fins · sandals · gloves · sunglasses · military_belt · sombrero_cinta_roja (secret)
- [x] oddities (16; `gps`, `habanos` (cigars), `periodico` (fire_pages), `bomba_achique` (bilge_pump) (`las-rarezas`, 2026-12-22), `pelota` (baseball; `la-pelota`, 2026-12-22), `brujula_rota`, `mapa_sin_norte`, `botija` (`la-botija`, 2026-12-15), `vhf` (`el-canal-68`, 2026-12-15), `dominoes` (`el-domino`, 2026-12-16) and `fardo` (`el-fardo`, 2026-12-16) exist): flare · radio · car_battery · solar_charger · vhf · gps · expired_medicine · cigars · fire_pages · baseball · dominoes · bilge_pump · botija · brujula_rota (secret) · mapa_sin_norte (secret) · fardo (and `radio` is El Loco's set, `la-onda-corta`; `car_battery` `wreck_battery`; `solar_charger` `cargador_solar`; `expired_medicine` `pastillas_vencidas`)
- [x] keepsakes (9): foto_familia · cuchillo_abuelo · medalla_caridad · nudo_pescador · pedazo_mapa · casete_son · pelota_firmada · llave_almendron · pluma_galleguito
- [ ] texts (16; `nota_llegaste_tarde`, `diario_periodo_especial`, `sobre_tres_generaciones` and `bottle_note` exist, the middle two from `el-diario-y-el-sobre`, 2026-12-15, the last from `las-botellas`, 2026-12-16; `cartas_de_la_yuma` too, `el-ahogado`, 2026-12-22; the patrol logbook page ships as `bitacora_guardia`, `la-chalupa`, 2026-12-16; `libreta_ramon`, `la_lista`, `yunior_notebook` as `cuaderno_yunior`, and `menu_board` as `menu_lancha`, `los-papeles-que-faltan`, 2026-12-22; `fallo_del_pilote` ships as the piling board's own line, `las-noventa-millas`, read for Ánimo since `el-fallo`, 2026-12-16; `lista_de_caridad`, Caridad's own watch log on the dark lighthouse, `la-luz-de-caridad`, 2026-12-21, is not `la_lista`, the wall's names; `captain_log` ships as `diario_capitan`; `wall_slogan` is the islands' signs and `consignas.tres`, `radio_fragment` the broadcasts of `cueva_de_la_radio`, `nota_se_vende` the sign of the paraje `se_vende_balsa`; only `reply_bottle` is left, v2): libreta_ramon · diario_periodo_especial · cartas_yuma · la_lista · bottle_note · reply_bottle · wall_slogan · radio_fragment · menu_board · bitacora_guardia · yunior_notebook · captain_log · nota_se_vende · fallo_del_pilote · sobre_tres_generaciones · nota_llegaste_tarde (secret)

## game/resources/recipes/ (42 files; the 22 first designed below)

- [ ] raft · raft_hardwood · raft_repair · solar_still · rain_catcher · spear · sail · mast · oars · snare · sandals · gloves · fire · flint_steel · signal_fire · resin · bandage · shade_pit · almendron_flotante · vela_tabla · milordo · parche_bici

Shipped under other names: raft_repair `raft_mend`, solar_still `destilador`, sail `raft_vela`, oars `pala_de_campana` (it makes the shovel-oar), sandals `chancletas`, gloves `guantes`, shade_pit `hueco`. There is no recipe for raft_hardwood, mast, flint_steel, signal_fire, resin, bandage and almendron_flotante (the almendrón is a route). The grapefruit steak is `toronja.cooks_into`, not a recipe. `parche_bici` ships as `camaras_de_bici` (`el-caserio`: 2 bicycle tubes and a cloth make an inner tube at the bench). `milordo` is no recipe file either: it is the sugar's *Batir* use (`el-milordo`: with a rain cup in the bag it takes the cup and gives a milordo, anywhere, as the beach mushroom makes the sleepy bait), since a hand craft with no station has no place in the crafter.

## game/resources/npcs/ (30 files) — `docs/CHARACTERS.md`

- [x] important (4): ramon · caridad · yunior · rodriguez (rodriguez: guardacostas-capture, handwritten in v1)
- [x] companions (8): dayana · papo · el_chino · marisol · alfredo · yusnavy · tania · tomas
- [x] minor (8), all in the game: loco_radio ships as `el_loco`, cubanos_bahamas as `rosita` (the storm key's family), pescador_miami with no NPC file (his boat on the Strait, `el-canal-68`); senora_del_cayo, yamile and suset (the two women of the tour boat) and turista (`la-gente-del-cayo`), otros_balseros (`los-otros-balseros`, with its set piece `balseros_camp` and five looks for its mates); ahogado (`el_ahogado`, `el-ahogado`: a set piece of the same id, and an NPC entry for his two lines in the credits)
- [x] animals (2): vieja_turtle · dolphin_pod (drawn by their routes, `turtle` and `dolphins`, and no NPC files: neither talks)
- [ ] v3: profiles for AI NPCs → `backend/prompts/npcs/<id>.md` (12)

## game/resources/dialogue/ (handwritten, es + en)

- [ ] story beats: the intro and one for each boss have no file. Done: la_captura (`beat_la_captura`, guardacostas-capture; the American cutter's is `beat_captura_us`, `la-avioneta`) · the minor NPCs' lines (`<id>_talk`) · endings (6) · quick-chat (8 phrases) · death one-liners (78; `death_one_liners.tres`)
- [x] balsero lore beats (2, content-batch-12): ~~beat_galleguito~~ (closed by `el-galleguito`: its four lines live on the creature and are said at their own moments, so no scene stops the last crossing) · ~~beat_pies_secos~~ (closed by `pies-secos`: the lines about the piling, `call_sign_el_pilote`, in Tomás's and Ramón's talk)

## game/resources/chains/ (9 chains × 2 variants = 18) — `docs/ISLANDS.md`

- [x] sandbar_crescent · sandbar_twin (done: the sandbar's variant `gemelos`, drawn whole, `los-gemelos`) · coast_bunker · coast_village · mangrove_maze · mangrove_river · reef_traps (done: the first generated chain, `island-generator`) · reef_bluehole · rock_colony · rock_quarry · lighthouse_caridad · lighthouse_dark · storm_family · storm_resort · wreck_freighter · wreck_yachts (done: the shipwreck reef's variant `yates`, painted by the YACHT_FLAT painter, `los-yates`) · final_sandbar · final_buoy (done: the final approach's variant `boya`, painted by the BUOY painter, `la-boya`). All 18 ship: 7 chain files here, each with its variant inside it (`rio`, `hoyo`, `cantera`, `apagado`, `hotel`, `yates`, `boya`), and the two handmade islands with theirs (`gemelos`, `caserio`)

## game/resources/pois/ (~50)

- [x] one per POI row in `docs/ISLANDS.md` chain tables (ruined_hut, palm_grove, flotsam_line, tide_pools, … , captains_cabin, engine_room, galley, hull_camp, sons_raft, the_buoy). Done: the_buoy (`mastil_de_la_boya` and `resaca_de_la_boya`, `la-boya`) · lobster_traps · limestone_cave · flotsam_line · palm_grove (the reef cay's, `island-generator`) · and every other chain's: 47 files ship, under their own ids (the handmade islands draw theirs in the layout)
- [x] the storm key's resort (3, `el-hotel`): hotel_a_medio_hacer · piscina · planta_electrica
- [x] the yacht graveyard (7, `los-yates`): yate_tabla · yate_cocina · yate_taller · yate_velas · yate_buzo · yate_impuestos · caseta_club
- [x] balsero lore (5, content-batch-12): almendron_varado · caseta_alquiler · balsa_se_vende (the paraje `se_vende_balsa`) · balsa_marcada (a look of `balsa_vacia`, `la-balsa-encalla`) · balsa_vacia (the piling is a POI too, `el_pilote`, with no set piece file)

## game/resources/set_pieces/ (18 designed; 23 files ship, the freighter's `cofre_del_capitan` among them)

- [ ] floating_cooler · other_raft · patrol_dinghy · others_fire · turtle_nest · reply_bottle · la_cola · el_apagon · the_drone · patrol_plane · the_bale · radio_contest · dominoes_night · the_funeral · patrol_stops · the_wedding · balsa_en_la_sala · el_pilote. Done: other_raft (`la-balsa-del-motor`) · la_cola (`la-cola`) · the_wedding (`la-boda`) · el_apagon (`el-apagon`) · balsa_en_la_sala (`la-balsa-en-la-sala`) · the_drone (`el-dron`) · radio_contest (`el-concurso`) · floating_cooler (`la-nevera-a-la-deriva`) · others_fire (`la-humareda`) · patrol_dinghy (`la-chalupa`) · dominoes_night (`el-domino`) · the_funeral (`el-entierro`) · patrol_stops (`el-chapuzon`) · the_bale (`el-fardo`) · el_pilote (a POI, `las-noventa-millas`; its board's Ánimo, `el-fallo`) · patrol_plane (`la-avioneta`) · turtle_nest (no set piece file: the nest near La Vieja, `el-nido`). Left: reply_bottle (v2, `vecinos-que-vuelven`)

## game/resources/routes/ (16)

- [x] raft · repair_wreck · turtle · binoculars_swim · tarp_sail · dolphins · signal_boat · gulf_stream · almendron · tabla (repair_wreck ships as `wreck_repair`, signal_boat as `fishing_boat`; six more ship: `bote_familia`, `bote_remos`, `chalupa`, `esperanza_ii`, `esperanza_nasas`, `esquife`)

## game/resources/backgrounds/ (6)

- [x] pescador · mecanico · medico · maestro · musico · ex_militar (and `el_recomendado`)

## game/resources/weather/ (11)

- [x] calm · trade_wind · squall · fog · hurricane · waterspout · red_tide · king_tide · heat_dome · sargassum · lightning (shipped as: trade_wind `brisa`, fog `neblina`, hurricane `huracan`, heat_dome `caloron`, lightning `rayos`, red_tide `marea_roja.tres`, king_tide `marea_viva.tres`; waterspout and sargassum are crossing events, `crossing_plan.gd`)

## game/resources/islands/ (3)

- [x] sandbar (handmade first island, change `sandbar-island`; `IslandLayoutData`: text rows plus glyph legend)
- [x] coast_cay (handmade second island, change `coast-cay`)
- [x] cayo_sin_norte (handmade secret cay, change `secret-cay`; marked `secret` and `off_graph`, so island generation never lists or numbers it; `docs/ISLANDS.md` "El cayo sin norte")

## Secret cay (change `secret-cay`)

5 new content files, built by the change itself rather than a content batch, because they need its new fields and enum values: items `brujula_rota`, `mapa_sin_norte`, `sombrero_cinta_roja`, `nota_llegaste_tarde` and island `cayo_sin_norte`. Its tuning file `game/resources/secret_tuning.tres` sits beside the other tuning files and is not content. Its dev hunt layout lives in `game/scenes/dev/`, outside the content folders, so no run or catalog offers it.

## Balsero lore batches (change `balsero-lore`)

The 35 new files of the lore research, in two batches under `TASKS.md` §10, each within the 30-file cap and each required to load in Godot.

- **content-batch-11 (balsero gear), 19 files:** routes 2 (`almendron`, `tabla`), recipes 4, items 11 (`tanque_55`, `propela`, `bidon_combustible`, `tabla_surf`, `tabla_vela`, `toronja`, `bistec_toronja`, `azucar`, `milordo`, `camara_bici`, `botija`), keepsakes 2. The routes and `llave_almendron` need `Vessel.CAR` and `Vessel.BOARD` from the later code change; the other 16 do not.
- **content-batch-12 (balsero world), 16 new files:** creatures 4, POIs 5, set pieces 2, texts 3 (`nota_se_vende`, `fallo_del_pilote`, `sobre_tres_generaciones`), dialogue 2. `galleguito` and `beat_galleguito` need `Behavior.PERCH_RIDE`; `pajarito` and `pajaro_bobo` need `ambient.gd`.

Batch 12 also edits existing entries (no new files; do these in the batch that creates each target, or in batch 12 if the target exists):

- `bottle_note` (+4 entries: done in `las-botellas`, the four papers of the one bottle), `wall_slogan` (+4), `radio_fragment` (+3), `diario_periodo_especial` (+4 pages: done in `el-diario-y-el-sobre`, which made the diary with those four days).
- `seagull`: codex line and the `pluma_galleguito` counter.
- `la_captura`: the `almendron_a_bordo` variant state that sets `almendron_hundido` (done in guardacostas-capture: the car return).
- Ending dialogue (`ending_todos`, `ending_los_que_llegamos`, `ending_solo`, `ending_el_nino`, `ending_devuelto`): the galleguito, piling and almendrón lines, gated by flags.
- `ending_se_quedaron` (*Los que se quedan*): built by `los-que-se-quedan`, with one `ending_table` line for each of the ten companions.
- Chains: the `almendron` and `tabla` route rows on `coast_village`, `storm_resort`, `mangrove_maze` and `wreck_yachts`, the empty-raft and raft-for-sale `poi_chances`.
- POI loot: `fishermen_houses` (toronja, camara_bici, tanque_55, botija), `village_dock` (bidon_combustible), `resort_generator` (tanque_55, bidon_combustible, botija), the galley (azucar: done in `el-milordo`, 1 to 2 in the freighter hull's `cocina` group).

The patrol plane (`patrol_plane`, `cutter_us`, `beat_captura_us`) is built by `la-avioneta` (2026-12-22) as `docs/ISLANDS.md` set piece 18. The drone was not reworked into it: it stays as set piece 9 has it (`el-dron`, 2026-12-15): 10%, far chains, a wave sets a Miami fisherman flag.

Ids are proposals. POI ids such as `fishermen_houses`, `village_dock`, `resort_generator`, `hull_camp`, `camp_ruin` and `keepers_house` follow the chain tables; of these only `keepers_house` shipped under its name (the resort's generator is `planta_electrica`).

## Totals

44 creatures, 159 items, 42 recipes, 30 NPCs, 7 chains (14 layouts with their variants), 47 POIs, 23 set pieces, 15 parajes, 16 routes, 7 backgrounds, 7 weathers, 3 handmade islands and 2 variants of theirs = **402 resource files** on 2026-12-27 (the handwritten dialogue files are listed separately). At the reference games' scale for a 6-island run. The creature and NPC counts still carry the mismatches in review item 47.
