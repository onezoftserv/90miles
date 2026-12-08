# Design: fire-anywhere

## Shape

- `RecipeData` gains three fields: `ground_craft` (made on the ground with no bench), `ground_energy` (what the hold costs with no fast tool) and `burn_s` (a fire's burn time when built from this recipe; 0 keeps the tuning's 360 s).
- `GroundCraft` (`game/scripts/crafting/ground_craft.gd`) is an `Interactable` each player's `Crafter` makes as its own child. It follows the body while interact is up and stays where the press began while it is held, so walking away drops the hold through the ordinary reach rule. It answers `usable_by` only for its own player and only while `Crafter.ground_recipe(spot)` finds something, and its priority is -1, so the shared `InteractionPicker` gives it the press only when nothing else is in reach. The host's `InteractionHold` and the HUD's `InteractPrompt` both already ask `usable_by`, `hold_time_for` and `prompt_target`, so neither needed a change: the prompt, the ring and the host's hold agree by construction.
- `Crafter.ground_recipe(spot)` is the one rule, read on every peer: the first known ground recipe by id whose inputs and tools the player carries, when `SitePlacer.ground_fits` accepts the cell (terrain, and nothing built or being built within 1.5 tiles). `Crafter.make_on_ground(spot)` is host only: it checks again, takes the inputs, spends the fast tool's use or the energy, and asks the session for the structure (`CoopSession.spawn_structure`, the path a bench-built fire takes), so every peer and every late joiner gets it with its synced state.
- `SitePlacer.payload_recipe` accepts a ground recipe for a structure payload and still refuses it as a site payload.
- `Fire` gains `burn_s`, `leaves_nothing`, `low` (synced beside `lit`), `climate`, `feed()` and a second interactable, `FireFeed` (priority 1, usable only by a player carrying the feed item while the fire is low). A fire that leaves nothing frees itself on the host when it goes out; the session's spawner removes every client's copy.
- `small_fire.tscn` is the same scene as `fire.tscn` under the recipe's id, because a structure's scene is named by its recipe.

## Decisions

1. **A hold on the ground, not a list.** The craft list is anchored to a bench or a raft and closes when the player leaves its reach; a list with no anchor would need a new open key, a new close rule and a row per recipe for one recipe. One ground recipe needs one prompt. If ground recipes multiply, the prompt can open a list later; `ground_recipe` already orders them by id.
2. **Two fires, one class.** Changing the bench fire's cost and burn time would re-pin the crafting, coast cay, patrol and sync tests and change an island the owner has played. The fogatica is the cheap tier; the bench's *fogata* is the lasting one.
3. **Low before feed.** A lit fire has two actions, put out and feed, and one button. Offering feed whenever driftwood is carried would hide put-out exactly when it matters (a boat on the horizon). The fire therefore asks for wood only in its last 60 s, which also makes tending it a small job: every 90 s someone walks back with a stick.
4. **No stockpiling.** A feed adds 90 s to at most 60 s left, so a fed fire never holds more than 150 s. A whole 300 s night by one fogatica costs 2 + 2 driftwood.
5. **No embers.** A dead fogatica is removed. Embers would block the cell and its neighbours for the next one (the 1.5-tile clear rule) and would pile up over a stay.
6. **Friction costs energy, tools do not.** The bench fire's 30 s of friction is free work; here the hold is short (12 s) and the cost is 10 energy at once, so lighting a fire when exhausted is still possible (the energy just reaches 0).
7. **Reef tinder is ambient scrub grass.** Placed last in the pick-up stage, so every other pick-up stays where it was; the island hash changes because the pick-ups are part of it.
8. **Squall.** `Fire` reads its climate's weather; a weather with `fire_extinguish_s >= 0` puts it out after that many seconds in a row. A fire with no climate (a bare test fire) burns in any weather.
9. **Patrols.** Nothing new: a fogatica is a lit fire and raises smoke on the world event bus like any other. The reefs have no patrol today, so the patrol side of the trade is live on the coast cay only, where a fogatica on the lee beach is as visible as a bench fire.

## Reference games

`reference/` is not cloned in this checkout, so nothing here was read from the three roguelikes' sources. The ideas below are only what the project's own documents record: `docs/REFERENCE_DST.md`, `docs/BESTIARY.md` and the `island-threats` and `island-generator` designs. No code, data table or text is copied from any game.

- **Don't Starve Together** (wiki pages as named in `docs/REFERENCE_DST.md`, in our own words):
  - *Campfire/DST*, *Fire Pit*, *Fuel*: a cheap fire that burns briefly, can be fed, cannot be relit and leaves nothing useful, beside a costlier contained one that persists and relights; fuel counted in seconds per item. Borrowed: the two tiers (fogatica and the bench's fogata), feeding by the item with a seconds value in data, the cheap one leaving nothing. Rejected: feeding to double the burn (ours caps at the starting time, decision 4), ash and charcoal, and four light sizes (the light radius stays 5 tiles; `docs/REFERENCE_DST.md` lists shrinking it as optional).
  - *Rain/DST*: rain burns fuel faster. Rejected for the simpler rule the design already had: a squall puts the fire out after 5 s.
  - *Charlie/Darkness*, *Night*: light at night is safety, and placing a fire is the one thing allowed in the dark. Borrowed: a fire can be made anywhere a player stands, with what they carry. Kept our twist from that note: the fire shows to patrols.
  - *Hound/DST* and *Spider Den/DST* are `island-threats`' sources; this change only makes its fire counter reachable.
- **Shattered Pixel Dungeon, Brogue CE, DCSS**: the existing documents record nothing about fires, fuel or camp crafting in these three, so nothing is borrowed or rejected from them here. Checking their sources for light-as-safety and fuel rules is an open task (tasks.md 5.2).

## Risks

- The fogatica is cheaper and quicker to light than the bench's fire (2 driftwood and 12 s against 3 and 30 s); it pays for that in burn time. If players stop using the bench fire, retune `burn_s` or the bench fire's time.
- The ground prompt appears whenever a player carries 2 driftwood and tinder on open ground with nothing else in reach. A long accidental hold (12 s) is unlikely, but a lighter makes it 1 s.
- Reef hashes changed, so a mixed-version host and client would disagree on a reef (the client takes the host's layout, by the existing rule).
- A squall now puts out the bench's fire too; a week "with a fire every night and a squall every day" (§4) needs the fire relit after each squall.
