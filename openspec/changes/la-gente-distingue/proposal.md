## Why

Two friends played side by side and what each one read was compared. The people of the game keep a favour, a tribute or a robbery for the whole party, but they spoke of it as if there were one player.

- A companion a friend had brought along never said who he was. The first talk with Papo, for whoever was not at the cay, was "my flask is dry", and the libreta wrote him down as somebody just met on the shore.
- Both were asked for Ramón's wood. One brought it, and the other went on looking for driftwood: the errand vanished from the libreta without a word.
- "The padlock gave without a sound", read somebody at the other end of the cay who had never seen a padlock.
- Yoyo asked for his parts with the motor running, Eusebio for the tribute his neighbour had just paid, and Garrido read out the fine for a lobster that was already settled.
- When a friend robbed the camp, everybody lost the Ánimo and everybody read the same words, so whoever was fishing learned that somebody had robbed somebody.

## What Changes

- A companion says who it is and what the deal is, once, in one line of its own, to a player who never talked with it, in this run or an earlier one, before a friend brought it along. That talk is no first meeting for the libreta.
- What Ramón asks for in a low voice while Garrido looks on is in the libreta like any other errand, alone or with friends. It was left out.
- A player who was asked for an errand too reads who did it: "Papo ya cumplió ese encargo: lo de Ramón."
- An opened or broken domino padlock names, to the others, who opened it and which lock it was.
- Yoyo, Eusebio and Garrido greet whoever comes after a friend settled as somebody whose people have already paid.
- The robber of a camp reads that they did it; the others read who.

A player alone reads what they read before, but for the robbery, which now says "you robbed them" in Spanish as it did in English, and for an errand asked in a low voice under Garrido's eye, which is now in their libreta.

## Capabilities

### Modified Capabilities

- `npcs-dialogue`: whoever a friend brought along, an errand a friend did, who comes after a friend settled, who robbed them.
- `island-generation`: who opened the locked box.

## Impact

- Code: `NpcTalk`, `NpcKeeper`, `CompanionKeeper`, `DominoKeeper`, `BalserosKeeper`, `InformerKeeper`, `InspectorKeeper`.
- Sent: four messages the host already sends carry one more number, whose player did it (`set_quest`, `set_favour`, `set_open`, `tell_robbed`).
- Saved: per companion, which players it still has to introduce itself to. A run saved before has none, and nobody is introduced twice.
- Words: one state `presento` in each of the ten companions' talks, `greet` with the tow (Yoyo), `greet_paid` (Eusebio), `greet_bribed` (Garrido), two robbery notices in Spanish, five lines of the HUD.
- No rule of the game changes.
