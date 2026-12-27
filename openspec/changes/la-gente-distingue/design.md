## Context

The host keeps what is done for the party (a favour, a tribute, a bribe, a lock, a robbery) and what each player has heard from each person. What it told the peers was only that the thing was done, and each peer worded it alone, so nobody could be named.

## Decisions

- **D1. What is owed is marked, not what was heard.** On a player's first talk ever with a companion that already walks with the party, the host notes that it owes them an introduction (`NpcTalk.owe_introduction`). It is said at the first talk where nothing more pressing comes first, and the mark goes with it. A player the companion knows from an earlier run is owed nothing: they know the name and the deal, and there is one line, which would come back word for word every run a friend invites first ("NPC memory"). The other way round, a mark of who has heard the greeting, would have to be set in every standing talk, and a run saved before this change would introduce everybody again.
- **D2. What cannot wait comes first.** Hunger, a cure, a hand-over, a favour paid, the guard ashore and a patrol boat about to show come before the introduction. So does a loss nobody has spoken of with that player, as `en-la-cosa` puts it before a need: a cheerful "I'm Papo" over a friend who has just died would be the wrong word. While the hurricane blows nobody introduces themselves either. The small talk between two companions and the rest of the news come after it: they speak of people the player does not know yet.
- **D3. One line, over two players' heads.** The state `presento` asks for two players, so a player alone cannot hear it, and is held to what a call window holds (four rows), shorter than the talk panel. It has the name, the trade or where from, and the deal: what it wants, what it gives. It asks for nothing that may be settled by then: Dayana's ankle may be splinted already, so she counts it as her share of the deal.
- **D4. No page of the libreta.** The pages about people tell of somebody found standing on a cay. A talk with a companion that walks along never writes one, for whoever took it along has theirs already.
- **D5. An errand is told only to whoever was asked for it.** They may be out looking for the wood. Nobody else is told, or the notice would give away an errand they never heard of. At sea it is not told either: an errand belongs to the cay. Under Garrido's eye Ramón asks in other words (his `watched_` states, on about half the runs), and whoever heard those was asked too. The libreta left such an errand out, for a lone player too, although "One favour" says that it keeps what each player was asked; now it is there like any other.
- **D6. "Lo de Ramón".** The favours have names in the data ("La nasa", "La soga"), but no player has ever read them, and the libreta writes the errand as a sentence too long for the notice. So the notice says whose it was. A person who goes by what they are, not by a name, is said inside the sentence: "lo de los balseros", "lo del turista".
- **D7. Ids travel, words do not.** Each message carries the peer of whoever did it, last and 0 by default; each peer finds the name and builds the line in its own language. 0, which is what a player who joins later is sent, names nobody.
- **D8. What the lock did stays with whoever was there.** The one who opened it keeps today's words. The others read who and which lock, and whether half the cay heard it, because that part concerns them. Neither the lock nor a robbed camp is told to a player who has put to sea.
- **D9. Somebody else paid: another greeting, not another state of things.** Eusebio's and Garrido's roles choose the greeting by what is owed today; Yoyo's is a variant that asks for the tow's flag, above the greetings of who met him in an earlier run, because the ask for parts is in those too. Eusebio and Garrido have a second way in for a face they know, with the same second line, so that nobody they know is told their name again.

## Reference games

- Don't Starve Together (`docs/REFERENCE_DST.md`; wiki *Announcements*) names the player in what it announces to the others. Borrowed: the name in the line. Rejected: announcing to everybody, whether it matters to them or not.
- Shattered Pixel Dungeon, Brogue CE and DCSS have one player, and no such case.

No code or text was taken from any of them.

## Risks

- A companion that is always in need when talked to puts off its introduction. The mark waits, and its badge says what it needs meanwhile.
