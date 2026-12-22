# Weather and tide review, 2026-12-22

The question: when the sky or the sea changes, does the player learn what it means for them, in time to use it? Method: every weather's and the tide's data and code read for what they do, then checked for a line that says it; the new lines looked at on screen, alone.

## Findings, worst first

| # | What happens | Fix |
| --- | --- | --- |
| 1 | The tide that floods the cave takes energy, morale and an item in hand, in silence: the code announces it and nothing listens | `la-cueva-avisa` |
| 2 | A squall keeps the patrol in port for two minutes, the best moment to leave a watched island, and nothing says so as it falls | `ahora-es-cuando` |
| 3 | The back of the reef's cave opens only at low tide and holds a good find; nothing says so | `la-cueva-avisa` |
| 4 | The breeze after a squall is the only wind the sail works in, and it comes and goes without a word | `ahora-es-cuando` |

## What holds up

- **The squall is forecast** 90 s before its line on the horizon, in the player's own voice, and the weather window keeps it in sight.
- **The hurricane, the norte, the king tide, the red tide, the heat dome and the fog** each say what they are and what to do.
- **The last tide on the final bar** has its countdown, its steps and its lines.
- **What a squall can take** (a worn hat) is warned before the blow.

No chance, time, cost or effect was changed.
