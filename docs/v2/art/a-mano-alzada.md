# A mano alzada: the card of the raised hands

![On the island with El amarillo, and with large letters and the longest words over a full screen; twice as large](boards/mano_pantalla.png)
![Just called; a tie with 4 s left, in English; with a list open; in large letters; on a phone](boards/mano_fichas.png)
![The four hands beside whose they are and with no colour, and the arrow's two boards, six times as large](boards/mano_cosas.png)

For `a-mano-alzada`. Painter: `python3 -I docs/v2/art/painters/mano.py`. It lays out the fourteen names a heading can have with each of the twelve small prints, in both languages and at both sizes of letters, and stops if one takes a third row, if the card is wider than 370 px or if it ends lower than y 146.

## The sheets

| What | Sheet and cell (x, y, w, h) | Becomes | Stands on |
| --- | --- | --- | --- |
| The hand of the first place, blue, a full square on its palm | `sheets/manos.png`, 48×15: 0, 0, 12, 15 | `game/assets/art/ui/manos.png` | The row's right end, in the spot of its place |
| The second, red, a ring | the same: 12, 0, 12, 15 | the same | The same |
| The third, yellow, a diamond | the same: 24, 0, 12, 15 | the same | The same |
| The fourth, green, a triangle | the same: 36, 0, 12, 15 | the same | The same |
| The arrow on its post, to the left | `sheets/mano_flecha.png`, 26×13: 0, 0, 13, 13 | `game/assets/art/ui/mano_flecha.png` | The first row, while the arrow points there |
| To the right | the same: 13, 0, 13, 13 | the same | The second row, while the arrow points there |

```json
{"name": "manos", "kind": "painted", "size": [48, 15], "source": "manos.png"},
{"name": "mano_flecha", "kind": "painted", "size": [26, 13], "source": "mano_flecha.png"}
```

Their sizes go in `test_sizes` of `tools/art/test_ui.py`, and the card's scene names both. The column of a hand is the player's look slot (`CoopSession.peers_by_place`), and its mark is the shape that `sin-fiarse-del-color` gives that place on the map: square, disc, diamond, triangle. The disc is a ring here, because a full one of 5 px is a square.

## The card

`HudPanel`, in the middle of the screen, its top at y 44 (`LibretaCard.UNDER_ROWS`). The note of the HUD (`NoteLabel`: a chest, a hunt, a sign) stands in the same place, so it waits: `note_label.cover(true)` while the card is open, which stops its time too, as `RunHud` does today for a sign being read. It is 15 s at most. From the top:

1. **The title**, with the seconds, in the middle.
2. **The time**, a bar of 2 px across the card that gets shorter to the left: `#fbf236` on `#3f3f74`, and `#df7126` for the last five seconds. The number says it too.
3. **The two rows**, each 22 px tall (33 with large letters) whatever they say, two lines of words at most, and between them a line of 1 px, `#3f3f74`, with a clear one at each side.

| In a row, from the left | Small letters | Large letters |
| --- | --- | --- |
| The key, ↑ or ↓, in a `key_cap` | 13×12, in the middle of the row's height | 13×16, at its top |
| The arrow on its post, only in the row it points at | 3 px right of the key, in the middle of the row's height | under the key |
| The heading, a comma and its print, as one text | from 44 px, 240 wide | from 26 px, 288 wide |
| The hands, one spot a place, 12 px apart | the last 48 px, 4 from the edge | the same |
| The card's width | 340 | 370, all there is between the meters and the friends |
| Its foot | y 117 | y 143 |

- **The row where the player's own hand is** has the blue of a chosen row, `#306082`, under its words and up to 3 px before the hands, which always stand on the window's dark. A hand that moves takes the blue with it.
- **A hand has one spot, the same in both rows**, so whoever changes their mind moves straight up or down. Where the hand of somebody who can vote is not, there is a dot of 2×2, `#3f3f74`: four hands and four dots with four players, and two dots in one column is somebody still thinking.
- **While a list or a panel uses the two keys**, both caps go and nothing else moves.
- **With a controller** the caps are the same: they are the two arms of the d-pad.
- **On a phone** the two rows are buttons, 34 px tall and 2 px apart, with no caps and no line between them; the arrow's post stands in the middle of their height. The player's own is `button`, the other `slot_empty`, so there too the blue one is one's own. The card's foot is at y 144.
- It opens and closes with no movement, and it never takes the focus.

## Easy to undo by mistake

- **The hands are cloth, not skin.** Each is its player's shirt, which is how friends are told apart everywhere; and on the palm the mark tells them apart with no colour at all (the third board).
- **No hand stands on the blue.** On it the blue one and the red one were 1.5 and 1.0 to 1, and only their outline was left. On the dark they are 5.8 and 4.1.
- **The ring has nothing in the middle.** With a dot of cloth in it, it was a red cross.
- **Open, fingers up, with a cuff.** A closed one is a fist, and one with a finger up is a number or worse.
- **The little arrow stands on its post**, driftwood with dashes for its writing. Without the post it was one more key beside the key.
- **The bar is not the only clock**: the seconds are in the title.
- **No red for the one that is losing.** Nobody loses until it closes, and then he says it.

## Licence

Own work. Its block is on [lo-que-toca-hoy.md](lo-que-toca-hoy.md).
