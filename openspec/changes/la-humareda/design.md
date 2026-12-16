## Context

- `docs/ISLANDS.md` §"Set pieces" describes it as "The signal fire someone else lit: a fire on the far point is already drawing a patrol. Put it out or use the distraction." The expansion table lists it as row 4, "Any". `CONTENT_MANIFEST.md` names its id `others_fire`.
- **What already exists.**
  - **Fire.** `Fire` (`scenes/structures/fire.gd`) is the one fire structure. `CoopSession.spawn_structure(recipe, at)` spawns a built structure on every peer, lit, and runs its `on_built` on the host (the fire lights, raises smoke on `WorldEvents` and cheers whoever is near). A lit fire joins the lit fires group; its `lit` and `low` are synced; anyone puts it out with a 2 s hold (`fire_put_out_hold_s`); it burns `burn_s` or the tuning's 360 s, takes driftwood when low and goes out in a squall.
  - **Smoke.** A patrol boat in sight checks the lit fires once a second (`PatrolRoute._watch_smoke`, `PatrolTriggers.smoke_alerts`). By day a fire within 6 tiles of the open sea alerts it; at dawn, dusk and night one within 2 tiles under no roof. Each fire alerts a boat once a lap (`begin_lap` forgets).
  - **The squad.** Smoke always lands the squad when the boat has one and no squad is ashore (`_lands_squad`). The boat docks where it is (`_dock`, keeping `_dock_cause`), the dinghy rows to the nearest land, and the squad searches every lit fire first, then the last known position, then a random walk for `search_duration_s` (180 s, more with the vigilance), and rows back. The boat then resumes its lap.
  - **The informer's call.** `InformerKeeper.hurry(session)` (the living-room raft's wall, `la-balsa-en-la-sala`) brings the patrol sooner: boats that are away come to their horizon now, and an island whose patrol roll left it no boat gets the boats its patrol rule names (`CreatureSpawner.call_patrol`).
  - **The launch watch.** `LaunchSight.seen_in(session, point)` is the one rule for a seen launch. By day every boat on duty sees every launch, wherever it is; at night only its lit cone does. The launch itself (`IslandRoutes`), the prompt's warning (`InteractPrompt`), the objective row and the vigilance's stay clock all read it. It is pure over the boats' synced fields, so the host's check and a client's prompt agree. It must not name a class that names the island (a load cycle: the island preloads the raft, whose routes read the sight), so it reads the creature world by node name.
  - **Set pieces on islands are keepers.** `DroneKeeper` and `ConcursoKeeper` stand where the piece fits (`SetPieceSites.fits`, read against a chain) and its roll holds (`SetPieceSites.rolled`: own dice, never at run seed 0). `NeveraDeriva` is furnished after the creatures. All three tell clients by RPC and joiners through `CoopSession.join_state_sent`. `NoteLabel.show_in` puts a line on this peer's note label.
  - **Families.** Patrol boats spawn by family: the sandbar 1, the coast cay 1 or 2, the mangrove, reef and rocky key 1 or 2 on 30% of the stays (`patrol_boat.tres`). The lighthouse has only the dawn patrol, which passes by and never lands a squad. The storm key, the shipwreck and the last bar have none. Every layout carries `chain_family`, the drawn coast cay included (COAST). `SetPieceSites.fits` lets a chainless (drawn) island hold only an unfiltered piece.

## Goals / Non-Goals

**Goals:**
- A fire someone else lit burns on the far point of a patrolled island, and its smoke brings the guard. The party chooses: run there and put it out before the patrol sees it, or let it burn and use the moment the squad is searching the point to put to sea by day.
- Everything from parts the game has: the fire structure, the smoke rule, the squad, the informer's call and the launch watch. Only the window is new.
- Solo first: one offline player meets it and takes either way alone.

**Non-Goals:**
- **The other balseros.** Nobody is seen lighting it or leaving: no NPC balseros exist yet (set pieces 2, 7 and 15 wait for them).
- **Soldiers putting the fire out**, or a fire spreading.
- **Relighting it.** A fire that is out stays as embers, as any fire does.
- **Enforcing "at most one set piece per island".** No keeper does today; this one rolls on its own dice like the others.
- **A run-bot rule to put it out or to wait for the window.** The bot already launches whenever `LaunchSight` lets it.
- **A map marker or pointer.** The line names the compass point.

## Decisions

