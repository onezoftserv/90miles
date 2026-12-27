# How it looks: the raft lent out, and the raft in the bushes (`y-la-balsa-otra-vez`)

![The raft out there: fishing, and rowed in, new and worn, with nobody, one, two and four who climbed on](boards/prestada_balsas.png)

![The raft on its two logs, both ways, who pushes and where, and the man who lost his dog](boards/en_seco_cosas.png)

Design only: nothing here is in the game yet. Painter: `docs/v2/art/painters/venta.py`. Spec: `openspec/changes/y-la-balsa-otra-vez/`. The third card, the booby on her egg, her nest and her gulls, is on [boba.md](boba.md), with a painter of its own.

`python3 -I docs/v2/art/painters/venta.py` paints all of it, with what [se-vende-balsa](se-vende-balsa.md) needs too. A board's name after it (`loan`, `loan_screens`, `dry`, `trail`, `dry_way`, `dry_screens`) paints the sheets and that board alone.

| Board | What it shows |
| --- | --- |
| [prestada_cosas](boards/prestada_cosas.png) | The one with the rod and its three pictures; the bait and yesterday's flip-flop; the lamp out and lit |
| [prestada_balsas](boards/prestada_balsas.png) | Above, fishing, with the place for the raft to the west and to the east. Below, rowed in. A new raft, a worn one and one about to break; with every fitting; with 0, 1, 2 and 4 who climbed on |
| [prestada_pantalla_dia](boards/prestada_pantalla_dia.png), [noche](boards/prestada_pantalla_noche.png) | The first sight at 2x, from the empty place, by day and at night |
| [prestada_pantalla_palabras](boards/prestada_pantalla_palabras.png) | The bite, what he says, and the prompt at the empty place, with four players |
| [en_seco_cosas](boards/en_seco_cosas.png) | The logs under the raft for a way up or down and for a way to a side, their four frames; one who pushes, four who push from its four sides, the man who pushes; and under them the man, beside a person |
| [en_seco_rastro](boards/en_seco_rastro.png) | The trail on sand, scrub, open scrub, rock, shingle and mud |
| [en_seco_bajando](boards/en_seco_bajando.png) | One place three times: as they land, 3 tiles to go, on its site |
| [en_seco_pantalla_dia](boards/en_seco_pantalla_dia.png), [noche](boards/en_seco_pantalla_noche.png) | The first sight at 2x, with the first words, by day and at night |
| [en_seco_pantalla_palabras](boards/en_seco_pantalla_palabras.png) | One pushes, the man comes by and speaks, the prompt is up |

# The raft lent out

## The drawings

Everything is a child of one node, the **boat**, whose point is the middle of the raft's own picture (96 x 64) and stands on the middle of the cell that `Prestada.fits` gives. The boat rocks as other things afloat do, and everything on it with it. `side` is 1 when the raft's site is to the east of the boat, -1 when it is to the west: **the people, the bait and the rod go to that side** (x times `side`, picture flipped at -1); the raft, its fittings, the box and the lamp are never flipped.

| Drawing | Sheet and cell (x, y, w, h) | Anchor, from the boat's point | Frames | Over and under |
| --- | --- | --- | --- | --- |
| The raft | the game's `raft.png`, the column of its integrity | Top left at (-48, -32); `BoatAfloat.put` at row 59 | 1 | first, after the awning and the filling |
| Its fittings | the game's `raft_fittings.png` | as `RaftFittingsLook`, cut at the same water | 1 | as `RaftFittingsLook` |
| Its box, if it has one | `raft_locker.png` (0, 0, 24, 24), shut | Bottom centre at (-26, 8) | 1 | with the people, by its foot |
| La de la vara, the one with the rod | a look of the five, gesture `vara_side` | Her place at (22, 9) | 2, 1 s each | people and things by the y of their place |
| El de la carnada, the one with the bait | a look of the five, gesture `sit_down` | His place at (-3, 10) | 2, 1 s each | same |
| Who climbs on, in the order they come | the player's own, `sit_down` | (7, -8), (-9, -9), (22, -9), (-25, -10) | 2, 1 s each | same |
| The rod and its line | `vara.png` (0, 0, 40, 48) the cork lies still; (40, 0, 40, 48) it goes under; (80, 0, 40, 48) what bites | Top left at (38, -21) to the east. To the west, flipped, at (-78, -21) | see below | last, over all of it |
| The bait and yesterday's flip-flop | `carnada.png` (0, 0, 24, 12) | Bottom centre at (8, 20) | 1 | by its foot |
| Their lamp | `farol.png` (0, 0, 8, 12) out, (8, 0, 8, 12) lit ([el-amarillo](el-amarillo.md)) | Bottom centre at (-14, 21) | 1 each | by its foot; the lit one unshaded |
| Rowing in, she | gesture `row_side` | Her place at (36, 6), facing the site | 4, 0.2 s each | as they sit |
| Rowing in, he | gesture `row_side`, facing away from the site | His place at (-36, 6) | the same, two frames after her | as they sit |
| The umbrella they left | `sombrilla.png`, its shade and its order ([y-la-balsa](y-la-balsa.md)) | On a free cell by the raft's empty place, off its ground | 1 | as there |

