## Why

Set piece 7 of `docs/ISLANDS.md`, "La cola": other balseros queue at the village's well for a turn. It waited for NPC balseros. The queue is the joke everybody from there knows, and it needs one thing no set piece could do yet: a choice that takes time.

## What Changes

- In two villages out of five, three balseros stand in line at the rusted well, and nobody drinks there while they do.
- **Ask who is last:** the turn comes 150 s (5 hours) later on the island's clock. The player may work, sleep or walk meanwhile; when it is due everybody is told, and whoever stands at the well gets two cups of good water.
- **Cut in:** two cups now, 15 Salud to the one who did it and 10 Ánimo to everybody within 8 tiles.
- **Organize it** (a Maestro beside the well): three cups now and 10 Ánimo to every player.
- `ChoiceData` learns `after_s` with its lines, and `SetPieceData` `holds_water_tiles`.

## Capabilities

### New Capabilities

### Modified Capabilities

- `island-generation`: the queue; a choice that takes time.
- `content-data`: the two fields.
- `coop-networking`: the wait on every peer.
- `art-pass`: a set piece made of people.

## Impact

- Code: `set_piece_site.gd`, `choice_data.gd`, `set_piece_data.gd`, `scenes/art/set_piece_people.gd` (new), `balsero_mate.gd`; the run bot skips a shut drinking spot.
- Data: `set_pieces/la_cola.tres`, its look, its cell in the village.
