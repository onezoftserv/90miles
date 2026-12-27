## Why

Two promises of what went in today did not hold to the end (read against the game on 2026-12-27):

- `ni-una-palabra-a-medias` says that a build which lacks what it is made of is nobody's work, and that hunger is no longer doubled beside one that nobody can work on. It held for a Fogata and a rain catcher. At the raft, whoever kept the key down as one stage ended and the next one lacked its wood went hungry twice as fast, with their hands drawn at work, while nothing went on.
- `como-lo-traes` says that a friend's name that the top or the bottom of the picture cuts is not drawn. One cut by one or two pixels still was, and the capitals fill the row from its first pixel.

## What Changes

- A stage of the raft, or of any build with stages, that waits for what it is made of is nobody's work, also with the key held. The same hold goes on as soon as the thing is in, whoever puts it there.
- A name is drawn only while every row of it is in the picture.

No balance number changes.

## Capabilities

### New Capabilities

### Modified Capabilities
- `crafting-inventory`: "Waiting for a stick is not working".

## Impact

- `game/scripts/crafting/crafter.gd` (`_waits_for_things`), `game/scenes/ui/name_tag.gd` (`_give_way`). Nothing new is sent between peers.
- `test_build_stages.gd`, with exactly 1 player, offline; `test_como_lo_traes_solo.gd`.
