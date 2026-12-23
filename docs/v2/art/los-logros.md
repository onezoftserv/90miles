# Los logros: how they look

![The 27, nine a row, each over its dark shape](boards/logros.png)

For the change `los-logros`. One sheet, painted by `painters/logros.py`, which reads the game's own pictures.

| Sheet | Where it goes | Cells |
| --- | --- | --- |
| `sheets/logros.png` | `game/assets/art/ui/logros.png` | 27 columns of 22×16, in the order of `lines.md` section 1; the first row is won, the second not won |

- **It is the size of "Lo visto"** (`vitrina_cays.png`, `vitrina_ways.png`), so a row's picture (`RowPicture`) shows it as it is. Do not ask it for the shape (`is_shut`): the second row is the shape already, on its own dark.
- **What each one is.** The six keepsakes that open by the same feat (the photo, the key, the knot, the knife, the medal, the feather), so the page and the prize show the same thing. The three rides, the lighthouse and the people on the beach are cells of the page's own sheets. The rest are things from the bag and small pictures of the menus. The fin is El Tigre's from the boss sign; the cap is the neighbour's who is number four in line (`vecinos.png`). Only the fly and the crown are new.
- **One that has no name yet** shows the empty place of the endings' sheet, with its question mark, and never its shape: a shape of a dolphin says dolphin.
- **On the summary**, a plate of its own has the first row's cell at the size of the other prizes. On another prize there is only the name.
- **The large one**, a sheet of 64×64 a logro for the page's right side (`los-logros`, D16), is still to draw. **For a store** (`logros-en-steam`, D7) it is that cell, each pixel four times as wide: 256×256.
- **If the list changes**, `LOGROS` in the painter is the order. One added later goes at the end of the sheet, wherever it stands in the list.
- **Licence.** Cut from the game's own pictures: its line in `License.txt` names the sheets it comes from.
