# Nights review, 2026-12-22

The questions: what does a player meet between dusk and dawn, can they see what to do with it, and do light, sleep and the raids work together? Method: the rules of the night read (the clock, the dark, sleep, fires, raids, the patrol's searchlight); the hours of arrival, stay and departure on every island counted in 80 earlier bot runs (20 each of careful, novice and veteran alone, and four careful players); the first minutes of a night and a sleep looked at on screen, alone.

## Findings, worst first

| # | What happens | Fix |
| --- | --- | --- |
| 1 | Sleep is the answer to a night with nothing to do: time runs six times faster and dawn gives back 50 of energy. Nothing says so to a player who is not already beside a fire. Islands 2, 3 and 4 are nearly always reached in the dark, and pressing the rest button only answered "Sin candela ni techo no se duerme" | `el-sueno-que-paga` |
| 2 | A small fire burns exactly as long as the sleep that pays, so a player who lights one and lies down is always short by the second it took to lie down. They wake when it goes out, and dawn says "casi no pegaste un ojo" after most of a night asleep | `el-sueno-que-paga`: a sleeper with wood is woken while the fire can still be fed. No number changes |
| 3 | Dawn pays all or nothing at 5 hours, and nobody could know: not the hours, not how many they had, not that the night left was already too short | `el-sueno-que-paga` |
| 4 | A long line on the rest strip covered the Ánimo bar | the same change |

## What holds up

- **The dark reads.** The player sees about two and a half tiles, the shapes beyond stay visible, and a fire opens a wide circle.
- **The night is the time to leave**, and the game says it: the clock, the objective row and the launch all agree. That is why the bots launch in the dark.
- **The raid and the sleep fit.** The warning wakes everyone, the pace drops to normal at once, and what was slept is kept.

## For the difficulty owner

Not changed here, because it moves numbers.

- **Whole nights ashore are rare.** A careful lone player spends one on 7 of 115 island stays, a novice on 4, a veteran on 14, four players on 29. What only a full night shows (the dominoes, a long raid, the nasa left till morning) is seldom seen.
- **Arrivals leave little night.** Those who land in the dark have a median of 89 s of it left when careful, 202 when novice, 160 when veteran and 208 with four players. The sleep that pays needs 150 s and a fire first, so it was open to 22 of 63 careful arrivals, 24 of 41 novice, 31 of 63 veteran and 44 of 72 with four.
- **The small fire's 150 s and the paid sleep's 150 s** are the same number. Any fire a little longer, or a sleep a little shorter, and one fire would be enough.
- **The run bot never sleeps by a fire**, so no win rate says anything about sleep.
