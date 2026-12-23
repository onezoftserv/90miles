# Design: los-avisos

*Un aviso* is a warning, and also the piece of paper in the letterbox that says you have good news waiting at the post office. This change is both.

## Decisions (each with its reason)

- **D1 One listener for every menu.** `MenuSounds` hooks each button, slider, window and paper as it enters the tree (`SceneTree.node_added`). The other way, a line in each of some thirty screens, is thirty places to forget. A button that is not a plain press says so by its node name in `menu_sounds.tres`.
- **D2 One sound a frame.** A press that opens the map is a press, a highlight and a paper. Only the one that says most is heard, and none when the screen already plays its own (`spoken_for`).
- **D3 The highlight ticks only for a hand.** A screen that opens with its first button lit, or a list that rebuilds, moves the focus by itself. It is heard only within 0.12 s of a key, a stick or the mouse.
- **D4 The menus have their own voices.** The solo pause freezes the run's sounds, and the pause menu is where most presses of a run are. Six voices that are never frozen: a long prize is not cut by the four short ones after it.
- **D5 Warnings wait their turn.** Hunger and tiredness often reach the red together, after a night. Two at once are noise, so they are said 1.4 s apart, the worst first: health, breath, sun, hunger, tiredness.
- **D6 A warning arms again only once things are well.** Low at 25, armed again over 35. A bite of coconut and a minute of work would otherwise ring it all afternoon.
- **D7 A teammate down has no distance.** Every other sound of the world comes from a place and fades. This one is for running, so it is loud wherever they are, and its side says which way.
- **D8 Funny, and never about a death.** The belly gurgles, the thief laughs like a cuíca, the crabs march to a conga and go home on its last bar. A player's death and a friend's are three low bells and three notes of the game's own tune, plain. The owner's rule (2026-12-22): people laugh at their troubles, and nobody laughs at a death.
- **D9 A page that repeats the news keeps quiet.** The libreta writes down most of what goes right as it happens. A page is heard only when nothing else was in the last 0.8 s.
- **D10 News is not history.** A run gone on with, or joined, already has its recipes, friends and wounds. Nothing is news in the first 2 s.
- **D11 Sixteen voices.** People now talk with several notes a second (`la-habladera`), and with 8 voices a warning could be cut by a conversation. A voice that has finished is taken before one still being heard.
- **D12 The prizes are counted by the menus' listener.** The summary brings its prizes out row by row (`el-premio-en-la-mano`), each with the same click. The click is gone from the screen, and the listener plays one note a row, climbing, the big one for an ending or an oficio, and after them the big one again for a higher level.

## Reference games

- **Shattered Pixel Dungeon** (`Hero.java` `damage()`: `Assets.Sounds.HEALTH_WARN` and `HEALTH_CRITICAL`, played as health falls past a step; `Assets.Sounds.LEVELUP`; `BadgeBanner.java`: `Assets.Sounds.BADGE`; `StyledButton.java` `onPointerDown()`: `Assets.Sounds.CLICK` in the button itself): borrowed, a warning at the step and not at every hit, a sound for a level and one for a badge, and every button having its click without its screen knowing. Rejected: one click for everything, since with a gamepad the eyes are on the list and "back" should be told from "yes".
- **Brogue CE** (`Time.c` `handleHealthAlerts()`: an alert over the player as health crosses 40, 25, 10 and 5 percent, only on the way down): borrowed, only on the way down. Rejected: four steps; by ear one is a warning and four are a nag.
- **Dungeon Crawl Stone Soup** (`player.cc`: `Options.hp_warning`, a danger message and an event at a percentage of health; `sound.h`: one named sound for each kind of act, which a player can map to a file): borrowed, that each kind of news has its own id, kept as data.
- **Don't Starve Together** (wiki "Hound/DST": growls that announce a wave and grow louder; wiki "Overheating": a sound with the edge of the screen before the harm): borrowed, that a wave is announced by the voice of what is coming, and that a body warns before it hurts. Rejected: a warning that repeats as it nears. Ours is one sound as they gather and one as they leave the nest, and the line stays on the row.

## Solo

A lone player hears every menu, meter, wound, prize and piece of news, offline, with no second peer. What needs a teammate (one who falls, a seat in the lobby) is never there; in its place is the solo last stand, which beats like a heart until they are up or gone.

## Risks

- **A new button that opens something with its own sound is heard twice.** Only one sound a frame plays, and a named row silences it.
- **Too much good news at once** (a feat, a page and a skill in one blow). The page is dropped; the others are short, and rare enough to earn it.

## What the second reading changed (2026-12-22)

- **The death that ends a run was never heard**: the HUD, and this listener in it, goes in the same call. It is played from `SurvivalMeters.died`, at once. The summary's trombone waits for the bells and then answers them: the sad thing first, then the joke.
- A friend who falls out of hearing is heard from the middle no more: the side is told at any distance.
- The windows ticked twice as their highlight moved: once for themselves and once for the menus. Theirs is gone.
