## What was wrong

`GameShell._on_hosting` builds the run and shows the lobby on it, so that the island is ready when the host presses start. `NpcKeeper.attach` places the island's people there and tells every peer (`place`), and at that moment there is none. `CoopSession.join_state_sent` is what brings a peer up to date, and it was sent to whoever joined a run that was going, or came back to one that was kept, never to those who had waited in the lobby. From the second island on the host places people with everybody listening, so nobody missed anybody there.

Tests did not show it. The two-session tests join a run that is already going, and the test hook keeps the lady away unless a test asks for her.

## Reference games

- **DCSS** (`tileweb.cc`, `_send_everything`): whoever starts watching a game gets everything there is to see at once, and only then the differences. Borrowed: there is one full telling, and everybody who comes in gets it, whichever door they used.
- **Shattered Pixel Dungeon** (`levels/Level.java`, `create`) and **Brogue CE** (`RogueMain.c`, `startLevel`): one player, so a level's people are placed and seen by the same program. Nothing to borrow for a friend's screen.
- **Don't Starve Together** (wiki, "Celestial Portal"; `docs/REFERENCE_DST.md`): everybody steps into a world that already stands, the first ones too. Borrowed in the same sense: the first friends are not a special case.

## Decisions

1. **In the session, not in the keeper of the people.** `NpcKeeper` could tell its placings again when a run begins, but any keeper that holds something before the run begins has the same hole. One telling for all of them closes it for the next one too.
2. **The same messages a late joiner gets.** They are already written to be heard by a peer that knows part of it: each says how things are, not what changed.
3. **One frame later, as for a kept run**, so the host's own run has begun and the friends' players are in it.

## Solo

There is nobody to tell and nothing is sent. The test with one offline player checks both that and that the two stand where they always did.
