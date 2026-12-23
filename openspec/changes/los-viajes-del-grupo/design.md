## Reference games

- **Shattered Pixel Dungeon** (`Rankings.java`, `WndRanking`) and **Brogue CE** (`RogueMain.c`, `gameOver`): one player, compared with their own runs before, in a table. Borrowed: how far the best one got is what is worth keeping. Rejected here: the table. One line, about the group and not about anyone in it.
- **DCSS** (`hiscores.cc`): the same, one player and one list. Nothing more borrowed.
- **Don't Starve Together** (wiki page "The Forge"): the page mentions cards at the end of a match, only as conditions of achievements, and does not say what they show. Nothing borrowed.

## Decisions

- **The group is the party of this host**: the host counts the runs that ended, whether any of them landed and the furthest mile, and tells everybody who joins the lobby (`CoopSession.receive_group`, before the reply that opens it), which after "Otra vez" is every client again. Each window counting for itself was the first try, and the call to start again the second: a friend who came late, or back through "Volver a entrar", read another number or none. Nothing is saved, and the count goes with the host to the title.
- **The mile, and never the deaths.** A group that never left the first cay reads that Cuba is still in sight.
- **No awards for who did most of what.** They were written here ("Vanguardia en pesca") and left out: `los-nombretes` gives each player a nickname for what they did, and one summary needs one of the two.
- **Solo**: exactly one offline player has no lobby, and nothing is counted. A host alone has no line either until a run of theirs has ended.
