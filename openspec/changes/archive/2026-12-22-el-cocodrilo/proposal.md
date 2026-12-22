# el-cocodrilo: the ordinary crocodile

## Why

`docs/BESTIARY.md` "Sea crocodile" and two requirements of `creatures-ai` ("Grab and rescue", "Crocodile death roll") describe a crocodile that drags people off. Only the boss, El Viejo, was built, and it has no grab. The mangrove's channels are the one still water of the run and nothing lives in them at night.

## What changes

- **The crocodile** (`resources/creatures/cocodrilo.tres`): one or two on every mangrove key, sunk against the bank of an inland channel or pond, at least 10 tiles from El Viejo's skiff. By night it lunges at whoever stands within 2 tiles (40), drags them a tile a second toward deep water, and death-rolls them if the drag runs its course.
- **The drag** is data on `GrabData` read by the moray's and the boa's brain (`HiddenAmbush`), so no new behaviour is added.
- **Four ways round it alone**: it sleeps by day, it does not notice a crouched player, it stays out of a fire's light, and a thrown crab or fish is eaten first and buys 30 s.
- **A prompt** says how to get free while anything holds you (the boa too).
- **Fixed on the way**: killing or netting the boa while it held someone left that player unable to move until the next island; a client's screen moved a held player by its own keys between two host states.

## Solo

Every number is the same alone. The mash frees a lone player (50% a second), the drag never takes them to 15 health or below, and the four ways round need nobody else. The first lunge can put down a player at 40 health or less, as the moray's bite can.

## Not in this change

Fog: it lunges in fog by day too (`active_weather_ids`, the weather `neblina` of `la-neblina`).
