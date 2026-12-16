## Why

`docs/ISLANDS.md` lists the floating cooler first among its set pieces: "a sealed cooler drifting 6 tiles out, full of food and one beer. Sharks are circling it." (§"Set pieces", table row 1, "Any"). No island has ever floated one. `la-nevera` has since given the game a sealed cooler that floats and keeps its contents, so the set piece can now be built from parts the game already has: the closed cooler, the reef sharks and the swimmer.

## What Changes

- **The set piece** (`set_pieces/floating_cooler.tres`):
  - It stands on a generated island before the final approach: the mid and far bands, islands 3 to 5. The drawn sandbar and coast cay have no chain, and the last bar floods.
  - It stands on 20% of those stays, on dice of its own and never at run seed 0, so about half the runs meet it once. Once a player has taken the cooler, it stands on no later island of that run.
  - It holds two reef sharks (its `spawns`) and the cooler's contents: 2 cans of carne rusa, 2 salted fish, 1 compota and 1 can of beer (its `contents`). It has one choice, `agarrar`, whose run flag says the cooler was taken.
- **Where it floats.** On a deep-water cell exactly 6 tiles (Chebyshev) from the nearest land, chosen on the piece's own dice among every such cell. With no such cell, the first of 7, 5 and 8 tiles that has one is used, and with none of those the piece does not stand. Every peer works the cell out from the built island, with no message. Nothing of the island's generation, POIs, pick-ups or creatures moves.
- **Its keeper** (`NeveraDeriva`, a session child on every peer, made by the island after its creatures):
  - It draws the closed cooler bobbing on the water.
  - The first time this peer's player on the island comes within 10 tiles of it, the player reads «Allá afuera flota una nevera cerrada... y hay aletas dándole la vuelta.» once a stay.
  - It offers the grab to a swimming player within reach.
- **The sharks circle it.** The host spawns the piece's two reef sharks in deep water within 3 tiles of the cooler. Each gets the cooler as its post and a home range of 4 tiles of its own (`Creature.home_range_tiles`, new). The reef shark's patrol then keeps round the cooler, the way the bull shark keeps to its river. Otherwise they are the reef shark as it is: they circle any swimmer who comes near and strike only one who is bleeding or worn out (energy under 20). A swimmer with more than 15 of weight on them tires twice as fast, so it pays to swim out light. The sharks stay after the cooler is gone.
- **The grab.**
  - A player who is swimming, can act and is within 1.5 tiles of the cooler holds "Agarrar la nevera" 1 s.
  - The host hands them the closed cooler (`nevera_cerrada`) with the piece's contents sealed inside, as one strip slot, sets the run flag `set_piece:floating_cooler:agarrar` and tells every client. The cooler is gone from the water on every peer.
  - With no free slot, or with the cooler over their carry limit, the holder reads «No tienes dónde cargar la nevera.» and it keeps floating.
  - The first hold to finish takes it. Opening it ashore is the cooler's own "Abrir" from `la-nevera`.
- **The can of beer** (`cerveza`, new item, "Lata de cerveza"):
  - A drink found only in this cooler, with no brand.
  - Drinking it (1.5 s) gives the drinker +5 thirst at once and takes 5 back a minute later (it does not quench), and gives +10 Ánimo to every living player within 3 tiles, the drinker included. The can goes round.
  - It has a hand-drawn 16×16 icon.
- **Joiners and returning players** hear whether the cooler is still afloat after their join state.
- **Solo:** the lone player meets it, swims out, grabs it and drinks the beer alone, with the same two sharks and the same contents. Nothing needs a teammate.
- **The run bot** never swims out for it. The bands are measured with the piece rolling as shipped.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `island-generation`: ADDED "The floating cooler".
- `creatures-ai`: ADDED "A home range given by a set piece".
- `crafting-inventory`: ADDED "A can of beer".
- `coop-networking`: ADDED "The floating cooler on every peer".
- `art-pass`: ADDED "The floating cooler's look and the can's icon".

## Impact

- **Code:**
  - new `scripts/world/nevera_deriva.gd` (the keeper: the cell, the sharks, the grab, the line, the joiner) and `scripts/world/nevera_deriva_view.gd` (the bobbing cooler);
  - `scenes/levels/sandbar_island.gd` furnishes it after the creatures;
  - `scenes/creatures/creature.gd` gains `home_range_tiles`;
  - `scripts/ai/patrol_circle_strike.gd` reads a creature's own range before its data's.
- **Data:**
  - `resources/set_pieces/floating_cooler.tres`;
  - `resources/items/cerveza.tres` with its icon (`assets/art/items/cerveza.png`, hand source in `tools/art/fixes/items/`);
  - prompt, target and lines in `resources/hud_text.tres`.
- **Docs:** `ISLANDS.md` (the set piece row and §"Set pieces"), `ITEMS.md` (the beer), `TASKS.md`.
- **Tests:**
  - `test_la_nevera_a_la_deriva.gd` (data, roll rate, the cell, nothing moved, the sharks' range, the grab and its refusals, the flag, the beer);
  - `test_la_nevera_a_la_deriva_solo.gd` (1 player, offline, through the shell);
  - `test_la_nevera_a_la_deriva_net.gd` (host and client).
- **Balance:** two more reef sharks round one island in five from island 3 to 5. The bands are measured, main against this.
