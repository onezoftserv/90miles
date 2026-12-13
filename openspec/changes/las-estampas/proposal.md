# Proposal: las-estampas

## Why

`docs/GAME_DESIGN.md` §13 describes each ending as a picture: *Todos*, "the whole group walks up the beach together"; *Los que llegamos*, "reunion on the pier; a chair stays empty"; *Solo*, "a long silent walk. A phone call home."; *Devuelto*, "fade on the deck of the cutter"; *El Niño*, the kid's own scene. Today every ending is only text on the cream card over a dark screen: the five scenes are written (`el-estrecho`, `la-cuenta`, `los-finales`) but nothing is drawn. This is the last piece of the endings in the roadmap (TASKS.md: "a drawn scene behind each ending card").

## What Changes

- **An estampa for each ending.** When the ending's scene plays, a drawn picture fills the screen behind it: the game's own ground art (sand, sea, foam, dunes) drawn from a few rows of glyphs, props from the structure art, and the people who made it standing in it. The picture is composed from the run on each peer, not painted once: the living players with their own looks (slot clothing and their *pinta*), the companions who arrived with their NPC looks, the companion whose arrival picked the ending (Yunior in *El Niño*) at a spot of his own, an empty chair for each person lost where the ending has chairs (with what the lost companion left on it: Papo's dented flask, Dayana's aloe...), the vessel they landed in, and the galleguito when it rode the last crossing.
- **The card over the picture.** The ending's own pages are written on a caption card low on the picture, like subtitles (the title as its heading, the last two lines on show). Once the scene's pages are read, a landing darkens the picture and reads the libreta back on the centred card exactly as today. Devuelto shows the picture and its scene alone. The reading times, the presses, the press gate and what the card reports stay as they are. An ending with no picture plays the card as today.
- **Five pictures.** *Todos* at dawn: the party walks up the beach from the boat, backs to us, the gull ahead. *Los que llegamos* in the morning: the survivors stand at the root of a plank pier beside a row of plastic chairs, one empty for each loss. *Solo* at dusk: one figure at a pay phone by the scrub, a trail of footprints from the waterline. *Devuelto* at night: the party crouched on the cutter's grey deck, a coast guard standing over them, the lights of the coast behind. *El Niño* at sunrise: the kid in front at the waterline, the others behind him.
- **New art (own work):** a plastic chair, a pay phone on a post, a plank pier, the cutter's deck from above, a footprint, the coast's lights, and four small things left on chairs (a dented flask, a scratched internet card, a cap, a stitched baseball).

## Capabilities

### New Capabilities
- (none)

### Modified Capabilities
- `endings-progression`: ADDED "The ending's picture", "Who stands in the picture"; MODIFIED "The ending scene" (its pages are written over the picture).
- `art-pass`: ADDED "Ending picture art".

## Impact

- Data: new `EndingArtData` (and `EndingPropData` rows), one file per ending in `game/assets/art/endings/` (drawing only); `EndingRoleData.chair_icon` on the companions' empty-chair roles (`npcs/*.tres`).
- Code: new `EndingPicture` (builds the picture from the data and the run summary), `LibretaEnding` (the caption card and the picture behind the scene's pages, then the libreta on the darkened card), `SummaryScreen._play_ending` (hands the picture and the scene's page count over), `RunSummary` (keeps each player's look slot and *pinta* by peer, `looks`).
- Art: hand sources in `tools/art/fixes/structures/`, sheets in `tools/art/structure_sheets.json`, built into `game/assets/art/endings/` with its `License.txt`.
- Tests: pure tests of the data and the placement (who stands, where, the chairs, the props by vessel and flag), the card's two parts, a 1-player offline landing through the shell that shows the *Solo* picture with exactly one figure, and a two-player landing where both peers draw the same party.
- Solo: every picture works with one player; nothing needs a teammate.

## Out of scope

- Moving figures (the picture is a still estampa; only the sea and the foam move), a picture for a run that ends with everyone dead (no ending plays), music (the music thread's `la-musica` owns the endings' themes), Caridad and Rodríguez in the pictures (they come with their quests).
