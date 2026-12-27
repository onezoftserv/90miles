# The wave has the last word

## Why
Twelve more whole runs of the bot were read as the screen shows them (2026-12-27). At sea two things were still said at a bad time.

- A swell sweeps off whoever is loose and does not hold on as it lands. In its last second or two the row told of a rock called just then, which was still 3 to 5 s away. The player paddled and was thrown in the water.
- "That one landed close! Get down, get down" was said of a bolt that fell in the sea. At sea a bolt strikes only by the mast, so there was nothing to get down from.

## What changes
- **A swell about to land keeps the row** for whoever is loose: its last 1.5 s are its own, and whatever is called within 3 s of it is read as it passes. A line said once does not lose its time to the wave.
- **A bolt in the water gets a word of its own**, with no order in it, once a crossing. The lesson is kept for the mast.
- **The Strait's opening promises no reward for speed.** It said "a squall if you dawdle", but the squall comes in nearly every crossing there, however fast the raft is. It says that one nearly always comes.

## Impact
- Specs: `crossing`.
- Code: `CrossingHud` (`danger_now`, `_calls`), `CrossingText.grip_s`, `LightningWatch`, `LightningTuning`; words in `voz_propia.tres`, `lightning_tuning.tres` and `estrecho_tuning.tres`.
- No number of the simulation changes, and nothing is sent.
