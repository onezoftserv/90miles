# Proposal: tuning-pass-1

## Why

`run-bot` (2026-12-08) measured a whole run for the first time and left five calls open and four findings unfixed: 13 mends in a lone winning run, a careful lone player who never goes under 40 thirst, four players who run dry on the last reefs behind one knife, a lone rusher who never wins, a reef tour of 90 s against a target of 150, captives pinched to death by crabs, and a player who stands still killed by one land crab in 20 s. The owner asked for the redesign to keep being built without waiting for answers, so the lead made the calls on 2026-12-10 and this change builds them, measures each with the bot (20 seeds each for a careful lone player, four careful players and a lone rusher) and lists them for review.

## What Changes

**The raft** (data)
- A mend gives +35 integrity (it was +20) for the same driftwood, rope and 10 s. A lone careful run takes 8 mends (it was 13): about two a reef. The wear per arrival and the refusal under 30 are unchanged, so skipping stops still sinks a raft.

**Water for one player** (data)
- The sandbar holds 7 coconuts (it was 10). A lone careful player ends the first day thirsty and reaches the coast cay's lagoon under 40: two islands under 40 in a median winning run (it was none). Parties get their share by the per-head rule (11, 15 and 20 for two, three and four).
- The reefs, the seep and the lagoon are unchanged: thinning the reefs further killed runs without making them thirsty (design.md "Water").

**The knife** (data and one rule)
- A coconut can be cracked without a blade: a third use, 6 s instead of 2, thirst +10 instead of +15, no food and no meal. The use button sends it when the first use lacks its blade and the player is thirsty. The knife stays three times as fast, a third richer and the only way to eat a coconut. Four careful players no longer queue for one knife: their lowest thirst in a run goes from 0 to 28.

**Harvest holds** (data and one rule)
- A pick-up that is work to get is taken with a hold, set per pick-up set in `crafting_tuning.tres`: a lobster out of its trap 5 s, rope cut off a trap 3 s, a plank off the empty raft 3 s and its rope 4 s, driftwood off the far rocks 3 s, a bunch in the thicket 1.5 s. The beach's driftwood, the flotsam line, the seep and everything on the first two islands stay a press. A reef's collect-everything tour is 131–164 s with its holds (median 150; 93 s of it walking).

**Crabs** (two fixes)
- A land crab pinches at most 3 times a night, runs off and then leaves players alone: a beach's six crabs take 90 health at most, so a full-health player who never moves is not killed by them.
- A land crab or a raid crab never goes for a player a patrol squad holds or took.

**The bot and its table** (test code)
- The rusher heeds the raft's orange warning (mends a raft under 50, up to it); it used to mend never. The bot cracks a coconut when the knife's holder is more than 8 tiles away, and holds a pick-up's harvest hold.
- The profiling leftovers are gone; the manual scene stops the sea loop before it quits (the "1 resources still in use at exit"); `--set=<resource>:<property>=<value>` tries a number without editing a file; the row prints mends per win.

## Solo

Every number was measured with exactly 1 player first, offline (no hosting, no port, no second peer). A lone careful bot wins 20 of seeds 1–20 (17 before) and 15 of seeds 21–40, in 39 and 42 minutes (45), with 8 mends (13) and 2 islands under 40 thirst (0). Four careful players win 17 of 20 (14); a lone rusher who heeds the raft's warning wins 5 of 20 (0). Solo alternatives: a lone player cracks a coconut exactly as a party member does and works every hold alone; nothing here needs a teammate. Solo tests added: `test_harvest_holds.gd` (4 of 7 cases run a 1-player offline session), `test_use_plan.gd` (3), `test_night_thief.gd` (3), `test_night_raid.gd` (1), and `test_run_bot.gd`'s bands.

## Calls made (for the owner's review)

1. **+35 a mend, not less wear.** Wear is what makes a stop necessary; the mend's size is what makes it busywork. +40 was measured too (7 mends) and rejected: design.md "Mends".
2. **The thirsty islands are the first two.** The sandbar's long day in the sun is where a cut bites without killing, and the lagoon is the relief. This replaces the 2026-11-05 line "one player gets through 3 days on the sandbar on 9 of its 10 coconuts": it is 2 days on 4 of its 7 now, and a run leaves on the first night.
3. **A slower way without the knife, not more knives.** One rule for 1 to 4 players, no new per-head count, and a lost or worn-out knife no longer ends a run.
4. **The rusher's 0% was the bot's rule, not the game's.** A rusher who obeys the warning the HUD shows wins sometimes; one who ignores it still loses every raft.
5. **Holds on the far and the fiddly, none by the landing.** The tour reaches 150 s without a bigger reef.
6. **The bot does not light the fogatica.** Not cheap: design.md call 7.
7. **Not met: "wins most, not all".** A careful lone bot wins 35 of 40 seeds (87%), above the 60–85% the review asked for. This pass removed more deaths than it added; the next one has room to squeeze.
