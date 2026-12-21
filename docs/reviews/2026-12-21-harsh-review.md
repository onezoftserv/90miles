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
