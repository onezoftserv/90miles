# Proposal: el-hotel

## Why

`docs/ISLANDS.md` "Chain variants" gives the storm key a second face: **the abandoned resort**, a half-built hotel from 2008 with a pool of green water you have to boil, a generator ("fuel!") and, in the storm key's "Escape routes", the almendrón and the board rolled beside the raft. `TASKS.md` lists it among the storm key's follow-ups, and the almendrón's own line waits on "the coast-village and storm-resort variants once those islands exist". Today every storm key is the family's. The variant layer (`el-faro-apagado`, `la-cantera`) can rename an island, keep an NPC away, break a fitting and swap the signature POI, but it cannot add POIs or routes, and the shelter drawn over an island's hut is chosen by chain, so a variant cannot look like a different building.

## What Changes

- **A chain variant may add POIs and routes.** `ChainVariantData` gains `poi_ids` (POIs every island of the variant places, required, on top of the chain's, with their walk bands in the existing `poi_walk_s`), `routes` (route rows added to the chain's table on the variant's islands) and `route_count` (the routes offered there; 0 keeps the chain's). `ChainVariants.generating` builds the variant's chain copy with them, as it already does with the signature POI. A standard island, and a variant that lists none of them, are generated exactly as before.
- **The shelter drawn per variant.** `ShelterArtData.shelter_of(layout)` looks for an entry named `<chain>:<variant>` before the chain's own, so a variant can stand a building of its own over the hut.
- **The half-built hotel.** The storm key (`storm_family`) lists the variant `hotel` with weight 0.5 against the standard's 1.0 (about one storm key in three). The island is named "El hotel a medio hacer" ("The half-built hotel"), with its own description, and each player says one line on landing. Its signature POI is the hotel's bare concrete shell (`hotel_a_medio_hacer`) in place of the family house: a 3×3 roofed floor that shelters the party from the hurricane as the house does, with no bed and no daily cups or coconuts. Rosita and her family are not there, so nobody calls the party in; the weather window's countdown and each player's own warning line still tell the storm.
- **The pool.** A guaranteed POI by the hotel, the old swimming pool (`piscina`), is a standing water fitting: a 1 s hold scoops a cup of green pool water (`agua_de_piscina`), and the next at once. It never runs dry (a standing POI with a water item and no capacity is drawn at its fitting, endless). Drunk raw it gives 25 thirst and, half the time, a sick stomach (20 health over 30 s, as raw meat). Set on a lit fire's sticks it boils in 20 s into a cup of boiled water (`agua_hervida`, 25 thirst, safe). The sticks' prompt says "Hervir" ("Boil") for it, not "Asar" ("Roast"): `ItemData.cook_prompt_id` lets an item name its own word.
- **The generator.** A guaranteed POI, the resort's generator shed (`planta_electrica`), holds 2–4 55-gallon drums and 1–2 fuel jugs.
- **Its routes.** The raft and the tarp sail stay guaranteed and Papo's launch stays at half the haul-outs. The almendrón (weight 0.8, its beached car) and the board (weight 1.0, the rental shack) are added, rolled, and the resort offers 3–4 routes against the standard's 2–3.
- **Drawn.** The hotel's shell over the hut, the pool, the generator shed, and the two cups' icons, hand-drawn to the master palette.
- **The run bot** scoops pool water on the resort; every policy but the novice boils it on its fire's sticks before drinking, the novice drinks it raw. The storm key's bands are measured with the resort pinned against the standard.
- **Left for later**: the resort's feral dogs (its threat, a creature change of their own), the botija, the apagón set piece.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `island-generation`: a chain variant's own POIs and routes; the half-built hotel (the storm key's variant, its POIs, its routes, the pool's water).
- `crafting-inventory`: pool water and boiled water; an item that boils on a fire's sticks names its own prompt word.
- `art-pass`: a shelter chosen per chain variant; the hotel, the pool, the generator shed and the two cups' icons.
- `ui-shell`: the hotel's name, description and landing line; the pool's prompts.

## Impact

- New: `resources/pois/hotel_a_medio_hacer.tres`, `piscina.tres`, `planta_electrica.tres`; `resources/items/agua_de_piscina.tres`, `agua_hervida.tres`; the art (the hotel shelter scene and sheet, `piscina_frames.tres`, the generator decor, two icons, their hand sources and recipe rows); tests `test_el_hotel.gd`, `test_el_hotel_solo.gd`, `test_el_hotel_net.gd`.
- Changed: `scripts/data/chain_variant_data.gd` (`poi_ids`, `routes`, `route_count`), `scripts/levels/generation/chain_variants.gd` (`generating`), `scripts/art/shelter_art_data.gd` and `assets/art/structures/shelter_art.tres`, `scripts/data/poi_data.gd` (`is_drawn_water`), `scripts/data/item_data.gd` (`cook_prompt_id`), `scenes/structures/asador.gd` (reads it), `resources/hud_text.tres` (the boil and pool prompts), `resources/chains/storm_family.tres` (the variant), `tests/helpers/run_bot.gd` (pool water), `docs/ISLANDS.md`, `docs/ITEMS.md`, `docs/CONTENT_MANIFEST.md`, `TASKS.md`.
- The standard storm key is unchanged: its text and island hash stay as they are on every run seed that draws it; a test pins this.
- Networking: nothing new. The variant is in the island text every peer reads; the pool is a `Well` (its scoops already sync and reach a joiner); the sticks already sync what is on them.
- The storm key gets different, not harder by design: no daily cups from the family and pool water that must be boiled, against more routes and the generator's fuel. Its bands are measured again.
