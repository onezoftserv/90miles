# Proposal

## Why

The 2026-12-22 review found that the new islands sound like the first one. The mangrove has the scrub's cicada, the rocky key's cliff the beach's surf, and four places that anyone would expect to hear say nothing: the queue at the well, a wedding with dancing guests, a buoy with a bell on its mast and a night of dominoes.

## What Changes

- Beds of single grounds, as data: the mangrove by day, its frogs at night, waves breaking on a cliff.
- A voice for a place, as data on a set piece, a POI or the dominoes table: the queue's murmur, the wedding's music, the buoy's bell, the tiles on the table.
- Seven generated sounds. The wedding's four bars are our own; no song is quoted.

## Capabilities

### Modified Capabilities

- `audio`: two requirements are added.

## Impact

`scripts/audio/` (`monte_ambience.gd`, `shore_ear.gd`, `monte_tuning.gd`, `world_sounds.gd`, new `place_bed.gd`, `place_speaker.gd`), new `scripts/audio/place_voice.gd`, one field on `PoiData`, `SetPieceData` and `DominoTuning`, a content check, the bank, the mix and the recipe. Sound only on each peer: no RPC, no synced property, no noise a creature or a patrol could hear. Tests in `test_cada_cayo_suena.gd` (one offline player).
