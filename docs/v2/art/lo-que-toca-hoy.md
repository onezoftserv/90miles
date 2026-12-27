# Lo que toca hoy: the page of the day

![The page on a Wednesday, before going: a player alone, with no store; twice as large](boards/hoy_pagina.png)
![So full that its left half rolls, in English: a Saturday still to go, two slips of other days, and the party's list with the longest words under its month](boards/hoy_pagina_llena.png)
![The same Saturday, gone both ways, and last in line](boards/hoy_pagina_despues.png)
![The two buttons, the tabs, and the squares of the month, four times as large, beside a person](boards/hoy_cosas.png)
![Each half in every state it has](boards/hoy_estados.png)
![The same in English](boards/hoy_estados_en.png)
![On a phone, and on a computer with large letters: both languages, rolled up and down](boards/hoy_telefono.png)
![Around it, one to one: the title, the summary, two lobbies, the run's menu and what giving up asks](boards/hoy_alrededor.png)

For four changes that build one page among them: `lo-que-toca-hoy` (the window, the lone player's trip, the title, the menu, the summary), `lo-que-toca-al-grupo` (the party's card, the lobby), `la-cola-de-hoy` (the tabs, the line, the month) and `el-sabado-con-medida` (the medida's row). Each takes its part, and the places are for the whole: what each finds different from the last is under "Built one change at a time".

Painter: `python3 -I docs/v2/art/painters/hoy.py`. It lays out the left half with every state of the two trips, on a Saturday and not, and with the longest slips of other days, in both languages: 2368 pages. It stops if one has to roll with nothing waiting from another day. The letters and the boxes are the game's own files, laid as `medidas_cunos.py` does, which gave a window of the game back pixel by pixel. The page itself has not been built in the engine.

## The sheets

Nothing here is flipped or turned.

| What | Sheet and cell (x, y, w, h) | Becomes | Stands on |
| --- | --- | --- | --- |
| Stamp of a mile | `sheets/mes_sellos.png`, 88×13: 0, 0, 22, 13 | `game/assets/art/ui/mes_sellos.png` | A square of the month, its right edge 1 px from the square's edge line and its foot 3 px from the square's. The digits go over it, centred, 3 px down |
| Stamp of a landing | the same: 22, 0, 22, 13 | the same | The same; its digits are "90" |
| Three dots, under way | the same: 44, 0, 22, 13 | the same | The same, with no digits |
| A dash, no result | the same: 66, 0, 22, 13 | the same | The same |
| The four for a phone | `sheets/mes_sellos_grandes.png`, 112×17: the same four, 28 wide | `…/mes_sellos_grandes.png` | The same, its foot 1 px from the square's |
| Today's ring | `sheets/mes_hoy.png`, 14×15 | `…/mes_hoy.png` | Round the number: 1 px from the square's left edge, in the middle of its height |
| Today's ring for a phone | `sheets/mes_hoy_grande.png`, 20×16 | `…/mes_hoy_grande.png` | 1 px from the left edge and 1 from the top |
| Tab, open and shut | `sheets/tab_paper.png`, `sheets/tab_paper_shut.png`, 10×10, margins of 3 | `…/tab_paper.png`, `…/tab_paper_shut.png` | Boxes of the theme (nine pieces) |
| Picture of «Lo que toca hoy» | `sheets/menu_hoy.png`, 11×11 | `…/menu_hoy.png` | A button, as every `menu_*` |
| Picture of a clave's buttons | `sheets/menu_clave.png`, 11×11 | `…/menu_clave.png` | The same; `la-clave.md` says which |

The medida's picture and its small stamp are in `las-medidas.md`. The oficio's picture (112×64), the four marks before its rows and the player's figure in it are the ones of "¿Qué oficio llevas?".

**The rows**, for `tools/art/ui_kit.json`, with the sheets in `tools/art/fixes/ui/`. Tried in a copy of the game together with those of the other two pages: `ui.py` gives the same bytes back and `test_ui.py` passes.

```json
{"name": "mes_sellos", "kind": "painted", "size": [88, 13], "source": "mes_sellos.png"},
{"name": "mes_sellos_grandes", "kind": "painted", "size": [112, 17], "source": "mes_sellos_grandes.png"},
{"name": "mes_hoy", "kind": "painted", "size": [14, 15], "source": "mes_hoy.png"},
{"name": "mes_hoy_grande", "kind": "painted", "size": [20, 16], "source": "mes_hoy_grande.png"},
{"name": "tab_paper", "kind": "painted", "size": [10, 10], "source": "tab_paper.png"},
{"name": "tab_paper_shut", "kind": "painted", "size": [10, 10], "source": "tab_paper_shut.png"},
{"name": "menu_hoy", "kind": "painted", "size": [11, 11], "source": "menu_hoy.png"},
{"name": "menu_clave", "kind": "painted", "size": [11, 11], "source": "menu_clave.png"}
```

- **In `tools/art/test_ui.py`**: the eight sizes in `test_sizes`, and the two tabs beside `tab_dark` in `test_outer_corners_transparent`, which looks only at the upper corners of a tab.
- **Who names them**, or `check.py` refuses them: `game_theme.tres` the tabs, the month's scene its four, the title's scene and the lobby's the pictures.
- **The theme**: a variation `FolderTab` of `Button`, normal and hover `tab_paper_shut`, pressed and hover_pressed `tab_paper`, focus `focus_ring`, the letters `#45283c` in every one of them; its three lines in `KIT_STYLES` of `test_theme.gd`.

## The page at 640×360

All in pixels of the screen. The paper, `panel_paper`, is at 12, 4 and measures 616×352. The title stands at y 12 in the middle (`HeadingLabel`), the date under it at y 31 in the quiet ink, `#663931`.

**The left half**, x 21 to 318, from y 45 to 348. From the top:

1. A slip for each trip of another day (`panel_paper`, 4 px apart), the lone player's first: its words at the left, its one button at the right. What a guest is told once («No viste cómo acabó…») is a slip with no button, after the party's.
2. The card «Por mi cuenta» (`PaperInset`). It takes all that is left, so its lower edge never moves.
3. The card «Con mi gente», as tall as its words, 4 px under it.
4. «Volver», 80×20, 5 px under that, its foot at y 348.

A card has its heading with a line after it, and its words 6 px from its edge. Its own button is 20 px tall, with its picture, and at least 140 wide while it is alone; «Copiar resultado» stands 6 px to its right, with no picture. **A result is stamped**: the frame of the month's stamp round the words, 17 px tall (24 with large letters) and 16 wider than they are, and its ink, `#ac3232` for a mile and `#306082` for a landing. It is a `StyleBoxTexture` over the cell of `mes_sellos.png` (`region_rect`), with margins of 5.

**What gives way when a day has much to say**, in this order. The card measures its words first and then picks:

1. The four rows of what the oficio is good for. They show only on a weekday whose trip has not started and with no slip that takes their place.
2. The oficio's picture, with the player in it. In its place, the oficio's own thing in a well of 20×20 (the one its button in the lobby has), and the words beside it.
3. Nothing else. The slips and the two cards roll together over «Volver», which stays, and the bar stands in the 8 px between the two halves (`FingerMenus.scrolled` does the same). It opens rolled as far as the button in focus asks and no more. With nothing waiting from another day it never comes to this; with one slip, only on a Saturday; by 74 px at most. No text is made shorter.

**What each state says, and where** (the fifth and sixth boards have them all):

| | Its place | Its button |
| --- | --- | --- |
| «El viaje no se pudo guardar. ¿Queda espacio en el disco?» | In `#ac3232`, where «Las mismas islas…» was, until the next try | The same |
| «Lo empezaste en otra computadora: allá lo sigues.» | Where every state has its words, beside the picture | None |
| The clock is wrong | In `#ac3232`, all the card has. **There is no card of the party's**, and the lone player's goes down to «Volver». Nor is there a Saturday | None |
| The party's day ended, or joined halfway, or its repeat halfway | The result, stamped; under it the words, and «Quien no ha ido…» in the quiet ink | Its own, and «Copiar resultado» beside it |
| Gone along, or another window has it, or it stayed at the host's | The words alone | Its own, or none |

**The focus**, where the lone trip has no button: the party's, or that of the first slip that has one, or «Volver».

**The right half**, x 326 to 619:

- **The two tabs** at y 45, 100×19 the open one, 6 px from the card's edge and 3 between them. The open one covers the card's upper line, which is how it is joined to it; the shut one is 2 px lower and stands behind that line.
- **The card**, y 62 to 348.
- **The line**, from y 67: its heading, a row every 11 px, and the sentence under it in the quiet ink. The place, with a point after it and in the quiet ink, ends at 12 px; the name begins at 20; the result ends at the right edge. **The name is cut with «…»** 6 px before the result, but never under 56 px: there the result leaves out its last part, and then the one before. The player's own row has a band, `#efcf9c`, and its result in the ink of the text; a line of dots over the band says that there are others between it and the row before.
- **The month**, at a place that never moves: its name in large letters at y 187 between two arrows of 22×16, then five rows of seven squares of 39×18, 1 px between them.
- **The words of the square in focus**, from y 305, four rows at most. The longest there can be takes the four.

| A square | Its ground | Its edge |
| --- | --- | --- |
| Gone by, and today | `#ffffff` | `#c08a5a` |
| To come | `#f6dcb4`, its number in the quiet ink | `#e4b488` |
| In focus | its own | `#222034`, and `focus_ring` round it, 2 px out as the theme has it |

The arrow of a month there is none after stays in its place at 0.3, as any button that is off.

**On a phone, and with "Grande" on a computer** (`FingerMenus`): the paper is 624×352 at 8, 4. The title goes to the left and the date to the right of one row. The two halves are 296 wide each and **roll each by itself**, with its bar at its right; «Volver» stays at the foot. A slip, a card and the squares are the same with large letters: tabs 136×33, squares 39×36 with the stamp in the lower corner, the month's arrows 44×32, and every button as wide as its card, «Copiar resultado» under the other. The oficio's picture always shows and its four rows do not. On a phone everything touched is 32 tall (`FingerMenus.TALL`), and that is the board. On a computer "Grande" reaches the menus with the change `los-menus-en-grande`, which makes those rows 24; until it is in, a computer has the small page with either size.

**Built one change at a time.** Until `la-cola-de-hoy` there is no right half: the paper is 315 wide, in the middle, at x 163, and all of the left half stands in it as here, 9 px from its edge. Until `lo-que-toca-al-grupo` there is no second card, and the first goes down to 5 px over «Volver»; when the party's comes, its foot goes up. When the right half comes, the paper grows to both sides, and the left one goes from the middle to x 21. The title and the date stay in the middle of the paper, whatever it measures. On a phone the paper is the same from the first day, and the one half there is takes the 606 px of the two.

## Around the page

- **The title**: «Lo que toca hoy» comes after the ways to play and before «Recuerdos», with `menu_hoy`. With a kept trip and a goal to tell, everything still fits (the last board). On a phone it takes the free third place of the right column, under «Unirse»: `FingerMenus._title` places the ways to play by name, so a button it does not name lands on top of the others.
- **The lobby**: the line of the day under the title, in the ink of the text; the medida's row under it, 304×26; and «Quitar lo de hoy» with `menu_hoy` in the row of «Tu pinta». The fullest (who has gone, two clocks, a Saturday, four friends) is 331 of the 352 px there are. 3 px between one line and the next. The two clocks' line is in the quiet ink. On a phone (`FingerMenus._lobby`) the note under the address is not there while the day's trip is, and if the rest is still taller than the picture, all that stands between the title and the buttons rolls.
- **The run's menu**: «Lo que toca hoy · 13 de marzo» over its first button, as the trip's other lines. **Giving up** asks in the dark box of the run, with «Cancelar» in focus.
- **The summary**: its line first, over the ones it has, and the well gives the 11 px. «Repetir por amor al arte» has the focus and `menu_go`; «Copiar resultado» has no picture. When the summary comes after its day has turned, the four words show too ([la-clave.md](la-clave.md)): their line goes under the day's, and «Copiar la clave» after «Copiar resultado». «Tu pinta» leaves the row then, or it would be 632 px of the 568 there are.

## What the code has to give

- **The month is one `Control` that draws itself** (`MonthGrid._draw`), with the digits in the theme's fonts: `chica` on a square, `grande` with large letters. The number of a day is centred on the ring's width whether the ring is there or not, so today's does not stand apart.
- **Which of the four stamps**: a mile, red; a landing, "90" in `#306082`; three dots for one under way, here or in a friend's game; a dash for no result and for having gone along.
- **Today's ring stays when today's trip is over.** It says which day it is, and the stamp says how it went.
- **The player's figure** in the oficio's picture is dressed as they are (`Tu pinta`), with their frame at 68, 26 of it and the flat shadow under them, as `OficioScene` does in the oficios' window. The day's picture can be that same class.
- **The words under the month**: the date, the row, the sittings, the medida of an old Saturday, the oficio, and what the trip has of its own, in that order. They leave out what an oficio's name means, in brackets, when they would take a fifth row.
- **Moving the focus moves nothing**: the month, its words' place and the line's heading are where they are with nothing to say.

## Easy to undo by mistake

- **The month is not by weekdays.** By weekdays it can need six rows, and there are five.
- **The frame of a mile's stamp is broken** where the ink did not reach. Whole, it was a button.
- **A landing's stamp is a ring with cut corners, and a mile's is a box.** In grey the two are still two things.
- **Today's ring is a pencil's**, open where its ends cross. A clean circle was a second stamp.
- **The tabs are paper.** As blue buttons, one lit and one not, nobody could tell which of the two was the one showing.
- **The date is not in the title's row on a computer**, where the two halves would push it out of the middle.
- **The leaf of `menu_hoy` has a day gone round in red, as today's on the month.** With a tick it said that today was done. A number is a smudge at 11 px, and the wrong one on 30 days of 31.
- **The place has its point and stands off the name.** On one's own line the name is a date: "1 5 de marzo" was read as the 15th.
- **A result has no box of a text field.** It looked like something to write in, and red on a party that had arrived.

## Decided here

- **Two columns, trips at the left and what became of them at the right.** Three cards one beside another left 200 px each, and «Repetir por amor al arte» with «Copiar resultado» needs 280.
- **The mock-up `docs/v2/lo-que-toca-hoy.png` is older than this page.** It has a month by weekdays, and digits of 2.6 to 1 on the paper. These go from 5.7 to 13.
- **Several friends out in one row**: «Papo y 3 más», «en camino». The line has room for seven rows and never for a row a friend.
- **No picture of the day's islands.** The page names no island, and a drawing would.

## Licence

Own work, painted from palette colours alone. The block for each `License.txt`, which serves the three pages:

```text
Work: 90 Millas day's trip (lo-que-toca-hoy, la-clave, a-mano-alzada)
Author: 90 Millas
Licence: All rights reserved (see LICENSE)
Source: 90 Millas (own work)
Files: mes_sellos.png (4 cells of 22x13), mes_sellos_grandes.png (4 cells of 28x17), mes_hoy.png (14x15), mes_hoy_grande.png (20x16), tab_paper.png and tab_paper_shut.png (10x10), menu_hoy.png and menu_clave.png (11x11), clave_fichas.png (6 cells of 11x9), manos.png (4 cells of 12x15) and mano_flecha.png (2 cells of 13x13), painted by hoy.py, clave.py and mano.py of docs/v2/art/painters from palette colours alone
```

Each change names only the ones it brings.
