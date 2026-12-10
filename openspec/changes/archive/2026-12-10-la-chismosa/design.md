# Design: la-chismosa

## Shape

- `LightKind` (`game/scripts/light/light_kind.gd`) is one light's numbers; `LightTuning` (`light_tuning.tres`) lists the items that are lights, the lit and dark phases, the raft's lamp and the darkness.
- `LightSpot` (`light_spot.gd`) is a Node2D in the group `light_spots`: one per light lit now. The host's rules and every peer's drawing read the same nodes, filtered by session.
- `LightKeeper` (`light_keeper.gd`) is a child named `LightKeeper` of every `CoopSession`, made in the session's `_ready` so it exists under one path on every peer before any message. On the host its `step`:
  - finds who has a lit light in hand (`ToolVerbs.held_item`, a lit phase, alive, in play, not in the water) and spends one use of that slot per `fuel_unit_s` (faster under a weather with `fire_extinguish_s`);
  - burns the lamps lying in the session's pick-ups through `WorldItem.uses_left`, and replaces a dry one with its remainder item;
  - sends the clients a short list of marks when it changes (who carries which light), never per tick, and again to a joiner (`join_state_sent`).
  On every peer `refresh` keeps the `LightSpot` nodes in line: carried lights from the marks, lamps on the ground and the raft's lamp from what each peer already has (the pick-ups and the raft's fittings are synced by their own systems).
- Setting down is the item's own use: `ItemUseData` action PLACE with one `DECOY` effect whose `param` is `set`. `EffectApplier` hands DECOY to `LightKeeper.apply_decoy`, which moves the unit in hand to a `spawn_pickup` with its uses. No new RPC: uses already go through `CoopSession.request_use`.
- Filling and soaking are plain data on the bidón: HAS_ITEM conditions, TAKE_ITEM and GIVE_ITEM effects, one use spent. `UsePlan` already picks the first use whose conditions hold.
- The raid: `RaidLights` (`raid_lights.gd`) answers `covering`, `blocks` and `near` over the lit spots with a crab radius; `NightRaid` asks it in the three places it asks about fires, and `CreatureWorld.is_sheltered` in one. `ThreatTuning.lights_hold_raiders` switches it.
- The patrol: `LightSight` (`game/scripts/stealth/light_sight.gd`) is the pure rule; `PatrolWatch.step` adds a boat in sight or a soldier to the sources lighting a player when the rule says so, and a player with a lit light in hand is not hidden. `PatrolData` gains `light_sight_factor` and `soldier_light_sight_factor` (0: this patrol ignores lamps).
- Darkness: `NightDarkness` (`night_darkness.gd`, a CanvasLayer between the world and the HUD, added by the shell beside the tint) passes up to 24 clear circles to a small shader: the local player's bare-eyes radius, each lit fire's company radius, each `LightSpot`. `LightLook` gives each spot a ring pool like the fire's.

## Decisions

1. **One node per lit light, not a query API.** The raid, the patrol and the drawing are three readers in three folders; a group of plain nodes needs no shared service and a test adds one by hand.
2. **The lamp's reach is the lamp's, the eye is the patrol's.** `seen_tiles` on the light times a factor on the patrol, so a brighter lamp and a sharper-eyed boat are each one number.
3. **The light term fills the meter; it is not an instant spot.** Two seconds in the open with a lamp is the same mistake as two seconds in the beam, and the same Stealth bonus applies.
4. **Standing in someone else's light counts.** The rule reads the pool the player stands in, so a lamp set down by the raft gives away whoever works there, and a player who sets the lamp down and steps out of its pool is in the dark again.
5. **Crab radius below the pool.** The crabs hold at 3 tiles from a chismosa whose pool is 3.5: the player sees the claws at the edge of the light.
6. **Fuel is the item's uses.** The strip already shows uses; a lamp reads "4" like a lighter reads "19". No new HUD.
7. **Marks, not a synchronizer per light.** Lights come and go with a slot selection; a spawner entry per change would be heavier than one small reliable message.

## Reference games

`reference/` is not cloned in this checkout, so nothing was read from the three roguelikes' sources; what follows about them is only what the project's documents record. DST is read through the project's study (`docs/REFERENCE_DST.md` and the engagement review) and its wiki pages, in our own words. No code, data table, number or text is taken from any game.

- **Don't Starve Together**
  - *Torch*, *Lantern*, *Fuel*: a held light with a fuel meter that only runs while it is lit, a cheap one that burns fast and a better one that is refilled. Borrowed: the two tiers, fuel that runs only while lit, refilling the better one from a fuel item. Rejected: a percent meter (ours is a handful of whole uses, shown as the strip shows any tool), and any fuel item at all feeding any light (only the bidón fills the lamp).
  - *Charlie* / *Night* (`docs/REFERENCE_DST.md` "Darkness"): darkness as a threat that light cancels. Borrowed: the dark limits what you can do without light. Rejected: any damage or block from darkness itself; ours hides and nothing else (the study already rejects instant health hits as too harsh for solo).
  - *Rain* (fuel burns faster in rain): borrowed as `wet_burn_mult`.
  - *Deck Illuminator* (a lamp fitted to a mast): borrowed as the farol, a fitting. Rejected: fuelling it.
  - Our own twist, not DST's: the light shows to the patrol.
- **Shattered Pixel Dungeon, Brogue CE, DCSS**: the project's documents record nothing about carried light in these three. Brogue's light sources and SPD's torch are the places to read when `reference/` is cloned (tasks.md 5.2).

## Risks

- A lamp trivialises the raid while its fuel lasts on an island with no patrol. The bidón's four fills are the limit; if lamps are everywhere, cut the cache weights or the fuel.
- Every peer works out the ground and raft lights itself; a client whose clock is a few seconds off sees a lamp light a moment early or late.
- The darkness hides pick-ups a new player does not yet know about. 2.5 tiles and 0.8 are guesses to play.
