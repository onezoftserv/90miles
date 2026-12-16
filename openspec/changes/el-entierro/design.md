## Context

Set piece 13 of `docs/ISLANDS.md`: "The funeral | Any island after a companion dies | Their body washes up; bury it (shovel, a phase, morale +15) or leave it (morale −15, gulls)". The companions' keeper (`scripts/npc/companion_keeper.gd`) already settles every death: one that dies ashore (thirst, hunger, Alfredo's missed doses, Tania drowned in her flight) goes through `_died` and its body lies on its side where it fell, offering nothing (`CompanionBody._draw_alive`); one whose crossing ends with no living rider, or whose broken vessel leaves it nothing to hold on to, goes through `_lost_at_sea` at the next island's load (`island_ready` → `_land`): its record turns `GONE` with fate `DIED` and no body stands anywhere. The luto (`scripts/animo/`) gives a teammate's death its weight, its cross and its rite; a companion's death has none of it. The pieces this change stands on are all there: the entity spawner (every peer and a joiner get what the host spawns, and the host frees it on travel), the tool verbs (a tool in hand changes a hold and wears), `AnimoPlaces.raise_cross` (a cross with an epitaph on every peer, kept for joiners), the island clock on `ClimateState` and `IslandRoutes.route_started`.

## Goals / Non-Goals

**Goals:** the body comes back to the party once per dead companion; burying it is real work in the open that a shovel shortens and any number of players can share; burying lifts the ones who stand by and leaving it weighs on everyone, once; everything is the host's and every peer sees it; a lone player can do all of it.

**Non-Goals:** carrying a body; burial at sea (the shore's rite already casts a flower for anyone carrying a death); a luto mark for a companion; companions speaking at the grave; the gulls drawing a patrol; teaching the run bot.

## Decisions

### D1. One piece, two ways a body comes
The table's "body washes up" is the death at sea, where no body is left: it comes back on the first island the party lands on after it (the death is settled at that island's load, so it is that island). A companion who dies ashore already lies there, and today offers nothing; leaving it out would make the washed-up body buryable and the one at the player's feet not. Both take the same grave, the same reward and the same cost. The set piece has no dice: it stands once for every dead companion (`once_per_run` false), at most three a run (the companions' own cap). The host marks each companion handled with the run flag `set_piece:the_funeral:<id>` the moment its body has a place (or is found to have none), so it never comes twice; a body's island is never revisited for it. Burying adds `<id>_enterrado` (an ending can read it later).

### D2. Where a washed-up body lies
On the shore, in sight of the landing: a `BEACH` cell with a water cell (`SHALLOWS`, `DEEP` or `BRACKISH`) on one of its four sides, not one the tide floods, not roofed, not cluttered (no palm, tide pool, workbench, chest, sign, scenery or standing POI, as the dominoes' camp reads them), not a landing cell, between 6 and 14 tiles from the first landing cell; one of them by the dice `hash([run_seed, journey_index, id, "orilla"])`. With none in that band, the shore cell nearest past it; with none past it, the one farthest from the landing; with none at all (the buoy's steel deck), the body waits for the next island the party lands on. The grave is dug on that same cell (sand).

### D3. Where a grave is dug for a body ashore
The body stays where it fell (a dead `CompanionBody`, unchanged, so every test of a death ashore keeps it). Its grave is the nearest cell, by tile distance then reading order, within 6 tiles of the body's cell whose ground takes a shovel: `BEACH`, `DUNE`, `SCRUB`, `HAMMOCK` or `CASUARINA`, the shovel-oar's pit's own ground (`recipes/hueco.tres`), unroofed and uncluttered. Rock, shingle, roots, reef flat, the cliff and the wreck take none: with no such cell within 6 tiles, nothing stands (the flag is set; leaving it costs nothing, since it could not be buried).

### D4. The grave is an entity
`Sepultura` (`scenes/structures/sepultura.tscn`) is spawned by the host through the session's entity spawner (`CoopSession.spawn_grave`, kind `grave`, payload: the companion's id and whether it draws the figure), so every peer has it at the same path, a joiner gets it with its first sync, and the host frees it with the island's other entities when the party travels. Its synced state is the work dug (`depth`), whether the gulls came (`gulls`) and whether it is closed (`closed`). Its interactable belongs to it; what a use does is the keeper's, on the host.

