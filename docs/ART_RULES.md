# 90 Millas: drawing rules

The rules every picture in the game follows, decided 2026-12-22 in the full art pass the owner asked for ("everything, even the pixel art decisions and sizes"). `docs/ASSETS.md` says where art comes from and how the tools build it; this page says how it must look.

## Sizes

| What | Size | Why |
| --- | --- | --- |
| The picture | 640×360, scaled by whole numbers | 2× is 720p, 3× is 1080p, 4× is 1440p and 6× is 4K, with no bars and no blur. A finer picture would double every sheet and shrink the text; a coarser one would not hold the HUD. |
| One pixel grid | everything, text included | No picture is drawn at a half, a rotated or a scaled pixel. A thing that turns has frames. |
| An ending's picture | 320×180, all of it at 2× | A close-up, like a postcard: the last picture of a crossing is of faces and of what lies on the empty chairs. Every pixel in it is the same size; only the words over it are at 1×. |
| A tile | 16×16 | One metre of the world. A person's footprint is one tile. |
| A person | about 16×28 in a 32×32 frame | The measure for everything else. A boy is 24 tall. |
| An item icon | 16×16, the item inside the middle 14×14 | The same picture lies on the ground and sits in the bag. |
| A doorway | at least 14×26 | A person walks through it without bending. |
| A house | about 80 wide by 80 tall on a 3-tile footprint | Its roof reaches north over the ground behind it; it goes see-through when somebody stands there. |
| A palm | about 48×80 | Three people tall. |
| A fishing boat | about 96×64 | Room for a crew of three. The coast guard's cutter is about 160×80. |

Tall things keep a small footprint. The picture grows up and over the ground behind, never the cells that block.

## Light, line and colour

- **Light from the top left.** The top and left faces are lit, the right and bottom are in shade, the shadow falls under the thing and a little to the right.
- **A dark outline of one pixel.** Black round what acts or can be picked up (people, creatures, item icons). The palette's dark tones, #222034, #45283c or #323c39, round structures, plants and windows, so they stay a step behind. None on the ground, the water, foam, shadows or decals, nor on the open cord of a thrown net. Inside a drawing, separate parts with a darker tone of their own colour, not with black.
- **Three or four tones a material**, stepping in hue as well as in light: shade leans to blue or purple, light leans to yellow. No soft gradients and no dithering.
- **One master palette, at most 64 colours** (`game/assets/art/palette/`). A new colour has to earn its place and go in every theme it touches. It is full: a new one takes another's place.
- **What a player must notice reads by lightness, not by hue**: 3:1 against the ground it stands on, by its outline or its body. Small effects that matter are at least 12 px across.
- **Nothing is told by a colour alone** (sin-fiarse-del-color). A shape, a mark, a word or a number says it too; empty is hollow and full is whole, or 3:1 apart in how light they are. Two pictures with one outline differ in a mark inside, as the orange fruit's ribs do. `tools/art/sights.py shot.png out.png` draws any picture as somebody sees it who has no red, no green or no blue, and its test holds the whole bag to it.
- **The ground is quiet.** Its marks stay close to its own tone, so people, animals and finds are always the liveliest thing on the screen.

## Faces

A face is about six pixels wide, so what is meant and what is seen part easily. Nearly everybody in this story is Cuban, of every skin, and each of them has to be somebody their own family would be glad to see drawn.

- **White eyes never touch another white or light shape**: teeth, a moustache, a beard, cream on the nose, glasses. One whole row of skin stays between. On dark skin a white mouth under white eyes joins them, and the shape is that of an old racist mask, whatever was meant.
- **No row of white teeth in a small face.** A smile is two pixels in a darker tone of the same skin. A mouth that shouts or sings is dark red or dark brown. No red lips and no red cheeks.
- **A grey moustache or beard has skin down its middle**, and a dark line for the mouth.
- **A light collar never curves up at both ends right under a chin.** At the size of the game it is the mouth, and a wide one. A neck of a darker tone of the cloth, in a V, is a collar in every pose; look at the crouch too, where it touches the face.
- **Hair is worn by somebody**: locks, a cloud, braids gathered, a wrap. Nothing stands out all round like spikes. Two bumps on a head are ears.
- **Funny for what they do, never for what they are.** It holds for the sunburnt and the pale too.
- Look at every new head at 1, 3 and 8 times its size, beside three people of the game.

## The ground and the sea (la-isla-de-nuevo)

- **Ground is painted on the world, not on the tile.** The tile sheets hold shapes; inside the shape is one flat key colour. `ground.gdshader` paints a 64×64 fill there, laid by the world's position, so a ground runs on from tile to tile with no grid. Each ground has two fills; broad soft patches take the second, so a beach is never one even tone.
- **Edges belong to the shape.** The sand's wet lip, the dune's rim, the leaves of a hedge and the rock's lit lip are drawn in the tiles, by corner masks. Where a ground is one tile wide it has no whole corner, so its tiles are thin pieces with an arm to each neighbour (el-hilo-de-arena): two tiles of one ground side by side always touch.
- **The sea deepens in bands**: lagoon, shallows, drop, deep, and the mangrove's brackish water. Only the edge between the shallows and the drop means anything in play (it is where a swimmer starts to tire), and it is the strongest step. The other bands are looks.

## Making or changing a picture

1. Look at it alone, at 6 or 8 times its size, next to a person. Ask what it is without its name. If you need the name, redraw it.
2. Draw the silhouette first, then the three tones, then the outline, then at most two or three details.
3. Look at it at its real size on sand, on scrub and on the sea, at noon and at night.
4. Sources go in `tools/art/fixes/<area>/`, the tools copy them into `game/assets/art/<area>/`. The painters are Python with no packs and no libraries: `tools/art/paint.py` is the brush box, `ground.py` paints the ground and the sea, `houses.py` the buildings, `boats.py`, `rafts.py`, `vessels.py` and `yachts.py` what floats, `plants.py` the trees, `trastos.py` and `monte.py` the things of the shore and of the wild, `bag_icons.py` and `things.py` the item icons, `drift.py` what drifts by on a crossing, and `title.py` the title's picture.
5. What a thing says is painted on it. A name on a bow or a paper on a door is in the picture (`DecorLook.carries_words`), and no signpost stands before it. What the words say lies on the ground is drawn lying (a-la-vista).
6. `python3 -I tools/art/check.py game/assets/art` and the tests hold the rules a machine can hold.
