# Harsh review, 2026-12-21

Main at 5dfaa39, after about 150 merges since the last review (2026-12-12). Method: two code reviews (co-op state; rules and data), the run bot over 56 runs, and a first-launch capture. Each finding below was read back in the code before it was listed.

## Balance: leave it alone

| Player | Wins | Target |
| --- | --- | --- |
| Careful, solo, nothing carried | 10 of 20 | 35 to 55% |
| Careful, four players | 5 of 12 | 35 to 55% |
| Veteran, solo | 8 of 12 | at most 65% |
| Novice, solo | 0 of 12 | at most 15% |

The veteran row is one win over its cap in 12 runs, which is noise. No script errors in any run.

## Findings, worst first

| # | What happens | Fix |
| --- | --- | --- |
| 1 | Falling overboard strips the life vest you are wearing, and it cannot go back on at sea | `lo-tuyo` |
| 2 | A battery, motor or drum left by the raft is lost: it never sails with it | `lo-tuyo` |
| 3 | A teammate whose connection drops while the party sleeps has 15 s to come back, not 90 | co-op pull request |
| 4 | A companion dies at sea because the rider beside them reconnected | co-op pull request |
| 5 | Items an action gives you vanish when the bag is full | `lo-tuyo` |
| 6 | The Pescador's salting can eat a finished sancocho | `lo-tuyo` |
| 7 | Salt turns rotten fish into food that never spoils | `lo-tuyo` |
| 8 | Dominoes seat a disconnected teammate, and the night is lost | co-op pull request |
| 9 | Clients never see that the second talk with the smugglers pays them everything | co-op pull request |
| 10 | Yunior stands still while the player who fed him is at sea | co-op pull request |
| 11 | A dead or abandoned El Chino still guarantees the smugglers' deal | co-op pull request |
| 12 | Killed by a waterspout, told it was rocks | small-fixes pull request |
| 13 | Deaths by hurricane and lightning are named in Spanish in the English game | small-fixes pull request |
| 14 | The tiger's pass can land inside the cutter's cleared window | small-fixes pull request |
| 15 | The clock reads "Cen 14h": the moon sits against "en" | small-fixes pull request |

Not reviewed: what survives a rematch, joining while the whole party is at sea, the hurricane and lightning keepers, trades.

## Second pass (2026-12-22)

Thirteen more, each reproduced by a script or traced through its whole call path, plus one lead confirmed afterwards.

| # | What the player sees | Fixed in |
|---|---|---|
| 16 | The secret cay keeps the last reef's norte: no sun for the still, a rougher crossing | `el-ultimo-en-llegar` |
| 17 | A heavy find that sails to the secret cay vanishes | `el-ultimo-en-llegar` |
| 18 | A friend who joins at the summary lands alone on the dead run's island | `el-ultimo-en-llegar` |
| 19 | Reconnecting after the cutter's devuelto reads "Llegaste" and banks a win | `el-ultimo-en-llegar` |
| 20 | A raft lost at sea still brings its heavy find | `el-ultimo-en-llegar` |
| 21 | After a rejoin, a trader already met never trades, and an informer or inspector takes the held item unannounced | `lo-de-la-mano` |
| 22 | Using or paying takes the unit from another stack | `lo-de-la-mano` |
| 23 | A craft with a full bag spends the time and energy and makes nothing | `lo-de-la-mano` |
| 24 | "Echar el cordel" follows every step along a shore, and swimmers | `lo-de-la-mano` |
| 25 | "Cómo se juega" covers what the balsero says | `lo-de-la-mano` |
| 26 | A trader and a trap name an unknown plant | `lo-de-la-mano` |
| 27 | Four item descriptions promise what the rules do not do | `lo-de-la-mano` |
| 28 | Rotten food comes back fresh from a trap or a dead fire, a swig of rum as a bottle | `lo-de-la-mano` |
| 29 | A split party's second raft overwrites the first's heavy find | `el-ultimo-en-llegar` |

Run bot with every fix in (careful, solo, seeds 1 to 20): 10 wins of 20, the same as before the fixes. Four careful players, seeds 1 to 12: 6 of 12; the earlier 5 of 12 used other seeds.

Left as it is: a player who joins on the final sandbar after the tide forced the party out plays on alone on the flooded bar while the others wait. That is the split-party rule every island has, and the raft site still takes a raft there (read, not played).
