# Design: relleno-de-goma

## Shape

- `raft_relleno.tres` is a `VESSEL_UPGRADE` recipe; the raft's work list, `VesselFittings` and the crossing already read any fitting from data. `RaftFittingsLook.PIECES` gets its one drawing entry.
- `FloatTable` / `FloatRow` (`game/resources/floats.tres`) list what floats a body and by how much. `Flotador` (`game/scripts/crossing/flotador.gd`) is the pure read: the row of the item in the player's hand (`ToolVerbs.held_item`), and the four factors, 1 with none.
- Three call sites, one factor each: `PlayerBody.advance` multiplies the body's own speed in water (host and predicting client read the same held slot), `Crossing._swim` multiplies the keep-up energy and the drowning harm, and `RescuePoint.hold_time_for` multiplies a climb's and a pull's hold by the swimmer's factor (the HUD ring asks the same function).
- `inner_tube.tres` gains `kept_overboard` (the flag of `lo-que-se-lleva-el-mar`, which otherwise drops the item in a falling rider's hand) and a description.

## Decisions

1. **In hand is worn.** See the proposal's calls. The swim penalty applies wherever the tube is in hand, so nobody swims an island with a tube "just in case" for free.
2. **Half, not immunity.** A swimmer with a tube still tires and still drowns, in twice the time. The shark does not care.
3. **The fitting is plain integrity.** `VESSEL_LEAK_RATE` exists as a stat but nothing reads it; +15 is honest and already shown by the raft chip.
4. **No toggle item.** A "worn tube" item would need an icon, a full-inventory rule and two more uses for the same choice.

## Reference games

`reference/` is not cloned in this checkout; nothing was read from the three roguelikes' sources, and no code, data, name or text of any game is used.

- **Don't Starve Together** (`docs/REFERENCE_DST.md` "Falling overboard", wiki *Drowning*; "Sea stacks", wiki *Sea Stack*, which notes bumpers on a boat; in our own words): falling in is a setback softened by gear, and a boat takes add-ons that trade materials for hull safety. Borrowed: one material that is either hull or personal safety. Rejected: the teleport to shore (we swim and climb), and worn armour that soaks damage (the study's own row; the brief chose the float).
- **Shattered Pixel Dungeon, Brogue CE, DCSS**: the project's notes record nothing about floats or boat fittings from these three; nothing is borrowed or rejected here.

## Risks

- A tube in hand on the first island slows the swim to the build site; the description says so, and the raft's own two tubes are usually carried, not held.
- With the tube in hand a rider has no paddle verb from a tool and no light in hand at sea: intended.
