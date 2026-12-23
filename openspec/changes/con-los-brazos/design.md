## Reference games

- **Shattered Pixel Dungeon**: `Rankings.java` keeps the cause of the end, not the plan the hero had, and words the row from it. Borrowed: read how the crossing ended.
- **Brogue CE**: `victory` in `RogueMain.c` words the last line from what the player carried out. The same idea.
- **DCSS**: `ouch.cc` and `hiscores.cc` tell the end from what happened on the last turn. The same idea.
- **Don't Starve Together**: no ending of this kind (`docs/REFERENCE_DST.md`, the end of a world); nothing taken.

## Decisions

1. **Broken means at the end.** A raft floated again (`a-flote`) lands as a raft: `CrossingResult.broken` is already false then. A rider who was in the water beside a whole raft still lands with her.
2. **The ending has its line already.** Every landing scene says the swimmers; `vessel_of` answers SWIMMERS and the picture, which asks the same function, leaves the raft out.
3. **A pool of its own for the summary** (`wrecked`) and not the swim's: "que diga que vino en crucero" is for who chose to swim. The two lines name no vessel, since a boat or a board breaks as a raft does.
4. **"Se fue en: Balsa" stays**: it is what they left on.
5. **Boards are each rider's**: the party is said to swim in when more than half of those who left on them did.

## Solo

The same with one player; the first test is one offline player.
