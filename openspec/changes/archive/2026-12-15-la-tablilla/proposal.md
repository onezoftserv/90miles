# Proposal: la-tablilla

## Why

Dayana joins with a broken ankle (`tobillo`): she walks at half speed, must be carried on crossings, and the party cures it with aloe and a rag ("Entablillarle el tobillo a Dayana"). Her story says she splinted it herself ("La encontraron en un cayo del arrecife con el tobillo partido, entablillándoselo ella misma"). But her figure is the same with the ankle broken or cured: nothing on screen tells the player why she lags behind, or that the cure worked. `caras-conocidas` left this as follow-up 5.1 (design D10): a look that follows a status needs the status on every peer's figure and a redraw on the cure.

## What Changes

- **A status can be drawn.** `CompanionStatusData.overlay` (drawing only) is a 32×32 frame laid over the companion's standing figure while the status holds. It is flipped with the figure and lies down with it. It is data: another companion's arm in a sling would be a PNG and one line in its NPC file, with no script change.
- **Dayana's splint.** `splint_dayana.png`: a driftwood slat along her right shin and a white rag round her ankle, in master palette colours with the black outline, drawn from a text recipe by `tools/art/companions.py` (new `overlays` list in `companions.json`). Her `tobillo` status points at it.
- **On every peer, before and after she joins.** The companion body already syncs its statuses to every client, so each peer draws the splint from the statuses it holds, and takes it off when the cure removes the status. Her standing figure before she joins shows it too, from her companion data's initial statuses, because she was found splinting it herself.

## Capabilities

### Modified Capabilities
- `art-pass`: ADDED "A companion's status drawn on its figure".

## Impact

- Data: `CompanionStatusData.overlay`; `dayana.tres` (the overlay on `tobillo`); `assets/art/characters/status/splint_dayana.png` with its `License.txt` (own work).
- Code: `StatusOverlays` (scripts/art, drawing only) puts one sprite per drawn status under a figure's sprite; `CompanionBody` redraws when its synced statuses change, and `NpcBody` draws a companion's initial statuses. No rule, meter or message changes.
- Tool: `tools/art/companions.py` builds overlays from rows of palette keys, refuses colours outside the master palette, and writes the same bytes twice.
- Tests: `test_la_tablilla.gd` (the data, the splint on her legs, the body's overlay following its statuses, its flip and its fall), `test_la_tablilla_solo.gd` (1 player, offline, through the shell: the splint on her standing figure, on her companion body after she joins, gone after the cure), `test_la_tablilla_net.gd` (a client draws the splint and takes it off when the host cures her); `tools/art/test_companions.py` for the recipe.

## Out of scope

- The splint on her seated and swimming crossing frames (a-bordo poses draw other cells; a still frame overlay would sit wrong there).
- El Chino's tracksuit and Papo's flask (caras-conocidas 5.2).
