# Design: el-norte

## Context

See proposal.md for why. The state this change starts from: main 5761592 (#204, with #201 and #202) merged with `la-sequia` (PR #203: reefs thin 0.2 a stage from the first reef, 1.0 a head for extra players). Measured there with the la-medida method (careful = `--policies=attentive --sight=11`, veteran = careful + `--meta=0`, novice = `--policies=novice`; run seeds 1-40 solo, 1-20 four; logs in the project files under `el-norte/`, rows `MB_*`):

| Row | Wins | Losses |
|---|---|---|
| careful solo, knows the still | 29/40 (72.5%) | thirst 7, drowning 4 |
| careful solo, does not (`--water=0`) | 19/40 (47.5%) | thirst 18, drowning 2, moray 1 |
| careful four | 9/20 (45%) | thirst 9, hunger 2 |

`la-sequia` showed that water cannot pull the first row down: stock from 0.2 to 0.8 a stage, a slower or smaller still and spoiling coconuts left it at 28/40 with the same seeds lost, and only took wins from the player who does not make water. The levers below were first tried on an older tree (main 7f096d1 + `la-sequia`, rows `old_*`: careful with the still 28/40, without it 16/40, careful four 9/20 before any change), then measured again on the merged code.

What the bot does on the late reefs, read from `--trace` runs:

- The long stays are waits, not work: for the dark (a lookout that sees the raft refuses the launch, `LaunchSight`), for a squall forecast to pass (the careful player never puts to sea with one about), and, since `la-sequia`, for the still's next cup.
- With the still those waits cost nothing: it drips a cup every 150 s of sun, so a careful player can sit out a day of lookouts and squalls on a reef with no spring. Without it, the same waits are what kill (18 of the 21 losses are thirst).
- The late reefs had no clock of their own. The coast has the coast guard's vigilance (`la-vigilancia`), which tightens with the stay; the reefs' patrols sweep, but a careful player hides from them.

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

**D2. Three levels at 180, 360 and 540 s.** The median late-reef visit of the careful bot is about two minutes with or without the still (128 and 109 s on the merged code before the norte), and a third of the visits pass 360 s either way (36% and 31%): those are the waits of the Context. Level 1 at three minutes warns early, level 2 at six minutes is where it bites (D3), and level 3 at nine minutes is the hard sea. A first try at 240/420/600 s with rougher crossings only was too late to change anything (rows `old_A` and `old_B` in the logs).

**D2b. A bigger party's norte comes later: half of each threshold again per player past the first.** Four careful players stay about four times as long on a late reef as one (a median visit of 476 s against 128 s before the norte, merged code): four mouths to water and feed, four bodies to gather at the raft. On solo's clock the grey sky would cover 68% of their late visits against solo's 36%. Measured on the merged code (careful four, seeds 1-20): 9/20 before the norte, 7/20 at `party_stretch` 0.25 (levels at 315, 630 and 945 s, the grey sky on 36% of their late visits, the same share as solo's at 360 s) and 8/20 at 0.5 (450, 900 and 1,350 s, the grey sky on their longest 17%). The differences are inside a standard deviation (about 2 wins in 20); 0.5 is chosen because four careful players were already inside the band before the norte (45%), so the change should leave them as close to where they were as it can, while their longest waits still meet the grey sky. It counts the players alive when the island began (`CreatureSpawner.norte_party`), so a death on the island never brings the norte on sooner. This follows the per-head rule the game already uses for food and raft parts (`la-travesia`).

**D3. From level 2 the sky closes over: no sun for a solar still or a drying rack.** `NorteTuning.clouds(level)` (from `cloud_from_level` 2): `SolarStill.sunny()` and `Tendedero.sunny()` answer false under the grey sky, so a still keeps what it counted and gives no new cup, and a rack stops drying; the screen's CanvasModulate is multiplied by `cloud_tint` (drawing only). A calm new island gives the sun back. Why the still: it is what made the waiting free, so the norte takes back exactly that, after six minutes, and only from a player who lingers. A careful player who sets the still on landing still gets its two cups on most visits (150 s each), and one who does not make water loses nothing ashore. Measured on the older tree (careful solo, the still known, seeds 1-40): 28/40 before, rougher crossings alone 29/40 (row `old_C`), with the grey sky 20-22/40 (rows `old_D`, `old_E`); the player who does not make water 15/40 against 16/40 before. On the merged code: 29/40 before, 22/40 with the norte (Result). Why the rack too: the rule is "no sun", and a rack drying fish under a sky that stops the still would read as a bug.

