# How it looks: the photo, the two cutters and what they push (`ya-tienes-expediente`)

![At night, a cutter on each side with the photo on its bow, both lights on the raft, one rider tied and one at the oar with the open eye over them, and the two logs coming down](boards/medidas_foto_dos.png)

Design only: nothing here is in the game yet. Painter: `python3 -I docs/v2/art/painters/medidas_foto.py`. It stops with a list if a sheet breaks the art rules. Spec: `openspec/changes/ya-tienes-expediente/`.

Tried in the running game on 2026-12-27, on the main of that day: both cutters by day and by night, in fog, with one, two and four aboard, the chase to its end, the plane by day, the drone by night with one, two and four. The numbers below are the ones that were right there. Four things were changed afterwards, from the boards, and have to be looked at in the game: the photo held over the rail and drawn in its own colours, the ships 6 px lower in the chase (so that the photo is where it was), the frame that ends as a print, and the star's shorter point.

| Board | What it shows |
| --- | --- |
| [medidas_foto_dos](boards/medidas_foto_dos.png) | Whole screen at 2x, 3.25 s into the sweep: both cutters, both lights, one tied, one loose, both logs |
| [medidas_foto_cuatro](boards/medidas_foto_cuatro.png) | Four aboard, one of them loose. Above, the lights crossing on the raft; below, the chase, with both photos under the words |
| [medidas_foto_una](boards/medidas_foto_una.png) | The first crossing, by day: the Cuban cutter, the ID photo, and its log going by in the lane that was left |
| [medidas_foto_avioneta](boards/medidas_foto_avioneta.png) | The plane's photo, by day. Above, as it is taken; below, 0.6 s later, when the frame has become a print |
| [medidas_foto_dron](boards/medidas_foto_dron.png) | The drone's, at night, posing. Below, the same with flashes reduced, in its last 0.4 s |
| [medidas_foto_momentos](boards/medidas_foto_momentos.png) | At 4x. Above, the blink in its order, and the print it ends as. Below: flashes reduced, a fire with nobody by it, four in one print |
| [medidas_foto_cosas](boards/medidas_foto_cosas.png) | Every drawing at 4x beside a person |

**What it must never look like: a state boat shooting at people.** The first drawings did: a yellow line from the bow to the raft, and white sparks round a log at the end of it. Three things keep it a searchlight and a wave, and all three are needed: the beam has no line in it, the foam has no loose spray, and whoever stands on the bow has the elbow bent and holds a photo up, over the rail. The same goes for the two cameras: four corners round somebody and a star under a plane are a sight and a shot, so the corners have a camera's red dot and end as the white border of a print.

## The drawings

