# Proposal: la-cantera

## Why

`docs/ISLANDS.md` "Chain variants" gives the rocky key a second variant, *the quarry*: an abandoned stone quarry with a flooded pit (fresh water, 20 cups) and scorpions. `TASKS.md` lists it as the rocky key's follow-up, and the backlog thread's split leaves the scorpion (BESTIARY row 33) to this thread. The variant layer built by `el-faro-apagado` can only change names, NPCs, broken fittings and a landing line after the island is generated, so it cannot stand a quarry in place of the bird colony. This change lets a variant change what is generated, then builds the quarry with it.

## What Changes

- **A chain variant may change what is generated.** A variant may name its own signature POI (in place of the chain's) and walk bands for it. The generator applies them after the island's ramp stage and shape, so the island keeps its chain id, its ground rule and every other POI. The draw is the same as before (its own dice), and a standard island's generation, text and hash do not change. The painter, the creatures' spawn rules and the routes stay the chain's.
- **The quarry** (`cantera`, weight 0.5 against the standard's 1.0: about one rocky key in three). The island is named "La cantera". The old quarry stands where the bird colony would (so no gulls roost on the rock and no eggs are laid); the radio cave, the cairn, the rock pools and the flotsam line stay. On landing each player says "Bloques corta'os... Esto fue una cantera. Por ahí tiene que haber agua." once.
- **The flooded pit.** The quarry's pit holds 20 cups of fresh water (rain cups). Holding interact for 1 s fills one cup; there is no wait between cups; after the 20th the pit is dry for the rest of the stay (its look and prompt change) and no squall fills it again. The 20 cups are shared by the party and are not thinned by the island's stage. The well fitting learns a capacity and its own art for this. A lone player draws the same way.
- **The scorpion** (`alacran`). Four to six stand among the loose stones round the quarry. Each looks like a loose stone until it stings: a player on foot who steps on one takes 15 damage and loses 30 energy, and the scorpion comes out, tail up, for 15 s before it slips back under its stone. Tire sandals do not stop it. A blow (a fist is enough) makes it come out; a second fist or any blade breaks it. It never moves.
- **Seen only once it shows.** The album keeps the scorpion, and says its line, only once it has come out within sight. The libreta writes its note only while it is out (10 s of watching, as for any creature).
- **The run bot** draws from the pit as from any well and stops when it is dry. It does not see a scorpion until it comes out (it stung someone or was struck); from then on it keeps clear of that stone for the stay, as an attentive player remembers where one came out.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `island-generation`: ADDED "A chain variant's own generation", "The quarry" and "The quarry's flooded pit".
- `creatures-ai`: ADDED "The scorpion under the stone".
- `ui-shell`: ADDED "A hidden creature is seen once it shows".

## Impact

- Data: `ChainVariantData.signature_poi_id` and `poi_walk_s`; `PoiData.fitting_frames`; `chains/rock_colony.tres` (its variant `cantera`); `pois/cantera.tres`; `creatures/alacran.tres`; a scorpion row at the end of `creature_posts.tres`; the scorpion's note in `apuntes.tres`; the pit's prompts in `hud_text.tres`.
- Code: `IslandGenerator.generate` (an optional variant) and `IslandSource.reef_island`; `ChainVariants.generating`; `PoiData.is_drawn_water`, `PoiFittings.is_well` and `PoiPlacer` (a standing POI with a capacity is a fitting, not a pick-up); `Well` (capacity, dry, no wait, its POI's frames, the cups in its messages and join state); `CreatureBrain.shows` and `StaticHazard` (hidden until it bristles; a blow brings it out); `AlbumKeeper` (a hidden creature is not seen).
- Art: the quarry (water, dry) and the scorpion (a stone; out with its tail up), hand-drawn to the master palette.
- Tests: `test_la_cantera.gd` (the draw, the generation swap, the standard unchanged, the text round trip, 200 seeds without the fallback), `test_la_cantera_solo.gd` (1 player, offline, through the shell: land on the quarry, the line, 20 cups and dry, a sting, the album and the note, a blow and a break), `test_la_cantera_net.gd` (host and client: the same quarry, the pit's cups and the scorpion's coming out seen by the client, a joiner reads a dry pit). Rocky key tests that need the colony keep the standard.
- Docs: `docs/ISLANDS.md` (the quarry's "Built as"), `docs/BESTIARY.md` (the scorpion as built), `TASKS.md`.
- No new autoload. Solo: everything works for one player; nothing needs a teammate.
