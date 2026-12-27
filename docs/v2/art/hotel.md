# The hotel "Todo incluido": where to begin

![The whole hotel, by day, at its real size](boards/hotel_isla.png)

Three changes build it, in this order, and six pages say how it looks. This page is what the six share: what each change needs, what the code gives once for all of them, and the places, the words and the lights in one list each.

## Which page

| Change | What it needs drawn | Page |
| --- | --- | --- |
| `veintiseis-palmas` | The paving, the causeway, the pool, the stage and its bulbs, the loudspeaker, the arch, the stop | [the ground](hotel-piso.md) |
| | The main building, the ranchón with the buffet and the table, the four bungalows, the boats' shed, the guard's booth | [the buildings](hotel-casas.md) |
| | The beach chairs and towels, the umbrellas, the boats, the signs, the clothesline, what can be taken | [the beach](hotel-playa.md) |
| | Evelio with his lantern, Zenaida, Cuco, the singer and the trio, the guests who dance | [the people](hotel-gente.md) |
| `se-te-nota` | The wristband and the towel on every body, Yordan, Migdalia, Doreen, Gary, the four of the pool, the row in the meters' window | [passing for a guest](hotel-huesped.md) |
| `doblando-turno` | The cap on every head, what one carries, the ring of an errand, Yusimí and her game, El Gran Pepín, the conga | [working there](hotel-turno.md) |

The map itself is `openspec/changes/veintiseis-palmas/map.md`. Every place of these pages is that map's.

## What it has to look like

- **Turquoise, white and coral, and all of it a little worn.** Turquoise `#2fa9c4` (`#4fc7d1` in the light, `#2b93bd` in the shade), coral `#d95763`. Whoever works there wears turquoise with a white collar.
- **Twenty-six is on the arch, on the frieze and behind the desk, and five palms are in the ground.** One thing in each group is missing, crooked or off its nail. Never two, or it is a ruin and not a hotel that promises.
- **It is clean, lit and open, and nobody in it is laughed at.** The laugh is what the hotel promises and what there is.
- **One light moves at night, and it has a clear edge: the guard's.** Everything else that shines stays still and goes out in steps.

## Places the drawings asked for

These moved from where the map first had them, because what one reads, takes or watches was behind something. `map.md` has them already.

| What | Cell | Why there |
| --- | --- | --- |
| The five palms | (14, 15), (9, 30), (31, 14), (51, 17), (66, 43) | no crown is over a sign, a door, the lifeguard or the arch |
| The boats' sign | (20, 43) | the second thatched umbrella covered it |
| The buffet's sign | (29, 17) | read from the walk, clear of the roof |
| The arch and the stop | (61, 46) and (63, 67) | each carries its own words, so no board is drawn |
| The booth | (65, 46) | on a slab of paving of its own |
| Zenaida | (20, 15) | beside the clothesline and not behind it |
| The rack with the caps | (33, 21) | under the lobby's lamp |
| Cuco | (16, 43), 9 px west | his chair is seen, clear of the umbrella |
| Yordan's chair | (10, 32) | with the palm behind it |

`poi_cells` of the layout names four that a rule of the game would put elsewhere: `tendedera` (21, 15), `altavoz` (22, 20), `flecha` (18, 40), `amarre` (17, 44).

## What the code gives once

`veintiseis-palmas` makes 1 to 4 and 6 to 8. `se-te-nota` makes 5, and 9 for the towel and the wristband; `doblando-turno` adds the cap to 9. Each page says it in full where it is used.

**What the first change leaves for the others**: with `veintiseis-palmas` alone the towels are only drawn on their chairs, the buffet is closed and has no plate, and neither the lifeguard with his chair nor the rack with the caps is there.

1. **`PAVED`**, a terrain with tiles of its own and with stones and foam where it meets the water; dune and rock run up to its kerb ([the ground](hotel-piso.md)).
2. **One small decor scene for a thing of several pictures**, whose children sort by themselves: the main building, the ranchón, the shed, the arch, the thatched umbrella ([the buildings](hotel-casas.md)). With it `carries_words`: a thing that is its own sign draws no board.
3. **A look with a list**, for a letter of the map that has several pictures: chairs, towels and boats take theirs from the top, then from the left ([the beach](hotel-playa.md)).
4. **`picture_rect`**: whoever stands before a tall thing opens only the box that is drawn, and not the whole cell. What can be taken and the signs need it too. What can be taken and has a picture of its own has no shadow of the game's and is not raised ([the beach](hotel-playa.md)).
5. **`SeeThrough` with a height per person**: Yordan on his chair is 21 px up ([passing for a guest](hotel-huesped.md)).
6. **Two numbers for each speaker**: how high their words hang, and on which side their prompt is. The first change of v2 that needs them makes them for everybody ([README](README.md)).
7. **A light with a hard edge** in `NightDarkness` ([the people](hotel-gente.md)).
8. **Everybody by the clock.** Who is there, where and in which frame come from the hour alone, so every peer sees the same with nothing sent, and one player offline sees it too.
9. **What is worn is drawn.** `LookComposer` changes the head first (the cap, `doblando-turno`), then lays the towel and then the wristband (`se-te-nota`), and does it again when what is worn changes.

