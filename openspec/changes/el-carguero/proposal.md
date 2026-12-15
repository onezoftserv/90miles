# Proposal: el-carguero

## Why

`el-faro` and `el-manglar` made islands 3 and 4 forks; islands 5 and 6 are still reefs on every run. The shipwreck reef (`docs/ISLANDS.md` §8) is the first far-band island: a 1960s freighter broken on a rocky key, its hull a camp for three decades of balseros, *¡Patria y Vida!* painted on it, painted over and painted again. Two threads already wait on it: Ramón's photo (`la-foto`) lies beside his son's blue raft, `balsa_del_hijo`, "for the shipwreck reef", and Yunior's uncle's watch (`los-encargos`) is El ahogado's, "on the beach below" the hull camp. This change builds it as a generated chain and puts it in island 5's pool: since `el-ciclon` island 5 is the reef or the storm key, and with the shipwreck reef the run seed deals two of the three.

## What Changes

- **A new chain, `wreck_freighter`** (family shipwreck, far band, layout rule `FREIGHTER`, boss El Tigre). The reef's painter with its own numbers: a long, narrow rocky key (96×72 grid, 1,300–1,700 land cells), a rock shore with a little beach on the west lee, rock and scrub inside. The same size at any index.
- **The freighter's hull** (`casco_carguero`, the signature): a standing POI on the rock shore, 5 tiles from the water. Its 3×3 camp is the island's only shade, drawn as the rusted hull with its graffiti and a blue tarp over the camp. Around it lie the galley (8 nails, 3 cans of food, the caldero), the camp (2 cloth, a rope) and the captain's binoculars.
- **Four POIs:** the hull, the flotsam line, the palms and Ramón's son's raft on the rock shore. With beach and shore driftwood and scrub grass a lone player has a whole raft.
- **Routes:** the raft always; then one or two of the wreck repair (weighted 1.5: the hull is beside it), the fishing boat, the dolphins and the tarp sail.
- **Threats:** land crabs at night; the reef's morays, reef sharks and El Tigre (their reef rules now name the shipwreck family too); the patrol never comes, as on every far island so far.
- **Yunior's watch:** a new found-page row lays his uncle's watch beside the hull (from island 4, while Yunior is with the party), so the errand has a home on a path with no empty raft.
- **The fork.** Island 5 (`journey.tres` stop 5) holds `reef_traps`, `storm_family` and `wreck_freighter`, equal weights, two offered (as island 4 since `la-piedra`): the party picks at the arrow post on island 4.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `island-generation`: ADDED "Shipwreck reef contents", "Shipwreck reef threats".
- `journey`: ADDED "The island 5 fork".

## Impact

- Data: `chains/wreck_freighter.tres`, POI `casco_carguero`; `journey.tres` stop 5; the reef rules of `morena.tres`, `reef_shark.tres`, `el_tigre.tres` and the families of `land_crab.tres`; `found_pages.tres` (the watch beside the hull); `shelter_art.tres` (the hull by chain); art: the hull (hand source, recipe entry, built sheet, licence blocks) and `scenes/art/casco_carguero.tscn`.
- Code: `IslandGenerator.PAINTERS` maps `FREIGHTER` to the reef's painter. Nothing else.
- Tests: `test_el_carguero.gd` (generation over seeds, the fork, the creatures, the errands), `test_el_carguero_solo.gd` (1 player, offline, through the shell: the hull over its camp, the galley picked up alone, crabs at night and no patrol); the island 3 and 4 tests that list the fixed stops and the fork table in `test_los_rumbos.gd`.
- Docs: `docs/ISLANDS.md` §8 (built as), `TASKS.md`.
- No new autoload, no new script, no network message. Solo: the lone player finds and carries everything; nothing needs a teammate.
