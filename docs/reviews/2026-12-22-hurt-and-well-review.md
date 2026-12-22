# Getting hurt and getting well review, 2026-12-22

The question: when something hurts a player, does the game say what it is and what ends it? Method: every status, its source and its cure read in the code and the item data, and the start of bleeding, poison and a sting looked at on screen, alone.

## Findings, worst first

| # | What happens | Fix |
| --- | --- | --- |
| 1 | Bleeding, a sting, poison and sunstroke show a named row and never say what ends them. Only sunburn does | `lo-que-te-cura` |
| 2 | A player with aloe in the bag bleeds for two minutes beside it, with nothing pointing at it | `lo-que-te-cura` |

## What holds up

- **Every status has a named row with its time left**, and the health still to be lost is marked on the bar.
- **The item in hand says what it cures** and how much of its health would be wasted.
- **The end of each is said** ("Sin sangrado", "Sin veneno").

## For the difficulty work (numbers, not changed)

- **Health hardly comes back.** No food gives any, and neither does an ordinary night's sleep. Aloe gives 5, noni and the homemade serum 10, the expired pills 30 or poison; Dayana heals who sleeps near her, and a day in the storm key family's bed restores everything. `docs/GAME_DESIGN.md` §4 lists rest as a way to recover health, and the game does not do it.
- **Aloe is laid by hand in few places**: the coast cay's dunes, the lighthouse garden and one set piece. The médico starts with it.
