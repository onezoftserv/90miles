# The crab's ration (`la-venganza-del-cangrejo`)

![Owed, half paid, nearly, paid; in line by night with a torch near, paid by night, in a fog, kicked in](boards/medidas_lancha_cuota.png)
![Everything beside a person](boards/medidas_lancha_cosas.png)

Design only: nothing here is in the game yet. Spec: `openspec/changes/la-venganza-del-cangrejo/`. Painted by `docs/v2/art/painters/medidas_lancha.py`, with the boats of `operativo-nacional.md`. It was tried in the running game: somebody paying in front of the nest by day and at dusk with two plates and with eight, the nest paid, waves of 4 and of 12 in line by night, small letters and large. That the nest stands 8 px higher came after that.

![The first afternoon, one of two](boards/medidas_lancha_cuota_dia.png)
![The first night, one of three](boards/medidas_lancha_cuota_noche.png)

## What it says with no number

| The nest | What one sees |
| --- | --- |
| Owed | A crab leans in the door like a clerk at a window, half asleep, one claw in the air that opens and shuts: next. Before it, one plate for each piece it takes, empty |
| Half paid | The same, some plates with a mango in them |
| The wave in line | Today's stirred nest, **one plate more**, and the wave in a queue. The first one holds up the complaint, signed |
| Paid | No crab, no plates, no hole: a shell for a door, and sand in the other two |
| Kicked in | Today's flat heap. No plates |

## The drawings

| What it is | Sheet, cells | It becomes | Anchor | Frames |
| --- | --- | --- | --- | --- |
| The clerk | `crab_nest_cuota.png` cells 0 and 1, 28x20 | `creatures/crab_nest_cuota.png` | 8 px higher than today's: the nest's place is (14, 22) of the cell, 2 px under the foot, and not (14, 14) | `owed`: 0 for 1.25 s, 1 for 0.25 s |
| The nest shut | the same, cell 2 | | The same | `paid`: one |
| A plate, half a coconut shell: empty, and served with a mango over the rim | `cuota_plato.png` cells 0 and 1, 8x8 | `creatures/cuota_plato.png` | Top left, see below | One each |
| The first in line | `land_crab_queja.png`, 16x24, two | `creatures/land_crab_queja.png` | Today's land crab, 8 px taller: the foot is the same | `complain`: 0, 1 at 2 a second |

- **Today's serve** for the wave in line (`stirring`), the nest kicked in (`kicked`), the rest of the queue (`land_crab.png`, `idle`), the wave going out and coming back (`move`), and the nest asleep with its bait.
- **Under and over.** The nest and the crabs sort by their foot, as now. The plates lie on the ground: `DecorView.FLAT_Z` (-9), under everybody, no shadow, nothing to bump into.
- **Turned.** The nest is never flipped. The crab with the paper may be: its lines are only lines.
- **How they get there.** `tools/art/fixes/creatures/` and three rows in `tools/art/creature_sheets.json`, each with `"rim": true, "outline": "#000000"` and nothing loose: `crab_nest_cuota` 84x20 by 28x20, `cuota_plato` 16x8 by 8x8, `land_crab_queja` 32x24 by 16x24. `tools/art/creatures.py` took the three as they are and changed no pixel. The ids go in `tools/art/test_creatures.py`, and the files in both `License.txt`, as our own work. No row changes in today's sheets.

## The plates

Whoever pays stands on the tile south of the nest and covers its door, so **the plates are laid at both sides of them and the middle stays free**. From the nest's own place, plate n (from 0) has its top left at x = -16, 9, -24, 17 for n mod 4, y = 8 + 7 · (n div 4). The served ones come first. Alone on the first night it is 2, or 3 with the late fee; the most there can be is 12 (four players, three nights grown, the fee), three rows, 22 px deep.

If the tile south of the nest is thicket or rock, the same block goes to the first open side of west, east and north, against the mound.

## How high the nest stands, and its prompt

