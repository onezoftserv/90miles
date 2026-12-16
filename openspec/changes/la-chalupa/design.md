## Context

- `docs/ISLANDS.md` §"Set pieces" describes it as "a guardacostas dinghy left unattended on the beach while the squad searches. Steal it (escape route, but Rodríguez remembers)." The expansion table lists it as row 3, "Coast". `CONTENT_MANIFEST.md` names its id `patrol_dinghy`; `ITEMS.md` lists "Patrol logbook page | Patrol dinghy | HW".
- **What already exists.**
  - **The squad and its dinghy** (`PatrolRoute`). An alert on land, smoke, a seen launch or the vigilance's sweep docks a boat that has a squad (`_lands_squad`, `_try_sweep`). Its dinghy rows to the landing cell (`Creature.landing`, `dinghy_t`, `squad_state`, synced at 10 Hz), three soldiers step ashore and search by the boat's `SquadPlan`; when the plan says so they walk back (`_leaving`, the LEAVE call), the dinghy rows out with its captives (`_row_out`, `rowed_out`) and the boat resumes its lap (`_squad_gone`). Captives are led to the dinghy and sit in it on the landing cell (`seat`, `seated`). Nobody guards the dinghy: every soldier searches. `SquadLook` draws the dinghy (`DinghyLook`) on every peer from the boat's synced fields.
  - **Freeing a captive** (`FreeHandle`): a teammate's 1 s hold, offered on every peer only while no shore soldier (the `shore_soldiers` group, synced positions) stands within the boat's `free_guard_radius_tiles` (3) of the captive; a soldier coming back disables it, which stops a hold under way. `CaptureRules.release` frees.
  - **Routes granted mid-stay** (`IslandRoutes.grant`, las-nasas): a route offered from then on, already found, its SIGHTING carrier on the free shore water cell nearest a given cell; clients hear `receive_grant`, joiners get it in `send_progress`. A carrier that "leaves with its riders" (a tended one, or one a named skipper carries) has a `gone` state the host shares (`share_care`, `receive_care`) and `_depart` sets for everyone once its riders leave. `RouteSighting` is the carrier: its look is `RouteSightingLook` from `SightingArt` (a BOAT draws the fishing boat).
  - **Starting a route** (`IslandRoutes.start_for`): requirements, the launch watch when `seen_at_launch`, riders (`RouteLauncher.riders`: living, standing players within the boarding radius, the sender first; FIXED capacity keeps the nearest), the start effects on the sender (`on_start_effects`), then `_send_off` and `route_started`. A BOAT route never keeps its vessel: the raft stays.
  - **The capture scene** (`beat_la_captura`): dialogue states by name and priority with conditions. `open` (Marisol 10, a second capture 3/2, plural 1, default), `act`, `plea` (the letter 3, Médico 2, Maestro 1), `outcome` (the plea's release 3 when a Maestro or Médico with morale ≥ 60 stands; the second acta 2; the almendrón 1; the return 0). The letter's states play only when the plea would not release (`Cond_trato_no_plea`).
  - **Set pieces as keepers** (`Humareda`, `NeveraDeriva`, `DroneKeeper`): furnished in `SandbarIsland` after the creatures, rolled on their own dice (`SetPieceSites.rolled`), standing on every peer at one path, telling clients by RPC and joiners through `CoopSession.join_state_sent`. la-humareda added `SetPieceSites.fits_family` for the families whose patrol lands squads; set pieces 3 and 14 ("Coast") were to use the same reading.
  - **Run flags with lines** (`HudText.flag_lines`, `CoopSession.run_flag_set_live`): a flag set during play shows its line on every peer's note label.
  - **Found texts** (`TextData`, el-diario-y-el-sobre): items read from the bag through their READ use; presentation LOGBOOK exists and no text uses it.

## Goals / Non-Goals

**Goals:**
- While a squad searches inland, its beached dinghy is a way off the island, under the patrol's nose, for whoever dares: solo or any part of the party.
- It costs something real: the raft stays behind, and Rodríguez remembers it at any later capture of the run.
- Everything from parts the game has: the squad, the granted route and its carrier, the capture scene's states, the run flags. Only the boat without a dinghy and the carrier's guard are new rules.

**Non-Goals:**
- **Soldiers who guard the dinghy**, or a squad that splits to watch it. The soldiers' own sight is the danger; a 4-tile guard radius stands in for "they are right there".
- **Keeping the dinghy** as the party's vessel on the next island (no BOAT route beaches its boat), or relaunching it.
- **The cutter radioed for the dinghy** on the crossing it starts. Rejected: with the raft left behind and the plea gone, a cutter on that very crossing makes the theft a trap. "Remembers" is the later capture.
- **A run-bot rule to steal it.** The bot launches only its raft.
- **A map marker.** The line names the compass point.
- **Captives on other launches.** The riders' rule is not changed here; the dinghy frees its captive riders because they were sitting in it.

## Decisions

### D1. Where and how often
- **Where a squad can land.** The families whose patrol lands squads (sandbar, coast, mangrove, reef, rocky key: [0, 1, 2, 3, 4]), read by the island's own family (`SetPieceSites.fits_family`), so the drawn coast cay, the most patrolled island, holds it. "Coast" in the table is read as "where the coast guard lands", the islands near Cuba; the lighthouse (its dawn patrol never lands), the storm key, the shipwreck and the last bar have no squad. From island 2: the first island stays as it is.
- **One stay in two, once a run.** Its own dice (`SetPieceSites.rolled`), never at run seed 0. The piece only matters when a squad lands and walks off, which is not every stay, so the chance is higher than the fire's 0.2. A run that stole one never meets it again: the guard does not leave a dinghy alone twice (the flag is read by the host at the moment, never at the furnish: a joiner's flags can come before its island is built, la-humareda D1).