### D1. Where and how often
- **Families, not chains.** The piece lists the families whose patrol lands squads: sandbar, coast, mangrove, reef, rocky key ([0, 1, 2, 3, 4]). It is read against the island's own family (`IslandLayoutData.chain_family`) through a new `SetPieceSites.fits_family`, so the drawn coast cay, the most patrolled island of every run, holds it. Its ids and bands are not read. `SetPieceSites.fits` is unchanged, so the drone and the cooler keep their reading. Set pieces 3 and 14 ("Coast") will want the same reading.
- **From island 2** (`min_island` 2): the first island stays as it is for a newcomer. In practice it stands on island 2 (the coast cay), 3 (reef or mangrove) and 4 (reef or rocky key); the lighthouse, the storm key, the shipwreck and the last bar have no squad to draw.
- **20% a stay, once a run.** One draw on the piece's own dice (`SetPieceSites.rolled`), never at run seed 0. A run in which the fire was lit (`set_piece:others_fire:lit`) never lights it again: about half the runs meet it (36% from islands 2 and 3 alone, which always fit; up to 59% on a path whose islands 4 and 5 fit too). Its keeper's existence is read on every peer from the seed, the island's number and its family alone, so every peer's keeper stands at the same path; the flag is read by the host alone, at the moment, and a run that lit it on an earlier island lights nothing more. Rejected: reading the flag at the furnish on every peer. A joiner's flags come in the join state, which may arrive before or after its island is built, so a joiner on the island where it was lit could be left without the keeper that the host's catch-up message is for.

