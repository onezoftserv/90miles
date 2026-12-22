# Design

## Decisions

- **D1 The footprint stays, the picture grows.** A house still stands on the back edge of its three by three roofed cells, so every rule that reads those cells (rain, sun, rest, the hut's loot, the raft in the living room) is untouched. What grew is what rises behind that edge: 84 px instead of 48, about three people. Rejected: a bigger footprint. It would have moved generation on every seed for a drawing.
- **D2 Whole pictures, painted from code.** The old houses were cut and scaled out of a free pack and patched by hand, one from another, which is why they shared a door that fits nobody. `houses.py` paints each one from parts at the size of the page of rules. The outline and the check against the palette stay the builder's.
- **D3 See-through, not cut away.** A picture this tall hides four or five rows of ground. Three ways out: cut the roof when somebody enters (these houses have no inside), fade the whole building (it blinks as a crab walks by) or open a soft hole round whoever is behind. The trees do the third, so buildings do too, from one shared piece of shader. A picture lower than 40 px hides no more than a head and gets none.
- **D4 The rows a generated house keeps clear stay as they were** (`rows_behind` on its POI). Raising them to the new height would deal every seed's island again. A pick-up that lies further back now shows through the wall, which the old rule could not do.
- **D5 People stand where they can be met.** A person who shows for the whole stay as a ghost inside a wall reads as a bug. `NpcPlacement` leaves out the four rows behind a roof, a cell past each side: the nearest free cell is then the porch. It is worked out from the layout alone, so host and restart agree.
- **D6 Window glass and lamp glass stay the game's.** Panes are drawn in one dark colour and lit by `window_lights.gd` and `faro_tower.gd` at dusk, as before; only their rects moved.
- **D7 A hammock is not a mouth.** The hut's first drawing had a red hammock hung across the middle under a lamp, and at a glance it was a grinning face. It hangs off the middle, in blue. Kept here as a reminder to look at every picture small.

## Reference games

- **Don't Starve Together** (wiki pages "Structures", "Pig House"; `docs/REFERENCE_DST.md`): borrowed, that a house is about three times its owner's height and stands on a small foot, and that who lives there is met outside its door. Rejected: hiding things behind tall structures as part of play.
- **Shattered Pixel Dungeon**: borrowed, that a tall wall or door never hides who stands behind it: it draws the lower half of what is there over the wall. Ours opens a hole instead, since our buildings are far taller than a tile.
- **Brogue CE, DCSS**: one cell a thing, nothing taller. Nothing to borrow.
