## Why

The game tells a player most things in small bars and one row of text, and says almost none of it aloud. Hunger, health and tiredness reach the red in silence; only thirst has a sound. A teammate who falls behind a rock is a name that changed on a list. The crabs that gather for the night raid sound like a compass. The good news is as quiet: a recipe learned, a favour done, a friend who joins, El Tigre driven off with a stick. And the menus have no sound at all: sixty buttons, a map that unfolds, a friend who sits down in the lobby, the start of the trip.

## What Changes

- **Menus are heard**: the highlight, a press, a switch, a slider, going back, the map unfolding and folding, a page, a window of choices, the run menu, a friend who sits down or leaves in the lobby, and a conch and bongos as the trip begins. One listener hooks them all, so a new screen has its sounds the day it is made, and the menus are heard over a paused run.
- **Trouble is heard before it is read**: hunger, health and tiredness reaching the red, sunstroke, no breath left in the water, bleeding, a bad belly, a theft; falling, the seconds of a last stand, dying, getting up; and a teammate falling, wherever they are.
- **What is coming**: the crabs gather in a conga of claws and leave with its last bar, a small bell says night is near, and a dead friend's gust, which already asked for a sound, has one.
- **What goes right is heard**: a skill, a recipe, a new animal, a way off, a page of the libreta, a favour, a friend who joins, a feat, a promise made and kept, and a street parade for a boss.
- **The prizes of a run are counted out loud** on the summary as each comes out, each a little higher, with a bigger one for a new ending, a new oficio and a higher level.
- A mark on the ground is a finger whistle, no longer a menu's tick.
- 45 new sounds, all synthesised here. The game can hold 16 at once (it was 8), and a finished one is reused before one still being heard.

## Impact

- Specs: `audio`.
- Code: `game/scripts/audio/menu_sounds.gd` (one under the shell), `alarm_sounds.gd` (one a peer beside `HandSounds`) and their numbers; `AudioManager.play_ui` and its voices; three signals on the hold panel and one on the session (`feat_heard`); the raid warning's end; the promise's, the raid's and the mark's sound ids; the bank, the mix and `tools/audio/sounds.json`. Nothing in the simulation changes.