### D2. When and where it is lit
- **A moment, not the landing.** The host lights it at a moment on its own dice, 30 to 90 s after the furnish, counted only while a player is on the island (the drone's rule). Lit at the landing, a boat already in sight would land its squad in the first second, on a party that has not seen the smoke yet. The moment also waits while the weather puts fires out (a squall): the first bot runs lit two fires in a squall that rained them out 5 s later, which read as smoke nobody could have seen and then «se apagó antes de que la vieran» for nothing. A fire already burning when a squall comes in goes out in it as any fire does.
- **The far point** is computed on the host when it is lit, from the island as it stands then: among the cells where a fire may stand (the fire's own placement: land that is not the mangrove's roots, not tidal sand, no site or structure within half a tile), under no roof and within 2 tiles of the open sea (`PatrolTriggers.distance_at`, the smoke rule's own distance), the cell farthest from the nearest of the players on the island and the raft site. 2 tiles is the night's smoke distance, so the fire draws a boat at any hour. Far from the players, nobody sees who lit it; far from the raft, the window covers the launch. A tie goes to the first cell in reading order. With no such cell the fire is not lit and the flag is not set.
- **An ordinary fire.** `spawn_structure(fire recipe, cell)`: lit on every peer, synced, put out with the fire's own hold, fed when low, out in a squall. Its burn is set on the host to 420 s (tuning): long enough for the patrol to come (the draw at 45 s, a 20 s horizon) and for one squad's search, short enough that it does not keep calling squads all stay. Nothing else of the fire changes.
- **The line names a compass point** from the reader's place (the larger of the two offsets; north is up the screen), not a marker: four full lines in HUD text keep each language's word order.

### D3. It draws the patrol
- **The smoke rule answers it as it stands.** A boat in sight docks for it within a second, by day and by night.
- **The draw at 45 s.** If it still burns 45 s after it was lit and no boat has docked for it, the host calls `InformerKeeper.hurry`: away boats come to their horizon now, and an island with no boat gets its patrol rule's boats. Without it a mid island with no boat (70% of them) would hold a fire nobody comes to, and a coast cay's boat could take three minutes. 45 s is the party's time to decide and run: at 4 tiles a second the far side of a 64-tile island is 15 s away, and the hold is 2 s. Called boats stay for the rest of the stay, as the informer's do: the smoke brought the guard here.
- **Gone unseen.** A fire that goes out before any boat docked for it reads «La candela de la punta se apagó antes de que la vieran.» once. Put out, rained out or burnt down: the host cannot tell them apart and the line is true of each.

### D4. The window
- **Only for a dock for this fire.** `PatrolRoute` now keeps the point it docked for (`dock_point_px`) beside the cause it already kept (`dock_cause`). The keeper's window is open while some boat of the island has its squad out (`squad_ashore`: rowing in, ashore or rowing out) with cause `smoke` and its dock point on this fire. A squad out for the player's own fire, a spot, a launch, a sweep or a flare opens nothing.
- **Every boat, past 12 tiles.** `LaunchSight.seen_in` asks the keeper (by node name: `Humareda`, method `hides_launch(point)`) before any boat. While the window is open, a launch more than 12 tiles from the fire is seen by none of the island's boats, at any hour. All eyes are on the smoke: a coast cay with two boats would otherwise leave the second boat watching, and the prompt's warning would read as broken. 12 tiles keeps a launch beside the fire, under the soldiers' noses, as seen as ever.
- **It holds once docked, whatever the fire.** The squad came for the smoke and searches the point whether the party puts the fire out or not; the window ends with the dinghy back aboard. Putting the fire out pays only before a boat docks.
- **The soldiers are not blinded,** unlike a flare's boat (bengala). They are the window's risk: after the fires they search the last known position and walk at random.
- **Again on the next lap.** A fire still burning after the squad has gone is smoke again on the boat's next lap (`begin_lap`), as any fire is. A new dock for it opens a new window with its lines. 420 s of burning makes that one more visit at most.
- **Lines.** When the window opens, «La guardia viene a registrar la candela. Mientras buscan allá, nadie mira el mar.»; when it closes, «La guardia volvió a la lancha: ya miran el mar otra vez.» Every player on the island reads them.

### D5. On every peer
- **The keeper** (`Humareda`, a session child named `Humareda`) stands on every peer from the same roll. The host lights the fire (the structure spawns on every peer by itself), then sends each client in the run `receive_lit(point)`, `receive_busy(on)` and `receive_unseen()`. A joiner gets `receive_state(point, busy, unseen)` after its join state, and reads no line. `hides_launch` reads the point and the busy state, so a client's prompt agrees with the host's check.
- **A client's put-out** is its body's hold on the fire, decided on the host as for any fire.
- **Solo:** nothing is sent.

### D6. The run bot and the bands
The bot is not taught the piece. It launches when `LaunchSight` lets it, so it takes a window when its raft is ready and it is beside it, and the squads that come may catch it. Its tree is paused and it steps each island system by hand, so it steps the keeper as it steps the drone and the contest, and burns the keeper's fire down with its own fires (a first measure without that step stood the keeper on the bot's islands but never lit it: every run the same as main's).

Measured (shipped journey, main 840aa7ca against this change on the same seeds, `--events` for the fire):

| Lane | Main | This change | Band |
|---|---|---|---|
| Careful, 1 player, seeds 1–20 | 10/20 (50%) | 10/20 (50%) | 35–55% |
| Four players, seeds 1–10 | 5/10 (50%) | 4/10 (40%) | 35–55% |

The fire was lit on 9 of the 30 runs (four on the coast cay, three on the mangrove, two on the reef): careful seeds 6, 9, 11, 15, 16 and 19 and four-player seeds 5, 6 and 9. The 21 runs that never met it are identical, and so are 2 of the 9 (careful 15, four 6). In 5 of the 9 the party left the island while a squad searched the fire. Boats came three ways: already on their lap (docked within a second of the lighting), brought to the horizon by the draw at 45 s (docked 20 s later), or called by it to an island with none. Every careful run ends the same way. One four-player win became a loss: on seed 5 the party left the reef 8 s later than on main, in the window, and the run that followed was seen launching from the last bar 2,000 s on and sent back. Nothing tuned. A first rerun with the bot stepping the keeper also lit two fires in a squall that rained them out 5 s later; the moment now waits out a squall (D2). The bands are measured on the shipped journey, main against the change, on the same seeds, with the runs that met the fire listed.

## References

- **Brogue CE** (`src/brogue/Architect.c`, `buildAMachine`; `blueprintCatalog`): the set piece as a machine laid on a level. Borrowed: a situation with its own roll and place. `src/brogue/Items.c`, `aggravateMonsters`: an alarm resets the scent map so every monster in reach heads for the alarm's point, away from the player. Borrowed: something else's signal pulls the hunters to a point, and the player uses the time. Rejected: it waking every monster on the map.
- **Shattered Pixel Dungeon** (`items/bombs/Noisemaker.java`, `NoisemakerFuse.act`, `Mob.beckon`): a lure that keeps calling every mob to its cell until it is set off. Borrowed: the lure lasts while its source does, and the hunters come to it, not to you. `levels/traps/AlarmTrap.java`, `activate`: one call that beckons every mob to a place. Rejected: a lure the player places; here it is someone else's, and the player's choice is to stop it or use it.
- **DCSS** (`crawl-ref/source/shout.cc`, `noisy`): a noise at a place sends the monsters that hear it to investigate that place. Borrowed: the investigation goes to the source, so being far from it is the safety. Rejected: loudness falling off with distance; the guard's window is a plain radius.
- **Don't Starve Together** (wiki "Wildfires"): a fire you did not light, put out by hand before it does harm. Borrowed: stopping it is a short hold if you get there in time. Rejected: spreading fire (`docs/REFERENCE_DST.md`, a co-op griefing risk). Wiki "Hound/DST": hounds can be led into a pig village or tentacles, so someone else takes their attention. Borrowed: let the danger spend itself elsewhere while you do what you came for.

## Risks / Trade-offs

- **A day launch in the window** weakens the rule that by day the guard sees every launch. It is bounded: once a run at most, about half the runs, only while a squad that came for this fire is out (about four minutes), only more than 12 tiles from it, and only with a raft ready. The bands are measured.
- **The squad itself is a danger** the party did not ask for on about half the runs, unless it puts the fire out. That is the choice.
- **Called boats stay** on a mid island that had none: the stay gets harder for the rest of the visit, as the informer's call does.
- **Two set pieces on one island** (the fire and the cooler on a reef) can happen, as the drone and the apagón already can on the resort.
- **`LaunchSight` reads the keeper by node name**, the way it reads the creature world, to keep the load cycle closed. A test pins both the hidden and the seen case.
