# Design: el-polizon

## References
- **Don't Starve Together** (wiki pages "Florid Postern" and "World Customization/Don't Starve Together"): whoever joins later comes out of the same portal as everybody, and a world setting gives newcomers extra resources once the world is some days old (day 10 unless changed). Borrowed: a newcomer to an older world does not start from nothing. Rejected: one fixed place to arrive. That world stays; our party leaves its island for good.
- **Shattered Pixel Dungeon, Brogue CE, DCSS:** played alone, nobody joins a run. Nothing borrowed; no code was read for this.

## Decisions
1. **Aboard, not in the water.** Pulling them out would be a nice first minute together, but their game may still be loading, and a loading player drowns.
2. **Where the others are, only when all of them are gone.** With one living player still on the island the newcomer has company there, and that raft is theirs to share. A player who has dropped does not count as company.
3. **The first vessel with a place.** Else they wait ahead like a rider who has arrived (escape-routes "Split parties"), so nobody waits for them.
4. **The crossing is not rolled again.** Its plan was made for those who left; one more pair of hands makes it a little easier.
5. **The share is what the raft asks for one more player** (`party_tuning.tres`), so having company never makes the next raft dearer. None on the first island, which is full of wood.
6. **Once for each player id in a run.** Leaving and joining again brings nothing. A friend whose part waited in a saved run (`seguir-juntos`) has their own things and brings no more.
7. **The host decides; everybody hears the same line,** picked by how many have come.

## Limits
- The carried companions and their places on the deck are drawn as before; with four players and companions the deck is as full as it was.
- Whether being a stowaway is funny needs people: `docs/PLAYTEST.md`, question 14.
