# Design: bengala

## Shape

- The flare's use is data: `ItemUseData` action THROW, `spends_use`, one `DECOY` effect carrying `radius_tiles` (the throw) and `duration_s` (the burn). `EffectApplier` interprets DECOY by handing it to the session's `LightKeeper` (`la-chismosa`), on the host, through the use path that already exists (`CoopSession.request_use`).
- `FlareThrow` (`game/scripts/stealth/flare_throw.gd`) is the pure landing rule over the thrower's position, a facing and the terrain, sampled every quarter tile.
- The keeper holds the flares (serial, place, seconds left), burns them down, shares them with clients in its marks, and keeps a `LightSpot` with `decoy = true` for each on every peer. It also keeps each body's facing from its host-simulated velocity.
- `DecoyRules` (`decoy_rules.gd`) is the pure patrol side: `sees` (the patrol's `decoy_sight_tiles`, sight working), `pick` (the nearest burning decoy not yet gone for) and `holds` (one it went for still burns).
- `PatrolRoute` gains `_watch_decoy` beside its water and smoke watches, a per-boat memory of flares gone for, and `decoyed()`, which `spot` asks first. The alert uses the existing `_raise` with cause `flare`, so docking, the squad's pending last known position and the loudhailer need nothing new.
- `PatrolData.decoy_sight_tiles` (0: this patrol never falls for a flare).

## Decisions

1. **An effect, not a new RPC.** Throwing is using an item; the host already validates who may use what, where, and applies effects.
2. **The host picks the spot from what it simulates.** A client-sent aim point would be one more thing to distrust; "the way you last walked" is readable and cannot be forged.
3. **Once per flare, per boat.** A boat that has looked does not alert again every second; a second flare is a second look.
4. **Blind while it burns, by reading the flare itself.** `decoyed()` asks whether a flare this boat went for is still among the lit spots, so there is no timer to keep in step with the burn (or with a squall shortening it).
5. **The meter still fills.** The spot is dropped, not the seeing, so a player who stands in the beam through the whole burn is spotted the tick the flare dies.

## Reference games

`reference/` is not cloned in this checkout; nothing was read from the three roguelikes' sources. DST is read through the project's study and its wiki pages, in our own words; no code, data, numbers or text is taken.

- **Don't Starve Together**, *Flare* (a fired signal other players see from afar) and *Water Balloon* (an aimed throw that lands on a spot): borrowed: a one-use signal seen from far away, and a throw resolved to a landing point. Rejected: a map marker for teammates (our signal is for the enemy), a free aim cursor, and area effects where it lands.
- Decoys that move a guard's attention are a stealth-game staple; the roguelikes' versions (**DCSS** noise that draws monsters to where it was made, **Brogue CE** allies and lures) are where to read when `reference/` is cloned. `guardacostas-stealth` already has DCSS-style noise; this is its visual twin.

## Risks

- Thrown on a quiet lap it brings a squad that was not coming. The item text says what it does ("mientras arde, la lancha mira pa'llá"), not that it summons; watch for players feeling tricked.
- 40 s of a blind boat plus a 20-tile island may be enough to launch unseen every time. Launch sight (`A seen launch is a spot`) goes through `spot`, so it is blinded too.
- Facing "the way you last moved" surprises a player who stopped and turned only their eyes.
