# Design: companion-badge

## Context

Checked in `game/scripts/npc/`, `game/scenes/npc/`, `game/scripts/data/` and `game/resources/npcs/` on 2026-12-10: `NpcKeeper` places standing NPCs, `NpcTalk` runs their lines and favour, `NpcBody` is the standing sprite with a talk point. `CompanionData` and `CompanionStatusData` describe meters, movement, seats, statuses and skills, and `NpcData.companion` holds one, but no file in `game/resources/npcs/` has one (checked again at the end of the build, with this wave's new NPCs in place) and no script reads the block. `RunSummary.companions_saved` and `companions_lost` are always 0. There is nothing to bind a badge to, so the badge binds to a contract.

## Decisions

1. **The contract is a group and a method, not a class.** `CompanionState.GROUP` (`party_companions`) and `CompanionState.METHOD` (`companion_state`). The follower can be an `NpcBody`, a new scene or a creature; the HUD does not care and loads none of them. A node counts only when `CoopSession.of(node)` is this HUD's session, so two sessions in one tree (tests, a rematch) never mix.
2. **The answer may be the object or a dictionary.** A follower script can keep a `CompanionState` and return it; one that mirrors a host RPC can return the dictionary it was sent. `from_variant` validates the dictionary the way `CrossingSnapshot` validates a host message: wrong types and non-finite numbers make it null, numbers are clamped to their range.
3. **Needs are computed on the peer.** The state carries facts (thirst 20, status "tobillo"); `CompanionNeed.of` turns them into the one line, reading the status definitions from the NPC's `CompanionData`. Nothing about the need is synced, so the need lines can be retuned without a protocol change.
4. **The badge is a thin kit window.** `CompanionBadge` is a `Control` over a `HudPanelTight` panel (so `RunHud.panel_rects` counts it and the prompt and the teammate pointers keep clear), two 10 px lines, bars drawn in `_draw` in the Salud and Sed ramps' base colours on the kit's track colour; a sliver above 0 fills one whole pixel, as the teammate block's bar does.
5. **Placement follows the raft chip.** `RunHud.refresh_raft` already places the chip under the meters window each frame; the badges are placed right after it, under the chip when it shows and under the meters when it does not. Three badges end at about y 143, far above the strip's band.
6. **Survives freed things.** `companions()` checks `is_instance_valid` before anything else, never types a possibly freed node, and returns nothing when its session is gone; `data_source` is a Callable checked with `is_valid()`.
7. **No simulation.** The badges read and never write; no RPC, no synced property, no autoload. `CompanionState` and `CompanionNeed` live in `game/scripts/npc/`, not `scripts/data/`: they are run state and rules, not content.

## Reference games

`reference/` is not cloned in this checkout, so nothing was read from the three roguelikes' sources for this change. No code, data table, number or text is copied from any game.

- **Don't Starve Together**: the project's DST study lists "Companion badge" in its HUD table (a row per rescued companion with health, thirst and their need), pointing at the game's status badges. From `docs/REFERENCE_DST.md`, *Pig/DST* page ("Followers fed with food"): a follower close to leaving shows it on its face before it goes. Borrowed: a readable tell before a companion's need turns critical; ours is on the HUD (the need line appears at a threshold above the point of harm) because a 16 px sprite cannot carry it. Rejected, as that entry already says: loyalty rented with food and a follow timer; our companions are people with needs and ending flags.
- **Brogue CE**: the teammate block's comment already records that Brogue's sidebar gives every ally the player's health row and a state line (`printMonsterInfo`); the badge follows the same idea for companions. Source not re-read here.
- **Shattered Pixel Dungeon, DCSS**: sources not read here; nothing borrowed or rejected. Open reading task: tasks.md 3.2.

## Risks

- A contract with no real implementer can drift. `test_companion_badge.gd` pins the dictionary's keys and has a test that fails the day any NPC of the game joins the group in a real run, so the follower change must look at this one.
- The left column gets long on a raft with three companions (meters, chip, three badges: to about y 143). It stays clear of the play view's centre and of the strip.
