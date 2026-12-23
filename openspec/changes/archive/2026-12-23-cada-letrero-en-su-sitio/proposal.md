## Why

Five more places where one piece of writing lay on another, or broke badly, seen in a whole run read picture by picture on a main with fifty merges in it:

- A note about the island just left ("The guard is coming to search the fire...") takes two rows and lay over the crossing's strip. One of three rows would cover the line that calls the next danger.
- "-20 Morale" and "+5 Morale" were written across the crossing's own line.
- The yellow arrow to the raft was drawn over the first row of what the player was saying.
- "The gull crapped on me! ...Well, they say it's good / luck.": a last row of one word, because the count of the rows took the space before "..." for a place to break and the letters never break there.

## What Changes

- At sea the strip and its line stand under a note while one is up.
- A number over a body keeps clear of the HUD's windows as it does of speech; with no room over the head it rises from under the feet.
- The raft's arrow waits while it would touch the player's own words.
- A word that opens with a full stop, a comma or a closing mark goes with the word before it when rows are counted.

## Capabilities

### Modified Capabilities
- `crossing`: "Crossing HUD and telegraphs".
- `survival-meters`: "Change floats over the body".
- `ui-shell`: "When the raft-site arrow hides", "Windows as wide as their words".

## Impact

`crossing_hud.gd`, `change_floats.gd`, `run_hud.gd`, `hud_style.gd`. Drawing only; nothing on the wire.
