# Proposal: la-garita

## Why

The coast guard cutter closes act 1: the crossing that leaves the coast cay meets it (`el-guardacostas`, `cutter_tuning.tres` `acts = [0]`). The riders are warned only once they are already at sea, when the crossing starts. el-guardacostas left task 4.3 open: "A warning on the coast cay itself (an NPC's line or a sign) before the party sets out." So:

- a first-time party builds its raft on the coast cay with no hint that a boat with a searchlight waits outside, or how to slip it;
- the post's slogan says the post is empty ("La garita está vacía") and nothing says where the guards went.

## What Changes

- **The post's second slogan carries a warning scratched under it.**
  - The slogan stays first («VIGILANCIA REVOLUCIONARIA», formal, because that is the joke).
  - Under it, in a balsero's words: the guards moved to the cutter, and if its light finds you, tie yourself down flat on the raft or paddle for the dark side.
  - These are the two answers a rider has before the beam comes (tie down, or reach the dark side).
- The line fits the sign note's eight lines in both languages.
- The coast cay keeps its four signs; no layout cell, count or other text changes.

## Capabilities

### Modified Capabilities
- `island-generation`: "Coast cay contents" says one post slogan warns of the cutter.

## Impact

- `game/resources/islands/coast_cay.tres`: one sign's `text_es` and `text_en`.
- Test: `test_la_garita_solo.gd` (1 player, offline, through the real shell): the coast cay is the first act's last island and the cutter closes that act; the lone player reads the slogan with E and the note shows the whole warning within its lines.
- No code, art, autoload or network change. Solo: one player reads it alone.
