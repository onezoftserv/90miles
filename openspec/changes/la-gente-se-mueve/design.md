## Context

A look is composed at run time from part sheets on one 32×32 frame grid (body, outfit, hair, item). Drawing every new pose for every part (3 bodies, 5 outfits, 17 hairs, belts, bellies) by hand would be hundreds of cells, and every new hair would owe as many again.

## Reference games

- **Shattered Pixel Dungeon** (`sprites/HeroSprite.java`, `updateArmor()`; `sprites/CharSprite.java`, `operate()`, `attack()`, `turnTo()`): the hero has a short animation for each kind of act (idle, run, attack, operate, read) and turns to the cell it acts on before it plays. Borrowed: one "hands at work" gesture for every kind of work, turning to the thing first, and an idle that mostly holds still with an odd frame now and then. Rejected: a sheet per armour tier; our figures are made of layers.
- **Brogue CE** (`IO.c`, `flashCell()`; `Combat.c`, `flashMonster()`) and **DCSS** (`tilemcache.cc`: a figure is stacked from parts at draw time) have no moving figures: they say an act with a flash or a line. Borrowed from DCSS: the figure stacked from parts, so a gesture is laid over any of them. Rejected: the flash as the only sign; four players on one screen need to see who does what.
- **Don't Starve Together** (wiki: Oar, Boat, Emotes): each act has a motion of its own, rowing shows the oar over the side the player faces, and players can wave and cheer. Borrowed: the oar on the side rowed, and that a teammate reads your act from your body. Rejected: skeletal animation and blended motion; ours are whole-pixel frames of the pixel-art grid. An emote wheel is not part of this change.

## Decisions

- **D1. Made from the look, by one recipe.** `tools/art/gestures.txt` says, for each frame, which cell of the look it starts from, how many whole pixels the head, trunk and legs move, and the arms as rows of letters. `gestures.py` turns it into one sheet of arm drawings in key colours and one resource. `GesturePainter` paints them in the look's own skin and shirt when the look is composed. A new part needs nothing.
- **D2. One texture more a look.** The composed template stays as it was, cell for cell, so every rule and test about it holds. Gestures go in a second texture made with the first, cached with it.
- **D3. Which gesture shows.** `BodyGesture` holds the choice and the clock, with no nodes, so it is tested alone. A blow beats a swing, a swing beats a take, a take beats eating and drinking, and all of them beat what the body does steadily (row, work, talk), which beats blinking and looking round. Only an upright body gestures: crouched, in the water or down, its pose says it.
- **D4. From what each peer already has.** The hold, a teammate's shown hold, the crafter, the line over the head, the meters and the swing's message are on every peer today. The only new thing sent is who paddles on which side, inside the play state the host already sends on change. The host's own list decides; a client's is for drawing.
- **D5. The body turns to its work** while the gesture shows, and walks off facing its way as before.
- **D6. The steps keep the body's pace.** The walk plays at 10 frames a second at the normal 4 tiles a second (one stride a tile and a half), slower with a slower body down to 0.4 of it, and running has its own frames: the head ahead, the feet off the ground twice a stride.
- **D7. Frame budget.** The limit of 48 frames a character was set for hand-drawn sheets. Gestures are made, not drawn, and are counted apart: at most 6 a gesture and facing, as for any animation. They cost one small texture a look (about 0.3 MB) and 30 to 45 ms once, when a look is first composed, behind the loading of a run.
- **D8. Heard frames are told.** `PlayerLook.gesture_beat(gesture, frame)` names the frames that make a sound (an oar's catch, a hand on the work, an arm in the water). This change plays none; the sound pass does.
- **D9. Reduced flashes** changes nothing here: no gesture flashes.
- **Solo.** One player sees every gesture on their own body; a miss, an oar and a nap need no second peer.
