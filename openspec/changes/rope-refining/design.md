# Design: rope-refining

## Shape

- Three `RecipeData` files; no new fields. `work_energy_per_s` and `exhausted_work_factor` already exist for build sites and now also apply to a bench craft.
- `Crafter._advance_station` pays the work cost through the same `_pay_for_work` and `_speed` a build site uses: each second held counts as a second worked while there is energy, and as `exhausted_work_factor` of one with none.
- Inputs and tool wear are still taken only when the craft completes (`Crafter._finish`), so walking away loses the energy already spent and nothing else.

## Decisions

1. **Cost per second, not at the end.** A cost charged on completion could be dodged by cancelling late and would let a player at 1 energy twist for free. Per second is also what the raft already does, so the player learns one rule.
2. **It always finishes.** The point of the change is that no roll ends a run for want of a rope, so a tired player twists slowly, never not at all (the raft's own slow-work rule, owner Q4 (a)).
3. **Two units in, one out.** Each rope recipe eats two finds, so refining never beats picking a rope up, and a reef's two dry grass are one rope or two fogaticas' tinder, not both.
4. **Balance against the run bot.** The bot never crafts at a bench, so its runs do not change with these recipes: on HEAD plus this wave's three changes the attentive solo run still wins in six islands with 8 mends (2688 s against 2711 s on HEAD; the difference comes from `tool-verbs`' quicker harvests).

## Reference games

`reference/` is not cloned in this checkout, so nothing was read from the three roguelikes' sources; what follows is from the project's study document and `docs/REFERENCE_DST.md`. No code, data table, number or text is copied from any game.

- **Don't Starve Together** (wiki pages, in our own words):
  - *Crafting* (the refining group of recipes) and *Rope*: common gathered material is turned into the standard building part at a station, so the part is never truly out of reach. Borrowed: a gathered fibre becomes rope at the bench. Ours differs in the amounts, in costing energy per second and in the input doubling as fire tinder. Rejected: a second station tier.
  - The study names the file it read the idea from (`recipes.lua`, the refine filter); it was not opened here.
- **Shattered Pixel Dungeon, Brogue CE, DCSS**: none has material refining of this kind in the project's notes; nothing borrowed or rejected. Open task: check SPD's alchemy for a "many low things into one useful thing" rule once `reference/` is cloned (tasks.md 3.2).

## Risks

- If dry grass becomes plentiful, twisting could replace scavenging; the cost then moves to the recipe's inputs or time (both data).
- A blade is needed to split hardwood and the craft list names that tool with the blade's existing phrase ("sacarle filo"), which reads oddly for splitting wood.
