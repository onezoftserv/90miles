## Context

A crossing's deck is a rect that never moves: riders stand on it, points are placed on it and the sea scrolls under it. Its look was one still picture on that rect, and every other look (mast, stove, fittings, leaks, boards, riders) placed itself. To make the vessel float, all of them must move together, on every peer, with no body moved and nothing sent. The still pictures of the vessels are being redrawn in another change, so nothing here may depend on what a picture shows or paint on it.

## Reference games

- **Shattered Pixel Dungeon** (`effects/Splash.java`, `at()`; `effects/Ripple.java`; `sprites/CharSprite.java`, `bloodBurstA()`; `levels/SewerLevel.java`, `Sink`; `actors/hero/Hero.java` and `levels/traps/RockfallTrap.java`, `PixelScene.shake()`): a blow throws a burst of drops away from what struck, in a cone, and a big one shakes the camera; water is a ring that opens and fades. Borrowed: the burst goes away from the contact and its size says how hard it was, and the shake for the hard ones only. Rejected: free particles with sub-pixel motion, scale and smooth fades; ours are drawn frames and chips moved in whole pixels at 12 steps a second.
- **Brogue CE** (`IO.c`, `shuffleTerrainColors()`, `bakeTerrainColors()`; `Globals.c`, `deepWaterForeColor`): deep water is alive because its colours never stand still, and it is rolled with a die of its own (`assureCosmeticRNG`) so that looking at it never changes the game. Borrowed: that second rule: nothing here uses a game die, and what looks random is hashed from a number of its own. Its deep water also carries things off ("the current tugs you"), which is what our wreckage does. Rejected: changing colours as the only sign of water.
- **DCSS** (`tileview.cc`, `tile_apply_animations()`; `tiledgnbuf.cc`): animated tiles take their frame from one clock and a cell's own number, so neighbours are out of step. Borrowed: boards and gulls each offset by their own number. It has no vessels.
- **Don't Starve Together** (wiki: Boat, Leak, Mast, Waves; `docs/REFERENCE_DST.md`): a collision takes a chunk of the boat and can open a leak, raising and lowering a sail is an act that takes time and can be seen, a wave pushes what floats, and at zero the boat sinks with all that was built on it. Borrowed: a blow belongs to the place that was struck and leaves its leak there; the sail that goes up and down in steps. Rejected: its boat turns freely with everything on it, which a pixel grid cannot take; ours rolls by columns.

## Decisions

- **D1. One answer.** `CrossingRide.at(crossing, point)` says how far a thing on the planks at `point` is drawn from its place, in whole pixels. It runs before every other look in the frame (priority -20). A look adds it to what it draws; no node, body, point or rect moves. A new fitting, or a new vessel's picture, needs that one call.
- **D2. From the clock, by tables.** The step is read from `ride_tuning.tres` by the crossing's own clock, so every peer and a late joiner have the same one with nothing sent. Tables and not a sine: each step is a drawn pose, chosen to rest at the top and the bottom of a wave. The count of waves is integrated through a squall's blow, so the faster sea begins in the middle of a wave and never with a jolt.
- **D3. The roll moves columns.** `vessel_hull.gdshader` is the water line shader with one more step: each column goes down or up by its share of the roll, rounded, and the water line stays. The low side dips and the high side shows its planks. `RideMotion.column_px` rounds the same way for what stands there. No new pass: it is the deck's own material, in place of the old one.
- **D4. A vessel's weight is data.** `most_by_vessel` caps the rise and the roll: car 1 and 1, boat 2 and 2, turtle 2 and 1, board 2 and 0, raft 3 and 2.
- **D5. A rock is held off so that it touches when it counts.** The crossing counts a hit when the two middles are level. Drawn there, the rock was already under the planks. Only the picture of one that will hit falls behind its place, by up to 20 px over 4 s, which no one can see against a sea that moves at 32 px a second, and it touches the bow at the hit. The alternative, counting the hit earlier, would change the game.
- **D6. Blows are read, not sent.** `CrossingHits` sees the plan's beats go by on the clock with the crossing's own rule for what meets the vessel; a loss of integrity that nothing explains is a bite. A clock that jumps (a late joiner's first state) shows nothing.
- **D7. The shove slides.** The swell moves the vessel two and a half tiles in one step on the host. The sea is drawn from `slip_tiles`, what is left of that, which runs out in 0.6 s, fast and then slow. Every look that lies on the sea adds `slip_px`.
- **D8. The wreck is only a picture.** The rules take the deck away at once, as before. `CrossingWreck` draws the last picture of the hull going under in strips of 4 px behind the water line.
- **D9. The sail is its own picture in pieces.** The 32×32 frame is drawn as a yard, ten strips of cloth 2 px wide and the mast, each moved by whole pixels. If the sail is redrawn, the rows in `SailCloth` (`YARD_ROWS`, `HEM_ROW`, `HEM_END`) must be read again.
- **D10. Who may see what.** `HurtCues.reduce_flashes` makes splashes fainter and leaves out the flying bits of a torn sail; motion stays. `ScreenShake` scales by "Temblor" as it did.
- **D11. Cost.** No new full-screen pass and no node a drop: `SeaThrows` draws all that flies from one node and stops when nothing does. Looks redraw only when their step changes.
- **D12. Heard moments are told.** `CrossingHits.struck`, `CrossingWreck.broke_up` and `went_under`, `CrossingWeed.caught` and `let_go`. This change plays no sound.
- **Solo.** Every rule here is read from the crossing the lone player has; none needs a second peer, a host or a network.

## Limits

- One who joins while the sargassum holds the vessel is not shown the tufts: the catch is seen or not at all.
- The lean of the wake is each peer's own memory of the last second and a half of the vessel's track, so a late joiner's wake starts straight.
