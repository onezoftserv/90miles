## Why

`docs/ISLANDS.md` set piece 17, "El pilote": "Final sandbar, 50%. A piling six tiles offshore with an official board; read it (morale +5 on first read) for a ruling on whether a piling is land. Tomás or Ramón in the party adds an exchange." `las-noventa-millas` built the piling as the final bar's POI (`el_pilote`, its chain row at 50%, six tiles out in the flats) with its board as a POI's sign: pressing E opens the ruling in the sign note, and reading changes nothing. The +5 on first read was never built. `TASKS.md` still lists `el_pilote` among content-batch-12's leftovers, and `CONTENT_MANIFEST.md` among the set pieces not done. The exchange belongs to the companions and endings threads and stays out of this change.

## What Changes

- **A POI's sign may reward its reading** (`PoiData.sign_read_effects`): effects the host lands on the player who reads the POI's sign, each under its own limit (`EffectData.limit`, claimed in the run record as every limited effect is). The piling's board carries two: +5 Ánimo to the reader, once a run each (`ONCE_PER_RUN`: each player's first read, as a found text's Ánimo is each player's first read), and the run flag `pilote_leido`. A later read shows the ruling as ever and lands nothing. The content check holds a POI with read effects to having a sign.
- **A POI's sign knows its POI** (`IslandSignData.poi_id`): the layout writer sets it for a POI's sign and writes it as a fifth word of the island text's `sign` line, only when set, and the parse reads it back (refusing a POI the catalog lacks). The islands that carry a POI's sign (the final bar with the piling, the blue hole's reef, the buoy) get a new text and hash; their ground, finds and dice are unchanged. A layout's own signs and a dressing's carry none and are written as before. The island gives the sign node its POI id.
- **The reading tells the host.** When a player's sign note opens at a sign whose POI has read effects, that player's peer tells the host (`IslandSign.read`, an RPC on the sign, which stands at the same path on every peer). The host checks the reader (alive, standing, on the island, within the reach it holds every interaction to) and lands the POI's read effects on them. Every other sign still changes nothing.
- **Solo:** the lone player swims out to the piling, reads the board and gains 5 Ánimo once; nothing needs a teammate.
- **Every peer:** each player's first read lifts their own Ánimo on the host (synced as ever); the flag is mirrored to every peer as every run flag. A joiner reads it like anyone.
- **The run bot** does not swim out to read signs; nothing changes for it.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `island-generation`: MODIFIED "A POI's sign" (the POI id on the text's sign line) and "Flavour signs" (reading changes nothing, but a POI's sign with read effects); ADDED "A POI's sign rewards its reading" (the piling's +5 on each player's first read).
- `content-data`: ADDED "A POI's sign read effects" (the field and its check).
- `coop-networking`: ADDED "A sign's reading on every peer".

## Impact

- Changed: `scripts/data/poi_data.gd` (`sign_read_effects`), `scripts/data/island_sign_data.gd` (`poi_id`), `scripts/levels/generation/island_layout_writer.gd` (sets, writes and parses the POI id), `scenes/levels/sandbar_island.gd` (gives the sign node its POI id), `scenes/levels/island_sign.gd` (`poi_id`, `read_effects`, the `read` RPC), `scenes/ui/sign_note.gd` (an opened note tells its sign), `scripts/content/content_validator.gd` (the check), `resources/pois/el_pilote.tres` (the board's read effects).
- Tests: `test_el_fallo.gd` (data, the text's POI id, the host's checks), `test_el_fallo_solo.gd` (1 player, offline, the real shell on the final bar), `test_el_fallo_net.gd` (host and client).
- Docs: `docs/ISLANDS.md` row 17 and "The piling", `docs/CONTENT_MANIFEST.md`, `TASKS.md`.
