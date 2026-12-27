## Why

Whoever lies on the ground or has died goes on reading the screen, and it goes on talking to them as if they were on their feet. A dead friend is sent for tubes on an island nobody is on any more. Another, dead for a quarter of an hour, is told to eat and drink something. The one who lies on the deck with no strength is ordered to shoo the shark, paddle and plug the hole. Yuni, on the ground with thirty-eight seconds left, is told to lend a hand to the friend who has just come back. And whoever is on their feet is not told what they need: that Yuni lies on the next shore and will need a drink the moment they land, that Maikel has a minute left on the same raft, or that a friend who died twice is not coming back.

## What Changes

- The goal of whoever died is about the friend they watch: on the ground with so many seconds, or at sea; ashore they read the raft's news ("Pa' la balsa: 2/5 sogas", "La balsa 'tá lista pa' zarpar") and no errand.
- At sea, whoever is on their feet reads who is down, how long they have and that they need water on landing.
- Whoever lands on the ground reads that they made it; and whoever is still on the island, that a friend did and what to bring.
- A death that is the last is told to the living, and coming back says that it happens once.
- On the ground, that a friend is back reads as help that has come.
- A danger is called to whoever lies on the deck without the order.
- A companion's death is told to a dead player in words for up there, and waits while its reader lies on the ground.
- A page of the libreta that waited through somebody's last minute does not open as they die.
- Whoever the guard holds in the sun complains of the sun and of the guard, and is not sent under a roof or into the water by their own mouth (twelve lines, in `lines.md` of `a-dos-pantallas`).

| When | Spanish | English |
| --- | --- | --- |
| goal, dead, the friend is down | %s 'tá en el suelo · %d s | %s is down · %d s |
| goal, at sea, a friend is down | Al llegar, agua pa' %s · %d s | Ashore, water for %s · %d s |
| goal, across and on the ground | Llegaste, pero no te puedes parar | You made it, but you can't stand up |
| a friend across, on the ground | %s llegó a la otra orilla, pero no se puede parar: lleva algo de tomar. | %s made it across but can't stand up: bring something to drink. |
| a friend's last death | %s ya no vuelve en este viaje, pero sigue mirando y opinando. Dale, que falta menos. | %s isn't coming back this run, but is still watching, with opinions. Keep going: there's less to go now. |
| you are back | Volviste: débil y sin na' en la bolsa. Se vuelve una sola vez por viaje: cuídate. | You're back: weak, with nothing in your bag. It only happens once a run, so watch yourself. |
| a friend is back | Volvió %s: débil y sin na' en la bolsa. Échale una mano, que otra vuelta no hay. | %s is back: weak, with nothing in the bag. Lend a hand: there's no second time. |
| the same, on the ground | Volvió %s, y justo a tiempo: sin na' en la bolsa, pero con piernas pa' buscarte agua. | %s is back, and just in time: nothing in the bag, but legs enough to find you water. |
| a companion dies, to a dead player | Se nos fue %s. Hazle un huequito ahí arriba, que viene con cuentos. | We've lost %s. Make some room up there: there are stories coming. |

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `ui-shell`: the goal of whoever died, a friend down across the sea, who comes back and who does not, what waits for whoever is on the ground, what a captive says of the heat.
- `crossing`: a call its reader can obey, for whoever lies on the deck.

## Impact

- Code: `Objective`, `RunHud`, `MateWatch`, `CrossingHud`, `CrossingCalls`, `GameShell`, `LibretaKeeper`, `MeterVoices`; words in `hud_text.tres`, `se_nos_fue.tres` and `meter_voices.tres`.
- No rule changes: who falls, for how long, who comes back and what stands them up are as they were. Nothing new is sent or saved.
- A player alone reads four things differently: in the guard's hands, what they say of the heat; on the ground, the notice of a low Ánimo no longer tells them to light a fire, and a companion's death waits until they are up; and at sea, in the seconds their bonuses give them on the deck, the calls keep the danger and drop the order.