## New folders

- **`game/assets/art/characters/hotel/`**: whoever is painted whole. `structures/` refuses a black line, and people have one.
- **`game/assets/art/finds/`**: what can be taken, carried, worn or served and is bigger than an icon, with a black line as an item has.
- Each has its `License.txt` (own work, on the game's bodies).
- `finds` goes into `ACTOR_DIRS` and `OUTLINE_DIRS` of `tools/art/check.py`, `ACTOR_FOLDERS` of `game/tests/helpers/art_checks.gd` and `OUTLINE_DIRS` of `game/tests/unit/test_art_tracked.gd`. No list looks at the edge of what is in `characters/`, there or in the game: look at those by eye.

## Words and prompts, in one list

Px over the speaker's point where the tail of their words ends:

| Who | Px | Who | Px |
| --- | --- | --- | --- |
| Evelio; waving at the stop; with his coffee | 27; 33; 28 | Yordan on his chair; on the sand | 47; 31 |
| Zenaida | 28 | Migdalia | 31 |
| Cuco sitting; on his feet | 25; 28 | Doreen by day; by night | 39; 32 |
| The singer on the stage; in the conga | 66; 33, and on the road beside the line, hers and Evelio's ([working there](hotel-turno.md)) | The cousin's Cuban; the one with the braids | 19; 20 |
| Yusimí; El Gran Pepín | 35; 37 | The complaints; the undershirt | 22; 23 |

The mark of an errand ([working there](hotel-turno.md)): px over the point where its tip is, and where the words of whoever has it over them end, or the foot of the prompt of the place, 9 px over that tip.

| Over | Its tip | Words or prompt |
| --- | --- | --- |
| A guest on the pool's rim | 26 | 35 |
| Evelio | 33 | 42 |
| The buffet's counter | 36 | the prompt goes under, as below |
| A towel on its chair | 33 | 42 |
| A ring for the picture | 14 | 23 |
| The tap, 12 px west of the middle of (23, 15) | 34 | 43 |
| The clothesline, 5 px east of the middle of (26, 14) | 37 | 46 |

Prompts that go **under** the point, their top this many px under it, because words or a face are over it:

| Evelio, while he asks | The stage | The counter (plate, ice, coffee, the light) and the table | The rack | Handing something over |
| --- | --- | --- | --- | --- |
| 8 | 8 | 8 | 8 | 15 |

Every other prompt is where the game puts it, over the point, and clear of what is drawn there: over somebody it stands where their words would, and gives way to them; over a place with a mark, 9 px over the mark's tip, and the two are seen together.

## The night

`NightDarkness` takes 32 circles at most. The hotel uses 16, and each player brings one.

| Light | Circles | Radius | When |
| --- | --- | --- | --- |
| The pool | 10 | 42 px | while windows are lit |
| The string of bulbs | 2, at 384, 350 and 416, 350, and a light on the ground at 400, 350 (72 px, energy 0.75, `#df7126`) | 72 px: the front row of whoever dances is whole inside it | during the show |
| The lobby's lamp, the booth, the buffet's bulb | 1 each | 2.0, 1.5 and 2.0 tiles | the first two with the windows; the bulb until somebody turns it off |
| Evelio's lantern | 1, with a clear edge | 64 px; 96 at the show | while he carries it |

Evelio's circle on the ground is `(1, 0.82, 0.5)`, two flat tones, and is exactly as wide as he sees.

## To paint it again

`python3 -I docs/v2/art/painters/build.py hotel_gente hotel_huesped hotel_turno hotel_playa hotel_casas hotel_piso` (some four minutes; twice in a row, the same bytes). The people go one after another, since each board reads the heads the others paint; the ground, the beach and the buildings go last. The corners of the whole screens are captures of the game, so their clock and their meters are the capture's and not those of the moment shown. `hotel_map.txt` is the map of `map.md` as the painters read it: whoever moves a place moves it in both. `captures/hotel_ground.png` is a photograph of the game's own ground with that map, and no painter makes it: after a change of the sand, the rock or the coast it has to be taken again.
