## Context

What is there (read at `e4d0c7bf`; project files, `v2-specs/facts/m1-raft-lent-to-fishermen.md` and `m2-booby-and-stranded-raft.md`; "measured" is 25 to 60 generated islands for each chain of islands 3 and 4):

- The raft beaches on its own site, 3 to 8 s of walk from where the party lands: a median of 20 tiles. From the first cell it is off the screen of a lone player on 156 of 175 islands, and off everybody's with four on 144.
- The careful bot turns its back on the raft for twenty seconds in about half of its stays, and mostly after mending it.
- The site is 1 to 5 tiles from open sea. There is deep water 11 to 13 tiles from it and at least 4 from land on 174 of 175 islands.
- Swimming 12 tiles is 4 s and 12 of energy. No shark strikes a healthy swimmer on islands 3 and 4. On 3 of 10 a patrol boat goes round 4 tiles offshore and sees a swimmer within 6.
- No person in the game hears a noise, and there is no key to shout.
- Beach is a strip: eight tiles inland is scrub or rock. A raft fits there with a straight way down on every reef, rocky key and lighthouse of island 4 and 93 of 100 reefs of island 3, and on 2 to 5 of 100 mangroves; four tiles inland, on 27 of 100 mangroves.
- The booby exists, as a bird that rides with a raft. The game has no egg that is not food, one nest (the turtle's) and no gull at all on half the reefs and mangroves.
- Nothing in the game moves a raft ashore, and the tide covers one tile.
- Of 40 reefs, 16 have no dry cell in shade and 3 have one within 15 steps of the raft (rocky keys 12 of 40, lighthouse 2 of 20).
- The screen shows 20 tiles to each side of a player and 11 up and down. Of the cells where the loan may float, about half show the whole raft to somebody at the site; on 139 of 140 islands at least one does.
- `y-la-balsa` has a keeper of the held raft (`RaftHolder`), its doors, marks, umbrella, wait, refusal, goal row and bot, and a deck that deals the card by the highest of one roll each, so that later cards take their share.

## Goals / Non-Goals

**Goals:** three cards without a villain; each with one or two doors that one player opens alone and that cost different things (noise and hull, a swim, wood, a walk, time); a first sight worth a screenshot (your raft out at sea, a bird on it, your raft among the bushes).

**Non-Goals:** watching whether anybody is looking; a tide that moves things; carrying the bird, the egg or the raft; fishing with the two on the raft; a patrol boat called to an island that has none; eating the egg.

## Decisions

- **D1. It is settled as the party lands.** The plan wanted these three to happen when everybody's back is turned, with the clerk or the seller in their place if nobody ever turned it. Measured, a careful player would turn it about half the time and mostly after mending; two copies of the same number would not play the same card; and with four somebody is always beside the raft. But everybody's back *is* turned as they land. So the raft is laid where the card wants it before anybody sees it. Where it can be seen from the first cell (one landing of ten alone, most of them on the lighthouse) nothing is lost: it was never drawn anywhere else.
- **D2. An order and not a name.** `RaftDeck.order(run_seed)` gives the five from the highest roll to the lowest, and the first the island can hold comes: the bushes need a dry place with a straight way down, the loan deep water, the bird a cell for her nest and three for her gulls, the clerk his windows. Every peer works it out from the number and the island. `y-la-balsa` already gave the turn to the other card when one did not fit; with five it is the next one.
- **D3. Two runs of three.** The plan said four of five. Of the numbers a first trip draws, those that deal somebody for the raft are passed over, as are the neighbours', Felo's and the man in yellow's; with four of five a first trip would need 320 numbers on average for its eight, over a limit of 400, and one in five would run out. With two of three it is 192, and one in 170. A careful player then meets one in two runs of three, and each card about twice by run 20. El amarillo leaves that arrow to it, so in two of three of his runs he stands at two arrows and not at three; the prints are on all three all the same.
- **D4. Held means held.** The launch is refused, no boat tows it, the stay does not grow, a kept run finds what it left: all of that is `y-la-balsa`'s and speaks of any card. Only the loan is new: with the raft out at sea there is nothing to mend, no locker and no stove. That is its price, and why its wait gives something back.
- **D5. The node stays where it was.** While lent, `Raft` keeps its cell, hidden, with every point off but the launch one, which is the shout's (D6), and what floats is a drawing with the raft's own frame and fittings. Fifteen readers ask the session for `Raft` and expect it to be there with its integrity; moving it or taking it away would have to be taught to each. Two do have to know: `CreatureWorld.rafts()`, or bare sand would be a safe place, and the lamp's light.
- **D6. The shout is a place and not a key.** The empty site is where everybody walks to, so the raft's own point has another prompt there. It is heard 12 tiles round, as Fefa's whistle is, by whatever hears noises. The conch horn blown on the island counts as the shout, which gives it one more good moment. Nobody can shout to a person anywhere else, and this does not start that.
- **D7. None of the doors is free** (`y-la-balsa` D10).

  | Card | Door | What it costs | What it gives |
  | --- | --- | --- | --- |
  | Lent | shout | a noise of 12 and 12 of integrity | at once |
  | | swim | 12 of energy, wet, and the boat where there is one; 20 s until something bites | half a minute, and a raw fish |
  | | wait | 5 h without mending, locker or stove | two salted fish |
  | Tenant | nest | three pieces of wood, grass, feathers or paper, and a walk | about 20 s, and 10 of Ánimo to whoever sees it |
  | | gulls | three walks of 10 to 20 tiles, among gulls that steal food | about 30 s |
  | | wait | 5 h; everything on the raft can be used | nothing |
  | Bushes | rollers | 2 driftwood, 16 s alone and 8 with more | the raft untouched |
  | | by hand | two people, 16 s, 12 of integrity | no wood |
  | | wait | 5 h; everything on the raft can be used | a man who pushes |

  A swim with nothing to wait for would beat the shout on the seven islands of ten where no patrol boat goes round, so it takes the time of a bite: quick and scraped, half a minute and a fish, or five hours and two. The nest and the mend want the same wood, and that is the door's real price: on two of five reefs there is none within 15 steps.
- **D8. Five hours and not eight.** 150 s. The clerk keeps office hours; these do not. Measured for `y-la-balsa`, two minutes cost about the same landings as four, nearly all in water, so the number is chosen for boredom. The two who fish leave an umbrella. The bird and the bushes bring none, and on two reefs of five there is no shade at all, so the raft's own landward side is shade while either card is on, by the same call. Those two also have a floor of 45 s after the first words: a party that gathers first would otherwise find a normal raft, and read on the last page about a booby nobody met. For the same reason the goal row keeps quiet about them until somebody has seen them: it would tell the joke before the picture.
- **D9. The player explains it.** With no person in the scene, whoever comes near says the three things that matter: what it is, why, and what can be done. The neighbours at sea already do that for the manatee and the empty raft. It goes by the call windows and not by a bubble, which hangs over a head and is not seen by the friend who is off for wood. The first line says how quick it was ("¡Me bajé hace un minuto y ya hay un huevo en mi balsa!"): said aloud it is the joke, and unsaid it would read as a bug. The bird never talks.
- **D10. The bird is not the one at sea.** Her own `CreatureData`, `boba`, with no counters: the one at sea flies off when a squall comes, and here that would give the raft back for nothing. She is no target and has no press; the words are on the raft's prompt and on the nest. She stays out of the album, the prizes and the points: it is the same bird.
- **D11. The egg is not an item.** If it were, it would be breakfast, and breakfast would be a door. Whoever presses the raft twice is told so before they ask; the prompt has rows enough.
- **D12. Her own gulls.** Half of the islands have none. The card brings three, tells them apart from any other, and counts those who were told; a told one goes away for good, so nobody chases it twice. A theft ends in the same flight as a telling-off and a blow kills a gull outright, so the telling leaves a note of its own, and one that was killed counts as told. It is the press that shoos any gull, with other words. The prompt at the raft says to which side the next one laughs, and they laugh.
- **D13. She goes to the nest she had begun.** Both doors end there: finished, she moves in; with nobody laughing, she takes it as it is. If she gets tired she flies away over the water, egg and all.
- **D14. A raft is not a heavy load.** Those hang from one or two people and are drawn 16 px wide. This is the ropes' way of counting hands: whoever holds counts, whoever lets go does not, and what was moved stays moved. Unlike the ropes it goes away from the hands, which reach a tile and a half, so whoever pushes is carried along. On rollers a tile takes 2 s with one pair of hands and 1 with more: 16 s alone at the most, where the longest hold today is 12. By hand it takes two pairs at once, 2 s and 1.5 of integrity a tile, so what was only tried costs only that. The wood goes under it from the hand and not from the bag, or two friends with sticks for the mend would spend them without choosing it.
- **D15. It ends exactly on its site.** The cargo that came with it, the next raft site, the arrow, the libreta's map and the launch look at that cell. While it is dry, the side the picture falls to and how low it lies are those of its site, whatever the ground under it: worked out from where it lies, on two rocky keys of three it would jump over itself on the way or at the end.
- **D16. A man who looks for his dog.** Somebody passes, pushes, and leaves with a story. He is nobody of the island: Ramón stands on island 3 in half the runs, and he would have noticed. The dog turns up on the last page, and if one follows the party he says that it is not his. He waits while somebody pushes: nobody wants to be helped with one tile to go.
- **D17. Nobody is worse for having helped or robbed**, but they remember. Whoever helped the other balseros in that run is called to with the good news and gets one fish more; whoever robbed them gets the raft back and no fish, by any door. Whoever did both is answered for the robbery, as the other raft at sea does.
- **D18. No shark, no boat, no surprise.** The two out there are not seen by the patrol (they say why), draw no animals, and come in by themselves when a squall is on its way.
- **D19. The bot** takes `--balsa=prestada:<hora|grito|nado>`, `inquilino:<nido|gaviotas|hora>` and `seco:<rolos|hora>`, with the wood in its bag for the two that ask for it; without the option it waits, which it does today for the other two.
- **D20. Numbers** for the Duet chat (the merge does not wait): two runs of three; 150 s; 45 s after the first words; 12 for the shout's noise and 12 for its scrape; 20 s for a bite; one raw fish and two salted; 3 things for a nest and 10 of Ánimo; 3 gulls between 10 and 20 tiles; 4 to 8 tiles inland, 2 driftwood, 2 and 1 s a tile on rollers, 2 s and 1.5 of integrity a tile by hand.
- **D21. Three pull requests**, one a card, and the tenant first: she needs the least from the raft and is the picture people will share. The order of the deck goes in with her, and each card adds its roll when it arrives.
- **D22. How it looks is drawn already.** `docs/v2/art/y-la-balsa-otra-vez.md` has the loan and the bushes, and `docs/v2/art/boba.md` the tenant: the finished sheets, the looks, the tool rows and every place in pixels; nobody has to draw or decide anything. The choices that matter: the rod points to the empty place, so that the line is seen from where everybody stands and says fishing before a word does; what bites is a flip-flop whose pair lies by the bait from the start; the logs stick out of the raft and turn with the way and not with the clock; the trail is there as they land, because it is what says "from there to here", and it is the sea's and not the push's; whoever pushes uses the poses there are; and at night the lamp out there and a clear circle round the raft in the bushes show what is wrong, both drawing only.

## References

- **Shattered Pixel Dungeon** (`actors/mobs/npcs/RatKing.java`; `levels/rooms/special/*`): a room that somebody has already taken, who tells you off and does nothing else; special rooms are dealt so that the same does not come twice in a row. Borrowed: an owner who is only rude. Rejected: that there is nothing to do about it.
- **Brogue CE** (`Architect.c`, `buildAMachine` with `MF_` features; `GlobalsBrogue.c`, `blueprintCatalog`): a scene is laid whole as the level is made, only where it fits, and the next one is tried when it does not. Borrowed: exactly that (D2). Rejected: hiding that it did not fit.
- **DCSS** (`shout.cc`, `noisy`; `mon-behv.cc`): a noise has a radius and everything in it may come. Borrowed: the shout's price. Rejected: a shout that anybody can give anywhere.
- **Don't Starve Together** (wiki: [Tallbird](https://dontstarve.wiki.gg/wiki/Tallbird), [Tallbird Nest](https://dontstarve.wiki.gg/wiki/Tallbird_Nest)): a bird that defends her egg, and eggs you can carry off and hatch. Borrowed: a bird who thinks the place is hers. Rejected: that her egg is food, a weapon or a pet.

## Risks / Trade-offs

- **A landing with no raft in sight could read as a bug.** The arrow at the edge of the screen points at the raft wherever it is, and in the loan they shout within 20 s. In the other two nothing is said until somebody comes within 6 tiles, because there is nobody to say it.
- **The loan takes away the mend.** For a careful player the mend is what the landing is for. That is why a shout costs a second and 12 of integrity, which one plank gives back.
- **Three gulls more on the island for a while.** They go when told, when she leaves and when the party does.
- **By hand it is cheap for four.** 12 of integrity is half a mend. It is meant: carrying a raft together is the scene.
- **A raft in the bushes is hidden from the patrol a little better** than on the shore. Nobody will notice, and whoever does has earned it.
