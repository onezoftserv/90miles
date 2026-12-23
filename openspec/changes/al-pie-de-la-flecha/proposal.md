## Why

On 9 of 144 islands a find lay on the arrow post's own cell and took its press: the prompt offered the coconut, never the heading, until somebody picked it up. With the bag full the party could not choose where to sail. A buried cache under the post did the same until it was dug up.

## What Changes

- Whatever would come to rest on the post's cell, laid by the island, dropped, thrown or dug up, rests on the free cell beside it. The post stays where it was, and so does everything else of every seed.

## Capabilities

### Modified Capabilities
- `journey`: "The arrow post": nothing comes to rest on its cell.
- `island-generation`: "Buried caches": none under the post.

## Impact

`rumbo_keeper.gd`, one line in `CoopSession.spawn_pickup` beside the bulkheads' own, `buried_caches.gd`. The host lays pick-ups and sends their place, as before; the caches are moved the same way on every peer.
