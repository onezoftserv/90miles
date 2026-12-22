# la-borda: you do not walk off the raft by accident

## Why
Played as a newcomer, I died on the second crossing going to paddle. The paddle is inside the raft's edge, and the edge is one step past it: 0.3 s after "[E] Paddle west" showed, I was in the sea, 10 energy down, with what I held floating away. The line on the screen was "It slipped! Swim for it or climb back.", about the item and not about me. I was dead 14 s later.

## What Changes
- A walk stops at the deck's edge. Going on pushing for 0.8 s steps off, so swimming for something afloat is still a choice.
- The line says you are overboard first, then that the thing floats.

## Impact
- New `deck_edge.gd`; `crossing.gd`, `crossing_tuning`, `overboard_tuning.tres`.
- Specs: crossing.
- What a fall costs, how fast one drowns and every threat stay as they were. `edge_push_s` is a new feel number, not a difficulty one.
