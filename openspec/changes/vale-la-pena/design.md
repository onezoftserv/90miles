# Design: vale-la-pena

## What a companion costs

A flask and a full stomach last a companion about 1,600 s ashore (Papo 1,300 s). A careful run spends 1,500 to 3,500 s there, so one asks for two or three drinks and a meal in a run.

The review's bot paid for each drink out of the player's own thirst: 30 of theirs for 30 in the flask. In the game a coconut gives a player 15 and fills 30 of a flask, a cup of rain 25 and 50: half the price. This change's bot hands over the real thing (`CompanionKeeper.used`, the path a player's hold takes), so the numbers below are the game's.

## Decisions

- **D1. Give, rather than cost less.** Their needs are who they are (Papo drinks, Marisol eats for two) and stay as they are. What was missing is the other side.
- **D2. Each their own trade.** One gift for everybody would read as a rule, not as a person. The mechanic already in Papo's hands goes on working at sea; the nurse's works while you are up; the pitcher, the fisherman, the boy and Marisol find things.
- **D3. It is seen, not told.** What they say belongs to another thread, and a gift that needs a line to be noticed is a weak one. The thing brought flies from their hands to your feet (`WorldItem.fly_from`, as a creature's loot does). The leak closes with nobody on it. The health bar climbs.
- **D4. Lacking nothing.** The 45 s run only while the badge asks for nothing, or for a refill. So the badge, which only ever asked, now also promises. A dry flask does not stop it: a companion's flask is dry through most of a run's second half, which is where a careful player dies of thirst, and in the first count the coconuts all came on the first islands and none on the last two.
- **D5. Again on a long stay, by the run's claims.** The dry days that end a run are long ones on one island, so one gift as it begins comes too early to matter: another follows every 180 s, six an island at the most. A coconut every three minutes gives a player 5 of thirst a minute where the shade takes 6 and the midday sun 12, so nobody lives on it. `RunRecord.claims` is already kept with a run and rolled back with an island, so nothing new is saved, and a run closed and gone on with cannot be milked.
- **D6. Yunior's and Ramón's turns.** They begin at the island's number, so on a run of six islands the last bar, which has wood and no rope, gets his rope first. A coconut comes every other turn or so: what ends a careful player's run is thirst, not a missing rag. Ramón's fish makes you thirsty, so a coconut follows it.
- **D7. Marisol gives for two.** She drinks and eats for two, so she puts by for two as well: one coconut from her and one from *el polizón*, every five minutes instead of three.
- **D8. Tending beside healing (`bien-comio-y-dormio`).** A player who eats, drinks and rests now mends by themself. Dayana's 0.1 and Alfredo's 0.2 a second come on top, with an empty stomach too, and only while up: asleep the night's rest already counts them.
- **D9. At sea the best one counts**, never two together, like the hand pumps (`bail_factor`).

## References

- **Don't Starve Together** (wiki: *Woby*, *Glommer*; our notes in `docs/REFERENCE_DST.md`): a follower who fetches or drops small useful things. Borrowed: small and regular, never what wins the run. Our notes' warning, that it must not make scavenging trivial, is why it is one thing an island. Rejected: loyalty rented with food; ours are people with endings.
- **Shattered Pixel Dungeon**, `DriedRose.java` (as `agua-pa-todos` records): the ally's upkeep is a store the player sees. Kept: the flask; the badge at peace is what starts the gift.
- **Brogue CE**, `Monsters.c` `moveAlly` (as `yusnavy` records): allies pay for themselves in the fight. Borrowed: an ally acts by itself in what the player is already doing, here a leak. Rejected: no upkeep at all.
- **DCSS**, `monster.cc` `monster::heal` (as `agua-pa-todos` records): allies cost nothing. Rejected as before.

## Measured

The run bot (`--policies=attentive --party=1 --sight=11`), a new profile, 30-minute days, each companion from the first island, seeds 1 to 40, on main at 62437cc4 with this change's bot in both columns; "before" is that tree without this change's game files. Forty runs are rough: chance alone moves a row by about 3 wins either way, so read the rows together.

| Careful, alone, with | Before | After |
|---|---|---|
| nobody | 27 of 40 | 27 of 40, the same runs |
| Papo | 26 | 29 |
| Dayana | 29 | 28 |
| Yusnavy | 27 | 29 |
| Marisol | 22 | 27 |
| Ramón | 27 | 26 |
| Yunior | 21 | 23 |
| Alfredo | 29 | 30 |
| Papo, Dayana and Yusnavy | 21 | 26 |
| any one of the seven, together | 181 of 280 (65%) | 192 of 280 (69%) |

El Chino won 14 of 20 and Tania 13 of 20 on seeds 1 to 20 (nobody: 14 of 20); this change leaves both as they were. Tomás refuses rafts, so the bot cannot take him.

Thirst was the end of 8 runs with Yusnavy before and 3 after, and of 14 with Marisol before and 4 after.

The other players, with nobody along: veteran 13 of 20 (at most 65%), novice 0 of 20 (at most 15%), novice with a profile 11 of 20 and four together 7 of 20 (both 35 to 55%), all inside their targets; this change's game files do not touch a run without companions. The careful player alone stays above its 35 to 55% (27 of 40 here); it was there before this change (`bien-comio-y-dormio` found 69%), which does not touch it.

What the count taught:

- **Most of the review's gap was the bot, not the game.** It paid for a drink twice over; then this change's first bot went fishing the moment a badge lit and missed the dark, ate the fish it had caught for a companion who was starving, and stood at a palm with a full bag until it died of thirst. A careful player does none of that, so the bot no longer does: it leaves in the dark and feeds them on the next island, shares with whoever is worse off, and puts something down to make room for water (`_way_clear`, `_share`, `_make_room`).
- **One gift an island was worth nothing on the count** (Yusnavy 11 of 20 without and with it). It came on the first islands, where nobody is thirsty, and stopped for good once the companion's own flask ran dry. Hence D4's dry flask and D5's long stay.
- **Yunior is still the dearest** (23 to 27 alone): he drinks as much as a grown man and gives four turns in six in things for the raft. He is a boy to look after, and he stays within 10 points.
