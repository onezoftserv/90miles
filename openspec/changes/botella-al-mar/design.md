# Design: botella-al-mar

## Shape

- **The piece.** `crossing_tuning.tres` gains `botella` at the end of `flotsam_items` with weight 0, so the paced roll never draws it. `CrossingPlan._roll_extras` (shared with golpe-de-mar; its own generator, no draw from the crossing's) adds one FLOTSAM beat with that piece by `BottleTuning.chance`. `Crossing.take_flotsam` treats it like the plank (a piece that is no item): nothing is added to the inventory and `CrossingBottle.fished` runs. `Crossing.flotsam_name` and `CrossingHazards._texture` answer for it (the name from the tuning, the icon of `icon_item`).
- `BottleTuning` (`scripts/crossing/bottle_tuning.gd`, `resources/bottle_tuning.tres`): chance, the wreck's contents, and every word (piece name, crossing line, notes, libreta lines, compass words).
- `CrossingBottle` (`scripts/crossing/crossing_bottle.gd`, held by the `Crossing` as `bottle`): who took it (the play state's `"bottle"`), the crossing line, and the bridge to the run's keeper. The keeper is found by node name and method (`found`, `spent`, `read_note`), never by class: the crossing must not load the island's travel (the cycle `Crossing.launch` already documents). `CrossingBottle.allowed` strips the bottle from a rolled plan once the run's share is found, before the plan is sent.
- `BotellaKeeper` (`scripts/crossing/botella_keeper.gd`): a child named `Botella` of the run's `IslandTravel` on every peer (one line in `game_shell.gd`, beside the libreta and found-pages keepers), so the host's one message finds it at the same path.
  - Host: `found` marks the wreck owed. On `island_loaded`, `lay` picks the cell (`pick_cell`: `BuriedCaches.free_cells` minus the island's own caches, by the run seed and island index), lays the heavy find through `HeavyLoads.lay` and the pick-ups through `CoopSession.spawn_pickup` (both replicated by their own keepers, laid after the island is furnished, never from `furnish`), and sends `receive_wreck(index, cell)` to every peer in the run; a joiner gets it on `join_state_sent`.
  - Every peer: `BottleWreckLook` (a drawn pole with a rag) at the cell while that island is loaded, and the libreta's line with the compass word (`way`) after `arrival_note_s`.
  - The reader's peer: `read_note` opens `SignNote` on a hidden, disabled `IslandSign` that carries the note's two lines and follows the reader (the card closes when its sign is out of reach, and the sea has no sign to stand at). The libreta's line is written when the card closes, as la-cruz does, because the libreta's card and the sign note share one place on the HUD.

## Decisions

1. **A flotsam piece, not a new beat kind.** Drawing, the grab point, the swimmer's touch, the taken map and the snapshot checks all exist for flotsam.
2. **Heavy find plus pick-ups, not a new cache type.** Everything the wreck holds is replicated by systems that already handle joiners and reloads.
3. **Direction in words.** A compass word in the libreta fits the game's voice and needs no HUD.
4. **No profile state.** The bottle is per run; nothing is saved.

## Reference games

`reference/` is not cloned in this checkout, so nothing was read from the three roguelikes' sources. No code, data table, number or text is copied from any game.

- **Don't Starve Together** (wiki pages, in our own words; the study's row names the winch): *Message in a Bottle*: a bottle found at sea that, opened, marks a sunken chest on the map; and the *Pinchin' Winch*, which raises that chest from the sea floor onto a boat. Borrowed: a rare sea find whose whole value is that it points at a reward elsewhere. Rejected: the map marker (ours is a pole on the beach and a compass word), the winch and the salvage at sea (ours lies on the next island's sand, carried with lo-pesao's rules), the bottle as a tradeable empty item, and blueprints as the other possible content.
- **Shattered Pixel Dungeon, Brogue CE, DCSS**: from memory only, unverified: notes and keys found on one level that point at a vault on another (Brogue's key rooms). Borrowed in spirit: the find and the reward are in different places. Nothing else.

## Risks

- The wreck uses the buried caches' free cells; an island with little sand may have none, and the debt then waits for the next island (not lost).
- A client that joins between the bottle and the next island learns of the wreck only when it is laid; it never sees the note.
- The floating bottle borrows the broken bottle's icon.
- `LibretaKeeper.note` shows the card; a wreck line 8 s after landing can replace the island's own line on the card (both stay in the libreta).
