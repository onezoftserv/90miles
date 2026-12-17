# Design: la-lancha-de-las-seis

## Context

See proposal.md for why. The pieces this builds on:

- **The patrol boat** (`creatures/patrol_boat.tres`, brain `PatrolRoute`, guardacostas-stealth "Patrol route" and the rest of that spec).
  - Its loop (`PatrolLoop`) runs through deep water 4 tiles outside the island's hull. Its clock goes round a period of `route_period_s` plus 10 s per Experiencia level (`PatrolLoop.period_s`): the horizon warning first, then the lap in sight, then away.
  - In sight, its triggers raise an alert: the spot meter (`PatrolWatch`: a lit, unhidden player for `spot_time_s`), the water rule, smoke, a noise, a flare, a seen launch (`launch_seen`). The alert is a lock, a search, a chase or a docked squad (`_respond`, `_raise`).
  - Its loudhailer (`PatrolLook`) speaks when `alert_serial` moves: an alert line while alerting, else a give-up line.
  - Every reader goes by the boat's fields, never by its id: the horizon chip (`PatrolHorizon`), the motor (`PatrolSwell`), the danger music, Tania's forecast (`PatrolForecast`: `route_period_s`, the synced `route_t` and state), `LaunchSight`, the run bot's cover rule (`_boat_near`).
- **Hiding** (`HiddenRules.is_hidden_on_land`): under a roof, crouched in scrub, in the mangrove. The keeper's house on the lighthouse key is roofed, and the key has scrub inside.
- **Launch in view** (`LaunchSight`): in a phase when a boat's searchlight is off, the boat sees every launch, whatever its loop state ("by day the guard sees the whole sea"). With its light on, it sees only the launches its lit cone covers. A seen launch is refused (`IslandRoutes`) and is a spot.
- **The cutter** (`CutterTuning.acts`, `CutterPass.applied` in `Crossing.launch`, crossing "The cutter closes the coast", "sweep", "chase and ram"). The host adds one cutter beat to a crossing that closes an act the tuning lists, today act 0 (out of the coast). The riders tie down or paddle to the dark side, and a ram captures them.
- **Run flags** (`RunRecord`, `CoopSession.receive_run_flag`): the host sets a flag, every client gets it, and the HUD shows the flag's line (`HudText.flag_lines`) once on every peer.
- **The lighthouse key** (`lighthouse_caridad`, family LIGHTHOUSE, island 4; the dark variant `apagado` keeps the same ground). No patrol rule names the family, so no boat comes.

## Goals / Non-Goals

**Goals:**

- ISLANDS §6's "One patrol passes at dawn and does not stop", on every lighthouse key.
- A pass that matters but keeps the key a breath: nothing on the key itself is caught, searched or chased. The cost is paid at sea, by a threat players already know how to answer.
- Data, not code, for the boat itself. The behaviour (a loop that is the day, a report instead of an alert) is a patrol data switch any island could use later.

**Non-Goals:**

- Caridad talking about the launch, or "patrols leave her alone" as a rule of its own. Her house is roofed, so it hides anyone under it already. Her lines are the endings work's.
- A night patrol on the lighthouse.
- New art or sound. The launch is drawn and heard as the patrol boat.

## Decisions

**D1. A new creature kind, `lancha_de_las_seis`.**
- A PATROL creature with the `PatrolRoute` brain (behaviour 10), in the water domain, like the patrol boat. Its own data holds the pass, the report and the lines. Its album lines, description, hint and apunte note are its own.
- One spawn rule: chain family LIGHTHOUSE, deep water, count 1, `party_extra_count_every_n_players` 0, so one boat whatever the party's size.
- **Why a kind of its own:** a client draws and voices a boat from its data alone, and so do the badge, the music and the launch prompt. A spawn-rule switch on the patrol boat would leave every client unable to tell the passing boat from a patrol. A new kind costs an album entry and a note, which are content.
- **Why the patrol boat's look:** it is a border guard launch like the other. Every patrol reader picks it up from `is_patrol()`.

**D2. A loop that is the day (`PatrolData.passes_by`, `pass_at_s`).**
- `PatrolLoop.period_s` is `DayClock.DAY_S` (720 s) for a boat that passes by, with no Experiencia seconds. Its vigilance is none (`vigil_after_s` empty).
- Its clock is the time since its pass hour on the sky's clock: `fposmod(time_of_day - pass_at_s, 720)`, read through `CreatureWorld.time_of_day_s`. So the horizon warning starts at its hour, the lap follows, and it is away for the rest of the day.
- The data still says `route_period_s` 720. The content check requires that, so the readers that test the period (`PatrolForecast`, `PatrolView`, the build) need no change, and the forecast counts down to the next pass hour.
- **Why the sky's clock:** the doc says "at dawn", and the clock is the same on every peer. The boat's clock (`route_t`) is synced as any patrol's, so a client draws the pass from it as it draws a lap.

