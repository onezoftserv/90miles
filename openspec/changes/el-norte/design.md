# Design: el-norte

## Context

See proposal.md for why. The state this change starts from: main 5761592 (#204, with #201 and #202) merged with `la-sequia` (PR #203: reefs thin 0.2 a stage from the first reef, 1.0 a head for extra players). Measured there with the la-medida method (careful = `--policies=attentive --sight=11`, veteran = careful + `--meta=0`, novice = `--policies=novice`; run seeds 1-40 solo, 1-20 four; logs in the project files under `el-norte/`, rows `MB_*`):

| Row | Wins | Losses |
|---|---|---|
| careful solo, knows the still | 29/40 (72.5%) | thirst 7, drowning 4 |
| careful solo, does not (`--water=0`) | 19/40 (47.5%) | thirst 18, drowning 2, moray 1 |
| veteran solo (`--meta=0`) | 35/40 (87.5%) | thirst 3, hunger 1, crab raid 1 |
| careful four | 9/20 (45%) | thirst 9, hunger 2 |
| novice solo | 0/20 (0%) | thirst 16, drowning 3, reef shark 1 |

The veteran had grown stronger on the newer main than in `la-sequia`'s own table (31/40). `la-sequia` showed that water cannot pull the first row down: stock from 0.2 to 0.8 a stage, a slower or smaller still and spoiling coconuts left it at 28/40 with the same seeds lost, and only took wins from the player who does not make water. The levers below were first tried on an older tree (main 7f096d1 + `la-sequia`, rows `old_*`: careful with the still 28/40, without it 16/40, careful four 9/20 before any change), then measured again on the merged code.

What the bot does on the late reefs, read from `--trace` runs:

- The long stays are waits, not work: for the dark (a lookout that sees the raft refuses the launch, `LaunchSight`), for a squall forecast to pass (the careful player never puts to sea with one about), and, since `la-sequia`, for the still's next cup.
- With the still those waits cost nothing: it drips a cup every 150 s of sun, so a careful player can sit out a day of lookouts and squalls on a reef with no spring. Without it, the same waits are what kill (18 of the 21 losses are thirst).
- The late reefs had no clock of their own. The coast has the coast guard's vigilance (`la-vigilancia`), which tightens with the stay; the reefs' patrols sweep, but a careful player hides from them.

While this change was in review, the harsh review's last fixes landed (#209: salvage when a landing wears the raft to 0, a cap on the capture loop, an honest first hour, the oficio's starting kits, a broken raft that floats once and three more) and made careful runs stronger. On main ed24a13 (with #206 and #207 too), with the norte turned off (`after_s` out of reach, rows `N0_*`): careful with the still 34/40, without it 25/40, the veteran 33/40, careful four 13/20. The clock below was retuned on that code (D2).

## Goals / Non-Goals

**Goals:**

- A careful player who makes water inside la-medida's band (35-55% solo) and the veteran under its cap (65%).
- The player who does not make water, the four-player party and the novice left where they are.
- Lingering on a reef costs something a careful player can read and answer; moving on costs nothing new.
- Told in steps, in the players' voice, before it bites.
- Solo the same game: nothing here needs a teammate.

**Non-Goals:**

- No change to islands 1 and 2 (stage 0): the coast keeps `la-vigilancia` as its clock.
- No change to the still, thirst rates, reef stock (`la-sequia`), creatures, patrols or the between-runs layer.
- No new weather state: the norte is a level on the sky, beside the weather, not one of the rolled weathers.

## Decisions

**D1. A clock per island, on the reefs only, on la-vigilancia's stay.** The level comes from `CreatureWorld.stay_s`, the seconds with a raft on the beach that `la-vigilancia` already counts (the time spent building a raft does not count; on a reef the raft is beached from the landing). It applies from ramp stage 1 (island 3, the first reef) and every island starts at 0. Why per island and not per run: the advantage to answer is waiting on a reef, not a slow run; a run clock would also bill the first two islands, where every party spends 500-700 s building its raft (`la-vigilancia` is their clock). Why that stay: one stay rule for the whole game, which the host already keeps and resets in `CreatureSpawner._begin`. The host writes the level on the sky (`WorldSky.norte`) from the spawner's physics step; the island spawner of the island just left is removed with it, so two writers never fight.

**D2. Three levels at 120, 240 and 360 s.** The median late-reef visit of the careful bot is about two minutes with or without the still (128 and 109 s on the merged code before the norte), and a third of the visits pass 360 s either way (36% and 31%): those are the waits of the Context. Level 1 at two minutes warns early, level 2 at four minutes is where it bites (D3), and level 3 at six minutes is the hard sea. A still set on landing gives its first cup (150 s of sun) before the sky closes and not its second, so the norte leaves one cup a reef to a player who moves on. How the clock got there:

- On main before #209 (rows `M_*`, `P_*`): at 180, 360 and 540 s the careful player with the still came into the band (29 to 22 of 40) and the veteran only down to 31/40, over its cap of 26; at 150, 300 and 450 s the veteran won 26/40 and the careful player the same 16 of the 30 seeds measured both ways. The two clocks were within noise of each other (9 veteran seeds changed, 7 to a loss and 2 to a win).
- With #209 the careful player with the still won 29/40 on the 150 s clock (the harsh-review thread's measure on #209 + this change), over the band again. At 120, 240 and 360 s (rows `K1_*`) it won 20/40 and the veteran 24/40, both inside their targets. The harsh-review thread's partial runs of the other candidate, the grey sky from level 1 on the 150 s clock, gave about the same wins (18/31 against 16/29 for the faster clock on the seeds each finished) with more losses the norte does not explain; the faster clock keeps the levels' story (level 1 warns, level 2 closes the sky).

Whether two minutes of warning reads as fair is the playtest's question (TASKS). A first try at 240/420/600 s with rougher crossings only was too late to change anything (rows `old_A` and `old_B` in the logs).

**D2b. A bigger party's norte comes later: half of each threshold again per player past the first.** Four careful players stay about four times as long on a late reef as one (a median visit of 476 s against 128 s before the norte, merged code): four mouths to water and feed, four bodies to gather at the raft. On solo's clock the grey sky would cover 68% of their late visits against solo's 36%. Measured on the merged code with the first clock (careful four, seeds 1-20): 9/20 before the norte, 7/20 at `party_stretch` 0.25 (levels at 315, 630 and 945 s, the grey sky on 36% of their late visits, the same share as solo's at 360 s) and 8/20 at 0.5 (450, 900 and 1,350 s, the grey sky on their longest 17%). The differences are inside a standard deviation (about 2 wins in 20); 0.5 is chosen because four careful players were already inside the band before the norte (45%), so the change should leave them as close to where they were as it can, while their longest waits still meet the grey sky. On main before #209, at 150 s, four careful players won 7/20 and four veterans 14/20. On the shipped clock four players' levels come at 300, 600 and 900 s. With #209 four careful players won 13/20 with the norte off and 16/20 with it; with no stretch at all (the solo clock) 9 of the 15 runs that finished. None of these is inside the band, and two of the three seeds that turned to wins with the norte were final crossings the cutter had caught with it off, re-rolled by the norte's stages: the stretch is not the four-player lever, and it stays at 0.5 for the reason above. Four players are over the band because #209 lifted them (Result, Risks). It counts the players alive when the island began (`CreatureSpawner.norte_party`), so a death on the island never brings the norte on sooner. This follows the per-head rule the game already uses for food and raft parts (`la-travesia`).