| What | Sheet and cell (x, y, w, h) | Becomes | Anchor | Frames | z | Faces, flip |
| --- | --- | --- | --- | --- | --- | --- |
| The second American cutter | `sheets/medidas_foto_cutter_2.png`, frame * 160, 0, 160, 96 | `game/assets/art/creatures/cutter_us_2.png` | Today's: lens (112, 13), water row 86 | Today's four: dark, lit, moving, moving with the siren | -24 | Bow to the right. She is always the one from the east, so always flipped |
| Whoever holds the photo | `sheets/medidas_foto_cubierta.png`, frame * 40, row * 32, 40, 32. Rows: Cuban guard, American woman, American man | `sea/cutter_crew.png` | Feet at (15, 30), which go on (125, 55) of the cutter's cell: top left at (110, 25) | 0 looks at it, 1 holds it up, 2 holds it up sideways, 3 and 4 turn to us and wave. The photo itself is drawn twice: "The photo in hand" | the hull's, right after it | Right. Flipped with the hull, place and all |
| The pushed log | `sheets/medidas_foto_tronco.png`, 0, 0, 16, 11 | `sea/pushed_log.png` | Today's driftwood: `hazard_look_at()` as it is | 1 | -30 | Its pale end toward the cutter that pushes it. As drawn for the west; flipped for the east |
| The same in two | `sheets/medidas_foto_tronco_roto.png`, 0, 0, 24, 11: two halves of 12 | `sea/pushed_log_broken.png` | 4 px left of the log's top left | the halves part by today's `_draw_halves()` | -30 | Flipped with the log |
| Its wave | `sheets/medidas_foto_espuma.png`, frame * 48, 0, 48, 32 | `sea/bow_wave.png` | The log's top left is at (18, 16) of the cell | 0 to 2 at `hazard_fps` (5); 3 once it has struck, 0.3 s | -30, before its log | Heavier toward the cutter. Flipped with the log |
| The blink | `sheets/medidas_foto_flash.png`, frame * 41, 0, 41, 41 | `fx/photo_flash.png` | Its middle pixel on the camera's lens | 0, 1, 2 for 0.05, 0.08 and 0.10 s, once. 3 is the still one | the drone's sky layer (2), by day too | The same every way |
| A corner of the frame | `sheets/medidas_foto_marco.png`, frame * 10, 0, 10, 10 | `fx/photo_corner.png` | 3 px out from the corner of the rect it goes round | 0 is the top left one, with the red dot; 1 is the same without it. For the first 0.5 s | the same layer, under the blink | The other three are the flips of 1 |
| The print the frame ends as | `sheets/medidas_foto_copia.png`, 0, 0, 10, 13 | `fx/photo_print.png` | A nine-patch over the same rect: 3 px of it outside the rect at the left, the top and the right, 6 at the foot; its middle is clear | 1, for the last 0.4 s | the same | The same every way |
| The pose, `posa` | no sheet: `painters/gestures_medidas_foto.txt` | pasted at the end of `tools/art/gestures.txt` | the body's | 2, at 1.4 a second | the body's | down, side, up |

### How it gets into the game

The seven small sheets go to `tools/art/fixes/mood/` under their new names, with these rows in `mood_fx.json`. Tried with these very rows: `mood.py` gives back the same bytes. The crew goes in as one frame because `mood.py` only knows frames in one row.

```json
{"source": "pushed_log.png", "to": "sea/pushed_log.png", "frame": [16, 11], "frames": 1, "outline": "#000000"},
{"source": "pushed_log_broken.png", "to": "sea/pushed_log_broken.png", "frame": [12, 11], "frames": 2, "outline": "#000000"},
{"source": "bow_wave.png", "to": "sea/bow_wave.png", "frame": [48, 32], "frames": 4, "colours": ["#3a6f92", "#45a9cf", "#8fe0f0", "#cbdbfc", "#ffffff"]},
{"source": "cutter_crew.png", "to": "sea/cutter_crew.png", "frame": [200, 96], "frames": 1, "outline": "#000000"},
{"source": "photo_flash.png", "to": "fx/photo_flash.png", "frame": [41, 41], "frames": 4, "outline": "#222034"},
{"source": "photo_corner.png", "to": "fx/photo_corner.png", "frame": [10, 10], "frames": 2, "outline": "#222034"},
{"source": "photo_print.png", "to": "fx/photo_print.png", "frame": [10, 13], "frames": 1, "outline": "#222034"}
```

The cutter goes to `tools/art/fixes/creatures/` with today's `cutter_us` row in `creature_sheets.json`, its id and file changed to `cutter_us_2` (tried: the same bytes), and `cutter_us_2_frames.tres`, a copy of `cutter_us_frames.tres` over the new sheet. Its painter is `sister()`; it uses only `tools/art/boats.py`, so it can move there beside `cutter_us()`. The lists that name `cutter_us` need the new one: `test_boats.py`, `test_creatures.py` and `LOOSE` in `test_art_tracked.gd`. The three `posa` were tried too: `gestures.py` takes them, and every body in the game has them.

## The photo

