## Why

A camp of balseros is heard before it is seen, and it has shouted "¡Eh, familia! ¡Pa'cá, pa'cá!" in every run since it was built. So have the smugglers, the fisheries inspector, the informer, the committee and the boatman: one sentence for each thing they shout. The three with the washing-machine motor have a quarrel of seven lines, the same seven, in the same order. And a companion who has four ways to be hungry opens each run with the first.

## What Changes

- Each of the 29 things the people ashore shout gets one or two more ways, and the quarrel two more quarrels: 70 lines in Spanish and English.
- The game picks the way this player has not read, and then the one read longest ago, as it does with greetings and with the coast guard. Two warnings that belong together stay together, and a quarrel that is over starts another.
- The companions' calls over their head (hunger, a refusal, a stone thrown, a pill) stop beginning each run with their first line.

## Capabilities

### New Capabilities

### Modified Capabilities
- `npcs-dialogue`: "A shout in other words" added.

## Impact

`Gritos`, a helper `NpcKeeper` holds on each peer; `NpcKeeper.call_out`, `CompanionKeeper.call_out` and `call_routes`, and `BalserosKeeper.bicker` ask it for the words. Eight `*_talk.tres`. The messages from the host are the same ones, so nothing new is sent and an older game understands them.
