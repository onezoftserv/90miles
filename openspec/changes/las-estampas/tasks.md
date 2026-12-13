# Tasks: las-estampas

## 1. Art

- [x] 1.1 Hand sources in `tools/art/fixes/structures/`: `estampa_silla`, `estampa_telefono`, `estampa_muelle`, `estampa_cubierta`, and the chair icons `estampa_pomo`, `estampa_tarjeta`, `estampa_gorra`, `estampa_pelota`, in master palette colours (the footprints and the coast's lights are drawn in code, design D8)
- [x] 1.2 Their sheets in `tools/art/structure_sheets.json` (out `endings/<name>.png`), built by `tools/art/structures.py` into `game/assets/art/endings/`; `tools/art/test_structures.py` still green
- [x] 1.3 Licence blocks in `tools/art/fixes/structures/License.txt` and a new `game/assets/art/endings/License.txt`

## 2. Data

- [x] 2.1 `EndingArtData` and `EndingPropData` (`game/scripts/art/`, beside the other art data): ground rows and terrains, tint, props (texture, region, feet, flip, vessel, flag), party spot and rows, pose, lead spot and pose, chairs, trail; `EndingArtData.of(ending)`
- [x] 2.2 `EndingRoleData.chair_icon` (drawing only) and the icons on the eight empty-chair roles (Alfredo, Dayana, El Chino, Marisol, Papo, Ramón, Tomás, Yusnavy)
- [x] 2.3 The five pictures in `game/assets/art/endings/` (`ending_todos`, `ending_los_que_llegamos`, `ending_solo`, `ending_devuelto`, `ending_el_nino`)

## 3. Code

- [x] 3.1 `RunSummary.collect`: every player's `look_slot` and `pinta` by peer in `RunSummary.looks` (the entry keys stay as they are)
- [x] 3.2 `EndingPicture`: the ground (`TerrainView` over the rows), the tint, the props by vessel and flag, the trail, the figures (players by look and slot, companions by NPC look, the lead), shadows, the chairs and their icons; pure `standing`, `losses`, `spots`
- [x] 3.3 `LibretaEnding`: the picture in a 2× viewport behind the shade, the caption card low in the middle for the scene's pages (heading, last two lines), the shade darkening and the centred card for the libreta; unchanged without a picture
- [x] 3.4 `SummaryScreen._play_ending`: builds the picture for the ending and hands it and the scene's page count to the card

## 4. Tests

- [x] 4.1 `test_las_estampas.gd` (pure): every picture loads and its rows and glyphs are whole; who stands and in which order; the lead; the losses and their icons; the spots; the props by vessel and flag; the trail
- [x] 4.2 `test_las_estampas_card.gd`: the caption takes the scene's pages (heading, last two), the libreta goes to the centred card after the shade darkens, timings and `texts()` unchanged, no picture plays as before
- [x] 4.3 `test_las_estampas_solo.gd`: one offline player lands through the shell and the *Solo* picture shows one figure in their look at the phone; a `devuelto` run shows the deck with the player crouched; a lone player who lands with the kid sees him lead *El Niño*
- [x] 4.4 `test_las_estampas_net.gd`: a host and a client land together and both pictures draw the same two figures in the same places

## 5. Docs and checks

- [x] 5.1 `docs/GAME_DESIGN.md` §13 (the pictures) and `TASKS.md`
- [x] 5.2 Import twice clean, smoke run clean, the pictures looked at once with a real renderer, the new and touched tests green, the full suite green