**D3. From level 2 the sky closes over: no sun for a solar still or a drying rack.** `NorteTuning.clouds(level)` (from `cloud_from_level` 2): `SolarStill.sunny()` and `Tendedero.sunny()` answer false under the grey sky, so a still keeps what it counted and gives no new cup, and a rack stops drying; the screen's CanvasModulate is multiplied by `cloud_tint` (drawing only). A calm new island gives the sun back. Why the still: it is what made the waiting free, so the norte takes back exactly that, after four minutes, and only from a player who lingers. A careful player who sets the still on landing still gets its two cups on most visits (150 s each), and one who does not make water loses nothing ashore. Measured on the older tree (careful solo, the still known, seeds 1-40): 28/40 before, rougher crossings alone 29/40 (row `old_C`), with the grey sky 20-22/40 (rows `old_D`, `old_E`); the player who does not make water 15/40 against 16/40 before. On the merged code before #209: 29/40 before, 22/40 with the first clock, 21/40 at 150 s; with #209, 20/40 on the shipped clock (Result). Why the rack too: the rule is "no sun", and a rack drying fish under a sky that stops the still would read as a bug.

**D4. The crossing out is rolled 2, 4 or 6 ramp stages rougher.** `Crossing.launch` adds `NorteTuning.stages_at(sky.norte)` to the island's own stage before `CrossingPlan.roll`, so every per-stage step of "The ramp at sea" applies (longer up to the 120 s cap, more rocks and debris, less flotsam, the shark and the swell likelier); the final crossing keeps its length rule. Alone it is not a lever against a careful sailor (row `old_C`: 29/40 against 28/40), and it is kept for what the norte means: the sea out builds while the party waits, which the first line promises. It is what the player who does not make water feels of the norte: a win or two in 40 (15 against 16 on the older tree; on the merged code 19 before, 17 with the first clock and 16 at 150 s), inside a standard deviation; with #209, 25/40 with the norte off and 25/40 on the shipped clock.

