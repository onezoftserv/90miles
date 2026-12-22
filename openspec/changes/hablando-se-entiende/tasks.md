## 1. Rules

- [x] 1.1 `NpcTalk.exchange_with`: the state `con_<other>` with its two lines.
- [x] 1.2 `NewsKeeper` (host): two companions near each other and near a player who has not heard it; the answer once the opening can be read; once a run; quiet after a loss and in the hurricane; saved with the run.
- [x] 1.3 A call shows over the head of whoever its line belongs to.
- [x] 1.4 Tania's "not for a while" is followed by a line of small talk.
- [x] 1.5 Quiet after every loss, a second one and one at sea included, and news over the head is told to everybody on the island at once (two faults of `se-corrio-la-bola`, found in review).

## 2. Lines

- [x] 2.1 Forty-five exchanges, ninety lines, Spanish and English.
- [x] 2.2 Read by three reviewers (Cuban voice, English, facts).

## 3. Checks

- [x] 3.1 `test_hablando_se_entiende.gd` (one player, offline): every pair has an exchange that fits its window in both languages; opener and answer in order and over their own heads; once a run and not again in a later one; news first; quiet in the hurricane and after a loss; near each other and near somebody; no answer from somebody who is gone.
- [x] 3.2 `test_se_corrio_la_bola.gd` (one player: a loss at sea, a second loss) and `test_se_corrio_la_bola_net.gd` (two games: told once to both, a friend who dies twice).
- [x] 3.3 `test_la_pausa_larga.gd` for the saved run; the language and companion tests; the full suite in CI.
