# Design

## Context

See proposal.md for why, and `docs/art-pass/review-2026-12-12/README.md` for the ranked review and the before and after shots (also in the project files under `art-review/`).

How these objects are drawn today: each is a `Node2D` (or an `Interactable`) that draws itself in `_draw()` from `draw_rect`, `draw_line`, `draw_arc` and one `draw_colored_polygon`, with colour constants in the script, and calls `queue_redraw()` when a synced value it shows changes. Structures that have art (the fire, the lean-to, the raft, the locker and stove) use a `StructureLook` with `AnimatedSprite2D` frames, picked by the structure's state.

## Decisions

### D1. Hand sheets through the structure builder

Each object is a hand source in `tools/art/fixes/structures/<id>.png`, one frame per look in a row, built by `structures.py` like the turtle nest and the raft locker. The builder rims each frame in a dark tone of the structure family (`#45283c` for wood, cane and sand things; `#222034` for stone, metal, paper and flowers), never black, which is the actors' family (art-pass "Outline colour by family"). Every drawing uses the master palette's 61 colours, so the palette does not grow. No pack was fetched: the network refuses opengameart.org and kenney.nl here, so the builder ran with a recipe holding only the new hand sheets, which writes the same files the full recipe does; the full recipe has the fifteen entries appended.

### D2. One still frame per look, picked in the object's own `_draw()`

A look is a `SpriteFrames` animation of one frame (`loop` off). The object's `_draw()` asks `PropLook.draw(self, ART, look(), ART_FOOT_PX)`. Rejected: an `AnimatedSprite2D` child per object (`StructureLook`): these objects already know when to redraw from their synced values, several are `Interactable`s that other code finds by type, and a child node would add an enter-tree path for art (art-pass "Art never changes the simulation" guards those). Drawing a texture in `_draw()` keeps the node tree and the redraw triggers exactly as they were.

### D3. Anchors: the frame stands where the old drawing stood

`PropLook.top_left()` centres the frame on the object and puts its bottom row `foot_px` below the object's position, floored to whole pixels. Each object's `foot_px` was set so that the drawing's ground line falls where the rectangles' did (the trap 1, the rack 0, the bundle 5, the pot −6 on its fire, the Ánimo pieces 4, the chest 2, the domino box 1, the porch 0 on the lamp's place, the wreck marker 5, the cache 4, the stand 4, the page 6, the crevice 3, the flowers 6, the candle 3). The objects keep their `z_index`, so the flat ones (cache, page, crevice, flowers, candle) still lie under the players.

### D4. Counts stay counts

The rack and the bundle drew one piece per item. Their frames hold the piece at slot 0, and the object draws it again `ART_SLOT_PX` further right per item (5 px on the rack, 3 px on the cloth), up to four, which the frame has room for (a test measures it). The pot shows up to three levels of broth for one to three or more ingredients, as its rectangle grew by a row per ingredient. The trap shows one catch, or two for two or more, as before. The manual stand shows up to three pages under the stone.

### D5. What stays code-drawn

The comité's pool of light (two translucent circles and a ring whose radius follows the watch's reach) is a light, not an object, and stays code. A cross keeps the kit's sign look; only set pieces draw from `animo_places`.

## References

- Shattered Pixel Dungeon: `sprites/ItemSprite.java` `view(Heap)` shows a heap's container by picking one frame of `ItemSpriteSheet` per `Heap.Type` (`CHEST`, `LOCKED_CHEST`, `TOMB`, `BONES`, `REMAINS`), never drawing it in code. Borrowed: an object's state names one frame of its sheet.
- Brogue CE: `ALTAR_CAGE_OPEN` and `ALTAR_CAGE_CLOSED` (`src/brogue/Rogue.h`, tile types) are separate tiles swapped by a dungeon feature when a vault item is taken. Borrowed: a state change swaps the whole look (the domino box locked and open, the cache buried and dug), instead of painting a part over it.
- DCSS: `tilepick.cc` `tileidx_feature_base()` maps `DNGN_CLOSED_DOOR` and `DNGN_OPEN_DOOR` to their own tiles. Same idea. Rejected: DCSS's random flavour tiles per feature: each look here must read as one state at a glance, and a random variant would blur which state is which.
- Don't Starve Together (wiki, ideas only): "Drying Rack" shows each hung meat on the rack and changes its look as it dries, which our rack does per hung piece, raw then dried; "Crock Pot" shows its state on the pot itself, as our pot's broth does; "Chest" opens and closes on use. No art, names, text or numbers taken.

## Risks / Trade-offs

- Sixteen-pixel objects carry a dark rim, and a part narrower than 3 px becomes pure outline; the pot's mouth and the candle's flame were drawn larger than their rectangles were so the broth and the flame still show.
- The fallback floor of the capture gallery hid every object with `z_index` −1; the before shots for those objects were taken again with the floor below them, from `origin/main`.
