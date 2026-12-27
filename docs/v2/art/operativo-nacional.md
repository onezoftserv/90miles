# The boat with no fuel and its hour (`operativo-nacional`)

![The mark on the real HUD at four hours: at 1x, and three times as big](boards/medidas_lancha_reloj.png)
![Everything beside a person](boards/medidas_lancha_cosas.png)

Design only: nothing here is in the game yet. Spec: `openspec/changes/operativo-nacional/`. `python3 -I docs/v2/art/painters/medidas_lancha.py` paints all of it (and the crabs' part, `la-venganza-del-cangrejo.md`): the sheets and the eight boards. It was tried in the running game: the mark at eight hours of the day, the row of the goal, the boat dry by day, at dusk and in fog off a real beach, the jet-ski, the cough on a boat that sails, the fuel coming. The can, the red band, the drop, the mug, the arms and the leaning form came after that, on the same cells and anchors.

![Day 5 on a reef, twenty past one](boards/medidas_lancha_pantalla_dia.png)
![Day 1, half past six: they were after a swimmer, who has got to the shallows and says goodbye](boards/medidas_lancha_pantalla_tarde.png)
![Coughing, dry in a fog, the fuel coming, the jet-ski](boards/medidas_lancha_momentos.png)

## The three on board

The whole joke is in who they are, so they are people one laughs with: the boat has nothing left and they are doing what anybody does when the power goes.

- **The strong one** holds the whole drum over his head, for it weighs nothing, and shakes it for its last drop. Later he stands it up, looks at the player and shows both palms.
- **The one at the bow** has her boots off, up on the gunwale. She waits for the drop with a white enamel mug, its handle out. Later the mug is upside down and she fans herself with a form.
- **The sergeant**, bald, with his moustache, sits on the step of his open door and fans himself with his cap. He follows it all.

## The drawings

| What it is | Sheet, cells | It becomes | Anchor | Frames |
| --- | --- | --- | --- | --- |
| **The mark**: the drum of the boat's deck lying on its side, light blue, one rib blue and one red | `clock_fuel.png`, 6x4, one | `ui/clock_fuel.png` | Top left at (x0 + 1 + the hour's column, y0 + 7) of the strip's box: y 15 to 18 of the screen | One, always the same |
| **The can of fuel**, the game's own (`items/bidon.png`), red with its yellow spout, at the start of the goal's row | `goal_fuel.png`, 7x8, one | `ui/goal_fuel.png` | In the place of the flag (`goal_mark`, 5x7) | One |
| **The boat, dry**: the last drop | `patrol_boat_seca.png` cells 0 and 1, 112x76 | `creatures/patrol_boat_seca.png` | Today's: lamp (62, 39), water row 68 | `dry`: 0, 1, 0, 1, 0, 1, 2, 3, 2, 3 at 3 a second, for ever |
| They look at one another and at the player | the same, cells 2 and 3 | | The same | In `dry` |
| **The fuel comes**: the lamp lit, a cap in the air, the other two clapping | the same, cells 4 and 5 | | The same | `fuel`: 4, 5 at 5 a second |
| **The jet-ski, dry**: the driver shakes the red can upside down; the other fans himself with a form | `jet_ski_seca.png` cells 0 and 1, 64x48 | `creatures/jet_ski_seca.png` | Today's: middle (37, 36), water row 42 | `dry`: 0, 1 at 2 a second |
| Their fuel comes: the can up like a cup, and a clap | the same, cells 2 and 3 | | The same | `fuel`: 2, 3 at 5 a second |

- **The cough has no sheet.** It is the game's own pale smoke, `SmokeColumn`.
- **Under and over.** Both hulls are drawn where today's are: a child of `PatrolLook`, sorted by its water line, cut by `BoatAfloat`. The mark is drawn by `DayStripView`, before the marker.
- **Turned.** All of them look east and may be flipped, as `PatrolLook` flips them: no letters, and the lines on the forms are only lines.
- **How they get there.** The hulls by `tools/art/fixes/creatures/` and two rows in `tools/art/creature_sheets.json`. `tools/art/creatures.py` took both sheets as they are and changed no pixel.
  - `{"id": "patrol_boat_seca", "size": [672, 76], "cell": [112, 76], "layers": [{"hand": "patrol_boat_seca.png"}], "rim": true, "loose": [{"rows": [24, 34], "colours": ["#cbdbfc", "#847e87"]}], "outline": "#000000"}`
  - `{"id": "jet_ski_seca", "size": [256, 48], "cell": [64, 48], "layers": [{"hand": "jet_ski_seca.png"}], "rim": true, "outline": "#000000"}`
- The drum and the can as pieces of `ui_kit.json` of the kind `picture`, with the rows `MARK` and `GOAL_MARK` of the painter and the keys x `#8be8e0`, z `#8fe0f0`, M `#45a9cf`, K `#2670a8`, J `#1f649c`, R `#d95763`, r `#ac3232`, p `#45283c`, y `#fbf236`.
- **Lists to write them in.** `tools/art/test_creatures.py` (the ids), `LOOSE` in `game/tests/unit/test_art_tracked.gd` (the rail), `test_sizes` in `tools/art/test_ui.py` (`"clock_fuel": (6, 4)`, `"goal_fuel": (7, 8)`), and the `License.txt` of each folder, as our own work.

## Where the mark goes

The strip's box is 74x7 (`day_strip_view.gd`), on the screen at x 308 to 381, y 8 to 14. One pixel is ten seconds. The outline of the island marker in the row below (`journey_row.gd`) begins at y 19. So there are four free rows and no more, and the mark fills them.

