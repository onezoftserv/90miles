## Context

`InteractionHold.update` runs on the host in each player's physics step. It locks the thing the press began on, counts, and calls its `use` at the end. A thing that goes away for good is taken out by `remove_child` and `queue_free` (the raft in `SandbarIsland._on_hurricane_came_in`, an island left behind, a person who leaves), and is freed at the end of the frame. `is_instance_valid` says true until then.

## Goals / Non-Goals

**Goals:** nothing is used once it is out of the world, whatever takes it away.

**Non-Goals:** the hold ring on the HUD, which already follows what the picker finds. What happens to a raft the hurricane breaks.

## Decisions

1. **The hold asks, once, for every thing.** The other way was a guard in `Raft._on_interacted`, and then in each thing that may be taken away. A person and a site are taken away the same way.
2. **Only for a body that is in the world itself.** Tests of the hold alone use things with no tree at all; the question is whether the thing is still where the body is.
3. **It counts as gone, not as cancelled**: `release` is not called on a thing out of the world, as it is not on one that was freed. The press starts again on whatever is there now.

Reference games:
- Shattered Pixel Dungeon: `Hero.actOpenChest` (`actors/hero/Hero.java`) asks the level for the heap at that place again before it starts. When the key has turned, `onOperateComplete` takes the heap from the level and uses it without asking whether there still is one. Borrowed: ask the world and not one's own memory. Rejected: asking only at the start.
- DCSS: `Delay::invalidated` (`crawl-ref/source/delay.h`), asked before every tick of a longer action: `EquipOnDelay::invalidated` (`delay.cc`) ends it when the item is no longer defined. Borrowed: the same question before each tick, the last one too.
- Brogue CE: `rogue.disturbed` (`src/brogue/Time.c`) breaks off what goes on over several turns as soon as anything happens. Rejected: here only the loss of the thing itself ends a hold, or a passing gull would.
- Don't Starve Together (wiki page "Controls"): one key is the automatic action, on whatever is at hand. Borrowed: a press that lost its thing may start on what is there now.

## Risks / Trade-offs

- A thing that is taken out and put back within one tick ends the hold on it. Nothing in the game does that.