- **From where: a star that hangs under the camera, never on it.** On the plane at (30 * way, 14) from the middle of its picture, under the nose, and it rocks with the plane. On the drone 4 px under the foot of its cell. On the body itself the star hides who is taking the photo, and a plane with a star on its nose has been shot down. It follows the plane, which flies 33 px in those 0.23 s. If the lens is off the view, the star goes to the nearest point 28 px inside the edge.
- **The star's lower point is 6 px shorter than the others** while it is whole (13 px, not 19). The drone has come down to look: a long one reaches the ground and the fire, and is a blade that falls on them.
- **Of whom: a frame, that ends as a print.** For the first 0.5 s, four corners round whoever is in it, with the red dot of a camera's screen inside the top left one. For the last 0.4 s, in their place, the white border of a print: 1 px at the top and the sides, 4 at the foot, with a dark line on each side of the white. All of it stays where they stood, and it changes at once, with no easing. Round somebody: (-14, -28, 28, 32) from the point they stand on. Round several: the rect that holds all of theirs, with one dot. Round a fire: (-11, -20, 22, 26) from its foot. The neighbor's fire gets none: it is not a photo.
- **The prompt goes in the frame in which the photo is taken.** It stands right on the two upper corners, and the dot.
- **At night, the dark opens for 0.08 s** round whoever is in the photo: one more circle at the head of `NightDarkness`' list, 72 px, 10 px over the point they stand on, only while frame 1 shows. Nothing is painted white, no body and no screen.
- **It hurts nobody.** One blink, once, 41 px in a view of 640 by 360. It never repeats: a second camera is another day.
- **With flashes reduced** (`HurtCues.reduce_flashes`): frame 3, small and pale, still for 0.9 s, and the dark does not open. The frame is the same, corners first and then the print. The frame tells it all the same.
- **The drone comes down to look.** Today's dip for a wave (`seen_dip_px` 12, `seen_dip_s` 1.5) begins 0.25 s after it has somebody in sight, so it is at its lowest as it takes the photo.
- **The plane's captions do not follow the body:** one says that you came out pointing at it, and nothing is drawn for that. Whoever it photographs goes on standing, walking or bending over a fire.

## The pose

One new gesture. Of those there are, `cheer` is the nearest, but both arms up is calling somebody over, and it plays once. This one is a hand behind the head and the other on the hip, then the other way round: one for each profile. It loops while the prompt is held, and the body faces the drone. Once the photo is taken it stays until the frame goes (0.9 s), or the frame would be round somebody who has already stopped.

**With a torch or a lamp in the hand** (`HeldLight`): facing us whatever side the drone is on, and only the second frame, still. There the hand on the hip is the one that has the light, exactly where `HeldLight` draws it. In the other frame, or from the side, the light hangs in the air.

## The two cutters

**Two ships of the same yard.** Hull, orange band, lens, water row and frames are today's. Over the deck she is another: a tall mast and an orange crane aft, a white ball on the roof, three square windows, no funnel, a rubber boat. A cutter alone is always today's.

| | From the west, or alone | From the east |
| --- | --- | --- |
| Sheet | today's (`cutter`, `cutter_us`) | `cutter_us_2`, flipped |
| Water line in the sweep, over the deck's middle | today's 55 px | 67 px |
| Water line at the end of the chase | 22 px lower than today's (14 px under the deck's front edge) | 32 px lower (24 px under it) |
| Lamp when called, siren in the chase | today's `frame_index()` | the same, half a blink later (`elapsed_s + BLINK_S * 0.5`): they wink by turns |
| On the bow | the man, or the Cuban guard | the woman |
| Beam | today's place and clock | the same clock from the other side |

**Why lower in the chase.** The crossing's strip (x 220 to 420, y 68 to 91) and the words under it (from y 93, one row of up to 316 px or two) lie just where a cutter closes in today: they cover the photo and whoever holds it while the loudhailer speaks of that photo. The ship comes down in the first third of the approach and then only closes in, so that the photo passes under the words and stays there. It is also a better chase: they end up beside the raft and not ahead of it.

**The beam, only with this medida.** The band is today's (`BEAM`). In place of the yellow core of 2 px goes a second light half as wide, `Color(1, 1, 1, 0.14)`, from the lens to the foot of the screen, with the same shape: two cones and two bands, no line. Today's yellow line, twice, one from each ship and both ending on the raft, is gunfire.