- Its left edge is the hour, its right edge is when the fuel comes: the gap is 60 s, 6 px.
- 10:00 is column 12, 13:00 is 21, 15:00 is 27, 16:00 is 30, 18:00 is 36.
- The marker (2 px, y 8 to 14) stands right on top of it while the boats are dry. That is the whole sign: the yellow on the drum means now.
- **Four rows cannot say what it is, only when.** The word is said by the loudspeaker and by the goal, and the goal's row has the can beside it, twice as tall. No air is left between the mark and the marker, for there is no row for it. Large letters change neither row.

## Choices to keep

- **The mark is a drum and not a line with a drum.** A line of 6 px with a drum of 3x4 under it was tried on the HUD: it is a nail. The length is in the drum itself.
- **Two ribs and no dark mouth.** With a mouth of 2 px it was a battery. The right rib is red, as the band of the drum on the deck.
- **Light blue.** The strip's parts are pink, sand, orange, red and dark blue, the marker yellow, the last coast green. This is the lightest thing under the strip and no colour of the day.
- **One picture, never dimmed or lit.** Before, during and after are told by where the marker is.
- **Red is fuel, blue is water.** The game's can of fuel is red, and all that is water in the bag is blue. So the drum has a red band 2 px tall round its middle, standing and over his head, and the goal has the can itself: a small drum there was a glass of water. Whoever sees the boat learns the mark.
- **The last drop is a drop and not a flame.** One flat amber (`#d9a066`) with one white pixel and its own dark line, round below, in clear air: 3 px or more under the mouth and over the mug, and the same under the can of the jet-ski. No yellow or orange with it, and nothing red under it: with those it was a candle in a soldier's hand.
- **Every arm starts at its shoulder.** Sleeve and shirt are one green with no black line between them, in the shrug and with the cap in the air. Loose, they were two bananas.
- **Out of fuel is told by the crew and not by the hull,** for a still boat is also one that lies in wait. Nobody holds a weapon or looks through anything, the lamp is off, the door is open, and all six hands are busy with something else.
- **Nobody is asleep, drunk or hurt.** Everybody's eyes are open but for the laugh of the clapping.
- **They look back at you.** That is the libreta's line, "Nos miramos un rato".
- **They fan with forms.** What the guard never runs out of. The sheet leans one way and then the other, 9x8, always its face, with two lines of writing and a corner bent over: seen on edge it was a knife.
- **Nobody drowns and nothing flies.** The one who says goodbye stands up to the waist in the shallows, elbow bent, hand open, with the game's own swim ring and nothing else on the water between them and the boat. That person is only in the picture of the dusk: no gesture is asked of the code.

## Decided here

- **`fuel` plays for the last 3 s of the gap**, still dry, with the sound of the clapping. The row and the boat's leaving come at the hour. As they sail the deck is empty, as today. An ending one sees coming, as the design asks of DCSS's door.
- **The cough is drawn**, for twenty seconds of warning by sound alone are lost to whoever plays without it: a puff, a pause, a puff. Pale and not black: the game's dark smoke was tried, and on a blue sea by day it is a stone somebody threw.
- **The jet-ski has its own.** The spec has it run dry too, and today's two sit up straight in every frame.
- **Nothing new** for a boat stopped for a swim, a docked one, one on the horizon or one in port: they are today's.

## What the code has to give

- `Combustible.tank` and `left_s`, to `DayStripView` (the hour's column, or none), to the goal's row and to `PatrolLook`.
- `DayStripView._draw`: the mark after the parts of the day and before the marker, at `Vector2(1 + column, 7)` of the strip.
- `Row/Mark` of the goal's row (`run_hud.tscn`, `objective_row.gd`): `goal_fuel` while the goal is one of the two of the gap, else the flag. The row fits it as it is. A new goal already pops and turns yellow there: nothing is added for "now".
- `PatrolLook._draw_hull`: with the state `DRY` the hull plays from the dry frames, `fuel` when `left_s` is 3 or less, else `dry`. It starts at a frame of its own by the boat's name, so two boats do not shake their drums together.
- **It is always seen from its side.** A boat that sails up or down the screen is drawn from its end today (`SideTurn`), and that view has no crew. While it is dry `view` is `CreatureAnim.SIDE`, to the side it last looked. A boat with no engine does lie across the swell.
- `guardacostas_art.tres` gets `hull_dry_frames`, `jet_ski.tres` its own beside `hull_frames`.
- **The cough**: one `SmokeColumn` a boat, `Tone.PALE`, `height_px` 22, `count` 16, `life_s` 1.8, `feeding` for 0.3 s of every 1.5 while the tank says `COUGHING`, which is two or three puffs that touch. Its `foot` is (-56, 17) from the lamp, (-25, -3) from the middle of the jet-ski, the x the other way when flipped, 4 px to one side or the other from puff to puff. The node stands where the boat is as the cough begins and only the foot moves, so what is in the air stays behind. Fed for longer it is a sausage.
- The hint of waiting for the dark goes by itself, for it asks `Objective.raft_waits`. The line of the first sight does not, and it hangs right over the scene: `AlbumKeeper._next` passes over a boat that is dry.
- In a fog the boat is as hidden as any. The row and the goal say it, and nothing is drawn over the fog.
- Solo and four players look the same.

## Credits

All of it is our own work: the hulls are the game's (`tools/art/boats.py`), the crew are its soldiers (`looks/soldado_1`, `soldado_2`, `soldada`) with arms and faces set by hand.
