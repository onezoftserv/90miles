# Proposal: el-celular

## Why

`las-estampas` draws a picture behind each ending, and in *Los que llegamos* it sets out an empty white chair for each one who did not make it, with what that companion left on it: Papo's flask, El Chino's internet card, Tomás's cap. Each icon is the `chair_icon` of the companion's ending role. Yunior arrived on main after that change, so his two chair roles name nothing and his chair stands bare, while the scene's own line says what is on it: his phone with the cracked screen set in the sun to charge, or, when his charger errand was done, the phone with its solar charger, charged, and nobody daring to look at the last call. The endings thread left this for Yunior's thread once both changes were on main.

Yunior's two chair roles are gated by his errand's flag. The picture picks a chair's icon from the first role for that ending and fate, without reading the role's conditions, so even with icons on both roles it would always show the first one, whatever the line says.

## What Changes

- **Two icons:** `endings/celular.png` (his phone, the screen dark and cracked) and `endings/celular_cargado.png` (the same phone lit, still cracked, a small solar panel beside it on its cable), 16×16 and outlined in black like the other chair icons, drawn by hand in `tools/art/fixes/structures/` and built by `tools/art/structures.py` from `structure_sheets.json`.
- **His roles name them:** `Role_chair` (the errand not done) carries `celular.png`, `Role_chair_charged` (done) carries `celular_cargado.png`.
- **The chair reads the role's conditions:** `EndingPicture.chair_icon_of` takes the run's flags and skips a role whose conditions do not hold (`EndingScene.holds`, the check the scene uses to pick its line), and `losses` passes `RunSummary.flags`. No other companion's chair role has conditions, so every other chair stays as it was.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `endings-progression`: Yunior's empty chair in *Los que llegamos* holds the phone his line names, dead or charged.

## Solo

Drawing only. One offline player who lands with Papo after losing Yunior gets *Los que llegamos*, and its picture sets out one chair with his phone on it, dead or charged as the scene's line says. `test_el_celular.gd` builds that summary for one player and draws the picture.

## Out of scope

- Other endings: only *Los que llegamos* sets out chairs.
- The phone in *El Niño* (its picture's props are the endings thread's).

## Impact

- Art: two hand sources and two built icons with their `.import`, the recipe entries, both licence files.
- Data: `npcs/yunior.tres` (two `chair_icon`s).
- Code: `EndingPicture.chair_icon_of` and `losses`.
- Tests: `test_el_celular.gd` (new).
- Docs: `docs/CHARACTERS.md`, `TASKS.md`.
