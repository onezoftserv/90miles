# que-se-lea: a line said at the map's edge can be read

## Why

Whole runs drawn in both languages on main of 2026-12-22 and read label by label showed four faults in the text:

- The camera stops at the map's edge while the player walks on. What they say there was drawn under the meters' window, so the first words of the line were hidden, and more of them with the large text.
- At sea the crossing's bar and its line lie right over the raft, so half of what the player said there was behind them.
- At night the darkness and the night's tint covered what was said. Away from a light the line could hardly be read.
- An island's name kept its capital inside a sentence: "el rumbo se parte: El cayo del arrecife o El cayo de piedra", "Ya saliste pa' El cayo del faro".

## What Changes

- A speech bubble that would lie under a HUD window or past the picture's edge moves aside until it is clear, as far as its tail can stay over its speaker. With no room there it hangs under the speaker.
- The night's tint and darkness leave speech bubbles clear, whoever speaks.
- Inside a sentence an island's name begins with a small letter when it begins with an article, and "pa' el" is said "pa'l".

## Impact

- Specs: `art-pass`, `weather-daynight`, `journey`.
- Code: `game/scenes/ui/speech_bubble.gd`, `game/scenes/ui/rumbo_words.gd`, `game/scripts/light/night_darkness.gd` and its shader. Each peer draws it on its own screen; nothing is sent.
