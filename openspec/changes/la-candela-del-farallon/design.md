# Design: la-candela-del-farallon

## Context

See proposal.md for why. The pieces this builds on:

- **The rocky key** (`rock_colony`, `la-piedra`; the quarry look `la-cantera`). Its painter (`RockColonyPainter`, layout rule `BIRD_CLIFFS`) lays a band of cliff tops (`Terrain.CLIFF`) two cells deep along the windward (east) coast. The band drops straight into deep water, and no other painter lays cliff. The quarry keeps the same painter. Its routes: the raft and the binoculars swim always, the fishing boat rolled (`route_count` 2–3). The boat's hint says it passes off the stony beach on the lee.
- **The fire** (`recipes/fire.tres`, `scenes/structures/fire.gd`). 3 driftwood and tinder, built at a site in 30 s. It can be built on any land but the mangrove roots, so on the cliff tops too, and never on a tidal cell. While lit it is in the lit fires (`PlayerBody.FIRE_GROUP`), burns its fuel down, is fed when low, is rained out by a squall and is put out by anyone's interact. `WorldEvents.smoke_sources()` lists the lit fires of this session and none of an island being left.
- **The fishing boat** (`routes/fishing_boat.tres`, escape-routes "Signal a fishing boat", "Carriers that may not stop", "A refused route says why").
  - A sighting off the raft site, at its hours: the first hour of the night (20:00–21:00) and the last before dawn (05:00–06:00).
  - Requirements: the hour, and a lit fire within 3 tiles of the hailer (`LIT_FIRE_NEARBY`).
  - `success_chance` 0.6, answered once an in-game hour (`IslandRoutes.carrier_stops`, `ask_key`).
  - `seen_at_launch`: a hail in a patrol's lit cone is seen.
  - A failing fire rule reads "Sin candela al lado no te ven." (`RouteRefusal.FIRE`).
- **The guard's radio** (`la-lancha-de-las-seis`). `CutterTuning.radio_flags` lists run flags. In `Crossing.launch` the host places the cutter on a crossing launched while one is set (not the final crossing) and then clears them. A run flag with a line (`HudText.flag_lines`) is read once on every peer.
- **The posted patrol** (mid islands: 30% a stay). Its smoke rule (`PatrolTriggers.smoke_qualifies`) alerts on a fire by the shore while the boat is in sight: by night, unroofed and within 2 tiles of the sea.
- **Island keepers.** A keeper is furnished by `SandbarIsland.furnish` as a session child at the same path on every peer, the host acting (`DroneKeeper`, `ConcursoKeeper`). Every session child outside `IslandTravel.SESSION_NODES` is freed when the party travels, so a keeper lasts one stay.

## Goals / Non-Goals

**Goals:**

- The doc's cliff fire: the rocky key's one place to signal from, seen for miles by the boat and by the guard.
- A choice with a price the party can read: a sure boat, and the cutter if the fire is left burning into the night.
- Data for every number and word. The beacon's ground, its count, its flag and the boat's sure stop live in resources a later island can reuse.

**Non-Goals:**

- A new fire, recipe or art. The beacon is the plain fire, built in a chosen place.
- A posted patrol drawn to the cliff from out of sight. Its smoke rule already sees a cliff fire on its lap, and a boat that hunts fires from away would be a new patrol behaviour.
- The mirror signal (GAME_DESIGN §7 "Fire or mirror"), which is the fishing boat's own follow-up.
- The fire ants, Yunior's charger and the car battery (other threads), feathers and the radio fragments (the rocky key's next changes).

## Decisions

**D1. A beacon is a lit fire on beacon ground.**
- A beacon is any of the session's lit fires (`WorldEvents.smoke_sources()`) whose cell's ground is listed in `CandelaTuning.beacon_terrains` (`[CLIFF]`).
- Cliff exists only on the rocky key, in both looks. So the rule needs no chain id, and a later island with cliffs gets it for free.
- A smouldering scrub patch joins the lit fires when it flares, but no scrub grows on the rock.
- **Why the plain fire:** players already build it. Where it stands is the decision. A beacon recipe would be a second fire to learn.
- **Why the cliff tops:** the doc's "cliff fire". The cliff band is the key's high windward edge, as far from the boat's beach as the island is wide. Going there to light it is the cost in time.

**D2. The keeper (`CandelaKeeper`, `Candela` in the session).**
- `SandbarIsland.furnish` stands it when the island's ground holds a beacon ground cell: a scan of the built terrain at furnish. Every peer has it, at the same path, and it is freed with the island.
- `beacon_lit()` answers whether a beacon burns now. `CandelaKeeper.lit_on(session)` answers the same through the session (false with no keeper).
- On the host it counts the guard's seconds (D4). Clients only answer `beacon_lit()`, from the fires they draw. The conditions that read it are checked on the host.
- **Why per island:** the count is a stay's, and a keeper freed with its island starts the next stay at zero with no reset code. Islands without cliffs get no node.