**D3. No pass in the middle.**
- The boat checks once, when it is first ticked on the island: if its clock is already inside the lap, that pass is missed. It is also missed if a squall's port ends inside the lap. A missed pass keeps the boat away until the lap's time is over. Its clock reads the lap's end, so the forecast counts from there, at most 45 s early.
- Inside the horizon warning it is not missed. The warning shows for the seconds left, so the boat is still announced.
- **Why:** a patrol never comes into sight unannounced ("A squall keeps the patrol in port"). Otherwise a party landing at 06:20 would be reported before it could reach cover.

**D4. It never stops: a report.**
- In `PatrolRoute`, `_respond` and `_raise` hand a boat that passes by to `_report`: the spot meter, the water rule, smoke and noise. A seen launch goes through `spot`, then `_respond`, so it reports too.
- A report never changes the boat's state. At most once a pass, and the count starts again when the boat is away:
  - `alert_serial` moves by one, so `PatrolLook` calls a give-up line (the boat is not alerting): its radio report;
  - the run flag `report_flag` is set on the host's record (`CreatureWorld.record`, the session's);
  - the brain emits `reported(cause, at_px)` for the bot and the tests.
- `launch_seen` ignores a boat that passes by while it is out of sight: it does not come onto its lap to see a launch as a patrol does.
- Flares: `decoy_sight_tiles` 0, so it never turns to one.
- **Why the give-up lines:** the look already speaks them when the serial moves and the boat is not alerting. For this boat they are what it says as it goes on: a radio call to base. The data comment says so.

**D5. Its numbers.**
- On the horizon at 06:00 (`pass_at_s` 0) for 15 s, then a 45 s lap, so the pass fills dawn exactly. The lighthouse's loop is 162 to 176 tiles round (run seeds 1–6), so the launch laps at 3.6 to 3.9 tiles a second, against the 1.6 to 1.8 the patrol boat's 100 s lap would make on the same loop: a pass, not a watch.
- Searchlight on at dawn only (`searchlight_phases` [DAWN]), 60° wide, 10 tiles long, sweeping 30°/s over 120°, as the patrol boat's.
- The rest is the patrol boat's: a 2 s spot, fill 1, drain 0.5, a swimmer within 6 tiles, smoke 6 tiles by day and 2 by night, noises of 8 tiles. A lit lamp gives a player away (`light_sight_factor` 1).
- No squad, no chase (`chase_speed_mult` 0), no vigilance, no stand-off. `alert_s` and the alert lines are left empty: the content check does not ask a boat that passes by for them.
- **Why the light at dawn:** dawn is grey, and a beam the player can see coming is the patrol's language. With the light on, hiding is the known rule: under a roof (the keeper's house) or crouched in the scrub. With it off, only swimmers, smoke and launches would be seen, and a player on the beach would learn nothing.

**D6. Launches.**
- `LaunchSight` sees no launch from a boat that passes by while it is out of sight, at any hour. Without this, its being on the island all day would make every daytime launch "seen" ("by day the guard sees the whole sea").
- In sight, the boat is in its searchlight phase, so only its lit cone sees a launch. The objective row never says "wait for the dark" for it, and the launch prompt warns "La luz te 'tá alumbrando." in the light.
- A second press in its light is a seen launch: refused as ever, and a report.

**D7. The radio: the cutter on the next crossing.**
- `CutterTuning.radio_flags` (`[lancha_seis_aviso]`): `radioed(record)` and `spend_radio(record)`.
- In `Crossing.launch`, the host passes `radioed` to `CutterPass.applied`. It is true when a listed flag is set and the crossing is not the final one. The cutter is placed by the same rule as the coast's: its window, the squall's span, the in-port line. Then the host spends the flags, whether or not a window fitted.
- Clearing a flag goes to every client (`receive_run_flag`), and the plan with its beat is sent as ever.
- **Why the cutter:** players already know it, from the crossing out of the coast. They can answer it: tie down, or paddle past the beam to the dark side. Its price, a capture, is what a patrol's spot costs elsewhere. The cost lands off the key, so the key stays a breath.
- **Why spend at the launch:** one report, one cutter. A flag left standing would bring the cutter to every later crossing.
- **Why not the final crossing:** the Strait already ends with the last cutter (`EstrechoPass`). The lighthouse is never island 6, so this only guards the rule.

**D8. Words.**
- Album: "La lancha de las seis" / "The six o'clock launch".
  - Sight line: "La lancha de las seis: pasa y no para, pero tiene radio." / "The six o'clock launch: it never stops, but it has a radio."
  - The description and hint say when it comes, what it sees and where to hide.
