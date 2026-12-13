# Design: el-lazo

## Reference study

- **DCSS**, `trigger_trap` and `monster::trap_in_net` (traps.cc): a net trap drops on whoever steps on it, a monster included, and holds it. Borrowed: a net or a noose holds the creature that comes to it. Rejected: the trap as the dungeon's hazard against the player (ours are the player's tools, and nothing in the game sets one for them).
- **Brogue CE**, the `NET_TRAP` tile (Globals.c, `T_IS_DF_TRAP`) sprung in `applyInstantTileEffectsToCreature` (Time.c): stepping on the plate drops the net. Rejected for the same reason; and a creature stepping exactly on one cell is not how our crabs move (they wander, seek food, flee light), so a step-on rule would make a catch a matter of luck the player cannot read.
- **Shattered Pixel Dungeon**, `Trap.trigger` / `GrippingTrap.activate` (levels/traps/): traps fire once and are spent or rearm. Borrowed: a trap is used up by what it catches, not by waiting (our wear per catch).
- **Don't Starve Together** (wiki "Trap", "Bird Trap"): a trap is laid on the ground, a small creature that wanders onto it is caught, the player picks the trap up to collect the catch, and the trap wears out after some catches. Borrowed: lay it on the ground, it catches what lives there, it wears per catch, picking it up is the ordinary pick-up. Rejected: the catch alive in the inventory (our crabs and hutías are loot when caught, as when they are killed) and the bait in the bird trap (the nasa already is our baited trap).
- **la-nasa** (our own): the dawn settles the night; at least 60 s of night; the Pesca luck of whoever set it multiplies the odds. Borrowed whole, so the two traps read the same way.

## Decisions

### D1. Set from the hand, lie as a pick-up
`HandWork` already decides what the item in hand does where the player stands. SET joins it for an item with the `TRAP` capability and a non-empty `trap_catches` (the snare; the net, after its own verbs: a thief in range is a throw, the shallows are a cast, the sand is a set), on BEACH, DUNE or SCRUB (`trap_terrain`: where a stake goes in; not rock, not water). A 1.5 s hold (`trap_set_hold_s`). The host takes the item out of the held slot and lays it where the player stands with `spawn_pickup`, setting its `uses_left` to the uses the item had (a fresh item keeps -1). It is an ordinary pick-up: it reaches every client through the pickup spawner, it shows "Recoger" to anyone, and taking it back gives the same uses. No new scene, no new synced state, no art: the item's own icon on the sand is the set trap. The verb waits behind everything in reach (`IDLE_PRIORITY`), as the cast does, so standing on another pick-up takes that first.

### D2. The keeper counts the night
A `TrapKeeper` (a plain Node, child of the session named TrapKeeper, made on the host the first time a trap is set; never an autoload) holds each set trap: the pick-up, its item, who set it (their Pesca luck at that moment, la-nasa's `bait_luck`), the night it has lain and the creatures that visited it. It steps on the host (`_physics_process`; a test calls `step`). The session's climate gives the phase; the keeper tracks the step from NIGHT to DAWN itself, like the nasa. A trap whose pick-up is gone (taken, or freed with its island) is dropped at the next step.

### D3. What came near that night
Every `trap_scan_s` (1 s) of night, the keeper looks at the session's living creatures once; a creature whose id is in a trap's `trap_catches` and that stands within `trap_reach_tiles` (8) of it is noted on that trap. Only noted creatures can be caught at dawn. So a snare on a beach where the land crabs come out at night can catch one, and a trap on an island (or a stretch of it) where none came near catches nothing; the catch is never invented. The hutía joins the snare's list later (content-batch-4's note) and is then caught where it lives, with no script change. A lit fire is not checked: the crabs keep out of its light, so they are rarely noted by a trap set inside it.

### D4. The dawn
At the step from NIGHT to DAWN, each trap that lay through at least `trap_min_night_s` (60 s) of night and noted a creature rolls once: under `trap_chance` (0.5) times its setter's luck, it caught one of the noted creatures (picked by a second roll in its list's order). Its loot is laid beside the trap with `spawn_pickup`, thrown from the trap (loot-fling) and with the take hold `trap_take_hold_s` (1 s: out of the noose). The trap loses `trap_wear` (1) use; at none left it is freed, the catch stays. Every trap's night and visits then start again, caught or not. The dice are `TrapKeeper.roll` (a test replaces it).

### D5. Practice
The raw crab joins `PracticaTuning.trap_catches` (the lobster's list): a pick-up with a hold whose item is listed is Pesca practice (`TRAP_CATCH`) for whoever takes it, the rule `WorldItem` already has. A crab killed with a weapon drops its loot with no hold, so it stays no practice.

### D6. Host's work, every peer sees it
The hold completes on the host (`HandWork.work`); a client's call does nothing. The set trap and the catch are pick-ups, so the pickup spawner shows them to every client and removes them when they are taken; nothing new is synced. The keeper lives only on the host.

### D7. What the bot does
Nothing: the run bot never holds a snare or a net (it holds nothing, or the jug and the pot while distilling), and it never kills land crabs for practice, so its runs and la-medida's bands do not change.

## Numbers (provisional, all data: `food_tuning.tres`)

| Field | Value | Why |
|---|---|---|
| `trap_terrain` | BEACH, DUNE, SCRUB | where a stake goes in; the crabs' beach first |
| `trap_set_hold_s` | 1.5 | a knot and a stake, between the nasa's bait (1) and a cast (5) |
| `trap_min_night_s` | 60 | the nasa's night |
| `trap_scan_s` | 1 | one look a second is enough for crabs that wander 3 s at a time |
| `trap_reach_tiles` | 8 | about a beach's width round the trap |
| `trap_chance` | 0.5 | half the visited dawns: two snares feed one player a crab a night |
| `trap_take_hold_s` | 1.0 | out of the noose |
| `trap_wear` | 1 | the snare's 10 uses are 10 crabs |

## Risks

- A trap left on an island is lost with it, like anything on the ground: the player must take it back before the launch. Accepted; it is the game's rule for every pick-up.
- Two traps on one beach both catch on a good dawn: a party that crafts several snares eats crab every morning. The snare costs driftwood and rope at a bench and a raw crab is 20 hunger with a chance of a bad stomach until it is cooked, so it does not replace the coconut and the fish.