**D3. The fishing boat sees a beacon from anywhere.**
- New condition kind `BEACON_LIT` (appended after `ITEM_IN_HAND`). `ConditionCheck` asks `CandelaKeeper.lit_on` of the actor's session.
- The boat's fire rule becomes `ANY_OF(LIT_FIRE_NEARBY 3, BEACON_LIT)`. The hour, the 6-tile riders, the sighting and `seen_at_launch` are unchanged.
- New `RouteData.sure_when: Array[ConditionData]`. In `IslandRoutes`, when a route that may not stop has `sure_when` and every one of those holds for the hailer, the carrier stops. The hourly answer is not drawn and the hour is not marked asked. The boat's `sure_when` is `[BEACON_LIT]`.
- `RouteRefusal`: an `ANY_OF` that is not an hour window reads its first part's reason, or "Ahora no se puede." when that part has none. A failing signal still reads "Sin candela al lado no te ven." The Gulf Stream's navigator rule (a background or a skill) has no line for its first part, so it reads as before.
- **Why sure:** "visible for miles" (ISLANDS §5) against "Boat may not stop" (GAME_DESIGN §7). The boat's refusals are the captain not seeing, or not wanting to see, a small fire on a beach. A fire on a cliff over the sea leaves no doubt. A beacon that only met the fire rule would cost a walk across the island and buy nothing.
- **Why "no fire beside you":** the cliffs face the windward sea and the boat comes off the lee beach, a whole island away. The boat sees the beacon over the rock.

**D4. The guard sees it: a count of night seconds.**
- On the host, each physics frame (`advance(delta)`): while the clock's phase is in `seen_phases` (`[NIGHT]`) and a beacon burns, the keeper adds `delta`. When the sum reaches `seen_after_s` (20 s, forty minutes of clock), it sets `seen_flag` (`candela_farallon_vista`) on the run record, once a stay, and emits `seen`.
- One count for all beacons: two at once count once, and a beacon put out keeps what it burned.
- The flag is in `CutterTuning.radio_flags`. The next crossing the party launches meets the cutter, and the launch clears the flag (`la-lancha-de-las-seis` D7). The rocky key is never the journey's last island, so the final-crossing guard does not apply.
- **Why 20 s of night:** the boat's first hour is the first 30 s of the night. A party that lights the beacon at dusk, waits by the beach and hails as the boat shows sails before the guard sees it. A party that lets it burn on, lights it early in the night, or waits for the last hour, is seen. To use the last hour unseen, a fire has to be finished (it lights as it is built) within twenty seconds of the hail. That is a plan players can learn from the hint and the line.
- **Why night only:** the doc's fire is a flame seen for miles in the dark, and the boat comes only at night. By day, the fire's smoke near the shore is the posted patrol's own rule, unchanged.
- **Why the radio flag:** players met it at the lighthouse. One answer, tie down or paddle to the dark side, serves both. A capture's cost lands at sea, where the cliff fire pointed the guard.
- The posted patrol, when there is one, sees a lit cliff fire on its lap by its smoke rule: the cliff tops lie within 2 tiles of the sea and have no roof. Nothing new.

**D5. Data.**
- `CandelaTuning` (`game/resources/candela_tuning.tres`, `CandelaTuning.standard()` loads it):
  - `beacon_terrains` `[CLIFF]`;
  - `seen_phases` `[NIGHT]`;
  - `seen_after_s` 20;
  - `seen_flag` `candela_farallon_vista`.
- The content check reports:
  - no beacon terrain, or one that is water or not land;
  - `seen_after_s` not positive;
  - no seen phase;
  - an empty flag, a flag with no line, or a flag that is not among `CutterTuning.radio_flags`. Without the cutter, the line would promise a cutter that never comes.
- `RouteData.sure_when` is checked as any route condition list, by the existing reference checks.
- **Why a tuning resource:** the numbers and the grounds are content, and tests and a later island can read or override them without a script edit.

**D6. Words.**
- Flag line, in the riders' Cuban speech, its end the dawn patrol's report's own (the same cutter): "Esa candela en el farallón se ve desde Cayo Hueso. Ya la guardia la vio: el guardacostas los va a estar esperando a la salida." / "That fire on the cliff can be seen from Key West. The guard has seen it: the cutter will be waiting when you leave."
- The rocky key's hint for the boat (`chains/rock_colony.tres`), within a route hint's two notice pages (RouteWords.pages_of): "El barco de pesca pasa de noche, temprano y de madrugada, por la playa de piedras. Candela en la orilla, o en el farallón: esa la ve seguro… y la guardia también, si la dejas prendía de noche." / "The fishing boat passes at night, early and before dawn, off the stony beach. A fire on the shore, or on the cliff: that one it sees for sure… and so does the guard, if you leave it burning at night."
- Refusals are unchanged (D3).

