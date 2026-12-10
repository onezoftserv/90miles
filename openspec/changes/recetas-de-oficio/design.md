# Design: recetas-de-oficio

## Shape

- **Data.** `BackgroundData` gains `mania_es`, `mania_en` and `meter_drain_per_min` (meter -> extra points lost a minute); a work manía is a `ModifierData` in the existing `modifiers` (BUILD_SPEED or REPAIR_SPEED, MULTIPLY). `RecipeData` gains `backgrounds: Array[StringName]`, checked by the content validator as references to background files. `FoundPage` and `FoundPageTable` (`game/resources/found_pages.tres`) say which found text lies beside which point of interest and on how many islands of a run.
- **`Oficio`** (`game/scripts/crafting/oficio.gd`), a child of every player's `Crafter`, made in its `_ready` on every peer so the path is the same everywhere. It answers `knows(recipe)`, keeps what the run taught (host state, mirrored to the owning peer only), applies the meter manía from the Crafter's host step and gives the work factor `Crafter.recipe_time` divides by.
- **The gate.** `Crafter.known_recipes()` lists only known recipes, so the bench's list, the raft's list and the ground-craft prompt follow with no change of their own. `Crafter.recipe_for(id)` returns null for a recipe the player does not know, and that is what `CoopSession.craft_for` reads on the host: a client that asks for a locked recipe gets nothing started. `Crafter.start` checks again. Working a site a teammate placed is not gated (shared builds stay shared).
- **Choosing.** `GameSettings.background_id` (file key `player/background`, shape-checked). `OficioScreen` is a window over `SettingsScreen`; inside a run the row is hidden with the name (both are already sent). `GameShell` calls `Oficio.choose` for its own player's body when it spawns and when it is rebound after a reconnect.
- **Net.** `request_background` (client to host, `any_peer`): the host resolves the sender, checks it owns the body and that the id is a background file, keeps the first choice and answers. `receive_state` (host to the owner): background id and learned ids, each checked against the content; anything not from the host is ignored. Nothing is sent offline. Revised 2026-12-10: both messages are RPCs of `CoopSession` (`request_background`, `receive_background`), not of the `Oficio` node, which only holds the state (`asked`, `take_state`). The session's path exists on both peers for the whole connection; a player's body does not (in a rematch the host frees its run while a client's request for the old body is still in flight, an engine error on the receiver). The host resolves the sender to its own body, so a client can only ever choose for itself; the reply is `authority` and sender-checked; a message that arrives after its run ended finds no body and is dropped.
- **Teaching.** `EffectApplier` interprets `TEACH_RECIPE` (the subject, or every player of the session for PARTY and ALL_PLAYERS); `EffectLine` says "Enseña: <recipe>". Ramón's quest gains that reward as data (no script in `game/scripts/npc/` changes). The page is an ordinary item with a READ use.
- **The page on the ground.** `FoundPages`, a child of the run's `IslandTravel` like the NPC keeper: on the host, when an island loads, each page due there is spawned as a pick-up on the free dry cell nearest its point of interest (`NpcPlacement.cell_for`). An island that loads again gets it again; after `islands_per_run` islands it is laid no more.

## Decisions

1. **Filter in the Crafter, not in the list.** One rule serves the HUD (what is shown), the host (what is started) and the ground prompt, and other changes' recipes need nothing.
2. **`background_id` stays host state**, as its comment said; the owner alone is told its own. Other peers do not need it yet.
3. **Manía as wear, not as a rate multiplier.** `SurvivalMeters` has no per-player factors and is shared by many changes; a flat extra loss a minute, applied from the Crafter's host step, needs no edit there. It runs only while the player is on an island and standing, so a Pescador "ashore" is literal.
4. **Work manías never touch the two shipped backgrounds' pinned times except on purpose**: the Maestro keeps base speed (existing tests use a Maestro as "no Building skill"); the Médico mends slower and no existing test times a Médico's mend.
5. **No new autoload, no new dialogue tree, no generator change.**

## Reference games

`reference/` is not cloned in this checkout, so nothing was read from the three roguelikes' sources; what follows is from the project's own notes and general knowledge of their structure, in our own words. No code, data table, number, name or text is copied from any game.

- **Don't Starve Together** (wiki pages as cited in `docs/REFERENCE_DST.md` and the project's DST study):
  - *Crafting/DST* and the per-character pages reached from it: some crafts belong to one character and each character carries a drawback. Borrowed: a recipe tagged with who may build it, and one small cost per background. Rejected: stat-shaped characters (different maximums), since players here have no maximum a cost could lower, and whole exclusive tabs (one recipe each is enough for a six-island run).
  - *Science Machine/DST* "prototype once": knowledge kept per player for the world. Borrowed: what a player learns lasts the run and is theirs. Rejected: learning by standing at a station.
  - Blueprint items on *Crafting/DST*: a found paper teaches a recipe. Borrowed as the mechanic's page; ours is not used up, so a party shares it (co-op first).
- **Shattered Pixel Dungeon**: hero classes start with different kits and class-only actions (the hero class setup). Borrowed: the class changes what you can do from minute one. Rejected: class-locked gear.
- **DCSS**: backgrounds set starting skills and spell books teach by reading (its job and book rules). Borrowed: read-to-learn as a second route into another background's knowledge. Rejected: skill training costs.
- **Brogue CE**: no classes at all; identity comes from finds. That is the reason every win-critical recipe stays open here: a background is a lean, never a lock.
- Open task: read the three sources once `reference/` is cloned and name files and functions here (tasks.md 5.2).

## Risks

- The default background's manía reaches every player who never opens Ajustes. It is mild (0.5 morale a minute ashore); the run bot wins seed 1 with it.
- The Mecánico is the strongest pick for a solo player (builds and mends twice as fast, and a cheaper mend). Tune `raft_calafateo` or the thirst wear after playing.
- Agua de sereno turns a rag into water anywhere with a bench; reefs have no bench, so it does not replace the rain catcher there.
- `pescado_salao` is also produced by the salting change's salt and rack; if that change renames or retunes the item, this recipe's output follows it.
