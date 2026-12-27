## Why

What a way off takes is told on the notice row, two rows at a time. With large letters the same words take more pages, and where no sentence ended near the middle a page was cut at whatever word lay there: "...and an old crocodile guards", six seconds, "it: at dusk it goes off to hunt for a while"; or a page that begins with a bracket, "(a shovel oar counts as one)". Read on 2026-12-27 in a whole run drawn with large letters. Whoever chose those letters reads slowly, and lost the thread between pages.

## What Changes

- Where no sentence ends near an even cut, a page ends where one takes a breath: on a semicolon or a colon, or on a comma. Only where there is none of those near does it end at a word, as before, and none begins with a bracket if it can be helped.
- No words change, nor how many pages there are. Each stays as long as it takes to read.

## Capabilities

### New Capabilities

### Modified Capabilities
- `escape-routes`: a new requirement, "A page ends where one takes a breath".

## Impact

- `game/scenes/ui/route_words.gd` (`pages_of`).
- Tests: `test_lo_que_se_lee_entero_solo.gd` (one player, offline).
