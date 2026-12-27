## Why

Forty runs played by the bot were written down as the screen showed them and read in order. The people ashore turned out to have no memory and no window. Eusebio wishes everybody a good morning at two in the morning; Caridad lets people in out of a sun that is under water; El Loco offers shade in a squall. The rafters who got their rope hail the player as a stranger on the next cay, and say they are stranded on every cay they turn up on. The smugglers recite four lines to somebody they recited them to twelve minutes before. The ones with the washing-machine motor go on shouting about oars while a squad of guards walks past. Ramón, met at his boat, introduces himself again at his traps, and as a companion he has three things to say. And Rodríguez, who catches a player who has not left the first cay, sends them "back to the cay you came from", and after saying goodbye he goes on reading.

## What Changes

- Whoever is ashore says nothing that is false at some hour or in some weather, unless the line is held to it. El Loco has a greeting for a squall and one for the night.
- The rafters with the rope and the ones with the motor hail whoever helped them as a friend. Whoever talks to them first is not hailed after it.
- The motor people let their hail be read before they argue. While a squad is out they do not argue: one line as it lands and one once it is gone.
- The smugglers tell each player the whole deal once a run and in short after that, know whom the guard brought back, and have three things to say to somebody they are robbing.
- Ramón knows whom he knows: at his boat, on the reef after his boat, and when the trap is mended by an old hand. Six more chats, three more ways to be hungry, and something to say about the hurricane that is blowing and about the capture he was in. His chat about "this last stretch" waits for the last cay.
- What goes on now comes before what is over in Ramón's news, and after a loss.
- An old acquaintance (Ramón, Fefa, Tito, Caridad, Mirta, El Loco; Rodríguez too) is greeted as one at the fourth meeting, not the fifth.
- Caught on the first cay, the player is told they stay on it. On every return the act is read first and Rodríguez's goodbye is the last word.
- 71 texts in Spanish and English: 47 new, 24 reworded (`lines.md`).

## Capabilities

### New Capabilities

### Modified Capabilities
- `npcs-dialogue`: "Nobody ashore tells the wrong hour", "Friends are hailed as friends", "The smugglers tell the deal once", "Ramón remembers where you met" and "What goes on now comes first" added; "One favour" and "The other raft" modified.
- `guardacostas-stealth`: "Caught on the first cay" and "The act before the goodbye" added.
- `content-data`: "The island index condition" added.

## Impact

`game/scripts/npc/balseros_keeper.gd`, `smugglers_keeper.gd`, `carrier_talk_keeper.gd`, `game/scripts/crafting/condition_check.gd`, `game/scripts/stealth/capture_scene.gd`, `game/scripts/run/run_snapshot.gd` (one kept field), and fourteen talk files. Two run flags (`<skipper>_junto_al_bote`, `captura_en_el_mar`). Nothing a favour asks or pays, a deal costs, a robbery takes or a capture decides changes.
