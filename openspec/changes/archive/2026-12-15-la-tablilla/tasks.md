# Tasks: la-tablilla

## 1. The art

- [x] 1.1 `tools/art/companions.py`: an `overlays` list in the recipe, each a 32x32 still drawn from rows of master palette keys (no walk, pose or rim), written to `game/assets/art/characters/status/<id>.png`; the head's refusals (colour off the palette, a key the legend lacks, a legend key never drawn, a row of the wrong width, an empty frame, a bad id), every entry built before anything is written. Verified by `tools/art/test_companions.py` (`OverlayTest`, 12 cases: the tracked splint is the recipe's, two runs write its bytes, the command writes only into the status folder, each refusal writes nothing).
- [x] 1.2 `splint_dayana` in `tools/art/companions.json` (design.md D5: a driftwood slat with its black edge and a white rag, 13 pixels), built into `game/assets/art/characters/status/` with a `License.txt` (own work). Verified by `python3 -I tools/art/check.py game/assets/art/characters/status` (0 problems) and `test_art_tracked.gd`.

## 2. The drawing

- [x] 2.1 `CompanionStatusData.overlay` (drawing only) and `dayana.tres` (`tobillo` names the splint).
- [x] 2.2 `StatusOverlays` (scripts/art): one `Sprite2D` per drawn status under a figure's sprite, `Status_<id>`, with its filter, `centered` and offset, shown while the status is active, kept hidden after, `flip_h` copied on every draw.
- [x] 2.3 `CompanionBody` redraws when its synced `statuses` change, when it turns and when it enters the tree; `NpcBody` draws a companion's initial statuses on its standing figure.
- [x] 2.4 `test_la_tablilla.gd` (6 tests): the data, the splint on her right leg's rows touching her figure in palette colours with her outline closed in black, the body's overlay following its statuses, its flip and its fall, a status with no overlay drawing nothing, her standing figure splinted and Papo's plain.
- [x] 2.5 `test_la_tablilla_solo.gd`: exactly 1 player, offline, through the shell on her reef cay: her standing figure splinted, her companion figure splinted after the talk, the splint off after aloe and a rag, and still off when she turns.
- [x] 2.6 `test_la_tablilla_net.gd`: the client's standing figure splinted, her companion body splinted on the client from the synced statuses, off on the client after the host's cure, and a joiner after the cure draws her without it.

## 3. Checks

- [x] 3.1 `openspec validate la-tablilla`; import twice with no ERROR.
- [x] 3.2 The companion, look, portrait and art test files one at a time (37 files that touch companions, NPC figures, statuses or art: 327 of 327 passing on 2026-12-12), and `python3 -I -m pytest -q tools/art` (302 passed).
- [x] 3.3 `caras-conocidas` 5.1 points here.