**Who they are.** A woman and a man of `BalserosData.mate_looks` that do not travel with the party: `balsera_trenza` or `balsera_rubia` with the rod, `balsero_gorra`, `balsero_flaco` or `balsero_viejo` with the bait. The two poses go on all five.

**The rod's clock.** The cork lies still 2.4 s and goes under 0.4 s, for ever. While "¡Picó! ¡No, es una chancleta!" is up it is the third picture, and then the cork again. The cork floats 72 px from the boat's point and 20 under it, on the site's side.

**While they row**, there is no rod: it lies in the raft. The bait, the lamp and whoever climbed on stay where they were. Nothing else is drawn for an oar: `row_side` has it, with its splash.

**On the sand.** When the boat's point reaches the raft's own (36 px to the side it leans to and 27 px up from the site's place), the raft is the beached one again: no cut, no foam, its shadow. The two stand beside it, say their words and walk off; the umbrella goes in the frame they turn to leave.

**Their words hang 40 px over the boat's point**, 62 with the awning on: over the head of whoever climbed on, or over the awning's poles. Both of them speak from there; which of the two it is, the words say.

**Their lamp** is out by day and lit from the same share of dark as a house's windows. Its circle in the night is 80 px, its middle 16 px from the boat's point towards the site, and its pool 64 px of the same middle: raft, people, line and cork are in it. In the dark it is what says that somebody has the raft, so it is lit from the landing. Drawing only: no patrol sees it.

## How they get into the game

- **`vara`, `carnada`**: copy them to `tools/art/fixes/structures/` with these rows in `tools/art/structure_sheets.json`. Tried: the pixels stay the same. The rod, its line and the light on the water have no outline; without its `loose` the tool draws one.

```json
{"out": "structures/vara.png", "frame": [40, 48], "frames": [[{"hand": "vara.png", "rect": [0, 0, 40, 48]}], [{"hand": "vara.png", "rect": [40, 0, 40, 48]}], [{"hand": "vara.png", "rect": [80, 0, 40, 48]}]], "loose": [{"rows": [0, 47], "colours": ["#d9a066", "#663931", "#fae8c4", "#ffffff", "#cbdbfc", "#8fe0f0"]}]},
{"out": "structures/carnada.png", "frame": [24, 12], "frames": [[{"hand": "carnada.png", "rect": [0, 0, 24, 12]}]]}
```

- **What names them**: `data/vara_frames.tres`, for `game/assets/art/structures/` as it is. `cork` is the rod's clock (seven frames, 2.4 s still and 0.4 s under, for ever), `bite` what bites, `bait` the bait with yesterday's flip-flop.
- **The rod's line in `LOOSE`** of `game/tests/unit/test_art_tracked.gd`:

```gdscript
const ROD: PackedStringArray = ["d9a066", "663931", "fae8c4", "ffffff", "cbdbfc", "8fe0f0"]
"res://assets/art/structures/vara.png": [[0, 47, ROD]],
```

- **The gesture `vara`**: paste `docs/v2/art/painters/gestures_venta.txt` at the end of `tools/art/gestures.txt` and run `gestures.py`.
- **The five looks** `balsera_trenza`, `balsera_rubia`, `balsero_gorra`, `balsero_flaco` and `balsero_viejo` get `gestures = Array[StringName]([&"vara", &"sit", &"row"])` in their files of `game/scenes/npc/looks/` (`NpcLookData.gestures`, in the [README](README.md)).

# The raft in the bushes

## The drawings

"Place" is the raft's own: the cell it stands on, wherever it is on its way. `side` is 1 when the raft leans east, -1 west, worked out once from its site.

| Drawing | Sheet and cell (x, y, w, h) | Anchor | Frames | Over and under |
| --- | --- | --- | --- | --- |
| The raft, its fittings, its box, its stove, its shadow | the game's own | as ashore: `raft.png`'s top left at (`side` * 36 - 48, -59) from its place, lower by its site's drop | its own | as ashore: the raft z -3, what is laid on its deck -2, its shadow -4; its box, its stove and its lamp on their own rows |
| The two logs, for a way up or down the screen | `rolos.png` (0, 0, 104, 72), (104, 0, ...), (208, 0, ...), (312, 0, ...) | Top left 4 px left of the raft's own corner, on its row | 4, one every 3 px of the way | z -3, after the shadow and before the raft |
| The two logs, for a way to a side | `rolos.png` (416, 0, 104, 72), (520, 0, ...), (624, 0, ...), (728, 0, ...) | the same | the same | the same |
| The trail | `rastro.png` (column * 16, row * 16, 16, 16) | A piece a tile, on the tile's own corner | 1 | flat on the ground: z `DecorView.FLAT_Z` (-9), under the site's ropes and every shadow |
| The man who looks for his dog | look `el_que_busca_al_perro` | as everybody | the game's own | as everybody |
| Whoever pushes | the body's `carry_*` and `work_*` | At one of the nine places round the raft, below | 6 and 2 | as everybody; behind the raft, z -4: it hides their feet |

**The logs** show from the moment the wood is put under and stay under the raft for good, on its site too. The frame is `floor(way in px / 3) % 4`, so they turn with what the raft moves and stand when it stands. They are on the raft's own rows and never fall behind it: a raft that rolls over two logs would leave them behind, but nobody carries them round here, and it is not missed. The way to a side shows two round ends under the drums, the crack in each going round. The way up or down shows one log before the drums and the ends of another at both sides.

**The trail** is laid once, as the island is, from the site to where the raft lay when they landed, and does not change after: the sea dragged it up, and it comes down by the same marks. Two grooves, 64 px apart for a way up or down, 32 for a way to a side, so that they pass under its tubes:

| The way | Columns or rows of tiles | Pieces |
| --- | --- | --- |
| Up or down | The site's column, and the one 4 tiles further to `side` | Columns 0 and 1 of the sheet, one after the other; 2 at the north end, 3 at the south end |
| To a side | The site's row and the second row north of it, both lower by the raft's drop | Columns 4 and 5, one after the other; 6 at the west end, 7 at the east end |

Each piece has the ground of its own tile, by row: 0 sand (`BEACH`, `DUNE`), 1 scrub (`SCRUB`, `HAMMOCK`), 2 rock (`ROCK`), 3 shingle (`SHINGLE`), 4 mud (`MANGROVE`), 5 needles (`CASUARINA`). Where the ground changes, the last piece of one and the first of the next are end pieces. A tile of water has none.

**Whoever pushes is drawn with their hands on the raft.** The hands of `carry` and `work` reach 7 px, and the raft is held from a tile and a half away, on its deck or past its end. So while somebody holds, their picture goes from where their body is to one of these places, and the body stays where it is. `x` is from the middle of the raft's picture (`side` * 36 from its place), `y` from its place; both are the same for a raft that leans east or west. The right and the left are the picture's own.

| At the raft's | Places (x, y) | Pose | Where the hands are |
| --- | --- | --- | --- |
| Right end | (49, -8), (49, -28) | `_side`, flipped, facing left | On the lower and on the upper tube |
| Left end | (-49, -8), (-49, -28) | `_side`, facing right | The same |
| Front, the screen's foot | (-24, 12), (0, 12), (24, 12) | `_up` | On the drums, hidden by their own back |
| Back | (-24, -46), (0, -46) | `_down`, z -4 | On the edge of the deck, which hides them from the waist down |

- For a raft that leans east, whoever pushes it from inland to a sea in the west is at 85 px from its place and 8 up.
- Each takes the free place nearest to their body, in the order they took hold, and keeps it until they let go. The picture goes there and back in 0.1 s, in whole pixels, with its shadow.
- A raft about to break (the third column of `raft.png`) has no tube at its right lower corner: that place is (34, -8), with the hands on the wood.
- While the raft is drawn lower by its site's drop, so are the places.

They face the raft: behind it on its way they push, before it they pull, at a side they lean on it and walk along. `carry_<facing>` while it moves, at half its speed (3 frames a second) for one pair of hands and at its own (6) for more; `work_<facing>` while they hold and it does not move. Raft and people go in whole pixels, with no rocking: it is heavy.

**The man** walks up with the leash in his hand, looks at the raft (`idle`), and pushes with `carry_*` from the first place of the end the raft leaves behind, the leash trailing after him. The strap comes down from his hand to an open collar that lies on the ground: the ground shows through it, and the yellow tag is in front. It lies beside him from the front and from the back, and behind him from the side, so it is never on the raft. His words hang 30 px over where he is drawn.

**At night** the raft has a glint of its own while the card is on: a clear circle of 56 px round the middle of its picture, with no light on the ground. What is wrong is that it is *there*, and in the dark of the scrub nobody would know until they walked into it. It goes when the raft is on its site.

**The prompts and the words.** Every prompt of the raft in the bushes lies where a working one does, before the press too: its top edge 14 px under the raft's work point. Over it, it would cover the deck and whoever pushes. The words of whoever finds the raft hang 30 px over them, and so do the man's. From when he is on the island the prompt no longer says that somebody is coming.

## How they get into the game

- **`rolos`**: to `tools/art/fixes/structures/`, with this row. Tried: the pixels stay the same, eight frames in one line. The logs' far ends are cut under the raft.

```json
{"out": "structures/rolos.png", "frame": [104, 72], "frames": [[{"hand": "rolos.png", "rect": [0, 0, 104, 72]}], [{"hand": "rolos.png", "rect": [104, 0, 104, 72]}], [{"hand": "rolos.png", "rect": [208, 0, 104, 72]}], [{"hand": "rolos.png", "rect": [312, 0, 104, 72]}], [{"hand": "rolos.png", "rect": [416, 0, 104, 72]}], [{"hand": "rolos.png", "rect": [520, 0, 104, 72]}], [{"hand": "rolos.png", "rect": [624, 0, 104, 72]}], [{"hand": "rolos.png", "rect": [728, 0, 104, 72]}]]}
```

- **What names them**: `data/rolos_frames.tres`, for `game/assets/art/structures/` as it is: `down` for a way up or down, `side` for a way to a side, four frames each. The code sets the frame by the way; the animation is never played.
- **`rastro`**: to `tools/art/fixes/terrain/`, and in the `copies` of `tools/art/terrain_tiles.json` `{"from": "rastro.png", "to": "decals/rastro.png"}`; `terrain.py --only decals/rastro.png` writes it. Tried: the same bytes. `data/rastro_tiles.tres` goes to `game/assets/art/decals/` as it is and names it: a `TileSet` with the 48 pieces at their (column, row).
- **The man**: the entries of `docs/v2/art/painters/people_venta.json` go into `tools/art/companions.json`; it makes `hair_perro` and `item_correa`, whose `.tres` are beside them in `sheets/people/`. The two ids go into the [closed lists](README.md) (`COMPANION_PARTS` and `SHIPPED`). His look is `data/el_que_busca_al_perro.tres`, for `game/scenes/npc/looks/`.
- All of it, on both halves of this page, is our own work: say so in the `License.txt` of `tools/art/fixes/structures/` and `fixes/terrain/`, and of `structures/`, `decals/` and `characters/parts/` in `game/assets/art/`.

# For both

## What the code has to give

1. **`NpcLookData.gestures`**, if no other change of v2 has added it, and its lists in the six looks: without it `vara`, `sit`, `row`, `carry` and `work` do nothing, silently.
2. **`RaftAfloatView`**: the boat of the first table, flipped by `side`, with its clock for the rod, its two rowers, its seats for who climbs on, and its lamp.
3. **A look of the raft that is not the beached one**: the frame of its integrity and `RaftFittingsLook`, cut at one water line for all of them (`BoatAfloat.put`), under a point of its own.
4. **Where words and prompts go**, by the field every speaker and target of v2 has: words 40 and 62 px over the boat's point, 30 over the man's and over whoever finds the raft; the prompts of the raft in the bushes 14 px under its work point.
5. **`RaftPush` tells the look how far it has come**, in px, for the logs' frame; and the body its pose, `carry` when it moves and `work` when it does not, and which of the nine places its picture has. The body is not moved by it: for a player it is an offset of the look, as `PlayerLook.ride_px` is for whoever stands on a deck that rocks; for the man, of his sprite and his shadow.
6. **The logs drawn with the raft**: a node before `raft_bed.gd`'s picture that moves with it.
7. **The trail**: a `TileMapLayer` with `rastro_tiles.tres` at z `DecorView.FLAT_Z`, laid with the island on every peer, from the site, the way and its length. Nothing to sync.
8. **Two `glints()` in the group `night_glints`** (`WindowLights.GROUP`): the lamp's, with a `PointLight2D`, and the raft's in the bushes, with none. Neither is a `LightSpot`.
9. **The site's `side` and drop** while the raft is dry (design D15): the logs, the trail and the shadow hang from the same corner.

## Easy to undo by mistake

- **The line goes into the water on the side of the empty place.** On the other side it is off the screen, or behind the raft's own drums, and then they are two people sitting on somebody's raft.
- **The rod is long and bends.** A short one is lost over the tubes at 1x. The bend, and not a splash, says that something is on it.
- **What bites is a white flip-flop with a red strap, and its pair lies beside the bait.** Purple or dark it is a fish or a shoe at the end of a line, and nobody gets the joke before the words. The other one is there from the start.
- **The label of the tin is one band.** Two marks on it are a robot's face.
- **The rings on the water are white and pale blue.** Green rings are weed.
- **He sits facing us and she to the side.** Both from the side they are rowing.
- **The lamp stands left of the bait and not between them**: in the middle of the raft it is a fire.
- **The players sit behind the two, not among them.** It is their raft, and they are the visit.
- **The logs stick out.** Hidden under the drums, a raft that slides is a mistake of the game.
- **Only the near ends show when it goes to a side.** With the far ends drawn too, behind the raft, they are four posts and it is a pier.
- **The frame goes with the way and not with the clock.** Logs that turn under a raft that stands are a treadmill.
- **The grooves are quieter than any path of the game**, and long streaks and not dots: dotted they are a dug bed; white on rock they are road marks. On rock they are scrapes with the paint of the two drums, blue and orange.
- **The trail is older than the push.** It is there as they land, whole. It is what says "from there to here" before anybody has read a word.
- **The leaves in his hair are three and green.** He has been in every bush. With more it is a hat; brown, they are lost.
- **The collar lies open on the ground, and the ground shows through it.** Filled with the outline's black, or up by his knee, it is a purse or a padlock. Pulled tight, the dog is out of the picture; trailing, there is no dog.
- **The leash has a dark red line and not a black one.** It is a strap one pixel wide: between two black lines the red is lost.
- **The hands touch the raft.** With a palm of bare ground between them, somebody with their arms out walks after a raft that goes by itself.
- **The raft in the bushes has no lamp and no light on the ground at night.** Nobody is there: a light would say that somebody is.

## What of the spec it answers

`art-pass`, "The raft out there, the nest and the rollers", all but the booby and her nest:

| It says | Here |
| --- | --- |
| "with its own frame for its integrity and its own fittings, afloat with the water over its edge" | The game's own pictures, cut at row 59; [prestada_balsas](boards/prestada_balsas.png) |
| "two seated people of the other balseros, one of them with a rod" | `vara_side` and `sit_down` on the five looks |
| "a lamp lit by night" | `farol.png`, and its circle |
| "rowed in, it is the same raft" | The same boat with `row_side` at each end |
| "The rollers are two logs under the raft" | `rolos.png`, for a way up or down and for a way to a side |
| "it leaves a trail on the ground until the party goes" | `rastro.png`, six grounds |
| "SHALL be told at a glance at 640 x 360, by day and at night" | The four first-sight boards |

`kit.problems()` is empty for every sheet and pose. Open on purpose: the rod and its line, the light on the water, the far ends of the logs, the trail. The man differs from everybody in the game and in v2 by 306 px or more from the front (the rule asks 60).

## Decided here

- **Whoever pushes has `carry` and `work`**: no new pose. Hands before the chest and feet that walk are a push when a raft is at the end of them, and it always is: the picture goes to the raft.
- **One gesture is new**, `vara`: `fish` stands up.
- **Companions do not climb on.** They wait on the shore, as they do for a swimmer, so there are four seats.
- **The box has a place on the boat**, shut; the stove is not drawn out there, nor a sail: ashore the raft shows no sail either.
- **There is one trail for both reasons**, the sea's drag up and the push down.
- **The man has no gesture of his own.** A leash that trails with its collar empty says whom he is looking for.
