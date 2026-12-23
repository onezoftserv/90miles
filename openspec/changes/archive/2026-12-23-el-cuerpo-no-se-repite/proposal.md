## Why

Counted over 21 runs of three players who keep their profile, the speech bubbles that come back most are the ones a body says: the sun, the tiredness, a burn. A run says four of the eight heat lines at each step, picked from its seed, so a third of the lines had also been read in the run before, and "¡Qué clase de sol!" in nine runs of twelve. The lines said once in every run (the first swim, the burn, the sunstroke, a wound) had two ways each. And a wound that came back in the same run was said in the very same words, because only the meters' own steps were counted.

## What Changes

- Each set of lines goes on where the last run left it: first the line this player never said, then the one said longest ago. The host's profile picks for the party, so every screen still shows the same line over the same head.
- Within a run every set takes its turns, a wound's, a cure's and the water's too.
- 67 more lines in Spanish and English: fourteen for each heat step and for half energy, twelve for a quarter of energy, six for the burn, the sunstroke and the first swim, five for bleeding, a sting and running out of breath, and more for the rest.
- A run left for later remembers what was read on the island it starts again, and a run given up, or replaced by a new one, was read all the same.
- A friend who joins late, or comes back, reads the same words over the same head as everybody.

## Capabilities

### New Capabilities

### Modified Capabilities
- `ui-shell`: "Spoken meter lines".
- `core-services`: what a kept run remembers of the words read, and their order when two windows save.
- `npcs-dialogue`: a run given up was read all the same ("Nobody starts over"), and 1000 lines are kept.

## Impact

`meter_voices.tres`; `voice_turns.gd` (new), `meter_voices.gd`, `meter_voice.gd`, `game_shell.gd`, `coop_session.gd` (two more keys in the state a joiner gets), `run_snapshot.gd`, `run_save.gd`, `run_save_keeper.gd`, `recuerdos_keeper.gd`, `libreta_keeper.gd`, `perfil_merge.gd`. Words only: nothing in the simulation reads them.