**D5. Told in steps, before it bites.** `NorteWatch` (a HUD child like `SquallForecast`) hears each rise on the sky: the local player says the level's handwritten line in a bubble only that peer sees (Spanish first, Cuban voice; a downed or dead player reads the short hint on the notice row), a far thunder plays once, and the HUD's weather window reads the hint while the level holds ("Mar picado", "Norte nublado", "Norte duro"), after a squall's name and the squall forecast. Level 1 says the clouds are coming, level 2 says the sky has closed and no water comes from the sun. A fall (a new island) says nothing. The level is one int in the sky's state (optional key `norte`, an older host reads 0, a non-int is refused), so clients draw the same sky and hear the same line.

**D6. The careful bot waits for its still's cup until the grey sky.** It already waited for the next cup when short of drinks and the cup would come before dark (`la-sequia`, `RunBot._cup_worth_waiting`); the grey sky makes `SolarStill.sunny()` false, so the wait ends by itself at level 2, as it would for a person who sees the still stop dripping. Two other bots were measured and rejected as slips: one that also stopped topping up and gathering spares once the norte came (row `old_D`, 22/40) left dry and died of thirst while lookouts held its launch; one that stopped waiting for the cup at level 1 (`--norte-hurry=1`, rows `old_E`, 20/40) left the cups a person would have waited for until the sky closed. The run line prints the highest level reached on each island.

**D7. Rejected.**

