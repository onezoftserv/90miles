# How v2's new content looks

![Everybody and most of the things, beside a person of the game, at one size](boards/todos.png)
![The ones that come after them](boards/todos_dos.png)

Drawn before anything is built, so that whoever builds a change of v2 decides nothing about how it looks: the sizes, the drawings, where each one stands, what goes over it and how it moves are here. Nothing in this folder is in the game yet. The rules behind all of it are `docs/ART_RULES.md`; people are the size to compare with.

## Which page

| Change | Page | Its sheets |
| --- | --- | --- |
| `vecinos-de-mar` | [vecinos-de-mar.md](vecinos-de-mar.md) | `vecinos` |
| `y-la-balsa` | [y-la-balsa.md](y-la-balsa.md) | `sombrilla`, `ventanilla`, `cadena`, `shadow_34x12`; six looks |
| `felo-y-el-tareco` | [felo-y-el-tareco.md](felo-y-el-tareco.md) | `tareco`, `tareco_soga`, `tareco_flota`, `cartel_felo`; one look |
| `el-amarillo` | [el-amarillo.md](el-amarillo.md) | `rumbo_papel`, `farol`; one look |
| `donde-caimos` | [golf course](donde-caimos-golf.md), [marina](donde-caimos-marina.md), [coffee window](donde-caimos-ventanita.md), [dog beach](donde-caimos-perros.md) | `landfall_*` with their `data/landfall_*.tres`; two looks |
| `tres-luces` | [tres-luces.md](tres-luces.md) | `costa`, `costa_luces`, `costa_marca` |
| `la-lata` | [la-lata.md](la-lata.md) | `lata`, `sign_lata` |
| `vecinos-que-vuelven` | [vecinos-que-vuelven.md](vecinos-que-vuelven.md) | `vecinos_dos`, `respuesta_mar`, `respuesta_mar_2`; two looks |
| `se-vende-balsa` | [se-vende-balsa.md](se-vende-balsa.md) | `balsa_en_venta`, `cartel_venta` |
| `el-frio-y-el-merengue` | [el-frio-y-el-merengue.md](el-frio-y-el-merengue.md) | `tareco`, `tareco_soga`, `tareco_flota`, `cartel_felo` (Felo's four, with more cells at the end) |
| `hay-puesto` | [hay-puesto.md](hay-puesto.md), [the pig](hay-puesto-puerco.md) | `cajita`, `puerco`; four looks |
| `otros-cuatro-sitios` | [hotel pool](donde-caimos-piscina.md), [line outside the store](donde-caimos-cola.md), [movie shoot](donde-caimos-pelicula.md), [fifteenth birthday](donde-caimos-quince.md) | `landfall_*` with their `data/landfall_*.tres`, `costa_luces_ocho` (every place's lamps, `_a` and `_b` are its parts); two looks |
| `y-la-balsa-otra-vez` | [y-la-balsa-otra-vez.md](y-la-balsa-otra-vez.md), [the booby](boba.md) | `vara`, `carnada`, `rolos`, `rastro`, `boba`, `nido_boba`, `seagull_laugh`; one look |
| `mas-letra-chiquita` | [mas-letra-chiquita.md](mas-letra-chiquita.md) | `rompientes` |
| `un-pasito-al-fondo` | [un-pasito-al-fondo.md](un-pasito-al-fondo.md) | `bultos`, `bultos_flota`, `maletin`, `recado`, `raya`; four looks |
| `los-logros`, `logros-en-steam` | [los-logros.md](los-logros.md) | `logros`, `logros_sello` |

Each page has its boards, a table of cells (where in the sheet, what it stands on, frames, what goes over and under, whether it may be flipped), the rows that copy it into the game, what the code has to give, what is easy to undo by mistake, and what was decided. A sheet's PNG is in `sheets/`, a person's heads and clothes in `sheets/people/`, the `.tres` files in `data/`.

## How to build one

1. **Copy the finished files** from `sheets/`, `sheets/people/` and `data/` as they are, by the rows on the page. The sheets are what counts: a painter reads the game's own art (the people, the arrow's post, the palms), so after that art changes it may paint other pixels.
2. **Import and check.** `godot --headless --path game --import` twice, and commit each new `.png.import` beside its PNG (lossless, no mipmaps). Then `python3 -I tools/art/check.py game/assets/art` and `python3 -I -m unittest discover -s tools/art -p "test_*.py"`. The lists below are the ones they ask for.
3. **Then look at it in the game** beside the page's boards, by day and by night.
4. **To change a drawing**, change its painter, run `python3 -I docs/v2/art/painters/build.py [name]`, look at every board of its page, and copy again. The painters need only Python. Two runs give the same bytes. `V2_ART_OUT=<folder>` paints somewhere else, to compare.
5. **Once a change is in the game**, its page here has done its work: the painter goes on to `tools/art/` if the drawing will be touched again, and the page, its sheets and its boards leave with the change's archive.

**Closed lists.** The game's tests hold lists that a new drawing has to be written into, in the same commit. Every row of every page was tried in a copy of the game's tools on 2026-12-23, and these are what they asked for:

| What goes in | Where it is listed |
| --- | --- |
| Any sheet | A scene or a resource (`.tscn`, `.tres`) that names it, in the same commit: a `preload` in a script does not count for `check.py`. And its credit: `License.txt` of the folder it is copied to and of `tools/art/fixes/<area>/`, as own work |
| A head, clothes, a thing in the hand | `COMPANION_PARTS` and `CLOTHES` in `tools/art/test_companions.py`, in the recipe's order; `SHIPPED` in `game/tests/unit/test_look_parts.gd`, in alphabetical order (its test's name spells the counts). In `characters/parts/License.txt` a head is own work ("Work:"), and clothes cut from the game's own go in the block of the pack they come from ("Pack:") |
| A row of `mood_fx.json` | The list of targets in `tools/art/test_mood.py`, in alphabetical order |
| A row of `creature_sheets.json` | The ids in `tools/art/test_creatures.py`, in alphabetical order |
| An icon | The two counts in `tools/art/test_items.py`, together with its `game/resources/items/<id>.tres` |
| A picture of the interface (`ui/`), as `"kind": "painted"` in `ui_kit.json` | `tools/art/test_ui.py`: its size in `test_sizes`, and its name in `test_outer_corners_transparent` if its corners are filled |
| A gesture that plays once (`el-amarillo`'s `stop`) | `ONCE` in `tools/art/test_gestures.py` |
| A row with `loose` (water, sand or cord that has no outline) | `LOOSE` in `game/tests/unit/test_art_tracked.gd`, with the same rows and colours. And once, by the first change built: `tools/art/test_boats.py` asks that every `loose` of the recipes be one of `boats.py`'s; it has to ask it only of what `boats.py` paints (`if "loose" in entry and name in self.painted`) |

The whole-screen boards are laid on pictures of the game taken on 2026-12-22 and 23 (`captures/`). They show places and sizes; they are not the game running.

## Decided for all of them

- **Something needed by several changes is made by the first one built.** The others check for it and use it:
  - `NpcLookData.gestures` (`Array[StringName]`): the gestures somebody of v2 has, so `NpcLook` keeps their names when it picks a pose. `el_vendedor` has `vende`, `cliente_vendedor` has `jaba`, `el_amarillo` has `stop`; the five of `mate_looks` have `vara`, `sit` and `row`, and `el_que_busca_al_perro` `carry` and `work`; the passengers have `arrima`, `catedra` and `disimula`, the bride `rie`; the courier has `aguanta`, `callao` and `serio`, the inspector `abraza`, the exes `espalda`, `brazos`, `aparte` and `oye`. Each page has its own.
  - **A place for the prompt and the words of each thing.** `InteractPrompt` has one height for all today. Felo and his things, the man in yellow, the tin, the clerk's windows and a neighbour at sea each need their own: one field on the target serves them all. Near the middle of the screen a prompt over y 120 pushes a speaker's words down onto their face, so the clerk's window has its prompt under it.
  - `EndingPropData.host` and `flat.z_index = -1` in `EndingPicture.build` (`donde-caimos`, 4.1).
- **Every speaker has a number**: how far over their point the words hang. It is on their page, measured with the hats on.
- **Nobody of v2 wears the head of somebody the game has.** Each new head is at least 60 px different from every other from the front, and the pages say who the nearest one is.
- **Whoever only stands or sits is a look** (a body, a head, clothes, a thing in the hand). Whoever leans, bends, argues or lies down is painted whole in the sheet of their place, because no pose does that.
- **Yellow from cap to ankle is one man's.** `#fbf236` on that much cloth belongs to the man in yellow, and nobody else in v2 gets it.
- **No words, no flags, no brands.** Signs have numbers, arrows, a barred circle, a foot, a paw or grey lines. A cross, if one is ever needed, is green.
- **What is seen from the sea is what is found ashore**: each place to land has as many lamps on the coast as in its own picture.
- **The eight places to land share one light**, `Color(0.86, 0.80, 0.92)`, the hour before sunrise. The caption starts at y 116 of the picture at the earliest, so nothing that matters is lower.
- **The laugh is in the drawing before the words.** The hole of the golf course has its own light, the price board asks so much for a bare foot, the clerk is one man under three caps.
