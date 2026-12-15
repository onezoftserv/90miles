# Proposal: tania

## Why

With Yusnavy (`yusnavy`) the lot holds three companions. `docs/CHARACTERS.md` lists Tania, la bloguera, next: 27, she wrote about the queues and the blackouts until someone knocked on her door, found hiding in the observation post on the coast cay, writing on the walls. Her skill is paper: she finds found texts at twice the rate and reads the patrol's logbook to predict its next loop. Her need is that she will not be captured: if a squad lands, she runs into the water. If she makes it she narrates the credits with El Chino; if she dies, her last wall text is the final screen.

## What Changes

- **Tania is content** (`resources/npcs/tania.tres`, `dialogue/tania_talk.tres`, `dialogue/tania_libreta.tres`, `scenes/npc/looks/tania.tres`). Her rule stands her beside the coast cay's observation post (new `NpcSpawnRuleData.stand_by_hut`), island 2, chance 0.35, through the lot. Her block holds company, TEXT_FIND_RATE x2, PREDICT_PATROL_LOOP, `flees_squads` and `water_health_per_s` 1 (new `CompanionData` fields). Her look is composed from the people parts with a purple ramp.
- **The lot of four**: Dayana's and El Chino's chance go from 0.6 to 0.5, so a run's lot meets one, two or three companions (176, 140 and 84 of seeds 1 to 400), and the run cap from `yusnavy` keeps the run at three with Papo.
- **The forecast** (`PatrolForecast`, pure): when the next patrol boat comes round, from a boat's synced clock, state and vigilance. Her badge, with nothing to ask, shows "Lancha en 1:20" or "La lancha 'tá aquí" on every peer; a talk plays her `forecast_soon` or `forecast_later` lines.
- **Found texts**: `FoundPages` lays each page on its islands times the party's TEXT_FIND_RATE (`CompanionKeeper.party_factor`, found by its group): a page of one island goes on two while she travels with the party.
- **The squad**: while a patrol's squad rows in or stands ashore on her island, she runs into the nearest water (shallows first) and stays there, losing 1 health a second, until a player talks her back (she then stays out for the rest of that landing). The state contract gains `fled` (synced on the body); her badge says "Se tiró al agua" (new need FLED, right after GONE); she boards nothing while in the water.
- **The ending**: she fills *Todos*' `credits` slot after El Chino (both narrate). *Los que llegamos* and *Solo* gain a last `last_wall` slot, which she fills when lost: her wall text is the final screen.

## Solo

One offline player meets her beside the observation post, keeps her, reads the launch's next pass on her badge and in her lines, sees a found page laid on a second island beside her, finds her in the water when a squad lands, wades out and talks her back, rafts on with her and lands: *Todos*, with her credits last. Left in the water she drowns and her wall is the last screen of *Solo*. `test_tania_solo.gd` plays it on the real coast cay and reef; `test_tania.gd` holds the pure rules and the lot of four; `test_tania_net.gd` checks a client's talk, the client's own badge reading the synced boat, her flight decided on the host and seen on the client, the client talking her back, and a joiner.

## Out of scope

- Found texts other than the run's found pages (the only found texts the run lays).
- Patrols seeing, chasing or capturing companions (she flees all the same).
- Her walking back to the party by herself after the squad leaves (she waits to be fetched).
- AI lines (handwritten in v1).
