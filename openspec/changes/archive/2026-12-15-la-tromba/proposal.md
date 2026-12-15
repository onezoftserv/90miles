# Proposal: la-tromba

## Why

`docs/BESTIARY.md` lists the waterspout among the weather events: "Mid crossings, squalls: a moving column; raft −60 if touched; 20 s warning. Steer perpendicular." A squall today is wind and a hit you brace for; nothing on the sea asks the party to paddle out of a lane early and hard.

## What changes

- A waterspout is a rock beat marked `CrossingBeat.WATERSPOUT` in its `extra` (rocks carried 0 there): it comes down its lane like a rock, but 3 tiles wide (`waterspout_width_tiles`) and takes `waterspout_hit` 60 integrity (times the route's hazard factor) where it meets the vessel. The old wire form still parses; a rock with any other mark is refused.
- It is called `waterspout_warn_s` 20 s ahead on the riders' line with the side it bears down on: "¡Una tromba por la derecha! Remen pa' la izquierda, ¡ya!". Paddling out of its lane (the existing steer) is the counter.
- `CrossingPlan._roll_extras` rolls one, last (every other draw unchanged), only on a crossing that has a squall: `waterspout_chance` 0.5 plus 0.05 a stage.
- Drawn from simple shapes in the master palette (a grey column with a turning spray ring) by `CrossingHazards`.

## Capabilities

### Modified
- `crossing`: "The waterspout".

## Impact

`CrossingBeat` (mark, parse), `CrossingTuning` (5 numbers), `Crossing` (width, hit, call, line), both threat resolvers, `CrossingPlan._roll_extras`, `CrossingHud` (line), `CrossingHazards` (drawing). No new sync: the beat travels in the plan as a four-number beat.
