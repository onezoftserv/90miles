## Context

Eight boats bring the party's raft along in tow (`a-remolque`, #579, merged after this was first written). The other five ways off (the swim, the board, La Vieja, the dolphins, the almendrón) leave it on the beach with what is fitted on it, and so does any boat while somebody has the raft (`y-la-balsa` D21) or when it breaks on the way. The party that lands so finds an empty place for a raft, on an island that lays the wood to mend one and not to build one: 6 driftwood, 2 inner tubes and 3 ropes alone, more with friends, and 120 s of work. So the way off that was cleverer on one island is a punishment on the next.

What the code already has (project files, `v2-specs/facts/e4-other-ways-off.md`):

- The raft left behind still stands as the session's `Raft`, with its integrity and fittings, while `IslandTravel.travel` runs on the host. A raft that sailed was freed when it left, and one that came in tow is among the results by then (`_tow_raft`). So "a raft was left" is one question asked in one place, right after the tow's.
- `BotellaKeeper` already is this feature with a bottle: it remembers something owed on one island, lays it on the next, passes over the secret cay, tells joiners, and lies there again on a kept run.
- `VesselLay` already completes an island's own place with a whole vessel and gives the deposits back.
- Two nodes that look like the raft cannot live on one island: the launch, the save, the goal row and the bot take the first they find.

## Goals / Non-Goals

**Goals:** an ending for the raft that stayed; the other ways off worth taking; an offer and not a rescue.

**Non-Goals:** the raft's lost cargo; a market of rafts; anything about it on the island where it was left; new ways to lose a raft.

## Decisions

- **D1. Not dealt: it follows from what was done.** No dice, no card, no number, so a clave and the daily stay whole. It is in every run from the first: whoever leaves a raft on their first trip is the one who most needs it, and there is nothing to learn. (The plan had kept it until the fifth run, with the held raft. That rule is for things that ask; this one gives.)
- **D2. Only for whoever lands with none.** It keeps two people from selling on one beach (the held raft of `y-la-balsa` needs a raft that landed), it answers "and what do I do with two?", and it is what makes it a help.
- **D3. Not after a capture.** The first draft sold it after a release too, "all of it legal". But a release keeps every item and meter, counts the island as reached and puts the party on the next one: the raft is its only price, and whoever could count on buying it back for five coconuts would get caught on purpose rather than cross. So only a crossing leaves a raft to be sold. A capture that sends the party back begins the island *before* again; the raft that waited for a buyer further on goes on waiting there, unless it was already sold.
- **D4. As worn as if it had crossed.** He says that it sailed here. With no wear, leaving with the dolphins and buying the raft back would be a cheaper crossing for the hull than sailing it.
- **D5. Five coconuts, always.** 10 in trade value: more than the seller of `y-la-balsa` asks for one that is there already (8), less than the work and wood of a new one. A half price after eight hours was dropped: it saved five sticks for four minutes that nobody could lie down through. He says how the raft is before anything is paid, because it may come at 10 of 100. The number goes to the project's Duet chat (rule 9 of `docs/v2/new-content.md`); the merge does not wait.
- **D6. No question.** He knows whose it is; it is why he came to this beach. The other seller's question is about the crossing the raft made, and this one made none with anybody aboard.
- **D7. The raft for sale is a drawing on its side.** Lying as a raft lies it needs 4 by 2 tiles, which 8 to 33 of 100 islands do not have near the place for a raft. Stood on its short end it needs two. One drawing: the sign says what is fitted, and eight more pictures would say it again. Where there is no room for that either, he says it is round the back, and sells it all the same: a missing drawing must not cost anybody their raft.
- **D8. The island's place stays free.** Whoever would rather build may start at once; if they finish, he has nobody to sell to. What was put in the site comes back when his raft takes the place, as with every vessel laid whole. On the last bar that is the whole kit that is laid there so that nobody is stranded, and it comes back too: a raft that lands at 25 there cannot be launched, the bar's own sand holds no rope, and the kit is what mends it. That is a good bargain for whoever got that far, and it is meant to be.
- **D9. A kept run.** Going on begins the island from its landing with the worse of both. That *this* stay's raft was paid for is a fact of the stay, kept beside `raft_tied` (`RunSaveKeeper._shared_cost`, `RunSave._shared_worst`) with the integrity the raft has now, and handed to the keeper before the island is laid again; the flag `balsa:segunda:pago` could not say it, because a raft can be bought on one island and left again. `_shared_worst` takes the landing's raft and the present one, and the landing had none: so the present one needs a key of its own. If there is none now (it sailed, it broke), none is laid. The nails that went into it are lost, as they are with the raft one lands with. The flag is kept for the last page, and leaving a raft anew clears both.
- **D10. The last page tells the second half.** "It'll never be better protected" and then finding it for sale are the two halves of one joke in the libreta, on two islands. On the last page there is room for one line, and the later one wins.
- **D11. A tow that failed is a raft left behind.** A boat that breaks, is rammed or is carried past its island brings no raft. The party lands wet, with nothing, and is the one that most needs this man; and he says that the raft was in the water an hour ago, which is true. It costs no code: the raft still stands where it was, and nobody asks why.
- **D12. The run bot leaves only by the raft**, so it never leaves one and never meets him. It learns nothing; the shell's tests play him.
- **D13. How it looks is drawn already.** `docs/v2/art/se-vende-balsa.md` has the finished sheets, the tool rows and every place in pixels; nobody has to draw or decide anything. The choices that matter: the raft stands on its short end, because on its long side it would be six tiles wide, and what is under it is what a buyer looks at; it stands beside him and a row lower, because behind him his hat and his words would cover it; the sign says that it is a sale with a small raft and two coins, and hangs like a price tag, so nobody takes it for Felo's or for the tin's; and he has a lamp at night, because without it whoever lands in the dark would walk past.

## References

- **Shattered Pixel Dungeon** (`Shopkeeper.java`, `buybackItems`): what you sold him can be bought back at the price he paid. Borrowed: your own thing, at a fair price. Rejected: that it is only what you sold.
- **Brogue CE** (`Items.c`, `updateFloorItems`; `Architect.c`, `restoreItems`): what falls down a hole waits on the level below, near where it fell. Borrowed: a thing left behind that turns up further on, where nobody expects it. Rejected: that it lies there free.
- **DCSS** (`mon-transit.cc`, `place_transiting_monsters`): whoever leaves a level is kept on a list and set down on the next one as you arrive. Borrowed: that is how the raft gets there, kept by the run and laid on arrival. Rejected: that it follows you everywhere; ours is on one island.
- **Don't Starve Together** (wiki: [Boat](https://dontstarve.wiki.gg/wiki/Boat), [Pirate Raid](https://dontstarve.wiki.gg/wiki/Pirate_Raid); `docs/REFERENCE_DST.md` "At sea: pirate raids"): a boat left somewhere stays there, and what the monkeys took can sometimes be found in their stash. Borrowed: that what was lost can be met again. Rejected: having to go and look for it.

## Risks / Trade-offs

- **It makes the other ways off cheaper**, which is what it is for. How much, nobody can say: the bot does not use them. The price is where to correct it.
- **He is met seldom** by whoever always sails or leaves in a boat. That is fine: he is what happens to those who do not.
- **A third man on some beaches.** He stands near the place for a raft, where Ramón or Garrido may be too. The same test of `y-la-balsa` asks that each keeps a place from where the press is its own.
