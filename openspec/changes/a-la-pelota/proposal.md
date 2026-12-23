## Why

Friends can bat coconuts on the beach now, and the coast guard runs out of gas and leaves on the sand whoever it was taking away. Both are the best jokes of the week, and the ear misses both. A pitch, a strike and a homer sounded like any stick and any shell, from nowhere in particular, however far off they were. Whoever came back from the launch heard cloth tear, as if a friend had just broken them out of a soldier's hands. And a deal with a trader made three sounds at once: the click of the row, the clink of the deal and the blip of the bag.

## What Changes

- **A game of ball is heard**, from where each thing happens: the pitch, the catch of one that was let by, the strike that falls behind the batter, the third one that sits them down, a foul, a hit, a homer with half a street band, the out, and the coconut that comes down where nobody stands.
- **The launch with no gas**: a motor that comes near, coughs twice and gives up, and two feet in the shallows. For a friend set ashore, for oneself, and for a whole party sent back from the station. Then the bag of food from the cook, for whoever was given one.
- **One deal, one sound**: `trade_done` alone.
- **On a phone** the tap that chooses what is lit is heard, as the key is.
- Seven new sounds, all synthesised here. The rest is said with sounds the game had.

## Impact

- Specs: `audio`.
- Code: `BallSounds`, new, which `CompanySounds` steps; `PitchWatch`, new, which knows the pitches on their way for it and for the next one; `ToldGains`, new, which says to `RunSounds` and `MetersHud` that what was gained is told already; `GuardSounds` and its numbers; `HudHoldPanel.choose_lit`, which the key and the finger share; `TradePanel`. Four local signals of `AlBate`, at places that already run on every peer. Nothing in the simulation changes and nothing new is sent.
