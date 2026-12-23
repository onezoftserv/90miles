# Proposal: a-quien-le-toca

## Why
The more friends play, the more of the time ashore they spend beside a ready raft: 21% alone, 34% with two, 38% with four (`docs/reviews/2026-12-22-co-op-review.md`). Quick chat aside, there is nothing two people can do with each other in those minutes. And every trip for water starts with the same question: who goes.

## What Changes
- Two players side by side can play rock, paper, scissors: one key dares, the same key takes the dare, three keys choose a hand, and both hands show at once.
- The loser says so with a joke. The dare says what is at stake: "El que pierda va por el agua." The game does not enforce it; friends do.
- Playing lifts both a little, once in four minutes.

## Capabilities

### Modified Capabilities
- `coop-networking`: "Rock, paper, scissors".
- `ui-shell`: "The hands on screen".

## Impact
`game/scripts/net/suertes.gd` and its tuning, `suertes_row`, the bag's give key with an empty hand (it did nothing), HUD lines, tests. Solo has none of it and loses nothing: Ánimo comes from the same places as before.