- Refusing the launch at the top level (a pinned party): it forces the lingering it means to punish.
- Battering the beached raft: the careful bot mends to full anyway, and a hidden cost on a beached raft is hard to read.
- A hunger or thirst burn with the norte: it hits the player who does not make water as hard as the one who does.
- Scaling with Experiencia: the veteran comes down with the careful player (D2, D3), and the between-runs layer promises that progress helps; difficulty that grows with it would take that back. If the veteran climbs over its cap again, the next lever is the between-runs layer itself, measured part by part as la-medida did (keepsakes, carry, boosts; `--meta-parts`).
- More creatures with time on a reef (the respawn timers below): the reefs' patrols already sweep, and a careful player hides from them; more bodies do not make waiting costly.
- Less water (`la-sequia`'s levers): measured there, they only hit the players who do not make water.

## Reference games

- **DCSS** (`crawl-ref/source/zot.cc`): `incr_zot_clock()` counts the turns spent on the current level, `bezotting_level_in()` turns that count into steps that warn before the end ("You have lingered too long. Zot senses you."), and `decr_zot_clock()` pushes the clock back when a new level is entered ("Zot loses track of you"). Borrowed: a clock per level that starts over on a new one, and steps warned in words before the bite; DCSS added it when it removed food, the same hole the renewable still opened here. Rejected: its bite (max HP drained, then death), which is permanent; ours takes the renewable thing back and roughens the way out.
- **Shattered Pixel Dungeon** (`levels/Level.java`, `addRespawner()`, `respawnCooldown()`, `TIME_TO_RESPAWN`): monsters come back over time on a level. Rejected (D7).
- **Brogue CE** (`src/brogue/Time.c`, `rogue.monsterSpawnFuse`, `rand_range(125, 175)`, firing `spawnPeriodicHorde()` in `src/brogue/Monsters.c`): periodic hordes on a level. Rejected (D7).
- **DST** (wiki pages "Hound/DST", "Guides/Hound Wave Survival Guide", "Hurricane Season", "Waves"; our notes in `docs/REFERENCE_DST.md`): hound waves are announced by growls and character comments before they come; Shipwrecked's storms build through stages with a dimming sky and bigger waves. Borrowed: a warning in the players' own voice before each step, and a sky that darkens as the sea builds. Rejected: a world-wide season (the norte is per island and short).

## Result

### With the harsh-review fixes (#209), the shipped clock

Measured on main ed24a13 (#209 on top of #206 and #207) + this change, the same method as below; rows `N0_*` with the norte turned off (`--set=res://resources/norte_tuning.tres:after_s=Array[float]([100000.0, 200000.0, 300000.0])`) and `K1_*` on the shipped clock, four players at `party_stretch` 0.5; logs in the project files under `el-norte/combined/`:

| Row | Norte off (main with #209) | Norte at 2, 4, 6 min (shipped) |
|---|---|---|
| careful solo, knows the still | 34/40 (85%); thirst 3, drowning 2, hunger 1 | 20/40 (50%); thirst 15, crab raid 2, drowning 2, El Tigre 1 |
| careful solo, does not (`--water=0`) | 25/40 (62.5%); thirst 13, drowning 1, moray 1 | 25/40 (62.5%); thirst 14, drowning 1 |
| veteran solo (`--meta=0`) | 33/40 (82.5%); thirst 6, hunger 1 | 24/40 (60%); thirst 16 |
| careful four | 13/20 (65%); thirst 3, devuelto 2, hunger 1, crab raid 1 | 16/20 (80%); thirst 3, hunger 1 |
| veteran four | not measured | 13/20 (65%); thirst 3, crab raid 2, hunger 2 |
| novice solo | not measured | 0/20 (0%); thirst 18, drowning 2 |

Against la-medida's targets on the shipped clock: the careful player with the still 50% (band 35-55%), the veteran 60% (cap 65%), four veterans 65% (the cap), the novice 0% (cap 15%). Two rows are over and the norte does not reach them: the careful player who does not make water (25/40 with the norte off and on) and four careful players (13/20 off, 16/20 on, inside noise of each other: D2b). #209 lifted both, and neither lingers the way the norte punishes. The lever for the player who does not make water is the reefs' stock (`la-sequia`'s finding): thinning 0.3 a stage instead of 0.2 brought that row to 18/40 on this code with the shipped clock (row `T3_car1w0`), and a follow-up change measures it on every row (TASKS).

### Before the harsh-review fixes (the first measure)

Measured on main 5761592 (#204) + `la-sequia` (PR #203 head f15bae5) + this change, careful = `--policies=attentive --sight=11`, veteran = careful + `--meta=0`, novice = `--policies=novice`, the bot waiting for its still's cup until the grey sky (D6); seeds 1-40 solo, 1-20 four (novice 1-20); logs in the project files under `el-norte/` (rows `MB_*` before, `M_*` the first clock, `P_*` the 150 s clock; four players at `party_stretch` 0.5 in both). The first clock's column gives wins only.

| Row | Before (main + la-sequia) | At 3, 6, 9 min (first try) | At 2.5, 5, 7.5 min |
|---|---|---|---|
| careful solo, knows the still | 29/40 (72.5%); thirst 7, drowning 4 | 22/40 (55%) | 21/40 (52.5%); thirst 14, drowning 2, crab raid 1, raft broke at sea 1, moray 1 |
| careful solo, does not (`--water=0`) | 19/40 (47.5%); thirst 18, drowning 2, moray 1 | 17/40 (42.5%) | 16/40 (40%); thirst 20, drowning 3, reef shark 1 |
| veteran solo (`--meta=0`) | 35/40 (87.5%); thirst 3, hunger 1, crab raid 1 | 31/40 (77.5%) | 26/40 (65%); thirst 11, hunger 3 |
| careful four | 9/20 (45%); thirst 9, hunger 2 | 8/20 (40%) | 7/20 (35%); thirst 8, hunger 3, drowning 1, raft broke at sea 1 |
| veteran four | 11/20 (55%); hunger 5, devuelto 2, stalled at the deadline 1, crab raid 1 | not measured | 14/20 (70%); thirst 3, hunger 2, devuelto 1 |
| novice solo | 0/20 (0%); thirst 16, drowning 3, reef shark 1 | not measured | 0/20 (0%); thirst 14, drowning 5, reef shark 1 |

Against la-medida's targets on the 150 s clock: the careful player with the still 52.5% (21/40; band 35-55%), without it 40% (16/40), the veteran 65% (26/40; cap 65%), careful four 35% (7/20), veteran four 70% (14/20), the novice 0% (0/20; cap 15%). One standard deviation is about 3 wins in 40 and 2 in 20. Four veterans won 11/20 before the norte and 14/20 with it, one win over their cap (65% is 13 of 20): the three seeds that changed all became wins (a final crossing the cutter caught, a hunger death and a crab raid), about one and a half standard deviations, so the norte neither helps nor reaches them in any way the measure can tell. Each carries the whole between-runs layer, and the norte's clock is stretched for a bigger party so that four careful players stay in their band (D2b), so the norte cannot reach four veterans without pushing four careful players under it. Merging main #184 (five more companions) after the measurement changed nothing the bot meets: `test_run_bot`'s seed 14 plays the same run on both trees.

## Risks / Trade-offs

- [A careful player whose launch is held by lookouts or a squall can now die of thirst on a reef with a still] → That is the norte's point: the still no longer buys an unlimited wait. The first line warns at two minutes, the sky closes at four, and a still set on landing has given its first cup by then; the bot's losses are players who stayed past four minutes with no water carried.
- [Big islands take longer to explore] → A careful player who explores island 6 for four minutes before setting the still gets no cup there. Accepted: the nailon lies by the landing, and the still can go up first.
- [Four players spread the waiting over more bodies] → their clock is stretched (D2b) and measured (Result). Before #209 four careful players sat at the band's floor (7/20 on the 150 s clock, the two seeds lost at sea); with #209 they are over it with the norte off or on, and the stretch does not move them (D2b). The reefs' stock is the next lever for them too.
- [The veteran close to its cap] → with #209 on the shipped clock the veteran wins 24/40 (cap 26) and four veterans 13/20 (the cap). If later changes push them over, the next lever is the between-runs layer (D7), measured part by part: on main before #209, at 150 s, a veteran without keepsakes won 21/40, without skill carry 23/40 and without boosts 14 of the 27 runs that finished, against 26/40 with all three.
- [#209 lifted the players the norte does not reach] → careful without the still and careful four are over the band on main with #209 whether the norte is on or off (Result). Not this change's lever; the reefs' stock is, as `la-sequia` found (TASKS).
- [All numbers are provisional until a playtest] → thresholds, stages and the cloud level are data in `norte_tuning.tres`.
