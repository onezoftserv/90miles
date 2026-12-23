> v2. Not to be built before the base and the six are in: by default the hotel is the first addition once v2 is out (`docs/v2/new-content.md`, "After the six" and "The owner's choices", 2). First of its three changes; `se-te-nota` and `doblando-turno` stand on it. Needs `y-la-balsa` (a raft somebody has), `se-vende-balsa` (a raft left behind) and `la-lata` (the last words of the number that is chosen). Written on 2026-12-23 against main at `41de7f16`; check the file names again before starting.

## Why

Every run crosses island 2, and it has two faces: a bunker and a village. On both the player is alone with the patrol, and the way to be safe is to hide. The hotel is the first new place of v2 and it turns that round: here nobody arrests anybody, and what you may not be is yourself. That is the whole joke, and it takes three changes to tell.

This one is the place, by night. It has to come first and it has to stand alone, because everybody lands on island 2 at night the first time (a careful player alone at about half past three in the morning, a beginner at ten to eleven at night). So the first thing anybody sees of the hotel is a beach full of towels, an old guard with a lantern, a show nobody asked for and their own raft with a number on it.

## What Changes

- **Island 2 has a third face**, one run in four: the all-inclusive hotel Veintiséis Palmas, of which five palms are left. A pool, a lobby, four bungalows, a paved walk and a causeway that ends at a bus stop. The village keeps its third of the numbers; the bunker pays for it. With the chooser of `quien-es-el-ultimo` the village comes in about 35 runs of 100, where it was 41.
- **It holds what any island 2 holds, as a hotel has it**: the wood is the poles of the beach umbrellas, the tubes are air mattresses, the rope is the cord of the curtains. Good water from a tap. Nothing washes up, because the beach is raked.
- **No patrol, no jet-ski, no arrest.** There is Evelio, a guard who walks the paving with a lantern, and the paving shows where he walks. He comes down it as you land, whatever the hour, so everybody meets him.
- **If he sees you he asks whether you are a guest**, and you have six seconds to stop being there. If you are still there, he walks you to the bus stop, very politely, telling you about his retirement. What you had of the hotel's goes back. And while he walks back, nobody guards the hotel.
- **Your raft is pedal boat number seven.** It has a number and is tied to a hook. Unhooking it takes six seconds and nothing else: at any time from nine at night to nine in the morning, or while the man of the boats is at lunch. Whoever will not wait on their feet can lie down in the shade until he goes.
- **From nine to midnight there is a show**: everybody is at the pool, the guard too, and the beach is yours.
- **Zenaida, the chambermaid**, has a cousin just like you. She tells you where the guard walks, and makes you a swan out of a towel. Whoever leaves without a word to her is called back from the clothesline.
- **Solo**, every part can be done by one person, by night or by day. **With friends**, one of you can keep the guard busy while the others work, or tell him the truth and be walked to the bus stop on purpose.

By day, in this change, the hotel is the same place with more light on it. Walking about it as a guest is `se-te-nota`; as staff, `doblando-turno`.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `island-generation`: ADDED "The hotel", "Paved ground", "What a face leaves out", "A pick-up's look"; MODIFIED "What a chain variant changes", "The fishing village" (its weight; it comes as often as before).
- `npcs-dialogue`: ADDED "A person of one face", "The guard's round", "Called by the guard", "Walked to the stop", "What goes back to the hotel", "The chambermaid", "The man of the pedal boats", "The show".
- `escape-routes`: ADDED "Number seven"; MODIFIED "A boat tows the raft" (as `y-la-balsa` leaves it: nor one on its hook).
- `survival-meters`: MODIFIED "Waiting for the raft" (as `y-la-balsa` leaves it: also while the man of the pedal boats sits by the hook).
- `coop-networking`: ADDED "The hotel on every peer".
- `ui-shell`: ADDED "The goal row at the hotel", "Whom he means".
- `endings-progression`: ADDED "The hotel on the last page"; MODIFIED "The host's next number" (as `la-lata` leaves it: no hotel in the first four trips).
- `libreta`: ADDED "The hotel in the libreta".
- `audio`: ADDED "The hotel is heard".
- `art-pass`: ADDED "The hotel's pictures".

## Impact

- New: `resources/islands/variants/coast_cay_veintiseis_palmas.tres` (from `map.md`), `scripts/world/hotel_keeper.gd` (the host's side and the state every peer has), `hotel_round.gd` (where the guard is, from the clock: pure), `hotel_shortage.gd` (what goes back: pure), `hotel_view.gd` (the people and the show, drawn), `hotel_tuning.gd` and `resources/hotel_tuning.tres`, `resources/npcs/zenaida.tres`, `evelio.tres` and `cuco.tres` (the last two with name and voice and no spawn rule), `resources/dialogue/zenaida_talk.tres`, `hotel.tres`, `resources/pois/tendedera.tres` and `altavoz.tres`, some 20 drawings.
- Changed: `scripts/data/data_enums.gd` (`PAVED` at the end of the terrains) and the lists that name dry ground (`scripts/levels/island_layout.gd`, `rumbo_keeper.gd`, `scripts/npc/npc_placement.gd`, `scripts/content/content_validator.gd`, `scripts/generation/island_validator.gd`, `poi_placer.gd`, `island_layout_writer.gd`, `resources/recipes/small_fire.tres`), the terrain's tiles and step sound; `scripts/data/chain_variant_data.gd`, `npc_spawn_rule_data.gd`, `island_glyph_data.gd`, `island_layout_data.gd` (a field or two each); `scripts/ai/creature_spawner.gd`, `scripts/levels/set_piece_sites.gd`, `scripts/world/chain_variants.gd`, `scripts/npc/npc_keeper.gd`, `carrier_talk_keeper.gd`, `favour_lays.gd` (what a face leaves out, a person of one face, the places of a drawn island); `scenes/net/coop_session.gd` and `scenes/items/world_item.gd` (the look in the spawn message); `scenes/levels/drink_spot.gd`, `resources/hud_text.tres`, `resources/hand_sounds.tres` (the tap's own prompt); `scenes/levels/sandbar_island.gd` (who is left out, the looks of every row, furnish, the shortage, laying back); `scripts/world/rest_keeper.gd` and `resources/rest_tuning.tres` (waiting for him to go), `scripts/routes/island_routes.gd`, `raft_tow.gd` (one question with two that answer it), `scenes/ui/interact_prompt.gd`, `scripts/ui/objective.gd`, `body_marks.gd`; `resources/islands/coast_cay.tres`, `assets/art/structures/shelter_art.tres` and `decor_art.tres`; `resources/dialogue/voz_propia.tres`; the chooser of `quien-es-el-ultimo`; `resources/run_save_tuning.tres`; `tests/hooks/pre_run.gd`, `tests/helpers/run_bot.gd`.
- Documents: `docs/ISLANDS.md`, `docs/CHARACTERS.md`, `docs/GAME_DESIGN.md`, `docs/CONTENT_MANIFEST.md`. `docs/LORE.md` has its section on hotels already, with its sources.
- About 3,300 lines: 1,150 of code, 650 of data, map and words, 1,300 of tests, 200 of documents. In two pull requests: the place, listed with weight 0 so that no run draws it yet (1,500), then its people, the hook and the weight (1,800).
- **It moves what a number deals**: with the weight, 6 numbers in 10 have another island 2 than before. It raises the seed's version ("the series", change `la-serie`).