### D2. The dinghy left alone
- **The host checks every step** the island's boats (the creature world's watch): the first boat whose squad is ASHORE, not leaving, its dinghy not stolen, with every living soldier of its squad more than 10 tiles (tuning) from the landing cell, while a player is on the island. 10 tiles is beyond a soldier's night sight (6) and near its day sight (8): they have gone off to search. Checked from the squad's landing on, so the first seconds, when the soldiers step out beside the dinghy, never offer it.
- **It grants the route** (`IslandRoutes.grant(chalupa, "", landing)`), and every player on the island reads where the dinghy lies by the compass point from their own place (la-humareda's `lit_line` reading): «La guardia dejó su chalupa sola en la orilla del norte. Con los remos puestos.» "Con los remos puestos" is the hint that it is a way off.
- **It goes when they come back for it.** When that boat's squad heads back (`squad_leaving`), is rowing out or is no longer out, or the boat is gone, before a theft, the host takes the carrier away on every peer (`share_care` with `gone`) and players on the island read «La guardia vuelve a su chalupa.» once.
- **Once a stay.** The keeper offers at most one dinghy a stay; a later squad leaves nothing to take. A granted route stays in `offered` with its carrier gone, as the family boat's does after the hurricane.

### D3. The route and its carrier
- **A SIGHTING route** (`routes/chalupa.tres`): granted with no NPC, already found. Its carrier floats on the free shore water cell nearest the landing (the grant's own rule), so the prompt sits at the water's edge beside the beached dinghy.
- **Drawn by the squad's look.** `SightingArt` gains a list of routes whose carrier another look draws (`drawn_elsewhere`); `animation_for_route` answers none for them, so the carrier shows nothing and the one dinghy on the beach is the squad's `DinghyLook`. Rejected: drawing the dinghy at the carrier and hiding the squad's (two systems drawing one boat).
- **Guarded within 4 tiles** (`RouteData.guard_radius_tiles`): `RouteSighting` is disabled on every peer while a member of `FreeHandle.SOLDIER_GROUP` stands within that radius of it (the captive handle's own reading), so a soldier coming back stops a hold, the prompt goes on every screen, and the host's use reads the same. The host's start check reads it too (`IslandRoutes.carrier_ready`): a start request names only the route, so a client's request while a soldier stands by is refused as its hold would be. 0 on every other route.
- **Its going is shared** (`RouteData.carrier_leaves`): `IslandRoutes.leaves_with_riders` is true for such a route, so the host's `share_care(gone)` reaches clients and joiners, and `_depart` marks it gone for everyone once its riders leave. False on every other route, so nothing else changes.
- **The launch:** no requirement; `seen_at_launch` false (the docked boat watches its squad; by day every boat sees every launch, which would make the piece unplayable by day); FIXED capacity 4 within 5 tiles (a squad of three and a captive came in it). A rowed boat: integrity 120, 75–90 s and sharks ×0.75, as the lighthouse keeper's rowboat (`bote_remos`); threats and squalls as they come; not beached on arrival. Its prompt: *Robar la chalupa de la guardia*.

### D4. The theft
- **The start effects** (`on_start_effects`, applied on the host to the sender once the route is sure to leave): SET_FLAG `set_piece:patrol_dinghy:robada` (its flag line on every screen: «Se llevaron la chalupa de la guardia. Rodríguez no se va a olvidar de esto.», true for the thieves and for anyone left behind), GIVE_ITEM `bitacora_guardia` to the thief (nothing when it does not fit: the page was in the dinghy).
- **Captives aboard go free.** The keeper listens to the routes' `route_started`: every rider of the dinghy who is still a captive is released (`CaptureRules.release`). Riders are standing players, so a captive who is down stays seated and the squad takes them at its row-out, as any captive left.
- **The boat is told** (`PatrolRoute.lose_dinghy`, D5).

### D5. The boat without its dinghy
- `Creature.dinghy_stolen` (synced with the squad's fields): no peer draws that dinghy (`SquadLook`: `out` is false).
- The squad, if not already leaving, heads back now (`_leaving`, the LEAVE call). Back at the landing, `_row_out` as ever (soldiers off the island, `rowed_out` with whoever still sits there), then straight to `_squad_gone` with no row: they swim to the boat, off screen as the rowing soldiers are. The boat resumes its lap.
- **No second landing that stay.** `_lands_squad` and `_try_sweep` refuse for a boat whose dinghy was stolen: it still alerts, lights, chases at sea and reports; it lands nobody. A new island's boats are new creatures, so it holds for the stay only.

### D6. Rodríguez remembers
The capture scene gains two states and two small edits, all data:
- **`open`, priority 5** (below Marisol's 10, above a second capture's 3): the flag holds. Rodríguez: «¿Tú no eres el de la chalupa? Esa chalupa 'taba a mi nombre. Todavía 'toy llenando el informe.» (plural «¿Ustedes no son los de la chalupa?...»), then the act's formal note «Se hace constar la sustracción de una embarcación auxiliar propiedad del Estado.». Then `act` as ever.
- **The plea's release** (`outcome` 3) also needs the flag unset: the unset flag goes inside the release's own plea check (any standing player who is a Maestro or Médico with morale ≥ 60, and no dinghy stolen), so the letter's states, which wait on that same check negated, keep reading the same parts. The dinghy's refusal reads a copy of the check without it.
- **`outcome`, priority 4**: the flag holds, the plea's check passes, no second acta on this visit and no almendrón aboard. «Muy bonito to' lo que dices, pero la chalupa no me la devuelve nadie. Pa'trás, pa'l cayo de antes.» (plural «...lo que dicen...»), in place of the return's apologetic lines, then the return's port line, its formal act and its effects (the return to the previous island, `captura_previa`, the confiscation). With a second acta the staying outcome (2) still plays; with the almendrón the car variant (1).
- **The letter** (`Cond_trato_no_plea`): "the plea would not release" now reads "not (a Maestro or Médico with morale ≥ 60, and no dinghy stolen)", so a party whose plea the dinghy spoiled can still be let go for Caridad's letter. Without the theft nothing changes.
- Rejected: the flag also bringing the cutter or raising the next island's vigilance (Non-Goals); a hidden grudge score (DST's naughtiness: the flag's line says it at once).

### D7. On every peer
- The keeper (`Chalupa`, session child named `Chalupa`) stands on every peer from the same roll. The host sends each client in the run `receive_alone(landing)` (the line, each from its own place) and `receive_back()`; a joiner, or a player back after its join state, gets `receive_state(landing, back)` with no line. The grant, the carrier's going and the departure travel on the routes' own messages, the boat's `dinghy_stolen` on its synchronizer. A client's theft is its own interaction, decided on the host. Messages not from the host are ignored.
- **Solo:** nothing is sent; the one player reads, takes and is remembered alone.

### D8. The run bot and the bands
The bot is not taught to steal it (it launches only its raft). Its tree is paused and it steps each island system by hand (la-humareda D6), so it steps the keeper and notes each change of its state (`chalupa left 1 back 0 stolen 0 at <cell>`, then `back 1` when the squad comes back for it): how often a run meets the dinghy left alone. With no theft the keeper changes nothing a run reads but an offered route and a carrier nobody uses, so the bands are expected unchanged; they are measured, main against this, on the shipped journey. Measured (main dc99cd31 against this, the same seeds, careful = attentive with sight 11): careful 10 → 10/20 and four players 4 → 4/10, all 30 runs identical line for line; the dinghy was left alone on 4 runs (careful seed 10; four-player seeds 7, 9 and 10) and offered for 49 to 208 s before its squad came back for it. Nothing tuned.

## References

- **Brogue CE** (`src/brogue/Architect.c`, `buildAMachine`; `blueprintCatalog`): the set piece as a machine with its own roll. `src/brogue/Movement.c`, `freeCaptive`: a captive freed by the player's act becomes free on the spot. Borrowed: whoever sits in the dinghy is freed by its theft. Rejected: the captive becoming an ally.
- **Shattered Pixel Dungeon** (`actors/mobs/Mob.java`, `Wandering` and `Hunting`): a mob hunting a target leaves its post and does not come back for it until it gives up. Borrowed: the dinghy is left behind because the squad is hunting. `actors/mobs/Thief.java`, `steal`: a thief grabs and runs. Borrowed the other way round: the player grabs and rows; rejected: chasing the thief down to get it back.
- **DCSS** (`crawl-ref/source/mon-behv.cc`, `foe_memory`): a monster keeps after a foe for a while after losing it. Borrowed: the guard's memory of the party. Rejected: memory that fades; Rodríguez's lasts the run.
- **Don't Starve Together** (wiki "Krampus/DST"): an act against harmless creatures is counted and comes back to the player later. Borrowed: a deed with a later price. Rejected: the hidden score (`docs/REFERENCE_DST.md` rejects it: invisible punishment); here the flag's line says it at once and the price is one named scene. Wiki "Boat": a boat is a thing on the water players board together. Borrowed: whoever stands within reach boards.

## Risks / Trade-offs

- **Too easy a way off.** A squad on smoke (the party's or la-humareda's) walks far, so the dinghy is often there to take; the raft left behind and the plea lost are its price. If it reads as free, the chance or the alone distance are data.
- **The raft left behind.** A party with a raft half built gives it up; the next island starts its raft from nothing, as after any boat. That is the intended cost.
- **Soldiers vanishing at the landing.** With no dinghy they leave from the landing as rowing soldiers do, without a boat drawn under them; only a player left behind sees it.
- **Dialogue priorities.** Four outcome states now share one scene; the tests read every combination named in the spec (theft with and without a pleader, the letter, a second acta, the almendrón).
