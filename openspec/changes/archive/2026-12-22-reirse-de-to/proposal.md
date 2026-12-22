## Why

The owner, 2026-12-22: "make sure the dialogs are not too depressing, lets try to keep it a bit fun. like the cubans that laugh of their problems". The game already jokes about the queue, the ration book and the blackouts, but it went silent whenever someone was missing: Ramón asked the sea about his son and the sea said nothing, Caridad cried over twenty years of letters, every rite on the shore ended in "no hacía falta", and an ending with a loss closed on an empty chair and no word. Those are the lines a player who loses reads most, and a player who comes back meets Ramón's in every run.

## What Changes

- About 115 lines that were only sad now laugh too, in Spanish and in English: Ramón, Caridad, Doctor Alfredo, Marisol, Yunior and his uncle, Tomás, the endings with a loss, the rites and the crosses, the libreta's promises and its days of mourning, four things that drift by at sea, and the words of a dozen things and places (the empty raft, the skiff, the feral dogs, the uncle's watch, Caridad's list).
- What happened stays true and what a player must know stays said: Rolandito is still missing, Octavio is still dead, the watch is still the uncle's.
- Marisol has not seen her husband since the raft flipped, and says he must be looking for parking. Nobody in the game says he drowned any more.
- `docs/LORE.md`'s rule "Nothing jokes about the dead or the missing" becomes: the living laugh, at their own troubles and with whoever they miss; nobody laughs at a death, and the game still never shows a count.
- `CLAUDE.md` states the tone, so new lines are written to it, and a test names a line that speaks of a death without anyone having looked at it.

## Capabilities

### New Capabilities

### Modified Capabilities
- `npcs-dialogue`: a requirement on the tone; Yunior's blue-cap line in the endings.
- `libreta`: the mourning lines may laugh.

## Impact

Text fields of `game/resources/**/*.tres`, the tests that quote them, one new test, `CLAUDE.md`, `docs/LORE.md`, `docs/GAME_DESIGN.md`. Nothing in the simulation changes and nothing new crosses the network.
