# Design: un-barco-a-la-vista

## Decisions

**D1. The player's voice, not a marker.** The words come from the same bubble the variants use, once, a moment after the landing. Rejected: an arrow or a pin on the map (the map draws what the party has seen, and finding the ship is the island's first small adventure), and a sign on the beach (nobody left one: the camp's people are all inside her).

**D2. It gives the direction.** "Pa'l este" is what a player can act on. The ship lies at the key's east end and the landing on the west lee on every seed; a test holds six seeds to it, so the line cannot begin to lie without anyone noticing.

**D3. The chain carries it, a variant never inherits it.** What the standard island's line speaks of may not stand on a variant (the reef with six yachts has no freighter). So a variant with no line of its own says nothing, as it did.

**D4. Only this chain.** This is the island that was played, and the one whose point can be missed whole. A line on every landing would soon be a line nobody reads, so another chain gets one when somebody has seen it need one.

**D5. Read, not flashed.** The libreta's rule for its pages (1 s plus 1 s per 15 characters) holds for this line too. The page of the landing hangs over the bubble's place at that moment; that is the card's to settle and `dicho-a-tiempo` settles it (the card steps to the foot of the screen).

## Reference games

- **Shattered Pixel Dungeon** (`scenes/GameScene.java`, `create`: a floor with a `Level.Feeling` says one line as the hero arrives). Borrowed: only a floor that is special speaks, once, on arriving.
- **Brogue CE** (`RogueMain.c`, `startLevel`, with `levelFeelings`): a line for two special depths and silence on the rest. Borrowed: the silence is what makes the line heard.
- **DCSS** (`dat/dlua/lm_tmsg.lua`, `timed_msg`): the messages of a portal say how far off it sounds, and so whether to run for it. Borrowed: the line says where, not only what.
- **Don't Starve Together** (wiki, *Set Piece*, *Character quotes*): a landmark is found by walking into it, and the character then has words for it. The words in the character's own voice are borrowed; finding out only by walking into it is what this change moves away from, because our stay is minutes long.

## Risks

- Two texts at once on a landing, the page and the line. The page can be put away with a press, and the line is one sentence.