**D7. Network and solo.**
- The keeper counts on the host. The flag reaches clients by the run-flag sync, with its line on every peer. Joiners get the flags in the world state.
- A hail is the client's intent and the host's check, as for any route. `BEACON_LIT` is read on the host, from the host's fires.
- The fire is a synced structure, built, fed and put out as ever.
- Solo needs nothing more. One player builds the beacon, walks to the beach and hails. Alone, they can take the boat with no fire beside them.

**D8. Run bot.**
- No new rule. The bot never hails the fishing boat. Its fires stand where it works (`_ground_spot` beside the bot), so a beacon is lit only if it works on the cliffs at night.
- Bands: heading the rocky key (`--heading=rock_colony`), the dawn patrol's tree against this one, the same seeds: careful 12 → 12 of 20, veteran 7 → 7 of 10, four players 7 → 7 of 10, novice 0 → 0 of 10. The shipped journey (the first offer at each fork): careful 12 → 12 of 20, four players 7 → 7 of 10.
- The same run on all 80 seeds, with the same losses by cause (thirst 17, drowning 10, hunger 3, devuelto 2, rock 2, one stalled). 48 rocky key stays, half of them under a minute and 8 over five minutes: no bot fire burned on the cliffs into the night long enough to be seen, since a radioed cutter would have changed that run's crossing. No script error in any log.
- Nothing tuned: the change is a choice for a player, the boat for sure against a cutter if the fire burns on. The heading's careful lane (60%) and the shipped journey's (careful 60%, four players 70%) were over their targets before this change and stay so, for the rebalance noted by the gulls and the dawn patrol.

**D9. References.**
- **Brogue CE**, `Items.c` `aggravateMonsters()`: an alarm alerts every monster within a distance and points them at the spot. **Borrowed:** a signal is also a beacon for the watchers you were hiding from. **Rejected:** at once and to the place. The guard's notice waits for 20 s of night, and its answer comes at sea.
- **Brogue CE**, `Time.c` `currentStealthRange()`: the player is noticed from twice as far in light as in darkness. **Borrowed:** a light in the dark gives you away, so only the night counts.
- **Shattered Pixel Dungeon**, `levels/traps/AlarmTrap.java` `activate()`: every mob is beckoned to the trap's cell. **Rejected:** the guard does not come to the cliff. The key keeps its patrol rules, and the price is the cutter later.
- **DCSS**, `shout.cc` `noisy()`: a loudness at a place alerts the monsters within its range. **Borrowed:** the signal's reach is its point, so the boat sees it from across the island. **Rejected:** a range. The cliff fire reaches the boat and the guard from anywhere, as the doc's "for miles".
- **Don't Starve Together**, *Campfire/DST* and *Fire Pit*: fuel that burns down, rain that puts a fire out, and a fire put out by hand. **Borrowed:** the beacon is that fire, with nothing added.
- **Don't Starve Together**, *Krampus/DST*: a count of the player's misdeeds that, past its mark, brings an adversary. **Borrowed:** a count (seconds of beacon in the dark) that brings the guard. **Rejected:** a hidden count. The hint warns that the guard sees a fire left burning at night, and the line says when it has.

## Risks / Trade-offs

- **A beacon is free with good timing.** Lit at dusk and hailed in the first forty minutes, it is a sure boat and no cutter. → That is the skill the doc's "also to patrols" asks for. The careless (a beacon left burning, the last hour) pay. The fishing boat is rolled on some rocky keys only, and a beacon where no boat comes only brings the guard.
- **The boat seen as the cutter's prey.** A fishing-boat crossing launched with the flag set meets the cutter like any vessel. → As any crossing that closes the coast does today. The crossing plays the cutter for every vessel.
- **A beacon lit in the last hour.** A fire takes 30 s of work to build. → A build site keeps its work, so the site can be worked almost to the end ahead of time and finished, lit, when the hour comes. A fire that is put out cannot be lit again; a party that needs a second hour builds a second fire.
- **The either-or refusal rule.** It changes how every non-window `ANY_OF` reads. → Only the Gulf Stream has one, and its first part has no line, so its refusal reads as before. A unit case pins both.
- **Tests that pin the boat's requirements.** `test_fishing_boat_route_solo` checks the boat's data and its hails. → Its fire scenarios hold unchanged, because a fire beside the hailer meets the either-or rule; the full suite found no pin on the requirement list.
