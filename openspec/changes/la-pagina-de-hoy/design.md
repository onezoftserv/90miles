## Reference games

- **Brogue CE** (`RogueMain.c`, `welcome`, called where a run begins; `Recordings.c`, `loadSavedGame`): the welcome belongs to the start of the adventure, and a loaded game shows the messages it had when it was put down. Borrowed: coming back shows the last thing written.
- **DCSS** (`main.cc`, the welcome line): a new character is welcomed, a restored one is welcomed back, one word apart. Borrowed: the two openings are not the same.
- **Shattered Pixel Dungeon** (`GameScene.java`, `create`, by the mode of `InterlevelScene`): a floor reached for the first time and one come back to are told in different words. The same idea.
- **Don't Starve Together** (the wiki's "World"; `docs/REFERENCE_DST.md`): Maxwell speaks at a character's first spawn only, and a player who comes back to a server hears nothing. We say a little more, because a run left for a week needs its thread picked up.

## Decisions

1. **The last page, not a new line.** The island's own line, with its day and its mile, already says where the party is and in the balsero's voice. A "welcome back" text would say it twice.
2. **Asked when what was kept is back on the run** (`LibretaKeeper.go_on`, called by `RunSnapshot.put` for the host and for one player, and by the guest's own part). The HUD goes up just before that, so the promise is taken off the card in the same frame, before it is drawn. The page is shown a moment later, when the island has been built again and its line is written.
3. **The keys stay.** A profile's first two runs read "Cómo se juega" behind the promise; picked up again they read it behind the page. Somebody who left their first run for the weekend needs it more.
4. **A newcomer who joins a run half way** still opens on their own promise: for them the run starts there.

## Solo

The same: 1 player offline is the first case tested.
