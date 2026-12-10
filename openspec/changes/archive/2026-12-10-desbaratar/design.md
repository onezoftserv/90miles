# Design: desbaratar

## Shape

- `RecipeData` gains a "Dismantle" group: `dismantle_s` (0: cannot be taken down) and `dismantle_returns` (item id to count; checked as item references).
- `Dismantle` (`game/scenes/structures/dismantle.gd`) is an `Interactable` a structure adds as its child (`Dismantle.attach(self)`). It reads the structure's recipe (its `recipe`, or the id its spawn named), is offered while `dismantle_s > 0` and the structure's `can_dismantle()` (when it has one) agrees, and sits one priority above the structure's own point. The host's `InteractionHold` and the HUD's prompt already ask `usable_by`, `hold_time_for` and `prompt_target`, so neither changed. `take_down(player)` is host only: it checks again, gives each returned item to the player, lays the rest as pick-ups on the structure's cell (`CoopSession.spawn_pickup`) and frees the structure; the session's spawner removes every client's copy, as it does a burnt-out fogatica.
- `RainCatcher` attaches one and answers `can_dismantle()` with "no water in it".
- The kit is set up through `fire-anywhere`'s ground craft with no new code: `recipes/rain_catcher_kit.tres` is a ground recipe whose only input is the kit and whose structure scene (`rain_catcher_kit.tscn`) is the rain catcher's, because a structure's scene is named by its recipe. It carries the catcher's yield fields and the same dismantle rule.
- Taking the kit apart is an ordinary item use (`ItemUseData.UseAction.TAKE_APART`, two `GIVE_ITEM` effects), so the host's `use_for` path, the prompt and the refusals are the existing ones.

## Decisions

1. **One verb on the structure.** A catcher has one button and already one action (take the water). A second choice there (kit or materials) would need a second key, a tool-in-hand rule or a menu. Taking down gives the kit; the kit decides later.
2. **Water first.** A catcher holding cups is not offered for take-down, so the take-water press is never hidden and no water is lost.
3. **The rule is the recipe's.** Any structure whose recipe sets `dismantle_s` and attaches a `Dismantle` comes down the same way; the returned items are data.
4. **The kit is a ground recipe.** It reuses the 1.5-tile clear rule, the terrain list and the host's `make_on_ground`, and it is never listed at a bench.

## Reference games

`reference/` is not cloned in this checkout, so nothing was read from the three roguelikes' sources; what follows is from the project's own notes (`docs/REFERENCE_DST.md`) and the study's rows. No code, data table, number or text is copied from any game.

- **Don't Starve Together** (wiki pages as the notes name them, in our own words):
  - *Hammer*, *Structures*: a built thing can be knocked down for about half of what it cost. Borrowed: taking down returns less than was spent (the loss is paid when the kit is taken apart). Rejected: a tool that does it and a flat half of everything; here it is bare hands and a rule per recipe. Our own earlier note rejected this idea for a single island; leaving islands behind is what makes it a choice now.
  - *Boat* (the flat-pack kit placed where it is wanted): a crafted thing can be carried as one item and placed in a moment. Borrowed: the packed catcher. Rejected: crafting the kit directly at a bench; ours only comes from a catcher that was built.
- **Shattered Pixel Dungeon, Brogue CE, DCSS**: none has player-built structures, so nothing is borrowed or rejected from them here.

## Risks

- Taking the kit apart with a full inventory loses what does not fit (`GIVE_ITEM` adds what fits). The kit frees one slot and the tarp takes it; the two sticks need a driftwood stack with room or a free slot.
- A kit makes rain water possible on every reef. It still needs a squall (30 s of rain, one cup), so it is not a water supply; if it turns out too strong, raise the kit's weight or its set-up time.
