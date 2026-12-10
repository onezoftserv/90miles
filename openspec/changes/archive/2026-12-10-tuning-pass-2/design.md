# Design: tuning-pass-2

## Measured (run bot, seeds 1 to 20, 2026-12-10)

| | careful solo | careful four | lone rusher |
| --- | --- | --- | --- |
| After landing-grace | 17 | 14 | 1 |
| A wear floor of 10 for every raft | 18 | 12 | 12 |
| The floor for a raft that set out at 50 or more | 18 | 12 | 12 |
| The floor for a raft that set out whole (shipped) | 18 | 14 | 1 |
| ...and 0.8 per extra player (shipped) | 18 | 18 | 1 |

The four-player column of the last row was run with `--set=res://resources/party_tuning.tres:consumable_per_extra_player=0.8` on the same code; solo and the rusher do not read that number.

What an island holds on landing (seed 13 solo; seed 17 for four, where players had already died):
solo 7, 10, 5, 4, 3, 2 coconuts on islands 1 to 6; a party of four 20 and 28 on the first two.

## Decisions

- **D1. Protect the raft that set out whole, not every raft.** A floor for every raft took the lone rusher from 1 win to 12 in 24-minute runs with island stays of 20 s: the lashing wear, which is what makes a party stop, stopped mattering. The rusher mends to the warning line (50), so a threshold of 50 protects it just as well. Only "whole" separates the two: the careful player mends three times instead of two and is paid for it.
- **D2. 90% of the maximum.** A mend gives 35, so a raft is brought to 100 or left at 65 to 80; 90% reads as "fully mended" and works for a fitted raft's higher maximum.
- **D3. Floor 10.** Under the refusal line (30), so a stop to mend is still forced; two or three mends make it whole again against a rebuild's six driftwood, two tubes, three rope and 100 energy.
- **D4. The sea can still break a raft.** The rule is about the wear only. Two rocks and a squall still lose a whole raft at sea.
- **D5. The player is told.** One prompt line at the raft when it would set out whole. The warning and refusal lines keep their place.
- **D6. 0.8 per extra player.** 0.6 was set on 2026-12-08 so that a party would not pay less per head than one player. The bot shows it pays more: its stays are as long as a lone player's. 0.8 leaves a party 15% short per head, still thirsty on two or three islands of six.
- **D7. Thinning by stage is left alone.** Late reefs hold two or three coconuts; with the raft no longer lost that is a short stop, as meant.

## Reference games

`reference/` was not cloned in this cloud checkout, so no file is named. Borrowed, as an idea only: preparation buys insurance, not immunity (the roguelikes' item identification and resistances work this way). Don't Starve Together (wiki pages "Boat", "Boat Patch"): a boat is patched, not rebuilt, as long as it has any hull left; we take that a prepared vessel degrades to "needs mending" and not to "gone". Rejected: its leaks that sink a boat over time on land.

## What is left

- Solo seeds 4 and 10 still end in a capture on the coast cay. With four players the captures went away in this sample with more water; whether that holds needs more seeds.
- The lone rusher wins 1 of 20 (5 before the waves).
- The careful bot does not yet light a fire or sleep.
