# Proposal: los-que-se-quedan

## Why

Rosita asks the party to stay ("Quédense, mijo. Aquí no hay cola, ni libreta, ni CDR") and nothing in the game lets them say yes. `la-cama` left it as a follow-up: "staying with the family as an ending". Her family did exactly that in 2015. A player who has beaten the hurricane and slept in her bed has earned a real answer to her question.

## What Changes

- **An empty chair on the family's porch.** After the hurricane has passed and someone has slept a day in the bed, a player can hold interact on it for 4 s: "Quedarte a vivir aquí (se acaba el viaje)".
- **Everyone or nobody.** In co-op the run ends only when every living player has sat and is still there. Walking away takes the word back. Solo, one hold is enough.
- **An ending of its own, *Los que se quedan*.** No landing and no loss: the run counts and its islands bank points, but the Experiencia level does not move. The scene has a line for each of the ten companions, a full plate for whoever was lost, and a picture of the house at dusk with Florida's lights across the water.
- **Rosita says what the chair is**, so nobody ends a run by surprise.
- The way north is untouched: a party that does not sit plays exactly as before.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `endings-progression`: ADDED "Los que se quedan" and "The hosts in an ending's picture"; MODIFIED "Ending selection".
- `island-generation`: ADDED "The chair on the family's porch".
- `content-data`: ADDED "Stay data".
- `coop-networking`: ADDED "Staying is everyone's word".
- `npcs-dialogue`: MODIFIED "Rosita and the bed".

## Impact

- New: `scripts/data/stay_data.gd`, `scenes/levels/stay_chair.gd`, `dialogue/ending_se_quedaron.tres`, `assets/art/endings/ending_se_quedaron.tres` (all from art the game already has).
- Changed: `PoiData`, `PoiFittings`, `IslandLayout.is_open_ground`, `IslandTravel.end_stayed`, `CompanionKeeper.fates`, `EndingScene.pick`, `Perfil.keep_run`, `SummaryScreen`, `EndingArtData`/`EndingPicture` (hosts), the ten companions' files, Rosita's talk.
- No island text, generation dice, balance number or run bot rule changes.