### D5. "A phase" is the dig
The old table's "a phase" was a unit of time. Jumping the clock a phase would move every meter, the tide and the patrols at once on every peer; the dominoes already spend a night by running it faster. Here the time is the digging, in the open where the body lies: a grave is 12 spadefuls; each is a 2.5 s hold costing 1.5 energy; by hand it digs one, and with a tool that digs (capability `DIG`, the shovel-oar) it digs four and the tool loses a use (a `grave` row in `tool_verbs.tres` whose own hold is the hand's 2.5 s: more a hold, not faster). By hand that is 30 s of holds and 18 energy; with the shovel three holds. The work stays in the ground: a hold broken off, a fright, a night between holds lose nothing already dug, and two players at it dig twice as fast (the solo alternative: one digs it all). A player digs while alive, able to act, on land and not captive, as the pit's dig asks.

### D6. The burial
The twelfth spadeful closes it on the host: every living player within 5 tiles of the grave (the luto's attend radius) gains 15 Ánimo, which the ceiling still caps; `AnimoPlaces.raise_cross` stands a cross on it with an epitaph from the luto's epitaph pool (those name nobody, give no cause and hold no number), carrying the cross aura, and its visit line goes in la libreta like any cross's; the grave stays closed as a mound; the dead companion's body ashore goes (`CompanionKeeper.lay_to_rest`, so its badge goes too); the flag is set; every player on the island reads the burial line with the name. Burying after the gulls came still gives the 15: the gulls lift off.

### D7. Leaving it
"Leave it (morale −15, gulls)" is one loss per body, whichever comes first:
- the gulls come 180 s of the island clock after the body came (counted on the host from `ClimateState.day` and `time_of_day_s`; never at night, when they wait for dawn); every living player on the island loses 15 and reads the gulls' line; the grave draws them circling until it is closed;
- a route that takes the last living players off the island while it is open and the gulls have not come: every living player of the run loses 15 and reads the departure line.
A capture that moves the party (`party_moving`) costs nothing: nobody chose to leave it.

### D8. Words
Four lines in `hud_text.tres`, each with the companion's name filled in on each peer in its own locale: first sight (own screen, within 8 tiles of a washed-up body, once per body), the burial, the gulls and the departure (every player on the island, by an RPC on the keeper, shown through `NoteLabel` like the dominoes' feast). The prompt is «Cavar la tumba de» + the name. None of them jokes; the epitaphs are the luto's.

### D9. The GUT hook
The piece has no dice, but a suite that kills a companion for its own reasons must not meet a grave. `SetPieceSites.allows(id)` answers for a piece with no dice: a pin decides, the GUT hook (`hold_off`) keeps it off, and otherwise it stands. The keeper asks it before placing a body, so every companion test keeps its numbers; this change's tests pin `the_funeral`.

### D10. The run bot and the bands
The bot recruits no companion, so no body ever comes in its runs, and the keeper only reads the companions' records. Measured on the shipped journey in frozen worktrees against this change's base (the dominoes' head, 3954b122), the same seeds: careful (attentive, sight 11) 10 → 10/20 and four players 4 → 4/10, all 30 runs identical (every field of the bot's run line but its wall time); losses by cause unchanged (shark 2, sent back 2, drowning 3, hunger 3, thirst 6). No body came in any run. Nothing tuned.

## References

- Brogue CE, `src/brogue/Combat.c`, `killCreature`: an ally that dies out of the player's sight still tells them ("a sense of loss"). Borrowed in spirit: a companion lost at sea is told again by the shore that gives the body back.
- Shattered Pixel Dungeon, `items/Heap.java`, `Heap.open` (a `TOMB` heap raises wraiths; `REMAINS` and `SKELETON` are bones to search): rejected. A grave here is never a threat and never loot.
- DCSS, `crawl-ref/source/corpse.cc`, `rot_corpses` and `_maybe_rot_corpse`: a body left lying changes with time. Borrowed as the gulls' clock; no rot and nothing eaten.
- Don't Starve Together wiki, "Grave", "Shovel" and "Sanity": graves are a shovel's work and the dead move the mind's meter (there, digging one up costs sanity). Borrowed: the shovel as the grave's tool and Ánimo moving with the choice; rejected: ever digging a grave up. "Skeleton": a dead player's remains stay in the world, which our crosses already do.

## Risks / Trade-offs

- **A shovel is rare.** The ex-soldier's trench shovel and Papo's are the sources; by hand the grave still closes, at 30 s of holds and 18 energy, which is the point of the choice.
- **Sharing a beach with the landing.** 6 tiles keeps the body off the landing cells and inside the first screen; on a small sandbar the band may fall back to the nearest shore cell past 6.
- **Gull timer and the sleeping pace.** The clock runs 6 times faster while everyone sleeps: a party that sleeps the night beside an unburied body meets the gulls at dawn. That is intended.