Whoever pays stands right under the nest, and with its foot at their hair it was a hat with a crab on it. So **with the rule on the nest is drawn 8 px higher, in every state**, today's three too, so that nothing jumps as it changes: `foot_px` -2 and not 6. A strip of ground shows between the hair and the mound. Only the picture goes up: its place, its cell, its order by the foot, the plates and the queue are counted from where they were, and the foot is still on its own tile.

`InteractPrompt` hangs 12 px over a thing's place (`RISE_PX`), and there it would cover the clerk. **The nest's words hang at 24**, with large letters too: 4 px more than today over the same picture, for at less the claw, which is what says "next", is cut by the box. Then whoever pays from the south sees the claw and the eyes of the clerk over their own head, and every plate.

## The queue

Today `RaidDirector._gather_spots` shuffles the open cells round the nest, and on the screen that is a square of crabs and not a queue. With the medida they stand as people do at a bank, on the game's own cells, counted from the nest's:

- The first at (2, 1), beside the plates. The row runs away from the nest, five crabs, one a cell. The sixth stands in the cell under the last one, at the turn; the next row comes back two cells lower, with its own turn, and so on. `queue()` in the painter is the whole rule.
- Each looks at the one ahead: rows that go out look left, rows that come back look right. The first one, with the paper, looks at the nest.
- A row ends before the first cell that is not open ground (water, thicket, rock, a fire's light), and turns there. With no open ground on that side the whole queue goes to the other. If it runs out, the rest take today's cells, but never the tile from which one pays.
- Four are one straight row and twelve are two rows and their turns. The front, where one stands to pay, is always free.

## Choices to keep

- **Empty is dark and low, served is tall and yellow**: two shapes, not two tones. It reads by night, in fog and on any ground without the colour, and there is no white in the empty one, which was an eye or a tooth. What was given is not drawn: any food is the same mango.
- **One claw up, not two.** Two is today's threat, and stays for the wave.
- **Paid is a light door where there were black holes.** It is seen from as far as the nest is.
- **The complaint is the same form the guard fans itself with** in `operativo-nacional`, with a scrawl for a signature. No letters.
- **No crab counts on its claws** and no number floats over the nest: the prompt has it for whoever wants it.

## Decided here

- The plates and the clerk are there **from the moment the nest owes**, by day, with nobody near: it is how one learns that this nest takes food.
- A plate is added in front of one's eyes as a friend lands, a night ends or the wave comes out, and taken away as somebody dies.
- Paid, the plates go in with the door. As the night ends the holes are open again, and what is owed is laid.
- By night one sees 40 px round oneself with no light (`light_tuning.tres`). From beside the nest that is the plates, the holes and, at the edge, the crab with the paper; the rest are shapes in the dark, and one can count them. No light was added for it.

## What the code has to give

- `shown_owed` and `shown_fed` (design D9) to a small node under the nest that draws the plates, and to `CreatureLook`: `owed` while the nest is `QUIET`, awake and owes. `paid` comes by the state's name. With `shown_fed` at -1 (kicked in) there are no plates.
- The one with the paper is worked out, not sent: of the raiders in `GATHER`, the one nearest to the first spot of the queue.
- The spots of the queue and the way each one faces, on the host (`RaidDirector`), with the rule on. The dice of today's shuffle are thrown all the same.
- With the rule on, the nest's `foot_px` (-2 and not 6, in every state) and the rise of its prompt (24 and not 12).
- **One scrap of paper for the whole queue.** A player who stands still and has not noted the raid crab gets the notebook's scrap and pencil over each crab they watch (`ApuntesKeeper._draw`): over a queue that is a dozen papers, and the complaint is lost among them. With the rule on `_draw` gives the raiders in `GATHER` one, over the farthest of those watched. The yellow marks of whoever has it noted stay as they are.
- Without the medida nothing here is drawn. Solo and four players differ in how many plates and crabs there are, and in nothing else.

## Credits

All of it is our own work, on the game's own nest (`tools/art/monte.py`) and land crab.
