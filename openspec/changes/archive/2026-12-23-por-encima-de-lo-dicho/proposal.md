## Why

About fifty pull requests were merged on 2026-12-22, each green on its own. Two whole runs were then watched shot by shot, one in English and one in Spanish, with 59 more played by the bot. Six things on the screen belonged to nobody:

- "+20 Hambre" was drawn over what the player was saying, and neither could be read. Eating and drinking are when they talk.
- Raw fish read "A veces veneno · A veces veneno". Cooked fish, safe on every shore without a red tide, warned of poison all the time, so cooking it looked useless.
- Under every speech bubble at night ran a strip of sand or sea as bright as by day.
- On a machine drawing fewer than about nine frames a second the player's body squashed, stretched and then vanished for the rest of the run.
- A player already at sea said "Sube la marea. El banco se 'tá achicando por la orilla."
- The line read on the black screen at a landing often left one word alone on its second row.

## What Changes

- The floating changes start over whatever is being said or offered at that spot, and stay on the body when there is no room above.
- A food's line and card name a harm once, and only when it can happen to whoever holds the food now.
- The night leaves the bubble and its tail clear, and nothing beside them.
- The body's spring is worked out in short steps, so a long frame settles it like a short one.
- A tide step on a bar already left is not told.
- The landing's line is laid out in even rows.

## Capabilities

### Modified Capabilities
- `survival-meters`: the change floats keep clear of words.
- `inventory-hud`: a status's risk is said once, and only when it is there.
- `weather-daynight`: the ground beside a bubble's tail is as dark as the rest.
- `art-pass`: the body's bounce on a slow machine.
- `ui-shell`: the last tide's steps for a player at sea; the rows of the landing's line.

## Impact

`change_floats.gd`, `effect_line.gd`, `night_darkness.gd` and its shader, `speech_bubble.gd`, `body_bounce.gd`, `flood_watch.gd`, `screen_fade.gd`. Drawing and words only: nothing is sent, saved or simulated differently, with one player or four.
