# Design: wreck-repair

## Shape

A tended carrier like the turtle, with several steps instead of one feeding, and the parts laid on the island so a rolled wreck can always be finished. Depends on `turtle-route` (care, `RouteSighting` stages) and `tarp-sail` (built just before; no code dependency).

## Decisions

1. Decided: **a SIGHTING carrier, not a build site**, because a `BuildSite` needs a structure scene per recipe (art, which another agent owns) and a placement cell the generator does not make, while the sighting is already at the same path on every peer, in the water by the beach, and its care already syncs.
2. Decided: **care steps as data** (`CareStepData` items/count/prompt), because CLAUDE.md asks for data, not code, and "nails, resin, oars or fuel" is three kinds and an OR. The units-given counter stays one int on the wire: no new RPC, no joiner change.
3. Decided: **bail first (10 s hold)**, reusing the free stage, because a half-sunk hull is the obvious first job and the hold gives a solo player something that is not an item hunt.
4. Decided: **4 nails, 2 resin, 1 oar or fuel**: four nails is the clavazón's count (the same stack of the coast post's nails fits either), two resin seals a hull, and the oar (`shovel_oar`) or the fuel drum (`bidon`) is the drive. The first listed item the user carries is taken, so an oar is spent before the drum (the drum also lights the chismosa).
5. Decided: **the island lays the parts** (`island_finds`: 4 nails, 2 resin, 1 drum), because resin is laid nowhere and the route must be winnable alone on any reef that rolls it; "quest-heavy" is the walk to scattered stacks, at least 10 steps from the landing and 8 apart. Host-only pick-ups in `place_pickups` (never `furnish`), on their own dice, so no hash or other roll moves. Never scaled by party size: the repair asks the same.
6. Decided: **the safest crossing**: integrity 200, threats, sharks and squall damage ×0.5, nobody dumped. Not beached: the launch is borrowed and stays with the next island's owners.
7. Decided: **everyone within 6 tiles**, the fishing boat's radius.
8. Decided: **seen at launch**, because a motor launch leaving by day is as visible as a raft; at night or in a squall it goes.
9. Decided: **gone after one trip**, as every tended carrier.

## Reference games

`reference/` is cloned. Ideas and structure only; nothing copied.

- **Shattered Pixel Dungeon**, `actors/mobs/npcs/Wandmaker.java`, `Wandmaker.Quest.spawnWandmaker`: the quest giver's level is generated with the quest item placed on it. Borrowed: the island that offers the wreck lays its parts. Rejected: a single item behind a guarded room; ours are several stacks on open ground.
- **Shattered Pixel Dungeon**, `actors/mobs/npcs/Blacksmith.java`, `Blacksmith.Quest`: a repair-for-materials exchange in stages. Borrowed: stages that each want their own material. Rejected: the reward choice.
- **Brogue CE**, `src/brogue/Movement.c`, `freeCaptive`: spend time beside something to win it. Borrowed (as for the turtle): the bailing hold.
- **DCSS**: no repair quests; `dgn-shoals.cc` shoreline placement was looked at for where a wreck sits (shallows by land), which our `shore_water_cell` already does.
- **Don't Starve Together**, wiki pages *Boat* (a hull with one health meter, 200 for the standard boat), *Boat Patch*, *Oar*. Borrowed: patching a hull with gathered materials and an oar as the drive. Rejected: DST's kits, numbers and leak timers.

## Risks

- Seven uses plus a walk is the slowest route to start; that is the design ("quest-heavy").
- A layout with too little walkable land lays fewer stacks than asked; the reef's land fraction makes that unlikely, and the raft stays guaranteed.
