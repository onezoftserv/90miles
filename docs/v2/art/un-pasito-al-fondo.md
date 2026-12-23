# Un pasito al fondo: the courier, the exes, the inspector and what they bring

![Each of the four: a player, then standing from the front, the side and behind, a step, seated aboard, in the water, and their own gestures; then beside those they could be taken for, by day, at night and in fog](boards/pasito_quien.png)

Rows 1 to 4: the courier (his last three with his mouth shut, for when somebody is missing), the ex-wife, the ex-husband, the inspector. Rows 5 to 7: the four, then the man with the pig, the man who knows, Ramón, Garrido, the tourist, El amarillo, a player and Papo.

![The courier and the inspector beside their own cells of the sea, by day, at night and in fog](boards/pasito_del_mar.png)
![At the arrow: sitting and up, on both sides of the post, across from El amarillo and beyond him, at night, in fog and on three other grounds](boards/pasito_flecha.png)
![The stack: straight, tied, and leaning west and east, with nine bundles to one](boards/pasito_tonga.png)
![Overboard: the nine afloat; the news and the cartoons going over; and who swims when the raft breaks](boards/pasito_al_agua.png)
![The message, large; over a seat, over heads with and without a hat, and beside the other papers of the game](boards/pasito_recado.png)
![The briefcase, and the game's lobster at its right](boards/pasito_maletin.png)
![Aboard: the stack, a message said, carried and heard, the briefcase; one rider and four, companions, Felo's chair, the boats; at night and in fog; two leaks seen over what they bring](boards/pasito_a_bordo.png)
![The next beach: a good trip alone, a fair one with four, at night, and with somebody missing](boards/pasito_playa.png)
![The exes call from beside the arrow, and get up when it is turned their way](boards/pasito_pantalla_ex.png)
![The stack leans: by day with every word there can be, and at night with four aboard](boards/pasito_pantalla_tonga.png)
![A message at night: over her seat, and over the head of whoever carries it](boards/pasito_pantalla_recado.png)
![The briefcase: somebody begins to look, and then sees](boards/pasito_pantalla_maletin.png)

A man who has flattened his hair for twenty years with a bag of other people's television. Two people who shared out everything, down to the straw hat, and each wear their half. An official who is on vacation from the ankles down.

Painter: `python3 -I docs/v2/art/painters/pasito.py`, after `pasajeros.py`, `animales.py`, `felo.py` and `vecinos.py`, whose places and sheets it uses. It prints whatever breaks the art rules and then returns 1.

## The drawings

| What | Sheet and cell (x, y, w, h) | Becomes | Copied by | Anchor | Frames | Over and under | Faces, flip |
| --- | --- | --- | --- | --- | --- | --- | --- |
| Heads: hair pressed flat by the bag, goatee, a smile of two teeth; the inspector's cap; red hair and the left half of a hat; bald, grey moustache and the right half | `sheets/people/hair_del_paquete.png`, `hair_de_civil.png`, `hair_la_ex.png`, `hair_el_ex.png`, 320×128 each, cells of 32×32 | `game/assets/art/characters/parts/`, each with its `.tres` | `companions.json`, "parts" | feet on row 30 | the body's own | layer 2 | the body's |
| Clothes: orange shirt with yellow sleeves, white shorts; white shirt, tie, orange shorts, white socks in green flip-flops; teal dress; striped pajamas | `sheets/people/outfit_del_paquete.png`, `outfit_de_civil.png`, `outfit_la_ex.png`, `outfit_el_ex.png`, the same | the same | `companions.json`, "clothes" | the same | the body's own | layer 1 | the body's |
| The courier's bag on its strap | `sheets/people/item_jaba_paquete.png`, the same | the same | `companions.json`, "parts" | the same | the body's own | layer 3 | the body's |
| Their looks | `data/pasajero_paquete.tres`, `pasajero_la_ex.tres`, `pasajero_el_ex.tres`, `pasajero_civil.tres` | `game/scenes/npc/looks/`, the same names | by hand | | | | |
| The nine gestures, below | no sheet: `docs/v2/art/painters/gestures_pasito.txt` | pasted at the end of `tools/art/gestures.txt` | `gestures.py` | the body's | 21 in all | the arms over what they wear | below |
| The stack | `sheets/bultos.png`, 432×240, cells of 48×40: a column for each bundle fewer, nine at x 0 and one at x 384; rows below | `game/assets/art/structures/bultos.png` | `structure_sheets.json`, below | the middle of its foot: column 24, row 38 | below | below | never flip: each side has its rows |
| A bundle in the sea | `sheets/bultos_flota.png`, 216×40, cells of 24×20: a column for each, in the order they fall; the second beat at y 20 | `structures/bultos_flota.png` | the same | column 12, row 14, the first wet row | 2, 0.6 s each | z −29 | never flip |
| The briefcase | `sheets/maletin.png`, 144×30, cells of 24×30: closed 0, jumping 24, feelers 48, the lobster 72 and 96, open and empty 120 | `structures/maletin.png` | the same | the middle of its foot: column 12, row 28 | below | below | never flip |
| The message | `sheets/recado.png`, 32×12, cells of 16×12 | `structures/recado.png` | the same | column 8, its last row is 9 | 2, 0.5 s each | with the HUD, under its windows | its nose points west; `flip_h` for the east |
| The line in the sand | `sheets/raya.png`: 0, 0, 6, 50 | `structures/raya.png` | the same | below | 1 | on the ground, under everything that lies or stands on it | never flip |
| What plays the five sheets | `data/bultos_frames.tres` (the stack and the bundles afloat), `los_ex_frames.tres` (the message and the line), `maletin_frames.tres` | `game/assets/art/structures/`, the same names | by hand | | the animations below | | |

**The recipe** is `docs/v2/art/painters/people_pasito.json`. Its five "parts" and four "clothes" go into `tools/art/companions.json`, and the new ids into the lists of `tools/art/test_companions.py` and `game/tests/unit/test_look_parts.gd`. Tried joined to the game's own and to those of `hay-puesto`: no id twice, the same bytes.

**The gestures**, tried with the game's: `gestures.py` takes them, 52 animations and 147 frames. Each plays round and round at the pace the file gives it.

| Gesture | Whose | Frames | What it is |
| --- | --- | --- | --- |
| `aguanta_down` | the courier | 2, 1.4 s each | cross-legged, one arm up to hold the stack beside him; then he looks at it |
| `callao_down` | the courier | 2, 1 s each | seated as in the game's `sit_down`, his mouth shut |
| `serio_down` | the courier | 1 | on his feet, his mouth shut |
| `mudo_down` | the courier | 2, 0.25 s each | in the water as in the game's `swim_down`, his mouth shut |
| `abraza_down` | the inspector | 6, 0.33 s each | seated, one arm round the briefcase beside him; in the second frame it jumps under the arm, and he shuts his eyes |
| `espalda_side` | both exes | 2, 0.67 s each | on the ground with arms crossed and legs out; chin and foot go up together |
| `brazos_side` | both | 2, 1.33 s each | the same on their feet |
| `aparte_side` | both | 2, 1.33 s each | the same from a seat aboard |
| `oye_side` | both | 2, 1.33 s each | from the seat, the head comes round, one eyebrow first |

**The rows** for `tools/art/structure_sheets.json`, "sheets", with the five sheets in `tools/art/fixes/structures/`. Tried: the same bytes, and `tools/art/check.py` finds nothing in their colours or edges; until the three `.tres` are beside them it says of each that no scene or resource refers to it. Their line is `#222034`, as that of all that stands about (`docs/ART_RULES.md`), and black is for people. `bultos_flota` (its first part is enough there) and `raya` go into `LOOSE` of `game/tests/unit/test_art_tracked.gd` too.

```json
{"out": "structures/bultos.png", "frame": [432, 240], "outline": "#222034", "frames": [[{"hand": "bultos.png"}]]},
{"out": "structures/bultos_flota.png", "frame": [216, 40], "outline": "#222034",
 "frames": [[{"hand": "bultos_flota.png"}]],
 "loose": [{"rows": [14, 17], "colours": ["#ffffff", "#cbdbfc", "#8be8e0", "#45a9cf", "#1f649c"]},
           {"rows": [34, 37], "colours": ["#ffffff", "#cbdbfc", "#45a9cf", "#1f649c"]}]},
{"out": "structures/maletin.png", "frame": [144, 30], "outline": "#222034", "frames": [[{"hand": "maletin.png"}]]},
{"out": "structures/recado.png", "frame": [32, 12], "outline": "#222034", "frames": [[{"hand": "recado.png"}]]},
{"out": "structures/raya.png", "frame": [6, 50], "frames": [[{"hand": "raya.png"}]],
 "loose": [{"rows": [0, 49], "colours": ["#c08a5a", "#8f563b", "#fae8c4"]}]}
```

**The frames.** Three `SpriteFrames`, one for each of the three who bring something, so each goes in with its sheets in the pull request of its passenger. The scripts preload them as `chest.gd` does with its own, and a centred `AnimatedSprite2D` plays them, at the places below.

| File | Animations |
| --- | --- |
| `bultos_frames.tres` | `straight_9` to `straight_1`, `tied_9` to `tied_1`, `west_9` to `west_1`, `east_9` to `east_1`, and `afloat_8` to `afloat_0`. The number is how many bundles are left: `straight_8` is the stack without the news, and `afloat_8` the news in the sea |
| `los_ex_frames.tres` | `recado`, `raya` |
| `maletin_frames.tres` | `closed`, `jumps` (twice, and it ends closed), `feelers`, `lobster`, `empty` |

All of it is our own work, on the game's bodies: say so in the `License.txt` of `tools/art/fixes/structures/`, of `game/assets/art/structures/` and of `characters/parts/`.

## At the arrow

The places, the 28 px of the words, the prompts, the 0.12 s of `crouch_down` between sitting and standing and the lantern's wider circle are those of `hay-puesto.md`. As there, what follows is for whoever sits at the right of the post; at the left all of it is mirrored.

| | The arrow points elsewhere | It points his way |
| --- | --- | --- |
| The courier | `aguanta_down`, the stack's foot (18, 0) from his point, drawn before him so that his hand lies on it | `idle_down`, the stack where it was |
| The exes | `espalda_side`: she at (−1, 0), looking at the post (mirrored), he at (17, 0), looking away from it | `brazos_side`, where they were |
| The inspector | `abraza_down`, the briefcase's foot (15, 0) from his point, drawn before him so that his arm lies on it | `idle_down`, the briefcase where it was |

- **The courier and the exes take first a place whose next cell out is free too**, as the man with the pig does: his is the stack's, theirs is the ex-husband's. If no place has it, the stack stands there all the same, over whatever is on the ground; and he takes the free cell nearest to hers, sits there facing away from her, and there is no line. The inspector asks for none: his briefcase is small.
- **The briefcase shows its second cell, the first frame of `jumps`, while `abraza_down` is in its second frame**, and closed the rest of the time. When he is up it jumps by itself, as aboard.
- **The line** goes half way between the two: the left top corner of its cell at (5, −34) from her cell's point, at the left of the post (−11, −34). It is there from the day they wait to the day they leave, sitting or standing, and it goes under the raft's site, the post and El amarillo.
- **Both exes play on one clock**: chins and feet go up at once.
- **Shadows**: `shadow_12x7` under each person and the briefcase, `shadow_23x5` under the stack.

## Aboard

From the deck's centre; z −18, in the same node as the passenger and before `Companions`.

| | On the raft | On a boat |
| --- | --- | --- |
| The courier and the inspector | the seats of `hay-puesto.md`, `crouch_down` | the same |
| The exes, no companion | she (−24, 3), he (24, 3) | the same |
| The exes, one companion | she (24, 3), he (−33, −12) | she the same, he (−13, −18) |
| The exes, two companions | she (−33, −12), he (33, −12) | she (−13, −18), he (13, −18) |

- **The exes look out over their own side**, never at each other: `aparte_side`, mirrored in the west. In a boat he does not take the bow, as the others do: each stays on the side of the seat that is theirs by the change.
- **Whoever is "beside" one of them** is so by that seat, (±24, 3) or (±18, −5), and not by the drawing: from a paddle one of the two is then always within the change's 14 px.
- **The stack's foot is at (0, −4)**, drawn before its owner and before the companions; the riders go over it. A centred sprite at (0, −22) that plays `bultos_frames.tres` by how it stands and how many are left.
- **The briefcase's foot is at (0, −8)**, a centred sprite at (0, −21). It goes under every rider but one who stands behind it, with their point at y −8 or above: whoever looks in it does, because its point answers only from there, and it must not vanish behind their legs. From in front of it a rider would hide the lobster with their own body.
- **With their owner in a boat's bow** they stand lower and he is seen over them: the stack at (0, 8), the briefcase at (0, 0).
- **Riders start as with the pig**, in their order at (−14, −4), (14, 1), (29, −7) and (−29, −7), with the stack and with the briefcase: from the usual places they hide either. With the exes they start where they always do.
- **In the water** each is one more swimmer (`swim_down`, 14 px apart), she first, then he. The stack and the briefcase are gone with the deck.

### The stack

18 px wide and 29 high with its line, and 4 more of aerials. From the deck up: the novela in the only big bundle, tied with two strings; the film and the fishes; the cooking and the mystery; the music and the baseball; the cartoons and the news, a television with two aerials and nothing on.

| Row of the sheet | What | When |
| --- | --- | --- |
| y 0 | straight | until it leans |
| y 40 | tied | from the moment it is tied until the knot goes |
| y 80, 120 | leaning west | 0.4 s each, from the moment it leans |
| y 160, 200 | leaning east | the same |

- **What goes**: the news, the cartoons, the baseball, the novela, then the music, the mystery, the cooking, the fishes, the film. The novela comes out from under, and the rest sits down.
- **Leaning, the top goes 9 px over the edge of its foot** in the second frame, and one aerial swings out. With one or two bundles there is nothing to lean, so they stand on one end.
- **Falling**: the frame with one bundle fewer, straight, and at once the game's splash at (±74, 12), the side it leaned to; 0.2 s later the bundle, which goes astern at `Crossing.beat_speed_px()` as Felo's things do (`felo-y-el-tareco.md`). Its cell's left top corner goes 12 px left of that point and 14 above it.
- **What covers what**: from their starts the first two riders hide 2 px of each side of it while it is straight, 7 of its pixels in 100. While it leans west the head of the first hides 22 in 100, and while it leans east that of the second 13; the last row and the aerials stay over their hair. It covers nobody's face and neither paddle's point (±26, 0).
- **The mark of the watch is under it**, the square of 5 px at (0, −12) that the game draws at z −19, and most of the ring that opens round it. The briefcase covers the mark too, and in a boat's bow most of it. Whoever stands there keeps watch as always, but nobody is sent to a mark that cannot be seen (below, "What the code has to give").
- **A leak goes over it.** The four nearest the middle, (±8, 8) and (±8, −8), have their drop or their jet behind the stack, and some behind the briefcase, and a leak is what a hand has to go to first. While either is aboard, those four are drawn over it, at z −17, still under the riders (the last row of `pasito_a_bordo.png`). The four at (±24, ±8) stay at −19: from there they hide nothing of theirs, and higher two of their drops would lie on the faces of the last two seats, (±18, −5).

### The message

- **Over a seat** its last row ends 22 px over the point where they are drawn, a centred sprite at (0, −26); their hats end at 20, and at 21 with the chin up.
- **Over a rider** it ends 28 px over the point, a centred sprite at (0, −32), or 2 px over whatever is higher: the name tag while it shows. The tallest hat ends at 26.
- **Never on an ex's hat.** With companions aboard an ex sits out at the north, and a paper over a rider on that side would lie on that hat, as if it had never been taken. On that side it hangs clear of it, and from where the riders stand and paddle (y −8 to 0) it covers nothing of the exes on the raft and 2 of their pixels in a boat:
  - with the ex in the raft's corner, (±33, −12): over the rider, but no further out than ±17 from the deck's middle;
  - with the ex in a boat's bow, (±13, −18): between the two hats and leaning to the side of whoever has it, at ±4 from the middle, for a rider up to 14 px from it, and at ±28, beyond the hat, for one further out. It never comes lower than 36 px over the middle of the deck, a centred sprite at y −40 from there: that is its height for every rider who stands at y −8 or nearer to the stern.
- **Its nose points at whoever it is for**, from wherever it is now: from her seat at him, and over the rider's head at him still.
- **It is drawn with the HUD**, as the floating numbers and the hidden mark are, so neither night nor fog dims it. In the dark a paper on a mast, a sail and a chair is one more rag.
- **When it is given** it is gone, and whoever was told plays `oye_side` until their own answer is no longer up. When they shout at each other neither turns: they stay in `aparte_side`.

### The briefcase

| Cell | When |
| --- | --- |
| closed, 0 | always |
| jumping, 24 | twice in a row, 0.1 s each with 0.1 s between, each time it scratches |
| feelers, 48 | while somebody holds to look; let go, it is closed |
| the lobster, 72 and 96 | 0.35 s each for the 3 s after somebody has looked, and then closed, still jumping |
| open and empty, 120 | on the next beach, from when he says his line, however the trip went; with somebody missing it stays closed |

## Words and prompts

- **The prompts of the stack and of the briefcase go under the rider**, their top 18 px under the rider's point, as the pig's. The message has none.
- **What is said aboard goes under the vessel**, on the side of the seat, and to the right of a prompt that is there.
- **"Crujido" and "Arañazos"** go in the written sounds' window, at the lower left, and nowhere else.

## The next beach

- **The courier** stands in the next cell (`idle_down`), and the stack beyond him, (18, 0) from his point, with the bundles it has left, straight.
- **The exes** stand in the next two cells in `brazos_side`, 18 px apart. There is no line: the tide has taken it, and she says so.
- **The inspector** stands, the briefcase at (15, 0): closed as they land, and open and empty from when he says his line. After a poor trip too: out of it come the tickets he hands over, and he leaves it open, as he tells whoever talks to him.

## When somebody is missing

- **The courier shuts his mouth.** His smile is painted on his head, two teeth, so every pose of the game has it from the front, and beside whoever has lost somebody it would laugh. For a party that comes one short, by the arrow, aboard, in the water and on the next beach, he plays `callao_down` wherever he would sit, `serio_down` wherever he would stand and `mudo_down` wherever he would swim. The stack stays where it is; at the arrow his arm is down.
- **On the next beach they sit**: the courier in `callao_down`, the stack where it was; the inspector in the game's `sit_down`, the briefcase closed, whatever he lays; the exes in the first frame of `espalda_side`, 8 px further out, and no line, which is his own line that day.

## Easy to undo by mistake

- **The bag hangs from his shoulder and not on his head.** With a floor under him nothing gets wet; his flat hair says where it has been.
- **No aerial on the courier's head.** The two aerials are the news's, and a head with two wires is an insect.
- **The aerials are bare dark wire.** With a line round them they are rabbit's ears.
- **The inspector took off his shoes and nothing else.** With the shirt open or the cap off he is any tourist; the joke is that he believes it is enough.
- **His flip-flops are over the socks.**
- **The arm in `abraza` and in `aguanta` ends in the air** without the briefcase and the stack. Neither is played without them.
- **The briefcase stands beside him and not in his lap.** There it is a table, or a boat he sits in.
- **It is one hat cut in half**, ribbon and all: hers stops at the middle of her head and his begins there. Back to back they make a whole one. Two whole hats are a couple.
- **A row of skin parts his eyes from his moustache**, and the moustache is grey, with skin down its middle and a dark mouth under it. White from the eyes down is a surgical mask from the front and a muzzle from the side.
- **The courier smiles with two teeth and skin all round them**, on the row under a whole row of skin. With a white row right under his eyes, eyes and mouth are one white band, and that is a cruel joke. **His hair is flat, round and curly**, with no spikes. In the tube ([vecinos-de-mar.md](vecinos-de-mar.md)) he has this same face.
- **He is in pajamas because he is at home**: that side of the line is his house.
- **The line is strokes.** Whole, it is a rope or a pole.
- **She does not cry, he does not sulk**, and they do the same thing at the same pace: neither is laughed at more.
- **The rope passes under the cartoons and the news.** Over them it crosses out a smile.
- **The baseball is the whole ball, with two whole seams that curve away from each other.** One, or a broken one, is a figure on a bag.
- **No knot, bow or string on the small bundles.** With one they are candies, and with a bow the stack is a gift.
- **The message is a dart and not a sheet or an envelope**: those are the arrow's paper, the inspector's and the letters.
- **The feelers droop.** Straight up they are a rabbit's.
- **Nothing written on any of it**, no channel, no make, no face of anybody.

## What the code has to give

- **`NpcLookData.gestures`**, if no change before this one has added it.
- **`PasajeroKeeper`**: the place with the next cell out free for the courier and the exes; the ex-husband's sprite 18 px from hers; the line as a sprite of the ground; the stack and the briefcase before whoever brought them.
- **`crossing_pasajero_look.gd`**: the stack by bundles, side and tied, and the briefcase, both before the passenger; two seats that face out, with corners of their own in a boat; the lower places of the other two in its bow. It goes before `Companions`; the pig stays after them.
- **The briefcase over one rider**: z 1 while the rider nearest to it stands behind it (their point at y −8 or above, within 14 px), −18 otherwise. **`MaletinPoint` is usable from there and from nowhere else.** With him in a boat's bow the foot is at (0, 0) and so is the line: all of its reach is behind it.
- **The leaks at x ±8 over what they bring**: `CrossingHazards` draws their jets and drops at z −17 while the stack or the briefcase is aboard. The bow's mark, which it draws with them today, stays at −19, or it is a light on the briefcase.
- **No watch offered over a hidden mark**: while the stack or the briefcase is aboard, `CrossingJobs` does not name the bow (`_is_open` is false for `Job.BOW`).
- **The courier's closed mouth** from the loss on: the three gestures in the place of `aguanta_down`, `crouch_down`, `sit_down`, `idle_down` and `swim_down`, in `PasajeroKeeper` and in `crossing_pasajero_look.gd`.
- **The riders' starts of the pig** for the stack and for the briefcase.
- **`SeaThrows.splash` and a bundle astern**, as `felo-y-el-tareco` makes for its thing.
- **The message in the HUD**: `world_to_hud`, the top of a head as `ChangeFloats._top_of` finds it, the places beside an ex's hat, hidden while a screen is over the run.
- **`InteractPrompt.vessel_key`** knows `BultosPoint` and `MaletinPoint`, so that their prompts go under the rider.
- **A gesture is painted for every look in the game**: these are 21 more cells on each one's sheet.

## What of the spec it answers

`art-pass`, "The other three and what they bring": four heads nobody else has (the nearest look in the game is 194 px away from the front, and the rule asks 60), the poses of a passenger, the exes facing away from each other in every one; the stack and its states; the briefcase; the message by day, at night and in fog. "Solo, straight and leaning": rows 1 and 2 of `pasito_a_bordo.png` and `pasito_pantalla_tonga.png`. "Solo, who has the paper": rows 3 to 5 and `pasito_pantalla_recado.png`. The leaks over what they bring: its last row. Somebody missing: the end of row 1 of `pasito_quien.png` and the last row of `pasito_playa.png`.

## Decided here

- **The stack is a little taller than a tile and a half** (29 px): nine bundles that can be told apart need five rows, and it has to be seen over the heads of four riders.
- **What is on in each bundle**, beyond the four the lines name: music, mystery, cooking, fishes and a film.
- **The exes give themselves away by the hat.** Everything else about them is different.
- **He sits behind his stack in a boat**, as one behind a counter.
- **The lobster is the item's**, in its colours, with her eyes over the edge: whoever has one in the bag knows her.