**The lights meet** on the raft's line 2.5 and 7.5 s into the sweep. Where they lie over each other it is lighter, and that needs nothing. In the chase both hold the raft.

**The photo in hand.** The line says "anda con tu foto en la mano", and there it is.

| When | From the west, or alone | From the east |
| --- | --- | --- |
| Called | 0 | 0 |
| The sweep | 1 for 1.4 s, 0 for 0.7 s | 2 for 1.4 s, 0 for 0.7 s, half a turn later: hers is sideways, for the other profile |
| The chase | 1 | 2 |
| It passes, alone | 0: they look at it once more | |
| The two pass | 3 and 4, 0.2 s each: they wave to each other | the same |

Held up (1 and 2), the photo's lower edge clears by 2 px the dark line over the bow's rail, in the three ships. At the height of the rail its long pale line left the photo like a barrel, and whoever held it was taking aim.

**At night the photo keeps its own colours**, and is the lightest thing on the bow: a paper, with a face on it. That is one more Sprite2D right after the crew's, with the same texture, place and flip, showing only the photo without its dark edge, with `CandelaArt.bright()` as its material: `LIGHT_MODE_UNSHADED`, which keeps the flames and the lit windows (`WindowLights`) out of the tint of `DayNightTint`. The dark of `NightDarkness` is on a layer over all that, and the material does not escape it; but the circle that opens round the hull (`glints()`) holds the whole photo well inside its edge. By day the two are the same, so it needs no clock.

| Frame | The photo in the cell (x, y, w, h); flipped, its x is 40 - x - w |
| --- | --- |
| 0 | 20, 18, 7, 8 |
| 1 | 25, 2, 7, 8 |
| 2 | 25, 3, 8, 7 |
| 3, 4 | none |

Nobody stands there when a cutter comes for something else than a photo.

**In fog** no beam shines, so there are no eyes and no pushed log. The crew stay on frame 0. The fog covers them but for the bow, as it covers today's.

## Who is loose

Seated and tied somebody is 22 px tall, standing 28: 6 px, which nobody sees at night with four aboard. So while a beam lies on the raft, and only with this medida, the game's own two eyes say it, for everybody on every screen:

- over each living rider who is loose, the open eye on its plate (`eye_open_plate`, 11×7, without its bar);
- over each one who is tied, the closed eye (7×5).

`BodyMarks` places both as it places them ashore: centred, 3 px over the head, or over the name when a name shows. "Lies on the raft" is `CrossingCutter.is_lit()`, for either beam, and the whole of the chase. All closed means: the light is on us and nobody sees us. For one player it answers "am I tied already?".

**The prompt makes room.** "Echar el cordel al agua", "Remar a la izquierda" and the rest stand over the middle of the raft, and covered three eyes of four. While there are eyes, the prompt's foot goes 3 px over the highest of them: `has_marker()` and `marker_rect()` must count these marks, and at sea `marker_rect()` gives the highest, not the player's own. The hole's own prompt (`balsa-de-segunda-mano`) stays 32 px under the deck's middle, under the beam too, for it covers no eye; every other prompt goes over the highest eye.

## The pushed log

- A log lying across on the front of a breaking wave: a white lip in scallops, its back dithered into the sea, as today's `golpe_de_mar.png` is made. Today's driftwood stays for the rest: a plank with a broken corner and no wave.
- The body is 16 px wide, as wide as its lane. Its collar is today's `debris_surf.png`, drawn after it, so it needs nothing of its own.
- The first one, at 4 s, is the west cutter's; the second, at 7 s, the east one's. With one cutter, it is of its side.
- When it strikes, the log breaks in its own two halves, each tilting outward, and the wave lies down (frame 3). Cut straight in two like today's plank, a log is two gravestones.
- At night its circle in `sea_glints()` is half a tile wider than driftwood's (28 px, not 20), or the dark cuts the wave.

## Nothing to draw

