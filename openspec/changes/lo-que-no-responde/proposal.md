# lo-que-no-responde

## Why
On the last crossing, played by key and by controller with a raft that broke up, "Espantar Galleguito" stood over the swimmer for more than a minute. Pressing it, tapped or held, did nothing: the galleguito only leaves a head it sits on, and over a swimmer it circles. A lone player in the water, looking for anything to do, had one button on the screen and it was dead. Looking through the code for others like it found the crab nest: with less than 15 energy, three seconds of kicking end in nothing.

## What Changes
- The galleguito is offered only while it sits on somebody's head.
- The nest's prompt says "Sin fuerzas: come o descansa." to a player too tired to kick it.

## Capabilities
### Modified Capabilities
- `creatures-ai`: when the galleguito and the crab nest answer a press.

## Impact
`perch_ride.gd`, `nest.gd`, `creature_brain.gd`, `creature.gd`. Every peer reads it from what is synced already.
