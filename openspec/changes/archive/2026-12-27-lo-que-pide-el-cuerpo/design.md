# lo-que-pide-el-cuerpo: design

## Reference games

- **Don't Starve Together** (wiki pages "Hunger", "Sanity", "Overheating", as read for `body-tells`; not opened again): how a character stands says how they are, so a teammate reads it without a HUD. Borrowed already in `body-tells`; this change follows it further, the whole figure instead of marks on top. Rejected: any of its poses, their look and their timing.
- **Shattered Pixel Dungeon** (`CharSprite.State`, `Buff` icons): a state is an icon in a row, or particles over the sprite. Rejected: what hangs over a head is `body_marks.gd`'s, and it is full.
- **Brogue CE, DCSS**: the state is a word on the screen's side. Nothing to borrow for a drawing.

## Decisions

- **D1. Gestures, not marks.** `BodyGesture` already picks one thing a body does with itself and `LookComposer` paints each frame from the look's own layers. A need is one more thing done while standing: `NeedTell.GESTURES` names it, `PlayerLook._step_gesture` asks for it last, after the paddle, the rope, the hands and the bubble. So the skin, shirt, hair and the boy's height come for nothing.
- **D2. Frames move the body, the node does not.** The old marks sank the sprite by 2 or 3 px with its feet. Now the head and trunk go down in the frame and the feet stay on their shadow.
- **D3. Slow.** One frame each 0.32 s, in an order with rests (`BodyGesture.NEED_ORDER`), so a body that stands for minutes breathes and does not twitch. The eyes shut in one frame of each, because a body that does something does not blink by itself.
- **D4. Sweat is water.** Two blue pixels a drop, no outline (`docs/ART_RULES.md`: none on water), a colour of the master palette.
- **D5. Nothing over the head.** The sagging line over a sunk head (low Ánimo) is gone: shoulders and hanging arms say it, and the space over a head belongs to names, bubbles and marks.
- **D6. Both arms full.** With a heavy load in the arms the carrying frames show, as before for every other gesture: a figure has two hands.
- **D7. A trap in the engine.** A packed array written inside a constant `Dictionary` is read back as other memory in Godot 4.7 (a frame number came out as 646853392). Each order is a constant of its own and the dictionary names them; the test walks every frame of every need.
- **D8. Sunstroke sees double.** It was a 5x5 soft blur over the whole picture, the one place in the game where the pixels melted (`docs/ART_RULES.md`: whole pixels, no soft edges), and it came and went in one frame. The line a player says is "Veo doble del calor", so that is what it draws: the picture twice, the second one 3 to 6 px off and drifting slowly, the rows swimming a pixel or two like hot air. Two looks at the screen a pixel instead of twenty-five. The speech bubbles and the crossing's warnings stay clear of it as before, and with "Reducir destellos" on it is double and stands still. The specs go on calling it the sunstroke blur.

## Solo

The one offline player's own body does it the same way; nothing needs a second one.
