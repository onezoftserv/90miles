# Proposal: los-yates

## Why

`docs/ISLANDS.md` "Chain variants" gives the shipwreck reef a second face, *the yacht graveyard*: "six small wrecks on a flat, each a one-room vault; pick three to dive, the tiger shark circles all", with the board route (weight 0.5: "one yacht vault is a surfboard and a forced shack holds the tarp, hardwood and rope for the sail"). `el-carguero` shipped the freighter and left the variant as a follow-up; `YACHT_FLAT` has been listed among the layout rules since the generator was written and nothing paints it. The owner asked for it on 2026-12-22 and keeps the freighter's own rooms (the walkable hull, the captain's chest, the engine room's dives, the drowned man's letters) in another thread, so this change builds none of those and touches none of their code.

## What Changes

- **The yacht graveyard** (`yates`, weight 0.5 against the freighter's 1.0: about one shipwreck reef in three). "El cementerio de yates". On landing each player says "Mira pa'llá: seis yates hundíos en el bajo. Y esa aleta que les da la vuelta es la Jefa." once.
- **The flat.** The freighter's own ground, then one wide flat of shallows off its long north or south coast, at least 28 columns from the lee beach, with six berths 6 to 10 tiles out from the land and at least 6 apart.
- **Six yachts**, each a standing POI and a vault under water with its goods in plain sight: the *Miss Hialeah* (a surfboard), the *Dulce Vida* (3 cans of food, sugar, 2 beers), the *Segunda Hipoteca* (8 nails, 2 resin, pliers), the *Viento Prestao* (a tarp, 2 rope, 2 cloth), the *Pulmón Libre* (fins, a wetsuit scrap) and the *Cero Impuestos* (binoculars, 2 flares, rum). The run deals which lies at which berth.
- **Three of six.** One dive (a crouch in the water) that stays 3 s within 1.5 tiles of a hull forces its hatch: its goods go into the diver's bag, and what does not fit floats up beside them. The bank is loose: when the party has opened three, the sand buries the other three. A lone player makes all three dives (30 energy).
- **El Tigre circles them.** The island's tiger shark, spawned by her own rule, takes the six yachts as her beat (`Creature.beat`), one after another round and round.
- **The board**, weight 0.5, with a starter of its own: the yacht club's shed (`caseta_club`: a workbench, the tarp, the hardwood and 2 rope, its board rack empty).
- **What stays and what goes.** The son's blue raft, the flotsam line, the palms, the driftwood and the chain's other routes stay. The freighter goes, and with it its shade, its galley, its rats and its nailed plates; the wreck's route hint says where its parts are here; Yunior's uncle's watch lies by the blue raft.
- The run bot needs no rule (it never dives), so its bands measure the island without the yachts' goods.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `island-generation`: ADDED "The yacht flat's painter", "The yacht graveyard", "The six yachts", "Three yachts of six".
- `creatures-ai`: ADDED "El Tigre circles the yachts".
- `coop-networking`: ADDED "The yachts on every peer".
- `content-data`: ADDED "Sunken vault data".
- `art-pass`: ADDED "The six yachts".

## Impact

- Data: `chains/wreck_freighter.tres` (the variant), `pois/yate_*.tres` (6), `pois/caseta_club.tres`, `hud_text.tres` (4 lines), `found_pages.tres` (the watch), `decor_art.tres`, `shelter_art.tres` (the shed drawn as the fishermen's house).
- Code: `YachtFlatPainter` (new), `DataEnums.Placement.BERTH` (appended) and `PoiPlacer.sites`, `SunkenVaultData` (new, on `PoiData.sunken_vault`), `SunkenVaults` and `SunkenVaultLook` (new, furnished by `SandbarIsland`), `Creature.beat` (read by `PatrolCircleStrike`), `ContentValidator.check_sunken_vault`.
- `HoleDive` (the blue hole's three dives) and `PoiData.vault_loot` are untouched: the freighter's engine room and captain's chest can use them as they are.
- Tests: `test_los_yates.gd`, `test_los_yates_solo.gd`, `test_los_yates_net.gd`; the GUT pre-run hook holds the freighter as it holds the standard reef; `test_item_sources` reads the vaults.
- No new autoload.
