# lo-que-no-responde

## Why
On the last crossing, played by key and by controller with a raft that broke up, "Espantar Galleguito" stood over the swimmer for more than a minute. Pressing it, tapped or held, did nothing: the galleguito only leaves a head it sits on, and over a swimmer it circles. A lone player in the water, looking for anything to do, had one button on the screen and it was dead. Looking through the code for others like it found the crab nest: with less than 15 energy, three seconds of kicking end in nothing.

## What Changes
- The galleguito is offered only while it sits on somebody's head.
- Where the raft sank, two tubes and a rag stay afloat instead of a tube, a plank and a log. The line asks for two pieces of wood, and two pieces of wood lay there that no key could take.
- A swimmer who bleeds, or is spent, read "Si no sangras ni 'tás agotao, ni te mira" as the fin came to bite them. Now: "Huele sangre o cansancio, y tú hueles a eso."
- The nest's prompt says "Sin fuerzas: come o descansa." to a player too tired to kick it.

## Capabilities
### Modified Capabilities
- `creatures-ai`: when the galleguito and the crab nest answer a press.
- `crossing`: what a fin's call says to who it comes for.
- `art-pass`: what stays afloat of a broken raft.

## Impact
`perch_ride.gd`, `nest.gd`, `creature_brain.gd`, `creature.gd`, `crossing_wreck.gd`, `crossing_calls.gd`, `crossing_text.gd` and `.tres`, `scripted_threats.gd`. Every peer reads it from what is synced already.
