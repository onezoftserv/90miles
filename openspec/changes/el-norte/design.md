# Design: el-norte

## Context

See proposal.md for why. The state this change starts from: main 7f096d1 (PR #188 and the stack before it) merged with `la-sequia` (PR #203: reefs thin 0.2 a stage from the first reef, 1.0 a head for extra players). Measured there with the la-medida method (careful = `--policies=attentive --sight=11`, veteran = careful + `--meta=0`, novice = `--policies=novice`; run seeds 1-40 solo, 1-20 four; logs in the project files under `el-norte/`):

| Row | Wins | Losses |
|---|---|---|
| careful solo, knows the still | 28/40 (70%) | thirst 6, drowning 4, hunger 2 |
| careful solo, does not (`--water=0`) | 16/40 (40%) | thirst 21, drowning 2, moray 1 |

`la-sequia` measured the rest on its own tree (veteran 31/40, careful four 10/20, veteran four 12/20, novice 0/20; its design.md "Result"). It also showed that water cannot pull the first row down: stock from 0.2 to 0.8 a stage, a slower or smaller still and spoiling coconuts left it at 28/40 with the same seeds lost, and only took wins from the player who does not make water.

What the bot does on the late reefs, read from `--trace` runs:

- The long stays are waits, not work: for the dark (a lookout that sees the raft refuses the launch, `LaunchSight`), for a squall forecast to pass (the careful player never puts to sea with one about), and, since `la-sequia`, for the still's next cup.
- With the still those waits cost nothing: it drips a cup every 150 s of sun, so a careful player can sit out a day of lookouts and squalls on a reef with no spring. Without it, the same waits are what kill (21 of the 24 losses are thirst).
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

**D2. Three levels at 180, 360 and 540 s.** The median late-reef visit of the careful bot is about two minutes with or without the still (118 and 111 s on the baseline), and a third of the visits pass 360 s either way: those are the waits of the Context. Level 1 at three minutes warns early, level 2 at six minutes is where it bites (D3), and level 3 at nine minutes is the hard sea. A first try at 240/420/600 s with rougher crossings only was too late to change anything (rows A and B in the logs).

**D2b. A bigger party's norte comes later: 25% of each threshold per player past the first.** Four careful players stay about four times as long on a late reef as one (a median visit of 476 s against 118 s on the baseline): four mouths to water and feed, four bodies to gather at the raft. On solo's clock the norte greyed 62% of their late visits and took careful four from 9/20 to 7/20 (row E). At `party_stretch` 0.25 four players' levels come at 315, 630 and 945 s, and the grey sky reaches 39% of their late visits, about solo's 36% at 360 s. It counts the players alive when the island began (`CreatureSpawner.norte_party`), so a death on the island never brings the norte on sooner. This follows the per-head rule the game already uses for food and raft parts (`la-travesia`).

**D3. From level 2 the sky closes over: no sun for a solar still or a drying rack.** `NorteTuning.clouds(level)` (from `cloud_from_level` 2): `SolarStill.sunny()` and `Tendedero.sunny()` answer false under the grey sky, so a still keeps what it counted and gives no new cup, and a rack stops drying; the screen's CanvasModulate is multiplied by `cloud_tint` (drawing only). A calm new island gives the sun back. Why the still: it is what made the waiting free, so the norte takes back exactly that, after six minutes, and only from a player who lingers. A careful player who sets the still on landing still gets its two cups on most visits (150 s each), and one who does not make water loses nothing ashore. Measured (careful solo, the still known, seeds 1-40): rougher crossings alone 29/40 (row C), with the grey sky 20/40 (row E); the player who does not make water 15/40 against 16/40 before. Why the rack too: the rule is "no sun", and a rack drying fish under a sky that stops the still would read as a bug.

**D4. The crossing out is rolled 2, 4 or 6 ramp stages rougher.** `Crossing.launch` adds `NorteTuning.stages_at(sky.norte)` to the island's own stage before `CrossingPlan.roll`, so every per-stage step of "The ramp at sea" applies (longer up to the 120 s cap, more rocks and debris, less flotsam, the shark and the swell likelier); the final crossing keeps its length rule. Alone it is not a lever against a careful sailor (row C: 29/40 against 28/40), and it is kept for what the norte means: the sea out builds while the party waits, which the first line promises. It costs the player who does not make water at most a win in 40 (15 against 16).

**D5. Told in steps, before it bites.** `NorteWatch` (a HUD child like `SquallForecast`) hears each rise on the sky: the local player says the level's handwritten line in a bubble only that peer sees (Spanish first, Cuban voice; a downed or dead player reads the short hint on the notice row), a far thunder plays once, and the HUD's weather window reads the hint while the level holds ("Mar picado", "Norte nublado", "Norte duro"), after a squall's name and the squall forecast. Level 1 says the clouds are coming, level 2 says the sky has closed and no water comes from the sun. A fall (a new island) says nothing. The level is one int in the sky's state (optional key `norte`, an older host reads 0, a non-int is refused), so clients draw the same sky and hear the same line.

**D6. The careful bot stops waiting for the still's cup once the norte comes.** `RunBot._hurried()` (norte level 1 or more, careful policy): `_cup_worth_waiting` answers false, so the party no longer holds the launch for the next cup; drinking, eating and the spares at hand are untouched. A first version also skipped the top-ups and spares (row D, 22/40): traces showed it leaving dry and dying of thirst while lookouts held the launch, which is the bot's slip, not the game's. `--norte-hurry=0` measures a careful player who ignores the norte. The run line prints the highest level reached on each island.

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
