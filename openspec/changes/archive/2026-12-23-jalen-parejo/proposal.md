# Proposal: jalen-parejo

## Why
On a crossing with four aboard, riders had nothing asked of them 77 to 79% of the time (`docs/reviews/2026-12-22-crossing-review.md`). `las-manos-libres` tells them of the jobs there are, but each of those takes one person: the paddle, the watch, the hand line. The same review found that the largest loss, the squall's 30, cannot be answered by anybody. The third and the fourth need work that counts, and that is better done together.

## What Changes
- The raft's deck is held by four ropes, one near each corner. They leave the island slack. A rider holds interact at one to pull it tight: 8 s alone, 3 s with a second pair of hands.
- Each tight rope takes a tenth off the next blow to the raft, whatever it is, the squall too. The blow leaves them slack, so there is work again.
- The HUD says so when the ropes held, and riders with free hands are told of the ropes; the third and the fourth, first.

## Capabilities

### Modified Capabilities
- `crossing`: "The raft's ropes"; "Free hands are told a job".

## Impact
`game/scripts/crossing/` (crossing_ropes, rope_point, ropes_tuning, crossing_jobs), `crossing.gd`, `crossing_hud.gd`, texts, the run bot, tests. Clients that join mid-crossing get the ropes with the rest of the play state. Solo has them too.
