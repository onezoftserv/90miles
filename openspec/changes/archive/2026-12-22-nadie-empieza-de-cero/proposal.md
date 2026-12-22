## Why

On the fifth run, five of every six lines people say were already heard in an earlier run (48 runs played by a bot that talks to everybody: 85% from run 5 on; Ramón 98%, El Chino 99%). Part of that is how few lines there are, but part is waste: each run starts every list at its first line, so a player who talks to Ramón twice a run hears his first two chat lines five times and never his seventh. `te-conozco` already did this for the libreta, which reads a line again only once the others were read.

## What Changes

- The profile remembers the last 600 lines people said to this install's player. They come along with the keepsakes and stay on that player's body on the host.
- A rotating list (`CYCLE`) starts, for each player, at the lines they have not heard in the runs before, then goes on with the ones heard longest ago. A first run hears the list as it is written.
  Over 40 such runs, chat lines that were already said in the run just before fell from 47% to 22%.
- Several entries of one state with the same priority and the same conditions are now several ways to say it: the one that player has not heard, or heard longest ago, plays. Nothing uses it yet; the next changes write the new greetings on it.
- `tools/text/voices.py` plays run after run on one profile, talking to everybody, and prints what was heard, so the repeats can be measured again.
- "Talk order" stops saying that no line may joke about the missing and that nothing of a talk is kept after the run.

## Capabilities

### New Capabilities

### Modified Capabilities
- `npcs-dialogue`: a requirement on not starting over; "Talk order" follows it and the tone of `reirse-de-to`.

## Impact

`NpcTalk`, `NpcKeeper`, `RecuerdosKeeper`, `CoopSession.ask_carried`, `Perfil`, `PerfilMerge`, `RunSnapshot`, the new `YaDicho`. The message a joining client already sends carries one more bounded list of numbers. No simulation rule reads it.
