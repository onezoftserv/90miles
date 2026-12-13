# Design: la-pesquera

## Reference study

- **Shattered Pixel Dungeon**, `FishingSpear.proc` (items/weapon/missiles/FishingSpear.java): a spear made for fish, much better against the piranha in water than as a weapon. Borrowed: the spear's second job is fish, and only where fish live. `AquariumRoom.paint` (levels/rooms/standard/AquariumRoom.java) puts its fish only on water cells: borrowed as the terrain gate.
- **DCSS**, `_place_aquatic_monsters` / `_place_aquatic_in` (dungeon.cc): what lives in the water depends on the water (shallow and deep water together, lava apart). Borrowed: the kind of water picks the tool, the spear's shallows and the line's deep water.
- **Brogue CE**, `monsterCanSubmergeNow` (Monsters.c): eels hide in deep water and strike from it. Rejected for fish: the reef's fish are not creatures to chase and kill; they are what the water gives to a tool held at it (the morays and the picúas are the creatures there).
- **Don't Starve Together** (wiki "Fishing Rod", "Ocean Fishing Rod"): cast, wait for the bobber, pull when it bites; a lure on the ocean rod changes what bites and how soon. Borrowed: waiting at the water with the line is the cost, and the lure shortens the wait. Rejected: a pull timed to a bite on land (the stern line's reel and ease already is our fishing fight at sea; on land a hold keeps the island's pace and works the same for one player or four) and ponds whose fish run out (enredado's call: the tool's uses are the limit, no cell is fished out).

## Decisions

### D1. Two more verbs of the hand
`HandWork` already decides what the net in hand does where the player stands. The spear and the line join it as SPEAR and LINE, after the net's verbs: the tangled net, then a net-fishing item (throw, cast), then a spear-fishing item (SPEAR), then a line-fishing item (LINE). A hand holds one item, so the order only matters for an item that would carry two of these capabilities (none does). Both wait behind everything in reach (`IDLE_PRIORITY`), as the cast does. The attack button is untouched: the spear still swings.

### D2. The spear: where, how long, what it costs
SHALLOWS, BRACKISH and REEF_FLAT (`spear_terrain`, the net's cast terrains): the wading water where fish come to the feet. A 3 s hold (`spear_hold_s`), 2 energy (`spear_energy`) and one use of the spear for every strike, caught or not (the point dulls on the rock); 0.35 (`spear_chance`) brings one raw fish. About one fish in 9 s of standing at it, against the net's 1.25 a 5 s cast: the net is rarer and the better tool. A spear of 30 uses gives about 10 fish, which salpreso's spoiling makes a run's worth, not a store.

### D3. The line: where, how long, what it costs
Any cell the player stands on with DEEP water within 2 tiles (`line_reach_tiles`, Chebyshev): a beach or rock that drops off, the outer edge of the shallows. No energy: it is waiting. An 8 s hold (`line_hold_s`); on 0.5 (`line_chance`) a fish bit: one raw fish and one use of the line. No bite costs no use (the stern line spends uses on fish landed or lines parted, never on waiting). About one fish in 16 s, or 8 s with the lure.

### D4. The lure and the Pesca level shorten the waits
The lure's modifier is `LINE_FISH_RATE ×2` while carried (`equipment`); the stern line already reads it for bites at sea. On land the rate divides the line's hold (`Equipo.factor(body, LINE_FISH_RATE, ON_LAND)`): twice the rate is half the wait, the same fish per hold. The Pesca level divides both holds (`Practica.fishing_factor`), as it divides the cast. A catch awards practice: the spear's `CAST_CATCH` (a catch by hand in the shallows, like the net), the line's `LINE_CATCH` (the stern line's event).

### D5. Host's work, every peer sees the bag
The hold completes on the host like the cast (`HandWork.work`); the dice are `HandWork.roll` (a test replaces it). The fish lands in the player's bag on the host and reaches the client with the inventory's sync; nothing new is synced. A client's own call to `work` does nothing.

### D6. What the bot does
Nothing: the run bot never picks up the spear for fishing or the line on land (it never casts the net either), so its runs and la-medida's bands do not change. Checked by the bot bands anyway (tasks 3.4).

## Numbers (provisional, all data: `food_tuning.tres`)

| What | Value |
| --- | --- |
| Spear | shallows, brackish, reef flat; 3 s; 2 energy; 1 use a strike; 0.35 a fish |
| Line | deep water within 2 tiles; 8 s (4 s with the lure); no energy; 0.5 a fish; 1 use a fish |