**D4. The crossing out is rolled 2, 4 or 6 ramp stages rougher.** `Crossing.launch` adds `NorteTuning.stages_at(sky.norte)` to the island's own stage before `CrossingPlan.roll`, so every per-stage step of "The ramp at sea" applies (longer up to the 120 s cap, more rocks and debris, less flotsam, the shark and the swell likelier); the final crossing keeps its length rule. Alone it is not a lever against a careful sailor (row `old_C`: 29/40 against 28/40), and it is kept for what the norte means: the sea out builds while the party waits, which the first line promises. It is what the player who does not make water feels of the norte: a win or two in 40 (15 against 16 on the older tree, 17 against 19 on the merged code; Result), inside a standard deviation.

**D5. Told in steps, before it bites.** `NorteWatch` (a HUD child like `SquallForecast`) hears each rise on the sky: the local player says the level's handwritten line in a bubble only that peer sees (Spanish first, Cuban voice; a downed or dead player reads the short hint on the notice row), a far thunder plays once, and the HUD's weather window reads the hint while the level holds ("Mar picado", "Norte nublado", "Norte duro"), after a squall's name and the squall forecast. Level 1 says the clouds are coming, level 2 says the sky has closed and no water comes from the sun. A fall (a new island) says nothing. The level is one int in the sky's state (optional key `norte`, an older host reads 0, a non-int is refused), so clients draw the same sky and hear the same line.

**D6. The careful bot waits for its still's cup until the grey sky.** It already waited for the next cup when short of drinks and the cup would come before dark (`la-sequia`, `RunBot._cup_worth_waiting`); the grey sky makes `SolarStill.sunny()` false, so the wait ends by itself at level 2, as it would for a person who sees the still stop dripping. Two other bots were measured and rejected as slips: one that also stopped topping up and gathering spares once the norte came (row `old_D`, 22/40) left dry and died of thirst while lookouts held its launch; one that stopped waiting for the cup at level 1 (`--norte-hurry=1`, rows `old_E`, 20/40) left the cups a person would have waited three more minutes for. The run line prints the highest level reached on each island.

**D7. Rejected.**

- Refusing the launch at the top level (a pinned party): it forces the lingering it means to punish.
- Battering the beached raft: the careful bot mends to full anyway, and a hidden cost on a beached raft is hard to read.
- A hunger or thirst burn with the norte: it hits the player who does not make water as hard as the one who does.
- Scaling with Experiencia: the veteran comes down with the careful player (D3), and the between-runs layer promises that progress helps; difficulty that grows with it would take that back.
- More creatures with time on a reef (the respawn timers below): the reefs' patrols already sweep, and a careful player hides from them; more bodies do not make waiting costly.
- Less water (`la-sequia`'s levers): measured there, they only hit the players who do not make water.

## Reference games

- **DCSS** (`crawl-ref/source/zot.cc`): `incr_zot_clock()` counts the turns spent on the current level, `bezotting_level_in()` turns that count into steps that warn before the end ("You have lingered too long. Zot senses you."), and `decr_zot_clock()` pushes the clock back when a new level is entered ("Zot loses track of you"). Borrowed: a clock per level that starts over on a new one, and steps warned in words before the bite; DCSS added it when it removed food, the same hole the renewable still opened here. Rejected: its bite (max HP drained, then death), which is permanent; ours takes the renewable thing back and roughens the way out.
- **Shattered Pixel Dungeon** (`levels/Level.java`, `addRespawner()`, `respawnCooldown()`, `TIME_TO_RESPAWN`): monsters come back over time on a level. Rejected (D7).
- **Brogue CE** (`src/brogue/Time.c`, `rogue.monsterSpawnFuse`, `rand_range(125, 175)`, firing `spawnPeriodicHorde()` in `src/brogue/Monsters.c`): periodic hordes on a level. Rejected (D7).
- **DST** (wiki pages "Hound/DST", "Guides/Hound Wave Survival Guide", "Hurricane Season", "Waves"; our notes in `docs/REFERENCE_DST.md`): hound waves are announced by growls and character comments before they come; Shipwrecked's storms build through stages with a dimming sky and bigger waves. Borrowed: a warning in the players' own voice before each step, and a sky that darkens as the sea builds. Rejected: a world-wide season (the norte is per island and short).

## Result

Measured on main 7f096d1 + `la-sequia` + this change (seeds 1-40 solo, 1-20 four; logs in the project files under `el-norte/`):

RESULT_TABLE

## Risks / Trade-offs

- [A careful player whose launch is held by lookouts or a squall can now die of thirst on a reef with a still] → That is the norte's point: the still no longer buys an unlimited wait. The first line warns at three minutes, the sky closes at six, and a still set on landing has given its cups by then; the bot's losses are players who stayed past six minutes with no water carried.
- [Big islands take longer to explore] → A careful player who explores island 6 for six minutes before setting the still gets no cup there. Accepted: the nailon lies by the landing, and the still can go up first.
- [Four players spread the waiting over more bodies] → measured (Result).
- [All numbers are provisional until a playtest] → thresholds, stages and the cloud level are data in `norte_tuning.tres`.
