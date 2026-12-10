# Proposal: luto

## Why

When a teammate dies for good, the game takes them off the board and goes on. The survivors lose a pair of hands and nothing else; the spec's -30 morale for an ally's death was never even applied (no code called it). A death should weigh, and the weight should be something the living can do something about, together, in a way that respects the dead. The project's DST study (the engagement review's "Luto" row; `docs/REFERENCE_DST.md`, "Portal revival and the max-health penalty") suggests a lowered ceiling until a small rite.

## What Changes

- **A death weighs.** When a player dies, every player still alive takes the survival tuning's blow for an ally's death (-30, now applied) and carries the death: their Ánimo ceiling drops by 15 for each death carried, never by more than 45 in all. Ánimo cannot rise past the ceiling. The Ánimo row stays on show and its label reads "De luto".
- **The rite, on a later island.** From the second island on, each island has a rite spot on its shore (a few wild flowers by the waterline). A player who carries a death from an earlier island holds interact there for 3 s: with 2 driftwood they plant a cross ("[E] Plantar una cruz por quien no llegó"), which takes the wood and stands there as a place that keeps you company; with less they cast a flower to the sea ("[E] Echar una flor al mar por quien no llegó"), which costs nothing. Either lifts every death from an earlier island off the holder and off each living teammate within 5 tiles, gives each of them +10 Ánimo, and writes one line in each one's libreta. The island a teammate died on is too soon: the rite waits for the next one.
- **A memorial can be tended.** The wrecked raft (`animo-auras`) has a rite point of its own. Anyone may hold the rite there once, carrying a death or not: the wreck stops sinking Ánimo and carries the cross's aura from then on.
- **No count, anywhere.** The HUD says "De luto", never how many. The libreta's lines name nobody and count nothing.

## Solo

Luto is co-op only. The story a solo run tells (the promise in la libreta) leaves people behind in Cuba, alive and waiting; it has no beat where someone dies, so a solo player never carries luto and the shore's rite spot offers them nothing. What solo gets is the rite as an optional comfort at a memorial: beside a wrecked raft, one hold gives +10 Ánimo, turns the wreck from a place that sinks Ánimo into one that keeps you company, and writes a line in la libreta. `test_luto.gd` has both 1-player cases, offline.

## Numbers (provisional, all data: `duelo_tuning.tres`)

| What | Value |
| --- | --- |
| Ceiling drop per death carried | 15 |
| Most the ceiling drops | 45 |
| Rite hold | 3 s |
| Cross | 2 driftwood |
| Who is in the rite | living teammates within 5 tiles |
| Ánimo from the rite | +10 |
| First island with a shore rite spot | 2 |

## Calls made without the owner

1. The -30 for an ally's death (`survival_tuning.tres`, already in the spec) is applied now, by the same code that weighs the death. It had no caller.
2. One rite lifts every earlier death at once. Asking a party to hold it once per death would turn mourning into a chore and would count the dead.
3. Whoever stands within 5 tiles is in the rite without pressing anything: gathering is the gesture.
4. A death during a crossing counts as the island left, so the rite can be held on landing.
5. A removed player (dropped for 90 s) weighs nothing unless their body had died.
