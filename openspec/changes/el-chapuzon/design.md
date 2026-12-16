## Context

- `docs/ISLANDS.md` §"Set pieces", row 14: "The patrol that stops | Coast | Rodríguez's boat anchors offshore for a full day phase: his crew is swimming. Steal from the boat, or be seen". `CONTENT_MANIFEST.md` plans the id `patrol_stops`. CHARACTERS: Rodríguez "is tired, and he wants his shift to end without anyone dying"; he commands the island's patrol boat (`patrol_boat.tres`, `commander_npc_id` rodriguez, a squad of three `shore_soldier`).
- **What already exists.**
  - **The patrol boat** (`PatrolRoute`, guardacostas-stealth): a clock that runs through HORIZON, LAP (in sight, 4 tiles offshore on `PatrolLoop`'s pose) and AWAY, paused while it alerts. By day its light is off; it spots a swimmer in deep water near it (the water rule, `_watch_water`), smoke (`_watch_smoke`), noise (`_on_noise`), and every launch is seen by day (`LaunchSight._sees`). A spot of a swimmer in deep water is a CHASE (haul, captive aboard); a cause on land docks the boat and lands its squad (`_dock`), else it locks or searches. A squall sends it to port. States are append-only and synced (`Creature.state_id`); `is_in_sight_state` reads LAP or an alert.
  - **Squad looks** (`SquadLook`, `GuardacostasArt.soldier_looks`): soldiers are people of the people pack, composed like players (`LookComposer`), drawn with `PlayerPose`, which has a SWIM pose (lowered, its own rows) and a ripple ring for swimmers.
  - **Set pieces as keepers** (`Humareda`, `Chalupa`, `NeveraDeriva`, `DominoNight`, `Entierro`): furnished by `SandbarIsland` after the creatures, rolled on their own dice (`SetPieceSites.rolled`), fitted by the island's own family (`SetPieceSites.fits_family`, la-humareda), at one path on every peer; lines by RPC, joiners through `CoopSession.join_state_sent`; run flags read by the host at the moment (la-humareda D1). The run bot's tree is paused, so it steps each keeper by hand (`tests/helpers/run_bot.gd` `_step`).
  - **A grab from the water** (`NeveraDerivaGrab`): an Interactable offered to a swimmer within reach, which reports the hold to its keeper; the host gives, or tells the holder why not.
  - **Items**: `flare` (a lifeboat flare: the boat looks where it burns) and `life_vest` (keeps a swimmer afloat with no energy left) exist, both with sources.

## Goals / Non-Goals

**Goals:**
- A day when the island's boat sits still, its crew in the water: a stealth puzzle out at sea (dive close, surface at the stern while the crew swims on the far side, take the gear), solo or in a party.
- Being seen is the cost: the boat comes for whoever the crew saw, with the rules every spot already has.
- Everything from what exists: the boat, its squad's looks, the swim pose, the spot rules, the grab. Only the anchored state, the crew's circles and their sight are new.

**Non-Goals:**
- **Soldiers as creatures in the water.** The squad's creatures are made to walk a search plan ashore; three entities swimming circles would sync positions for nothing a formula cannot give every peer.
- **Rodríguez drawn on the bow**, a chain, or any new art.
- **A launch window.** By day the guard watches the whole sea (`LaunchSight`), and an anchored boat sits in sight; a raft launched while it swims is seen as on any day.
- **Rodríguez remembering the theft.** The dinghy's memory (la-chalupa) stays the one he holds; being seen is this piece's cost.
- **A run-bot rule to steal.**

## Decisions

### D1. Where and how often
The islands whose patrol lands squads, read by the island's own family (`SetPieceSites.fits_family`, families sandbar, coast, mangrove, reef, rocky key: [0, 1, 2, 3, 4]), so the drawn coast cay counts: "Coast" read as la-chalupa D1 reads it. From island 2. One stay in four on its own dice (`SetPieceSites.rolled`, chance 0.25), never at run seed 0, never off the graph. Once a run: the flag `set_piece:patrol_stops:anclada` is read by the host at the moment, never at the furnish. The dinghy is one stay in two and the fire one in five; the anchor sits between them: it needs a morning on the island, which most stays have, and it is a big event.

### D2. The moment
The host checks each step for the first boat of the island (`InformerKeeper.boats_of`, the first by member index) whose data has a squad, that is on its LAP (in sight, not alerting, not in port), with no squad ashore on the island and its dinghy not stolen, while a living player is on the island, in the DAY phase before 14:00 (the day clock's 240 s: at least four hours of the clock, 120 s, are left before dusk). It anchors where it stands. "A full day phase" is then the rest of that day: from the anchor to dusk at 18:00, 120 to 300 s of play. A stay that never has such a moment never sees it. Once a stay.

### D3. The boat at anchor (`PatrolRoute.State.ANCHORED`)
- **Appended** to the states (7), so synced values keep their meaning. It counts as in sight (`is_in_sight_state`) and not as an alert.
- **It holds its place** and its facing; its clock does not run, so it resumes its lap where it stopped, as after an alert. No sweep (a due sweep waits for the lap). No water rule: the crew in the water is the boat's eyes (D5). Its light is off by day as ever.
- **What wakes it**: smoke, noise, a seen launch and its crew's alarm. Each first weighs anchor (`weigh_anchor`: back to LAP at its clock, the crew aboard at once) and then answers exactly as on the lap: `_respond`, `_raise` and `launch_seen` call it. A squall sends it to port as from any state.
- **Cues**: the danger music reads it as the lap's level (a boat in sight); the motor's swell is silent (the engine is off); `PatrolLook` draws the hull in sight, still.
- `anchor()`, `weigh_anchor()`, `anchored()` and `crew_alarm(body)` are the keeper's handles; the brain knows nothing of the crew.

### D4. The crew's circles
The boat's squad (`squad_size`, 3) swims round the anchor point. Swimmer *i* circles at a radius from `crew_radii_tiles` [3.0, 2.5, 2.0], starting at 120° steps, clockwise and counter-clockwise in turn, at `crew_speed_tiles_s` 0.6 along the circle. A circle must lie on water: 24 points round it, each on an in-bounds water cell of the island as built; a circle that does not fit tries the smaller radii in the list, then 1.0, and a swimmer with none stays at the boat's side. The host computes the circles at the anchor and sends them (radius, start angle, direction) with the anchor point, the stern point and the island-clock second the swim began. Each peer places the swimmers from the shared clock (`Chapuzon.swimmer_px(i, clock_s)`), so the circles cost no traffic while they swim and a joiner draws the same crew. The island clock is the climate's day and time of day (`day * DAY_S + time_of_day_s`), which every peer shares.

### D5. The crew sees (host)
Each step while anchored, every living player on the island who is not a captive and not hidden (`stealth_state` VISIBLE: not crouched in cover, not under water) and stands within `crew_sight_tiles` 3.5 of a swimmer is seen. The first seen: the anchor is over (`crew_alarm`: weigh anchor, then `spot(body, &"crew")`), every player on the island reads the swimmer's shout «¡Capitán, hay un individuo en el agua!» (formal Spanish, a soldier's), and the boat answers as to any spot: a swimmer in deep water is chased and hauled aboard; ashore or in the shallows it docks and lands the squad, or locks. 3.5 tiles is short (a swimmer's eyes are at the waterline) and Brogue's idea holds: a fixed reach, none for whoever is out of sight under water.
The geometry is the puzzle: the stern lies 2.5 tiles behind the boat's centre, so at the far side of its circle each swimmer is 4.5 to 5.5 tiles from it, out of sight, and near side within 1; turning at different speeds, the three leave the stern unwatched for a few seconds at a time. A player who dives up to the stern and surfaces in such a moment can hold the theft; a player who surfaces with a swimmer near is seen.

### D6. The theft
`ChapuzonGrab` (an Interactable) stands at the stern point, offered while the boat is anchored and not yet robbed, to a player who can act, is no captive, swims or floats at the surface (SWIM or FLOAT: you climb the gunwale, you cannot do it from under water) and is within `grab_tiles` 1.5 of the stern (the host accepts the same reach). *Registrar la lancha*, 2 s. On the host: the piece's contents (flare 1, life vest 1, `SetPieceData.contents` as the floating cooler's) go into the holder's bag, all or nothing (each `room_for`, then added; with no room for the next, the ones added go back); the run flag `set_piece:patrol_stops:robada`; the grab disabled on every peer; the holder reads «Te llevaste de la lancha una bengala y un chaleco salvavidas.». With no room: «No tienes dónde cargar lo de la lancha.» to the holder only. Being seen is checked on the same steps, so a hold under a swimmer's eyes ends in the chase.

### D7. The end
- **Dusk** (18:00, DUSK_START_S): the crew climbs aboard and the boat weighs anchor; every player on the island reads «La tripulación subió a la lancha y levó el ancla. Se acabó el chapuzón.», or, if the boat was robbed, «Rodríguez cuenta los chalecos... y le falta uno.» Nothing else follows.
- **Any other end** (the alarm, smoke, noise, a launch, a squall): the boat is no longer anchored; the crew is gone from every peer's water with the boat's state. No line of its own (the alert has its cues).
- The keeper goes with the island; leaving it leaves the anchor.

### D8. Words
Spanish first, Cuban narrator, the soldier's shout in formal Spanish. HUD lines `chapuzon_anchor`, `chapuzon_seen`, `chapuzon_taken`, `chapuzon_full`, `chapuzon_over`, `chapuzon_missing`; prompt verb `rob_boat` («Registrar», "Search") and label («la lancha de la guardia», "the guard's boat"). English is a plain translation ("the guard's boat", "Swim time is over"): neither word is slang that must stay Spanish.

### D9. Every peer
- Host → peers in the run: `receive_anchor(boat, at, stern, circles, started_s)`, `receive_robbed()`, `receive_seen()` and `receive_dusk(robbed)`, each peer saying the line it carries; `receive_told(key)` to the holder alone (the theft's line or its refusal). A joiner gets the anchor (if the boat still holds it) and the robbed state with its join state (`receive_state`), no line. The boat is named, and each client finds its own copy under the session's entities by that name.
- Clients draw the crew while the keeper has an anchor and the boat's synced `state_id` reads ANCHORED: the boat's state ends the drawing on every peer with no message.
- A client's hold is completed on the host (the grab reports to the keeper, the host decides).
- The keeper on a client whose link is gone asks nothing of it (the host check reads the connection first, as the dominoes' keeper learned).

### D10. The run bot and the bands
The bot steps the keeper (`run_bot.gd` `_step`, as the fire's and the drone's) and notes an anchor in its event log. It is not taught to steal. A bot walking the beach near the anchor or swimming near it can be seen like a player. Measured on the shipped journey in frozen worktrees against this change's base: frozen `/tmp/entierro_E` (the funeral, a36951b0: this branch's base) against frozen `/tmp/chapuzon_P` (3d47f577), the same seeds and lanes.

| Lane | Before | After | Identical runs |
|---|---|---|---|
| careful (attentive, sight 11), seeds 1–20 | 10/20 | 10/20 | 20 of 20 |
| four players, seeds 1–10 | 4/10 | 4/10 | 10 of 10 |

Every field of the bot's run line is the same but its wall time; losses by cause are unchanged (shark 2, sent back 2, drowning 3, hunger 3, thirst 6). The boat anchored on 9 of the 30 runs (careful seeds 4, 8, 10, 12, 14, 18; four-player seeds 4, 8, 10), each time on the coast cay: 4 anchors lasted to dusk and 5 ended earlier on another cause (a seen launch, smoke, noise or a squall). The crew saw no bot: the bot works the beach and lies low inland, and its swims are short. The risk noted below (the crew's sight reaching the beach) did not show. Nothing tuned.

## References

- Brogue CE, `src/brogue/Time.c`, `currentStealthRange`: a fixed stealth reach (14 in light, halved in darkness or shadow, never below 2) that monsters notice within. Borrowed: the crew notices within a fixed reach (3.5 tiles), and the "invisible" case is the dive.
- Shattered Pixel Dungeon, `actors/mobs/Mob.java`, `Mob.Sleeping.act`: a sleeping mob wakes when the least stealthy hostile in its field of view passes a roll by distance and stealth. Rejected the roll (every peer must agree, and a roll the player cannot see feels unfair); kept "anyone in sight who is not hidden".
- DCSS, `crawl-ref/source/shout.cc`, `check_awaken`: a sleeping monster's chance to notice by the player's stealth. Rejected as a roll; the dozing captain wakes only to the boat's existing noise and smoke rules.
- Don't Starve Together wiki, "Powder Monkey": pirate monkeys board a player's boat while its owners are busy and run off with what lies on deck. Borrowed reversed: the party boards the guard's boat while its crew is busy. "Anchor" (our `docs/REFERENCE_DST.md`): an anchored boat holds its place; nothing taken from its numbers.

## Risks / Trade-offs

- [The crew's sight reaches the beach near the anchor] → a party working that strip can be seen and bring the squad. It is the piece's danger and is told by the anchor's line and the visible swimmers; crouching in cover hides. The bands measure it.
- [Circles that do not fit the water] → smaller radii, then the boat's side; a crew bunched at the side watches the stern all the time, which only makes the theft impossible on that island, never unfair.
- [A new patrol state] → every reader of `state_id` was checked (music, swell, look, horizon band, informer, capture staging); it is appended, so saved values and other states keep their meaning.
