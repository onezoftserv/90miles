# la-proa-no-es-cueva: no tide pit in the ship's camp

## Why

Playing the shipwreck reef as one whole island (2026-12-22), a list of everything a player can press on eight seeds showed a crevice in the freighter's camp that nobody put there. The low-tide chamber (`mareas`) looks for a cave as "shaded cells on rock", and the freighter's camp is exactly that. So on every shipwreck reef the tide dug its chamber by the ship: three cells of deep water at every high tide, two highs a day.

Counted over 40 run seeds: on all 40 a chamber opens beside or in the ship; on 10 of them inside her; on seed 38 it covers both cells between the camp and the passage, her one way out on foot. Whoever is aft swims, and the outboard they dragged there, which crosses no water, waits up to three minutes for the low. Whoever stands in the camp as it turns is "caught" by the sea and pays for it, perhaps with what is in their hand.

## What Changes

- An island whose chain has a ship aground gets no chamber, no crevice and no tide mark. A reef's own cave keeps all three.

## Capabilities

### New Requirements

- `island-generation`: "A ship's shade is no cave", beside "The low-tide chamber", which stays as it is.

## Impact

- `game/scripts/world/tide_keeper.gd` (`caves`, set by `furnish` from the chain).
- The shipwreck reef loses the crevice's two finds. Her galley, camp, chest and engine room hold more than any cave.
- Nothing generated moves and nothing is sent: every peer has the chain.
