> v2. Not to be built before 1.5 is out (`docs/v2/new-content.md`, part 4). It goes right after `el-amarillo`, whose man and small print it stands on. Written on 2026-12-23 against main at `b8f71c7a`; check the file names again before starting.

## Why

With `el-amarillo` the two headings of a fork have a price, and with friends the price is everybody's. But the arrow belongs to whoever touched it last: one turns it, another turns it back, and the one who launches the raft decides. That is a quarrel at a post, and three of the four are usually somewhere else.

A show of hands is what a transportation inspector would do about it. And it is the one joke of this kind everybody in Cuba has sat through: the vote always passes unanimously, also when it does not.

## What Changes

- **Where the man in yellow stands and there are two or more of you**, a hold at the arrow no longer turns it: it calls a vote, with your hand already up for the other heading.
- **From wherever you are.** A card shows the two headings with their small print, whose hands are up and the seconds left. ↑ raises yours for the first, ↓ for the second, and nothing you were doing stops.
- **It closes as soon as the hands still down cannot change it, or after 15 seconds.** Most hands win. The arrow only moves then.
- **A tie goes to whoever lost on an island before**, so two friends take turns being right, one fork each. If nobody has lost yet, the arrow stays where it was.
- **He reads the minutes**, which always say it was unanimous, and whoever lost is authorized to paddle in disagreement. The libreta keeps it.
- **One call each on every island.** Whoever missed the first vote can ask for another; whoever already asked has it in the minutes.
- **If somebody leaves in the middle**, they go where the arrow pointed. That counts as a vote too.
- **Solo** nothing changes: the arrow turns at once. The first two times, he reads the minutes of an assembly of one.

Where he is not (the other half of the runs, the island where the number sends somebody for your raft, the secret cay), and while the needle is one of the ways, the arrow works as today.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `journey`: ADDED "A show of hands at the arrow"; MODIFIED "The heading at a fork", "The arrow post" (as `el-amarillo` left it).
- `ui-shell`: ADDED "The card of raised hands".
- `npcs-dialogue`: ADDED "The minutes".
- `coop-networking`: ADDED "The vote on every peer".
- `libreta`: ADDED "The vote in the libreta".

## Impact

- New: `scripts/npc/asamblea.gd` (the vote, a part of El amarillo's keeper), `scenes/ui/vote_card.gd` with its scene.
- Changed: `scripts/npc/amarillo_keeper.gd`, `scripts/levels/rumbo_keeper.gd` (who a hold belongs to), `rumbo_post.gd` (its prompt), `island_travel.gd` (`head_for(choice)`, the turn that names where), `scenes/ui/run_hud.gd`, `libreta_card.gd` (it waits), `scenes/phone/touch_controls.gd` (the card's rows), `scripts/world/rest_keeper.gd` (the two keys at the dominoes table), `scripts/run/run_snapshot.gd` (who lost last), `resources/dialogue/el_amarillo_talk.tres` and `el_amarillo_libreta.tres`, `resources/hud_text.tres`, `tests/helpers/run_bot.gd`.
- About 1,200 lines with tests, texts and documents, in one pull request. For scale: the chair where staying is everybody's word came with an ending in 1,465 (#357).
- No number of a run brings anything else, and no difficulty moves.
- No new autoload, no new input action, no new file in the profile.
