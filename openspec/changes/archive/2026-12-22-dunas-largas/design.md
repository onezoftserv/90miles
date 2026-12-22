# Design

## Context

`TerrainArt.slope` (art-rampas) draws a cell of the dune with a 45° piece when it sits on a one-cell stair and the dune is bare ground (dune on whole sand, no brush). A one-cell jog between two straight runs is not a stair, so it keeps its square corner tile and draws as a bump. The sandbar's bay edge had 39 such bumps on bare dune.

## Decisions

**D1. Long runs and 1:1 diagonals, nothing in between.** Every step of the bay's edge is either part of a straight run or part of a 45° diagonal that changes one column per row. A 1:2 or 2:1 stair, or a lone jog, is what the slope rule cannot draw, so the edge avoids them. The owner left the shape to the builder ("you can make the decisions", 2026-12-15).

**D2. Only `:` and `.` swap.** The edge moves by changing dune to beach or beach to dune inside the land. Land, water, the shallows ring and every other glyph stay, so every walk, count of land and reach rule of "Handmade sandbar", "Sandbar contents" and the bay tips' requirement holds unedited. The dune shrinks by 31 cells (1,143 to 1,112), still about 64% of the land.

**D3. The new edge.** As the first beach column `W(y)` of each row west of the bay, and the last beach column `E(y)` east of it:
- north-west: `W(y) = 51 − y` for rows 14 to 26;
- west: `W = 25` for rows 26 to 45;
- south-west: `W(y) = y − 20` for rows 45 to 57;
- north-east: `E = 54, 55, 56` for rows 14 to 16;
- south-east: `E(y) = 110 − y` for rows 46 to 57, the same line as the east arm's inner beach, so the two meet without a jog;
- (69, 37) becomes dune to straighten the east strip's point.

**D4. One corner stays square.** The east strip at rows 36 to 44 steps one column per two rows beside scrub at columns 68 and 69. Scrub is not bare dune, so it never slopes; reshaping the scrub would move content the dune pass does not own. One square corner is left there, near (70, 37).

**D5. The palms.** The three palms west of the bay, (23, 31), (23, 36) and (24, 42), still stand in the dune; with the straight run at column 25 the first is now dune all round (its mask 7 becomes 15). The other three palms were on the beach and stay there.

**D6. The island's dice roll again.** Several things on the sandbar are rolled from a hash of its rows (FoodSpots' salt and net, Matas' plants, BuriedCaches) or from the run seed over its ground (the parajes' dressing). Any change to the rows rolls them again; that is how the game is built, so nothing is forced back to the old rolls. With the new rows:
- the old cast net now washes up on the sandbar (the 0.35 roll), one more pick-up;
- Matas lays a plant within sight of the gulls' nest palms, so the gulls swoop on it as soon as the island starts;
- on the run seed the identify test uses (7), the dressing grows the monte paraje, whose wild tobacco is an unknown plant of its own on top of Matas' 3 or 4.

Every rule still holds (the net's odds, 3 or 4 plants from Matas, gulls nest and swoop as designed). The tests that pinned the old rolls are re-pinned or made to test only what they are about, each with its reason: `test_sandbar_island.gd` and `test_sandbar_net.gd` count the net; `test_fruta_roja_solo.gd` counts the plants Matas grows (the ones not on a layout pick-up's cell); `test_interact_prompt.gd`'s perched-gull test clears food from the ground first.

## Reference games

This is an edit of hand-made content, not a new mechanic, and `reference/` was not read for it. The level-generation ideas noted for the sandbar's sibling in `coast-cay-reshape`'s design (Brogue CE's smoothing rounds, SPD's and DCSS's clustered features, DST's handmade-versus-random note) are unchanged; nothing new is borrowed or rejected.

## Risks

- A test elsewhere may lean on a dune cell of the old edge (a hiding spot, a spawn, a creature's route). Dune and beach are both walkable land, so walking and reach do not change; the full GUT run is the check.
