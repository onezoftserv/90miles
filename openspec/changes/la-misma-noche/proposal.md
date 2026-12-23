## Why

Sleep began to pay energy by the second (`el-sueno-cunde`), and reading what the game says since against what it does, four lines of the night were not so:

- **The energy offered to a friend.** By a small fire with 70 s of wood left the host reads "(+49 de energía)" and the friend beside them "(+100 de energía)", and gets 49 before the fire dies. Only the host counts a fire's wood; a client took it to burn for ever until its last minute.
- **"Fogatica y [R] al lado: la noche vuela."** With friends the night flies only when all of them lie down, and never while one is out at sea. Whoever spends two sticks and tinder on that line alone gets the energy and an ordinary night.
- **"1 de 3 descansan. [R] y el tiempo vuela."** Pressing it makes them two of three, and time does not fly.
- **"Con el ciclón encima no se acuesta nadie."** The family's bed says so while the hurricane blows, under the very roof where the hint reads "[R] Echarte a aguantar" and lying down passes the four minutes in twelve seconds.

## What Changes

- The host tells every screen the tens of seconds of wood each fire has left, and a friend's offer is counted from them: never more than what is paid.
- With friends on the island the tip says that everyone has to lie down; with one of them at sea it is not given.
- "Time flies" is read by the last one up. The others read how to join.
- The bed says that it is for after the hurricane, which is true warned and blowing. Refusing to wait for the dark under a warning has its own line.
- With exactly 1 player, offline: the tip, the offer and the wait are the same; the bed's line and the wait's are the new ones.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `survival-meters`: what a night's sleep pays on a client, the bed's refusal, and the wait's under a warning.
- `ui-shell`: the rest hint and the count of friends who rest, with more than one player.

## Impact

- Code: `fire.gd` (one number more in its synchronizer, sent about every ten seconds of a lit fire), `rest_keeper.gd`.
- Data: five lines in `hud_text.tres`, one of them changed.
- No rule of sleep, energy or time changes.
