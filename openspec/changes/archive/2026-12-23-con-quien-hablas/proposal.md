# con-quien-hablas: whoever calls you can be seen, and answers when you press E

## Why

On island 2 somebody shouts "¡Eh, familia! ¡Pa'cá!". They stand right behind a palm, in one clump with the workbench, the arrow post and their own pile, and beside them E offers the bench, the palm and the post: seven presses and never a word. On island 1 the first person of the game stands behind a palm's trunk, a blue scrap on each side of it.

Measured on 32 runs, 192 islands of every kind, 611 people, mates and piles:

- 82 were hidden by a palm (a quarter or more of the figure under its trunk or its crown). The balseros who call you on the coast cay were, every single time.
- 143 stood right beside something fixed that answers the same button, or beside a page.

And a set piece you wait for says "(te toca en 355 s)" beside a clock that counts hours, and "your turn" of a wedding.

## What Changes

- People, their mates and their piles stand where a player sees them and has nothing else to use beside them, while the island has such a cell about as near. Where it has none, they stand where they did.
- Within reach, a person to talk to goes before a palm, a bench, a post or a sign, unless the thing is clearly nearer. The thing still answers from its other side.
- The wait of a set piece is told in the clock's hours: "(faltan 12 h)", then "(ya casi)" and "(¡ya es hora!)".
- The trees of the monte, which are only drawn, turn see-through round a camp's mates and its pile as they do round everybody else.
- What a seed lays lies where it lay: items, animals, set pieces, the locked box, the slogans and the found pages.

## Capabilities

### New Requirements

- `npcs-dialogue`: "Whoever talks is seen".
- `art-pass`: "A camp shows through what stands before it".

### Modified Requirements

- `npcs-dialogue`: "A standing NPC on the journey", "What a favour lays".
- `player-movement`: "Interaction".
- `island-generation`: "A choice that takes time".

## Impact

- `NpcPlacement`, `NpcKeeper`, `BalserosKeeper`; `DominoKeeper`, `ConsignaKeeper`, `FavourLays`, `BoatmanKeeper` and `FoundPages` keep their dice; `InteractionPicker`, `Interactable`, `npc.tscn`; `GrowthView`, `BalseroMate`; `SetPieceSite`, `DayStrip`, `hud_text.tres`.
- Nothing new is sent between peers: the host chooses the cells and tells them as before, and every peer's prompt comes from the same picker.