The plane, the drone, their shadows and the drone's light. The first cutter and the Cuban one. The two eyes. The driftwood that is not pushed. The tied rider, who sits (`PlayerPose.Seat.SITS`). A rope round the waist was tried: at this size it is a bone.

## What the code has to give

- **`CrossingCutterLook`**: a second one beside the first (a child of the crossing, right after it) when the beat is a pair, that knows it is the east one. Its side, its lane (`beam_lane()` mirrored; in the chase `vessel_lane()`), its sheet, its water line, its half blink. In `hull_rect()` the row goes down with `minf(1, (share - 1) * 3)` while x keeps today's pace. The crew is one more Sprite2D after `Hull`, without the water-line shader, and the photo in its own colours another after it. In `_draw()`, the core as above.
- **`glints()` with a pair**: a circle each 24 px (1.5 tiles) and not 20 (`beam_glint_step_tiles`). With that the 32 of `NightDarkness.MAX_LIGHTS` are enough: counted in the game, two cutters, both logs, two more pieces of driftwood, the raft's lamp and four lit torches take 32. With today's step they take 36, and the east beam ends in the middle of the sea. With neither lamp nor torch it is 24.
- **`CrossingHazards._draw_hazard()`** and **`CrossingArt.hazard_look_at()`**: for a pushed piece the log in place of `debris_texture`, its wave before it, and `_draw_halves()` over the broken sheet, 4 px to the left. The plan has to say the side: 4 s is west and 7 s east when there are two, else the cutter's.
- **`BodyMarks`**: the two lists of the beam's eyes, read from `Crossing.rider_state()` (`ABOARD` open, `TIED` closed), and the prompt's place.
- **A node on the drone's sky layer** (a CanvasLayer on 2 that follows the viewport, as a child of the session: under the root it draws on the wrong canvas) that plays the blink at a lens and lays the frame: the corners for 0.5 s, then the print for 0.4 s. The photo's message carries which camera and who is in it, so every peer draws the same.
- **`BodyGesture`**: `posa` among what lasts, two frames at 1.4 a second, in place of `work` while the pose's prompt is held and for 0.9 s after the photo; frame 1 and facing down when `LightSpot.carried_by()` says so.

## Easy to undo by mistake

- **No line in the beam, no loose drops round the log, no straight arm on the bow.** See above: any one of them and they are shooting.
- **The frame is what tells a photo from lightning** (`lightning_view.gd`, white over the whole view). Do not leave it out because the star is enough: on another player's screen the star may be off the edge.
- **The red dot and the print are what tell a photo from a sight.** With the plane nobody poses, and four corners round somebody who is just standing there are a target.
- **The star has four points and no more, and the lower one is short.** With rays round it, it is a burst; long, it is a blade.
- **The star's dark line stays.** White on dry sand is hardly there without it.
- **Nobody is painted white.** That is how the game says that somebody is hurt.
- **The wave lies across, one lip, the end near the cutter lower.** Along the way the log comes from, it is the trail of a shot; bent up at both ends, a pair of wings; in a heap, a cloud or a sheep.
- **They wave facing us, with an open hand and a bent elbow.** From the side the arm grows out of the mouth, a closed hand is a fist, and a straight arm is a salute.
- **The photo is 9 px wide, too big on purpose.** At its true size it is a white dot.
- **It is held over the rail, and lit at night.** Lower, or dark, it is a sight with a barrel.
- **The two water lines differ.** Level, they are one ship and its mirror.
- **The two lamps never wink together.**
- **The lens stays at (112, 13) in both sheets.** The beam begins there.

## What of the spec it answers

- "The plane takes pictures" and "The drone takes pictures": one photo, of whom, and by which camera; the fire's, with nobody by it; the group's; the pose, held from the moment the drone is heard.
- "A cutter for each photo": two cutters, one from each side, no dark lane, one piece ahead of each that is told from the driftwood that was already there; who is loose, while the light lies on them; the fog.
- Solo and four look the same: whoever is hosting or a guest sees the same drawings.
