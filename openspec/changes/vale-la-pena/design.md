# Design: vale-la-pena

## What a companion costs

A flask and a full stomach last a companion about 1,600 s ashore (Papo 1,300 s). A careful run spends 1,500 to 3,500 s there, so one asks for two or three drinks and a meal in a run.

The review's bot paid for each drink out of the player's own thirst: 30 of theirs for 30 in the flask. In the game a coconut gives a player 15 and fills 30 of a flask, a cup of rain 25 and 50: half the price. This change's bot hands over the real thing (`CompanionKeeper.used`, the path a player's hold takes), so the numbers below are the game's.

## Decisions

- **D1. Give, rather than cost less.** Their needs are who they are (Papo drinks, Marisol eats for two) and stay as they are. What was missing is the other side.
- **D2. Each their own trade.** One gift for everybody would read as a rule, not as a person. The mechanic already in Papo's hands goes on working at sea; the nurse's works while you are up; the pitcher, the fisherman, the boy and Marisol find things.
- **D3. It is seen, not told.** What they say belongs to another thread, and a gift that needs a line to be noticed is a weak one. The thing brought flies from their hands to your feet (`WorldItem.fly_from`, as a creature's loot does). The leak closes with nobody on it. The health bar climbs.
- **D4. Lacking nothing.** The 45 s run only while the badge asks for nothing. So the badge, which only ever asked, now also promises.
- **D5. One an island, by the run's claims.** `RunRecord.claims` is already kept with a run and rolled back with an island, so nothing new is saved, and a run closed and gone on with cannot be milked.
- **D6. Yunior's turns.** By the island's number, so on a run of six islands the last bar, which has wood and no rope, gets his rope.
- **D7. At sea the best one counts**, never two together, like the hand pumps (`bail_factor`).

## References

- **Don't Starve Together** (wiki: *Woby*, *Glommer*; our notes in `docs/REFERENCE_DST.md`): a follower who fetches or drops small useful things. Borrowed: small and regular, never what wins the run. Our notes' warning, that it must not make scavenging trivial, is why it is one thing an island. Rejected: loyalty rented with food; ours are people with endings.
- **Shattered Pixel Dungeon**, `DriedRose.java` (as `agua-pa-todos` records): the ally's upkeep is a store the player sees. Kept: the flask; the badge at peace is what starts the gift.
- **Brogue CE**, `Monsters.c` `moveAlly` (as `yusnavy` records): allies pay for themselves in the fight. Borrowed: an ally acts by itself in what the player is already doing, here a leak. Rejected: no upkeep at all.
- **DCSS**, `monster.cc` `monster::heal` (as `agua-pa-todos` records): allies cost nothing. Rejected as before.

## Measured
