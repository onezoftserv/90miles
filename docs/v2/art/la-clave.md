# Tengo una clave: a friend's trip in four words

![The window with a whole code, and in large letters with one word wrong](boards/clave_pantallas.png)
![All it can say, in both languages, twice as large](boards/clave_estados.png)
![Where else the words stand, one to one: the oficios, the host's lobby, the run's menu and the summary](boards/clave_alrededor.png)

For `la-clave`. Painter: `python3 -I docs/v2/art/painters/clave.py`; the key is `hoy.py`'s. It stops if a line of the window takes more rows than it has, with the widest four words of the list and the two widest medidas.

## The sheets

| What | Sheet and cell (x, y, w, h) | Becomes | Stands on |
| --- | --- | --- | --- |
| A word still to come | `sheets/clave_fichas.png`, 66×9: 0, 0, 11, 9 | `game/assets/art/ui/clave_fichas.png` | The window's paper, at the left of the line under the field |
| A word of the list | the same: 11, 0, 11, 9 | the same | The same |
| A word that is not | the same: 22, 0, 11, 9 | the same | The same |
| A phrase | the same: 33, 0, 11, 9 | the same | The same, one alone |
| A code whose day has not come | the same: 44, 0, 11, 9 | the same | The same, one alone |
| A code of another series | the same: 55, 0, 11, 9 | the same | The same, one alone |
| The key | `sheets/menu_clave.png`, 11×11 (row and credit in [lo-que-toca-hoy.md](lo-que-toca-hoy.md)) | `game/assets/art/ui/menu_clave.png` | «Tengo una clave», «Quitar la clave», «Copiar la clave» |

```json
{"name": "clave_fichas", "kind": "painted", "size": [66, 9], "source": "clave_fichas.png"}
```

Its size goes in `test_sizes` of `tools/art/test_ui.py`, and the window's scene names it.

## The window

A `panel_paper` in the middle of the screen, 358 wide, and 442 with large letters (on a phone; on a computer once `los-menus-en-grande` is in). **Its height is one, whatever it says**: three rows for the line, which a friend's message with two medidas can take.

From the top: the question (`HeadingLabel`); the field, 12 px from the edges; 6 px under it the cells, and at 58 px from the field's left edge the line; the three buttons, at least 60 wide, 6 px between them; and in the quiet ink the sentence that always stands there.

**The four cells are the four words, in their order**, 13 px from one to the next. They change as the player writes, with the line. What is said of the whole has one cell, the fourth, beside the line, so the line never moves.

| What the field has | The cells | The line's ink | «Usar» |
| --- | --- | --- | --- |
| Nothing | Four empty | the text's | off |
| A whole code, or a message with one | Four ticks | the text's | on |
| A code of another series | The warning, alone | the text's | on |
| A phrase | The quotation mark, alone | the text's | on |
| A code with a slip | The wrong word's cell crossed, each of the others with its tick | `#ac3232` | off |
| A code whose day has not come | The clock, alone | the text's | off |
| «Pegar» with nothing copied | As they were for what the field has | the text's | as it was |

«No hay nada copiado.» goes away at the next key, and the line says again what the field has.

- **The end of a long text is what shows** in the field, where the caret is.
- «Pegar», «Usar» and «Volver» have no picture, as in the other windows. One that is off is at 0.3, its word in the text's ink.

## Where else the words stand

- **The oficios' window** (only the one of «Jugar a solas»): «Clave: …» under its heading, and under that the medidas' line if there are any, 11 px each. The window grows by them and stays in the middle. Its foot: «Tengo una clave» or «Quitar la clave» with the key, «Las medidas» with its stamp, «Volver».
- **The host's lobby**: the line under the title, and a row of its own for «Quitar la clave» and «Las medidas», over «Empezar viaje». «Lo que toca hoy» is not there while a clave is in; with none, the row is «Tengo una clave», «Lo que toca hoy» and «Las medidas». With three rows of buttons it is 286 px tall, and the widest four words take a second line, 10 more.
- **The run's menu**: «Clave: …» over its first button, and «Copiar la clave» with the key before «Guardar y salir». The menu is as wide as its longest line and 16 px more, and never under 168: 208 with the words of the board, and 273 with the widest four there can be. On a phone, where `FingerMenus._pause` makes the rows by name, «Las medidas» and «Copiar la clave» are one more row of two.
- **The summary**: a line first, over the ones it has, and «Copiar la clave» beside «Otra vez». A daily's has its own line over this one ([lo-que-toca-hoy.md](lo-que-toca-hoy.md)).

## Easy to undo by mistake

- **The key is a key.** The other clave, the two sticks of a son, was tried first: crossed, at 11 px, they are bones.
- **The cells differ by what is in them**, and not only by green and red: a tick, a cross, a hole, two marks, a clock and a warning.
- **The four go in a row, as the words do.** Two over two, nobody could tell which was the third.
- **A code that has to wait, or of another series, has no four ticks.** With them, «Usar» off beside four right words looked like a fault of the game, and other islands looked like the same ones.
- **No picture of a lock.** Nothing here is shut to anybody.

## Licence

Own work. Its block is on [lo-que-toca-hoy.md](lo-que-toca-hoy.md).
