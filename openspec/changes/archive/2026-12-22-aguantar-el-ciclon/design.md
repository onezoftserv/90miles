# Design: aguantar-el-ciclon

## Decisions

**D1. The same wait, not a new one.** `State.WAIT` already is "lie down, give nothing, hurry the clock". What the player waits for is read from the synced sky on every peer, so nothing new is sent and the overlay's words follow it.

**D2. Only once it blows.** The two and a half minutes of warning are the island's game: ropes, the raft, the family's boat, the pit. Offering to sleep through them would teach the wrong lesson at the worst moment.

**D3. On a sheltered cell.** The same rule that spares a body from the wind (`GridTerrain.is_sheltered`: a roof, or a pit the sea has not reached). Out in the open the refusal says what to look for. If the sea climbs into the pit they are up at once and told why.

**D4. The siesta and the night first.** In their hours they do more for the body, so they keep their places, and a wait that meets the night under a roof becomes the night's sleep. A pit has no fire, so by night in a pit it is this wait.

**D5. Pacing, not difficulty.** Thirst, hunger, Ánimo, the sea and the wind run through the same 240 s. A player who prefers to watch it, talk to Rosita or read loses nothing.

**D6. Everyone rests, or nobody is hurried.** The co-op rule holds: a party of four under two roofs waits for whoever is still outside.

## Reference games

- **Brogue CE** (`Time.c`, `autoRest`): one key rests many turns and any disturbance stops it. Borrowed.
- **DCSS** (`delay.cc`, `interrupt_activity`): the causes that break a rest are a list, each with its message. Borrowed: the sea in the pit is one more.
- **Shattered Pixel Dungeon** (`Hero.rest`): waiting costs what the time costs. Borrowed.
- **Don't Starve Together** (wiki, *Tent*, *Siesta Lean-to*; *Hurricane Season* in Shipwrecked): the shelter that skips time takes hunger for it, and a storm is waited out behind walls. Borrowed: waiting it out is a thing you do; rejected: paying extra for it.

## Risks

- A lone player may ride the whole storm out in 40 s and miss the show. It is offered, not started, and the first storm of a player's life is loud enough to keep them up.
