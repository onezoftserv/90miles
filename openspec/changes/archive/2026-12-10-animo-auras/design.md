# Design: animo-auras

## Decisions

- **D1 Data.** `AnimoAura` (`id`, `morale_per_s`, `radius_tiles`, `keeps_company`) and `AnimoAuraTable` (`auras`, `company_id`, `fire_id`, the two place clearances) in `game/scripts/animo/`; the table is `game/resources/animo_auras.tres`, loaded lazily (`AnimoAuraTable.standard()`), never as an export default. Content names a row by id in a plain `animo_aura_id: StringName` field on `CreatureData`, `RecipeData` and `SetPieceData`, so the content model's round-trip and reference checks are untouched; `test_animo_auras.gd` checks every id named in content is a row.
- **D2 The scan.** `AnimoAuras.around(body)` reads the sources where they already are, so nothing registers twice: other living players in play (the company row), the lit fires group (the recipe's row, else the fire row, so a bare node in the group still counts as the old tests expect), finished structures by their `recipe_id` meta (one with a `lit` property only while lit), creatures by their data, and anything in the `animo_auras` group by its `animo_aura_id`. Each id counts once; rates of different ids add; `keeps_company` is true if any in range says so.
- **D3 The rate.** `MeterContext` gains `aura_morale_per_s` and `aura_keeps_company`; `PlayerBody._meter_context` fills them with one call and no longer sets `teammate_nearby` or `near_fire`. `SurvivalRules.morale_rate` starts from the aura rate, still honours the two old flags for a context built by hand, and drains at night only when neither flag nor `aura_keeps_company` holds. The survival tuning keeps `morale_company_per_s` and `company_radius_tiles` (the fire's light, the creatures' ALONE rule and hand-built contexts read them); a test pins the two rows to them.
- **D4 Places.** `AnimoPlaces` (a session child the island adds in `furnish`, like `BuriedCaches`) picks at most one island set piece that names an aura: by weight among those whose `min_island` allows it, then the piece's own `chance`, from a seed of the layout's rows and the island's number. It stands on a free sand cell by the buried caches' own rule (clear of everything standing and of the caches). The node is an `AnimoPlace`, a kind of flavour sign: looking opens its description in the sign note on the reader's HUD only. It is drawn from simple shapes by its id (a pile of stones for an id with no shape).
- **D5 Host and clients.** Only the host ticks meters, so only the host's scan matters; clients build the same places for drawing and for the look prompt. The cue is the existing trend mark, computed on each peer from the morale it already has. Nothing is sent.

## Reference games

- **Don't Starve Together** (wiki pages *Sanity*, and the per-creature and per-structure pages that list a sanity aura; our notes in `docs/REFERENCE_DST.md`, "Sanity", and the DST study's "Ánimo auras" row). Borrowed, in our own words: things in the world carry a rate and a reach, the meter sums what is in reach, and the gauge's arrow is the whole feedback. Rejected: an aura on every hostile creature (ours are few and named, so a player can learn each), auras that scale with darkness, and any of its numbers.
- **Brogue CE**: its set pieces ("machines") are picked per level from a catalog by depth and frequency and placed on qualifying cells. Borrowed: pick by weight with a minimum depth, then place on a cell that passes a clearance rule. `reference/` is not cloned in this checkout, so no file was read for this change; from memory this is the blueprint catalog and the machine builder in the level architect. To be confirmed by whoever next has the clones.
- **Shattered Pixel Dungeon** and **DCSS**: neither has a morale meter; nothing borrowed.

## Risks

- A free +6 a minute at the Virgencita makes the coast cay's night easy for a party that finds her. It is one place, 4 tiles wide, and the fire still matters for the crabs; watch it in the first playtest.
- The scan runs for every player every physics tick over five groups. The groups are small (players, fires, structures, creatures, a handful of places).
- The run bot (seed 1, attentive solo) still wins with the places and `miedo` in.
