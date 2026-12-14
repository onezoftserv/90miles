# Design

## Context

See proposal.md. Each of these is a `Node2D` that draws itself in `_draw()` from colour constants and calls `queue_redraw()` when what it shows changes. `art-objetos` added `PropLook` (`scripts/art/prop_look.gd`), which draws one still frame of a `SpriteFrames` by look name on whole pixels; this change uses it the same way.

## Decisions

### D1. Two builders, by family

The chamber and the post are ground structures, so they go through `structures.py` and are rimmed in `#222034` like the stone and metal objects. The tracks, glint, flare, flame, tide ticks and compass are effects and a UI piece: a rim would swallow a 3 px tick or a 5 px flame, so they go through `mood.py`, which copies them unchanged and checks their colours. The compass dial carries its own `#45283c` edge, checked by `mood_fx.json`'s `outline`. Everything uses the master palette's 61 colours. No pack was fetched; the structure builder ran with a recipe holding only the two new sheets, which writes the same files the full recipe does.

### D2. One still frame per look, drawn in the node's own `_draw()`

As in `art-objetos` D2: a look is a one-frame, non-looping `SpriteFrames` animation, and the node keeps its own `_draw()` and redraw triggers. No child nodes, so the node tree and enter-tree paths stay as they were (art-pass "Art never changes the simulation").

### D3. Growing parts stay growing

The tide's water and the post's wet line grew a row at a time in code. They now draw that many rows of the `low` (or `wet`) frame over the `high` (or `dry`) frame, cut with an atlas region, so the tide still reads as a level, not as two states. The rows follow the same numbers: chamber rows `floor((16 - 2) * coming * 0.75)`, post rows `floor(level * 10)` from its foot.

### D4. Ways and angles round to the nearest frame

A track faces the nearest of eight ways (`posmod(round(angle / 45°), 8)`; no way at all faces east). The needle shows the nearest of sixteen frames (`posmod(round(angle / 22.5°), 16)`). Drawn frames keep every line on whole pixels, which a rotated texture would not.

### D5. Lights keep their timing and tint

The flare alternates its two frames on the beat the old flicker used. The carried flame is drawn at the old flame's place by the hand and modulated by the light's `glow`, so a coloured lamp still shows its colour. The glint's small-then-full step is a local clock reset each time `shimmer` turns on; it reads no synced value and writes none.

## References

- Shattered Pixel Dungeon: `sprites/CharSprite.java` (and `MobSprite`) turn a facing into a flipped frame rather than rotating art; `effects/Speck.java` draws small effects as frames of `Assets.Effects.SPECKS`. Borrowed: a way picks a frame, and small effects are frames, not shapes.
- Brogue CE: the flood trap's dungeon feature `DF_FLOOD` (`src/brogue/Rogue.h`, dungeon feature types) spreads water cell by cell and then drains. Borrowed: water shown as a level that grows, not a switch.
- DCSS: `tilepick.cc` `tileidx_feature_base()` gives each feature state its own tile. Borrowed: dry and wet are two tiles, not a tint. Rejected: DCSS's random flavour variants, which would blur which state is which.
- Don't Starve Together (wiki, ideas only): "Torch" shows a small flame in hand and "Tracks" ("Suspicious Dirt Pile" hunts) leaves prints that point the way; ideas only, no art, names, text or numbers taken.

## Risks / Trade-offs

- Sixteen frames is a coarser needle than the old line; at 24 px, 22.5° steps still read as smooth, and the needle wobble the scene adds still shows as frame changes.
- The post is rimmed whole by the builder, so its dry and wet frames share the same outline; the wet rows are drawn inside it.
