## What was wrong

`CreatureWorld.on_raft` asked for the distance to the raft's own cell (`raft_safe_tiles`, 1.25). That number is older than the picture: since `la-balsa-de-verdad` she lies six tiles long and three deep, leaning to one side of her cell (`RaftBed`), and since `primero-el-remiendo` a hand's reach is measured from all of her (`Raft.hull_distance`). Fourteen or so of her eighteen cells sheltered nobody. `NightThief` never asked about rafts at all.

## Reference games

Named from what is known of their sources; `reference/` is not cloned in this checkout.

- **DCSS** (`areas.cc`, `create_sanctuary`): inside a sanctuary nothing is attacked, and a monster that was standing there leaves it. Borrowed: a refuge is ground with an edge, and the one caught inside walks off.
- **Brogue CE** (`Monsters.c`, `monsterAvoids`): what a monster will not step on is asked for at every step. Borrowed: the crab, the dog and the raider ask the same question of the raft.
- **Shattered Pixel Dungeon** (`actors/mobs/Mob.java`, `Hunting`): a mob that cannot get closer to what it is after gives it up and wanders. Borrowed for the food across a channel.
- **Don't Starve Together** (wiki, "Ocean", "Boats"): most of what walks the land stops at the shore, so a boat is a place to sit a danger out. Borrowed: the raft on the beach is that place here.

## Decisions

1. **All of her, as drawn.** The ground is `RaftBed`'s, the same rectangle her work answers from, and 15 px more behind it (`CreatureWorld.DECK_BACK_PX`): her picture is 11 px deeper than her cells, and a body's soles are 4 px below its position. The ring round her own cell stays, because that is where one stands to launch her. She never moves while beached, so the rectangle is read once; the list of rafts is read once a tick, because every raider and crab asks at every step.
2. **Land crabs too.** The words name the raid's crabs. On the sand both look alike, come at the same hour and go for the same bag, so advice that holds for one and not for the other is no advice: the same reason that put the water out of their reach. It is data (`keeps_off_rafts`), so the ship's rats keep going where they went.
3. **What lies on her is safe from them.** The raid's crabs already left it, and a creature that does not come aboard cannot take it. A fire's light has always done the same for less. The dominoes' feast takes all that was left uncovered, as its own words say.
4. **Round her, and no wall.** The way round was the raid crab's own (`rodear-la-balsa`); it goes to `CreatureBrain`, and dogs and land crabs plan with it. Without it, a deck eighteen cells wide would have been a place to stand behind.
5. **No way to it.** A crab whose search comes back empty lets that piece be for 20 s. No search is made for each piece of food: only for the one it is going for.
6. **Whoever is caught under her gets off first.** A crab the raft was finished over leaves her before it thinks of food or of a player, along the ground it may use (`CreatureBrain._way_off`): the nearest sand in a straight line can lie across water that a land crab steps into for nobody. The raid's crab had no such step, and followed the player about the deck.
7. **Finished, and the party's.** One half built has holes and few planks, and to count it would give the second half of the night's work free of crabs. The camp of another crew keeps its raft for them. The album's page says "tu balsa hecha".
8. **Where they come out.** The beaches are read as the island was built. The cells they would not set foot on now are left out of the draw; on every other night the draw is the same.

## What it costs

Thirty land crabs beside a raft with eight coconuts on her take 0.79 ms a step on the machine that built this, 0.76 before (where they carry the coconuts off). The rafts are read once a tick, and so is which food lies on none (`CreatureWorld.food_ashore`); asked by each crab of each piece it was 1.5 ms.

## What it does to the difficulty

The run bot on the same seeds, without and with the change (on al-agua-no-se-meten's branch, `--sight=11`):

| Player | Seeds | Lands without | Lands with |
|---|---|---|---|
| Careful, alone | 1 to 160 | 129 | 127 |
| Careful, two of them | 1 to 20 | 18 | 18 |
| Novice with nothing, alone | 1 to 20 | 0 | 1 |

Of the careful player's 160 runs, 14 were lost that had been won and 12 won that had been lost: every run changes a little, because a crab that goes round draws other dice, and the total stays. Without it one run was lost to a raid crab; with it none was. One run of the 127 side ended on the clock: the bot stood on the storm key with a full bag and gave up on every tube it could not take, which is a blind spot of its own. It does not know either that it may stand on the raft, so it does not show what a player gains by it.
