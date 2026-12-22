# con-que-cumplir: whoever asks can be answered

## Why

The crew arguing over their raft ask for four nails. On half the islands where they stand there are not four nails to find, so a party that said yes walks the whole island for nothing. The same question was then asked of everything somebody or some route wants, over 100 runs and 584 islands, with the real deal of islands, caches and people:

- the crew's four nails were short on the ground on 27 of 56 islands, and on 24 even after digging up every cache;
- the Gulf Stream was offered on 30 of 30 last buoys whose deck lay neither its compass nor its charts, the two things it needs: the deck is too small for the rule that lays them;
- Yunior stood on the fifth island in 14 of the 33 runs he was in. Only the last cay comes after it, and it never holds his charger or his uncle's watch, so both his errands were lost before he asked;
- Dayana asks for an aloe and a rag. The aloe is laid by her; the rag was missing on 3 of 12 reefs.

Everything else asked for was there: the balseros' rope, Ramón's driftwood and traps, Yamilé's tarp, the tourist's coconut, Caridad's drums, the stranded launch, the skiff, La Esperanza II, the rowboat, the almendrón, the surfboard, the binoculars and the son's photo.

## What Changes

- The motor's crew asked, the nails they are short of lie about the sand near them, and they say so. With nails on the island or in the party's bags only the rest is laid, and nothing when a Mecánico or Papo can start it.
- Dayana asked, a rag lies near her when the reef and the party have none.
- On a deck or a bar too small for the usual distances, a route's finds lie on the free ground there is. The buoy has its compass and charts.
- The last cay's wrack line holds Yunior's charger and his uncle's watch when he travels with the party and the run has not given them out yet.

No price, reward, chance or difficulty number changes, and nothing about building the raft.

## Capabilities

### Modified Requirements

- `npcs-dialogue`: "What a favour lays", "Starting their motor", "Dayana on a reef cay".
- `escape-routes`: "Route finds".
- `crafting-inventory`: "Yunior's errands lie where he travels".

## Impact

- `scripts/npc/favour_lays.gd`, `scripts/data/spawn_entry_data.gd`, `scripts/routes/route_finds.gd`; `resources/npcs/los_del_motor.tres`, `dayana.tres`, `resources/found_pages.tres`, `resources/dialogue/los_del_motor_talk.tres`.
- No new message between peers: everything laid is an ordinary pick-up of the host's.
