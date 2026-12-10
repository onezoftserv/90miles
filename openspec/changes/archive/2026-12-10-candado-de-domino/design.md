# Design: candado-de-domino

## Shape

- `DominoCode` (`scripts/npc/domino_code.gd`), pure: `roll(seed, dials)`, `is_shaped(guess, dials)`, `score(code, guess)` → (in place, out of place), `clue(code, template, words)`.
- `DominoBoxTable` (`scripts/npc/domino_box_table.gd`), `standard()` loads `res://resources/npc_domino_boxes.tres`: `islands`, `box_min_landing_tiles`, `clue_tiles` (min, max), `dials`, `reach_tiles`, `try_gap_s`, `force_noise_tiles`, `force_noise_every_s`, the pip words and clue templates in both languages, and the loot table (`loot_ids`, `loot_counts`, `loot_weights`, `loot_picks`). `contents(seed, catalog)` is the weighted draw, skipping ids the catalog does not have.
- `DominoKeeper` (`scripts/npc/domino_keeper.gd`), the NPC keeper's role "Candados". The lock is not a person, but the role gives it a host-owned RPC node at a fixed path on every peer with no edit to the session or shell (roles: see trade's design).
  - host, island loaded: `spots()` picks the box and clue cells among `NpcPlacement.free_cells` not taken by people; `place(index, box_at, clue_at, clue_es, clue_en, open)` goes to every peer and each joiner. The code is not in the message; the clue text is.
  - every peer stands a `DominoBox` (`scenes/npc/domino_box.gd`, drawn rectangles and an `Interactable`) and an `IslandSign` with the clue, read through `SignNote`.
  - a tap is the host's `interacted`; the host sends `show_dials` to that player's peer. `try_code(guess)` is `any_peer`: the host checks the player (alive, standing, within `reach_tiles`, not faster than `try_gap_s`) and the guess's shape, scores it and `code_result`s that peer alone. A right guess calls `set_open` on every peer.
  - forcing: two rows in `tool_verbs.tres` give the box's `tool_kind` a hold for pliers and for a machete; the tool verb system already runs the hold, the wear and the prompt ("Forzar candado (suena)"). `step(delta)` on the host sees a hold in progress on the box and calls `session.events.make_noise(box, force_noise_tiles, &"domino_lock")` every `force_noise_every_s`. The patrol's `noise_heard` does the rest.
  - open: the host spawns the contents as pick-ups, once.
- `DominoDialPanel` (`scenes/npc/domino_dial_panel.gd`) is a `HudHoldPanel` like the trade panel: up/down turns the tile in hand, interact sets it and goes to the next, the last one sends the try, pause leaves. It shows the last try and its score.

## Reference games

`reference/` is not cloned in this checkout, so no roguelike source could be read or cited (task 4.1). Nothing is copied from any game.

- **Shattered Pixel Dungeon / Brogue CE / DCSS.** From memory only, unverified: locked rooms and chests opened by a key found on the same level, and in Brogue vaults guarded by an alarm. Borrowed: the answer is always on the same island as the lock, and the shortcut costs attention. Rejected: a key item; the key here is something read.
- **Don't Starve Together** (wiki, own words; `docs/REFERENCE_DST.md` and our study's row for this change):
  - *Ancient Archive* and its puzzle chest ("Distilled Knowledge"): a lock answered by reading its surroundings, with feedback on a wrong arrangement. Borrowed: the clue stands near the lock, and a wrong try says how close it was. Rejected: its arrangement, its symbols and any of its numbers.
  - *Hammer* on chests: breaking a container open is always possible and never elegant. Borrowed: force is the fallback, at a price. Ours is noise, not lost loot.

## Decisions (made without the owner, for review)

1. Three tiles of seven faces: 343 codes, too many to walk through blind, few enough to solve from scores in a handful of tries.
2. Forcing does not damage the contents. Its cost is time, tool wear and the patrol.
3. A noise of 10 tiles is above the shipped patrol boat's minimum (8), so a boat in sight will hear a forced lock.
4. Islands 4 and 6: one before the informer's island, one after, so its chavitos have somewhere to go.
5. No sound cue for the dials, the lock giving or the forcing.

## Risks

- The box stands on a free cell beside which a pick-up may lie; a player in reach of both gets the pick-up first, by the interaction order that already exists.
- The loot table names items of other changes (lighter, rum); a missing id is skipped, not an error.