- Apunte note (no perk): it comes at six on the dot, laps once and goes, and reports by radio whoever it sees.
- Loudhailer (formal Spanish, the boat on duty): "Lancha 26 a base: movimiento en el cayo del faro. Continuamos el recorrido." and "Base, aquí la 26: personas en el cayo del faro. Se informa al guardacostas."
- Flag line, which the riders say in Cuban speech: "La lancha de las seis siguió de largo, pero los vio. Ya dieron el aviso por radio: el guardacostas los va a estar esperando a la salida." / "The six o'clock launch went on by, but it saw you. They've radioed it in: the cutter will be waiting when you leave."

**D9. Run bot.**
- No new rule. At dawn the bot takes cover from the lit boat (`_boat_near`: the nearest scrub, crouched). It does not launch while a boat would see the launch (`_launch_ready`), and it answers the cutter.
- A `RUNBOT lancha seed=… players=… stood=… passes=… reports=… radioed=… caught=…` line: lighthouse stays with the launch, passes it made in sight, reports, crossings planned with a radioed cutter, and those that ended caught.

**D10. Network and solo.**
- The boat is the host's creature, synced as any patrol: position, facing, state, `route_t`, beam, light, alert serial.
- The flag and its clearing reach every client with the flag's line. The plan reaches them with its cutter beat. Joiners get the flags and the boat in the world state as ever.
- Solo needs nothing more: a lone player hides, keeps out of the water and launches after the pass.

**D11. Bands.**
- Heading the lighthouse (`--heading=lighthouse_caridad`), the gulls' tree against this one, with the same seeds: careful 12 → 12 of 20, veteran 7 → 7 of 10, four players 7 → 7 of 10, novice 0 → 0 of 10.
- The shipped journey (the first offer at each fork, the default heading), with the same seeds: careful 12 → 12 of 20, four players 7 → 7 of 10.
- The same path on all 80 seeds and the same run on 76. Four runs (veteran seed 8, four players seeds 2 and 6 on the heading, seed 6 on the shipped journey) part at a dawn on the key, where the bots went to cover from the launch's light, and end as before.
- The launch: 38 lighthouse stays, 14 passes made while the party was there, no report, so no radioed crossing. Every policy of the bot already takes cover from a lit boat within its reach (`_boat_near`), the novice too, and most stays leave before six. Losses by cause are the same before and after (thirst 19, drowning 9, hunger 4, land crab 1, reef shark 1, rock 1). No script error in any log.
- Nothing tuned: careful did not fall under 35%. The levers stay as written, in order: a longer `spot_time_s` for this boat, then a shorter lap. Never the cutter's own numbers, which the coast's crossing shares.
- The cost is for a player who does not hide, as the doc's "a breath before the far chains" asks: a report is one cutter on the next crossing, which the solo and co-op tests play through. The heading's careful lane (60%) and the shipped journey's (careful 60%, four players 70%) were over their targets before this change and stay so: the rebalance noted by the gulls comes next.

**D12. References.**
- **Shattered Pixel Dungeon**, `levels/traps/AlarmTrap.java` `activate()`: an alarm at one cell calls every mob on the level to it, so being caught in one place costs you everywhere. **Borrowed:** a sighting that is paid for away from where it happened. **Rejected:** the call comes now and to this level. Ours is one threat, on the next crossing.
- **Brogue CE**, `Items.c` `aggravateMonsters()`: every monster within a distance wakes and is alerted at once. **Rejected:** no wide alarm on the key. The lighthouse stays quiet.
- **DCSS**, `shout.cc` `monster_shout()` and `noisy()`: a monster that notices you shouts, and the noise rouses others, with a message for the player. **Borrowed:** the sighting is said aloud (the loudhailer's radio call, then the flag's line), so the player knows at once what it cost. **Rejected:** the noise itself drawing anything on the island.
- **Don't Starve Together**, *Hound* (wiki, the hound attacks): waves come on a timer, announced by growls before they arrive. **Borrowed:** a threat on a schedule with a warning first (the horizon chip and the motor at 06:00), which a player plans the day round. **Rejected:** an attack. The launch never comes ashore.

## Risks / Trade-offs

- **A cutter for one careless minute.** A party caught on the beach at dawn meets the cutter on its next crossing, and a ram is a capture. → The answers are known from the coast's crossing, the pass is 45 s, and the roof and the scrub are near. The bands (D11) measure it for a bot that only takes cover when the light is near.
- **The forecast after a missed pass.** It counts from the lap's end, at most 45 s early, for one pass. → Rare: a landing or a squall's end inside a 45 s lap.
- **Tests that count creature kinds.** The album's total grows by one. → A test that pins such a count is re-pinned with a dated comment; the full suite found none.
- **The boat is on the island all day.** Every system that walks the island's patrol boats sees it. → They all go by state: away, it is in no light and makes no sound, no chip and no forecast of "here now". `LaunchSight` is the one rule that read a boat while away (D6).
