# Art and sound review, 2026-12-22

What was added since the last full passes (art 2026-12-12, sound 2026-12-16): the new islands and their landmarks, the set pieces, the other balseros, the companions, the new creatures and items, the fog and the ending scenes. Ranked worst first, with what is done about each.

## How it was looked at

Main at 0eb6fa7, Godot 4.7.2 under Xvfb. `tests/manual/capture_islands.tscn` plays the real shell solo and takes a picture of a whole island, one screen pixel to a world pixel, by its chain, variant, set pieces and hour: all 17 islands and variants by day, the inhabited ones by night, and each set piece on an island that takes it. The crossing, the endings, the creatures and the items came from the capture scenes already here. Sound was read from the code: which of the new things call `RunSounds`, `WorldSounds` or the ambience beds, and which say nothing.

## Art

1. **The mangrove is a flat carpet with no mangrove in it**: one tile repeated over 60% of the island, and the same in the river mouth. *Fixed in `monte-adentro`.*
2. **Whole scrub is a grid of identical round bushes** on the lighthouse key, the rocky key and the storm key. *Fixed in `monte-adentro`.*
3. **The rocky key**: one crack repeats, the cliff reads as dark strips and not as a drop, and rock, stones and cliff meet in hard square seams. *Fixed in `el-farallon`.*
4. **The tide chamber** is drawn as black-bordered squares. *Fixed in `el-farallon`.*
5. **Set pieces without their things**: the wedding is five people standing on sand, with no arch, garland or table; the queue at the well has nobody's jugs. *Fixed in `las-cosas-del-caserio`.*
6. **Lights that say nothing**: the dark lighthouse looks the same as the lit one, glass bright and all, and no inhabited house has a lit window at night. *Fixed in `hay-gente`.*
7. **The village**: three identical houses, and a dock that is a short ladder on the sand and never reaches the water. *Fixed in `las-cosas-del-caserio`.*
8. **The crossing**: the waterspout and the sargassum are drawn from rectangles; the sperm whale is plain. *The first two fixed in `la-mar-dibujada`, the whale in `lo-que-quedaba`.*
9. **Speech bubbles** sometimes open with two or three empty rows on top. *Fixed in `la-mar-dibujada`.*
10. Minor: rings in the fog's edge, the resort's small shell, the rain pools' small size. *The fog and the pools fixed in `lo-que-quedaba`; the resort's shell left as it is: beside a player it stands as high as the other houses.*
11. Found on a second look for things still made of rectangles: **the big swell** that throws the party off the raft is a straight dashed line, and **the trail** the machete cuts through the mangrove is a row of faint squares. *Both fixed in `el-golpe-dibujado`.*

Looked good, no action: the item icons, the ending pictures, the new creatures, the companions, Ramón's boat, the go-fast boat, the raft, the cave, the lighthouse itself.

## Sound

1. **Your own footsteps cannot be heard**, and are the same step on sand, rock, mud and planks. They do play (Pisadas, `PatrolCues`), but at the level that says "no patrol hears this", 18 dB down: about -39 dBFS at their loudest, under beds that sit at -25. It is the sound a player would hear most. *Fixed in `los-pasos`.*
2. **The new islands share the sandbar's beds**: the mangrove has no life of its own, the rocky key's cliff no waves breaking on it. *Fixed in `cada-cayo-suena`.*
3. **Places that should be heard**: the wedding, the queue at the well, the dominoes table, the buoy's bell. *Fixed in `cada-cayo-suena`.*

The sounds of the flock, the crab and the Ánimo messages were already being built elsewhere and are not listed here.

## The ground, before and after

![the mangrove and the lighthouse key, before and after](monte_before_after.png)

![the rocky key, its cliff and its cave chamber, before and after](farallon_before_after.png)

## The lights, before and after

![the lighthouse's lamp lit, Caridad's windows, the dark lighthouse and its shut house, before and after](hay_gente_before_after.png)

## The fishing village, before and after

![the village's houses, dock, wedding and queue, before and after](caserio_before_after.png)

## The crossing and the bubbles, before and after

![the waterspout, the sargassum and a long spoken line, before and after](mar_before_after.png)

## The whale, the fog and the rain pools, before and after

![the sperm whale breathing and diving, the fog and the rain pools, before and after](sobras_before_after.png)

`el-golpe-dibujado`, before on the left:

![the big swell coming and landing, and a trail cut through the mangrove, before and after](golpe_y_trocha_before_after.png)

## The second round, the same afternoon

What landed after the first pass, photographed the same way (`capture_islands --parajes=…`, `capture_crossing_gameplay --sights`, `--storm` and `--fisherman`, `capture_menus`): the wreck's rooms, the drowned man and the sunken engine, the seven new reef scenes, what floats by on a crossing, the Miami fisherman, lightning at sea, the conch horn and the mirror, and the new screens.

It matches the rest, but for three things, worst first:

1. **Lightning at sea**: a sail struck by a bolt is said to burn and is drawn as torn blue rags, a bolt in the water leaves the water flat, and the sail has no sound at all. *Fixed in `el-palo-arde`.*
2. **The signal mirror**: it calls the fishing boat at noon and no light is seen. The boat it calls is drawn half on the sand, over whoever hails it. *Fixed in `el-espejo-brilla`.*
3. **The Finales page** is a list of names, though every ending has a picture. *Fixed in `las-estampas-guardadas`, with the two settings windows that did not dim what was behind them.*

![a bolt on the sail, before and after](palo_before_after.png)

![the mirror's light and the boat off the beach, before and after](espejo_before_after.png)

![the Finales page, before and after](finales_before_after.png)
