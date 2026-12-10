# Design: el-manual

## Shape

- **Data.** `RecipeData.taught_only` (`open_to` is false for everyone). `ManualTuning` (`game/resources/manual_tuning.tres`): the islands, the counts and distances, the holds and the `reward`, a list of `EffectData` (one TEACH_RECIPE to the PARTY). The recipe file and one favour row in `npc_trader_tito.tres`.
- **`ManualPuzzle`** (`game/scripts/crafting/manual_puzzle.gd`), a Node2D named `Manual` that `SandbarIsland.furnish` adds to the session on every peer, on the run's island only (`island_for(tuning, run_seed)`, the run seed every peer holds in the session's world state). `spots(built, tuning, seed)` picks the stand's cell and the pages' cells from the layout's rows and the journey index, so every peer agrees with nothing sent. Its children are a `ManualStand` and the `ManualPage`s, all `Interactable`s that only report the hold and draw themselves.
- **Host.** A completed hold on a page marks it found; a completed hold on a ready stand marks the manual done and applies `reward` through `EffectApplier.apply` with the solver as actor. Clients hear `receive_state(mask, done)`; a joiner hears it on `join_state_sent`. Nothing is ever taken back.
- **Loans.** `Oficio` keeps `_lent` (recipe id to makes left) beside `_learned`. `knows` is also true for a lent recipe; `lend(id, uses)` adds (bounded by `MAX_USES`); `spend(id)` is called by `Raft.open_job_for` when the player's mend or fitting job opens, and by `Crafter._finish` after a bench craft. `EffectApplier` reads TEACH_RECIPE with param `lend` as `lend(ref_id, count)`; `EffectLine` words it "Presta: <recipe> (<n> usos)". The owning peer's copy rides in the message `recetas-de-oficio` already sends (`CoopSession.tell_background`): loans are appended to the learned list as `id:uses`, and `take_state` reads them, dropping anything malformed.

## Decisions

1. **Pages are things on the ground, not items.** A page in the inventory would need an icon, a silhouette of its own, a stack rule and a way to hand it over; counting it for the party on pick-up is co-op first and costs none of that. The found page of `recetas-de-oficio` stays the item kind.
2. **The reward is data, applied through `EffectApplier`.** The brief asks for the existing taught-recipe path; another reward later is a data change.
3. **`taught_only` and not a background nobody plays.** `backgrounds` is checked against the background files, and a fake one would show on the oficio screen.
4. **A loan uses the same effect kind** with a param, so every place that already carries effects (favours, quest rewards, choices, item uses) can lend with no new field.
5. **Learning beats a loan.** A player with a loan who then solves the manual knows the recipe for good and the count goes; a loan of a recipe already known for good is refused (the favour is still paid for: the trade has no condition on a row, left as is).
6. **The loan's sync reuses the existing message.** One RPC, one bound; no edit to `CoopSession`.
7. **The recipe is a raft job, not a bench craft.** Every NPC and three of the four islands that may hold the manual are reefs, and reefs have no workbench: a bench recipe taught there could never be made. A mend is worked at the raft on any island. (The first draft taught a bench recipe for the still's cup; it was dropped for this reason.) A loan's make is spent when the job opens, since whoever finishes a raft job may be a teammate; a job closed unfinished does not give the make back.
8. **One island a run, by the run seed.** An island restarted after a capture lays its pages again; a recipe already learned is simply not learned twice.

## Reference games

`reference/` is not cloned in this checkout, so nothing was read from the three roguelikes' sources; what follows is from the project's notes and general knowledge of the games' structure, in our own words. No code, data table, number, name or text is copied from any game.

- **Don't Starve Together** (wiki pages):
  - *Ancient Archive* and *Distilled Knowledge*: a small puzzle in one place whose solution gives recipes to the players standing there. Borrowed: a solved set piece teaches the party something nobody could make. Rejected: a power-routing puzzle and several unlock stations; ours is three pages and a stand.
  - *Blueprint*: a found paper that teaches. Already borrowed by `recetas-de-oficio`; here the paper is in pieces.
  - *Crafting/DST* (prototyping, and the temporary unlock some effects give for a single craft): Borrowed: knowledge that lasts a counted number of makes. Rejected: tying it to standing near a station.
- **Shattered Pixel Dungeon**: guide pages found one at a time over a run and collected in the journal (to verify in `reference/` when cloned: the journal's document pages). Borrowed: a text found in parts. Rejected: pages that only explain what you can already do.
- **Brogue CE**: its key-and-altar rooms: carry a thing found elsewhere to a marked place to open a reward. Borrowed: the two-place shape (find there, complete here). Rejected: a cage that takes the key back.
- **DCSS**: spell books teach by reading and some effects are single-use (scrolls). Borrowed: nothing new beyond `recetas-de-oficio`'s read-to-learn.
- Open task: read the three sources once `reference/` is cloned and name files and functions here (tasks.md 4.2).

## Risks

- The lashing is a better mend for less (45 for a rope against 35 for a rope and a stick). It is one island's find or two bought makes, and the run bot never learns it; watch the raft numbers after a playtest.
- The trade row reads "Te tiro un cabo" and does not name the recipe it lends; the panel has no second line for a favour.
- Two interactables can share a cell if another keeper later picks a page's cell; both stay usable (the page goes when picked).
- The pages and stand are plain drawn shapes.
