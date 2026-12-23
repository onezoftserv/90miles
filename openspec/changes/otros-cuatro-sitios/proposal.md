> v2. Not to be built before 1.5 is out (`docs/v2/new-content.md`, part 5, its second half; twelfth in the building order). Needs `donde-caimos` and `tres-luces`. Written on 2026-12-23 against main at `1591b091`; check the file names again before starting.

## Why

`donde-caimos` puts four places behind the beach, and whoever steers for a light they do not know has seen the four by their fourth landing. A careful player lands about twelve times in twenty runs. Four more take that to ten landings, and to twenty for whoever goes straight on.

## What Changes

- **The hotel pool**, full to the brim beside the ocean, where a man with towels wants a room number and a class in flowered caps wants more knee.
- **The line outside the store**, a block and a half long, with tents. People have been in it for two nights, for fun.
- **The movie shoot**, a few steps up the beach: a raft, brand new, with lights on it and a man wetting it down.
- **Somebody's fifteenth birthday**, in a garden by a canal, one dancer short.
- **Each with its light and its hint** on the last crossing (chlorine, a voice asking who's last, a voice yelling "Cut!", a waltz), its two scenes, its picture and its line in what is kept.
- **Three are still dealt a run**, now out of eight.
- One line of the libreta is rewritten: it said that there was no line to stand in, and now there may be one.
- **Solo** and with friends, the same pages and nothing that counts who came.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `endings-progression`: MODIFIED "A place behind the beach" (as `tres-luces` leaves it), "The places you know" and "Run log" (as `donde-caimos` leaves them).
- `art-pass`: MODIFIED "The places' pictures" (as `donde-caimos` leaves it).

## Impact

- New: `resources/dialogue/landfall_{piscina,cola,pelicula,quince}.tres` (each with its `hint` and `short`), `assets/art/endings/landfall_{piscina,cola,pelicula,quince}.tres` with one sheet each, two look files in `scenes/npc/looks/` (`el_de_las_toallas`, `la_de_la_lista`) with their six parts. All of it is drawn already: `docs/v2/art/donde-caimos-{piscina,cola,pelicula,quince}.md`.
- Changed: `scripts/run/landfall.gd` (four names in a list), `scenes/shell/recuerdos_screen.gd` (the line may take four rows), `resources/dialogue/libreta_lines.tres` (one line), the places' own tests, the coast's sheet, `tools/art/structure_sheets.json`, `companions.json` and `mood_fx.json`.
- About 1,250 lines with tests, texts, drawings and documents, in one pull request: nothing here is a new mechanism.
- The same number deals other places than before, so this raises the seed's version ("the series", change `la-serie`). No difficulty moves.
- No new autoload, no new resource folder, no new field in the profile, no new sound.
