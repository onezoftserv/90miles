# Companions, quests and endings review, 2026-12-22

The questions: how often does a run meet a companion or start a quest, does the game say what they want and what it leads to, can every quest be finished on every route, do companions help or mostly cost, and is each ending earned and different? Method: 49 dealt runs (seeds 1 to 49) read for who stands where, how far from the landing, and what lies on the island where each thing is asked; the run bot, careful and alone, on seeds 1 to 20 with nobody, with Papo, and with three companions it shares water and food with; every quest, talk and ending file read against the code that plays it.

## Findings, worst first

| # | What happens | Fix |
| --- | --- | --- |
| 1 | Talking is recruiting. Eight of the nine companions joined as their first line ended, with no word from the player. What they ask is real, and leaving one later is a loss that rules out *Todos* | `vente-conmigo` |
| 2 | What people ask is said once and kept nowhere. A run hears four or more asks. Every favour has journal text in both languages that no screen showed | `lo-que-me-pidieron` |
| 3 | The endings forgot who was aboard. In *Los que llegamos*, where nearly every party that lost somebody lands, six of ten companions arrived and were not mentioned; in *El Niño*, only Ramón was; a lone survivor's *Solo* remembered two of the ten; on the cutter's deck, two | `nadie-falta` |
| 4 | On the last cay Ramón sent the player after four traps that lie on the first reef, for a ride to a next cay that does not exist | `lo-que-si-hay` |
| 5 | Dayana, found only on reefs, asked for an aloe. It grows on the coast cay and the lighthouse key, and on 0 of 42 reefs | `lo-que-si-hay` |
| 6 | The motor's four nails are short on 7 of the 21 islands where it is asked, 5 of them the rocky key. A Mecánico, Papo, or nails carried from before also do it | left: the libreta keeps the ask and nails travel |

## What holds up

- **Meeting people is not the problem.** Every one of the 49 runs could meet a companion: one in 3 runs, two in 14, three in 22, four in 10. The first stood on island 1 in 8 runs, 2 in 18, 3 in 18, 4 in 5. Ramón is in every run, the other balseros in 94%, El Chino in 63%.
- **The rare ones are rare on purpose**, but two are very rare: Dayana 10% and Tania 12% of runs, and Rosita 8%.
- **The photo is in every run on every route**, so Ramón's story can always be finished. Yunior's charger can be found in 12 of his 12 runs and the watch in 8.
- On the island where it is asked there is always rope for the other balseros (55 of 55), a tarp for Yamilé (11 of 11), a palm for the tourist (11 of 11) and wood for Ramón (76 of 76). Caridad's drums are laid as she asks.
- **Each ending's own scene is different**, and each is reached by something the player did. What was missing was the people.
- The launch prompt already names who would stay behind.

## For the difficulty owner

Not changed here, because it moves numbers. **A companion costs more than they give.** Same seeds, careful bot alone, sharing water and food as they are asked for:

| Along | Wins of 20 | Deaths by thirst or hunger |
| --- | --- | --- |
| nobody | 12 | 3 |
| Papo | 7 | 12 |
| Papo, Dayana and Yusnavy | 5 | 12 |

The bot gives before it needs and does not plan its route round the extra mouth, so a person would do better, and it does not value what a companion does for Ánimo or in the endings. The direction is clear all the same: the more people someone brings, the less likely anyone lands. *Todos* needs them alive. The first things to look at are how much of a flask a full flask is worth and how long one lasts. With `vente-conmigo` the cost is at least chosen.

Logs and scripts: `companions-review-2026-12-22/` in the project's files.
