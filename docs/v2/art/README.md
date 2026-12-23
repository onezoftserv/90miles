# How v2's first pieces look

![Everybody and most of the things, beside a person of the game, at one size](boards/todos.png)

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

Each page has its boards, a table of cells (where in the sheet, what it stands on, frames, what goes over and under, whether it may be flipped), the rows that copy it into the game, what the code has to give, what is easy to undo by mistake, and what was decided. A sheet's PNG is in `sheets/`, a person's heads and clothes in `sheets/people/`, the `.tres` files in `data/`.

## How to build one

1. **Copy the finished files** from `sheets/`, `sheets/people/` and `data/` as they are, by the rows on the page. The sheets are what counts: a painter reads the game's own art (the people, the arrow's post, the palms), so after that art changes it may paint other pixels.
2. **Then look at it in the game** beside the page's boards, by day and by night.
3. **To change a drawing**, change its painter, run `python3 -I docs/v2/art/painters/build.py [name]`, look at every board of its page, and copy again. The painters need only Python. Two runs give the same bytes. `V2_ART_OUT=<folder>` paints somewhere else, to compare.
4. **Once a change is in the game**, its page here has done its work: the painter goes on to `tools/art/` if the drawing will be touched again, and the page, its sheets and its boards leave with the change's archive.

The whole-screen boards are laid on pictures of the game taken on 2026-12-22 (`captures/`). They show places and sizes; they are not the game running.

## Decided for all of them

- **Something needed by several changes is made by the first one built.** The others check for it and use it:
  - `NpcLookData.gestures` (`Array[StringName]`): the gestures somebody of v2 has, so `NpcLook` keeps their names when it picks a pose. `el_vendedor` has `vende`, `cliente_vendedor` has `jaba`, `el_amarillo` has `stop`.
  - **A place for the prompt and the words of each thing.** `InteractPrompt` has one height for all today. Felo and his things, the man in yellow, the tin, the clerk's windows and a neighbour at sea each need their own: one field on the target serves them all. Near the middle of the screen a prompt over y 120 pushes a speaker's words down onto their face, so the clerk's window has its prompt under it.
  - `EndingPropData.host` and `flat.z_index = -1` in `EndingPicture.build` (`donde-caimos`, 4.1).
- **Every speaker has a number**: how far over their point the words hang. It is on their page, measured with the hats on.
- **Nobody of v2 wears the head of somebody the game has.** Each new head is at least 60 px different from every other from the front, and the pages say who the nearest one is.
- **Whoever only stands or sits is a look** (a body, a head, clothes, a thing in the hand). Whoever leans, bends, argues or lies down is painted whole in the sheet of their place, because no pose does that.
- **Yellow from cap to ankle is one man's.** `#fbf236` on that much cloth belongs to the man in yellow, and nobody else in v2 gets it.
- **No words, no flags, no brands.** Signs have numbers, arrows, a barred circle, a foot, a paw or grey lines. A cross, if one is ever needed, is green.
- **What is seen from the sea is what is found ashore**: each place to land has as many lamps on the coast as in its own picture.
- **The four places to land share one light**, `Color(0.86, 0.80, 0.92)`, the hour before sunrise. The caption starts at y 116 of the picture at the earliest, so nothing that matters is lower.
- **The laugh is in the drawing before the words.** The hole of the golf course has its own light, the price board asks so much for a bare foot, the clerk is one man under three caps.

## The next ones

`quien-da-mas`, `el-frio-y-el-merengue`, `vecinos-que-vuelven`, `se-vende-balsa`, `hay-puesto`, `otros-cuatro-sitios`, `y-la-balsa-otra-vez`, `mas-letra-chiquita` and `un-pasito-al-fondo` have no drawings here yet. What they share with these is already decided above.
