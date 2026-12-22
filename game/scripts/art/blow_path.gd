class_name BlowPath
extends RefCounted
## la-balsa-se-mece (art-pass "Blows and what they throw up"): where a rock or a piece of debris is drawn while
## it bears down on a hull and after it has struck. The crossing counts a hit when the piece's middle comes level
## with the vessel's, half a hull after the two would touch; drawn there, it slid under the planks. So a piece
## whose lane meets the hull is drawn a little farther off, more the nearer it comes, and touches the bow just
## when it hits; then a rock goes round the hull's nearer side, back to its own place, and debris comes apart.
## Pure numbers, drawing only: the beat's own place and time never change.

## The seconds over which the piece falls behind its place, so slowly that no one sees it.
const APPROACH_S: float = 4.0
## Px of lane over the hull that hold it back in full: less where it only grazes, none where it goes by.
const GRIP_PX: float = 12.0
## The piece's end overlaps the hull's by this when they touch: the pictures' corners are round.
const TOUCH_PX: float = 4.0
## A rock is alongside after this long, and level with its own place after this.
const ASIDE_S: float = 0.5
const CATCH_UP_S: float = 0.85
## The px between a rock gone by and the hull's side.
const CLEAR_PX: float = 2.0
## A piece that goes by is back in its own place this long after it has been level with the hull; from
## `BESIDE_S` on it is going back.
const BESIDE_S: float = 1.4
const BY_S: float = 2.6
## Debris that has struck: its two halves are gone after this long.
const APART_S: float = 0.75


## How far the lane of a piece `half_px` wide each way covers a hull `hull_half_px` wide each way, their middles
## `apart_px` from each other. 0 or less: it goes by.
static func overlap_px(apart_px: float, half_px: float, hull_half_px: float) -> float:
	return hull_half_px + half_px - absf(apart_px)


## How far up the sea a piece is drawn from its place at `since_s` (below 0: before its time), its lane over the
## hull by `overlap`, `reach_px` between the two middles as they touch.
static func held_px(since_s: float, overlap: float, reach_px: float) -> float:
	var near: float = clampf(1.0 + since_s / APPROACH_S, 0.0, 1.0)
	return reach_px * near * clampf(overlap / GRIP_PX, 0.0, 1.0)


## How far aside of its place a piece is drawn that goes by a hull or only grazes it (`overlap`, what the rules'
## lane has over the rules' deck): `apart_px` from the hull's middle, it needs `clear_px` to be clear of the
## picture. It drifts out as it comes, slowly, and back once it has gone by.
static func aside_px(since_s: float, overlap: float, apart_px: float, clear_px: float) -> float:
	var near: float = clampf(1.0 + since_s / APPROACH_S, 0.0, 1.0) if since_s < BESIDE_S else clampf((BY_S - since_s) / (BY_S - BESIDE_S), 0.0, 1.0)
	return signf(apart_px) * maxf(clear_px - absf(apart_px), 0.0) * near * (1.0 - clampf(overlap / GRIP_PX, 0.0, 1.0))


## Where a rock that struck is drawn from its own place `since_s` after it: thrown back off the bow, then round
## the hull on `side` (-1 west, 1 east), `apart_px` from its middle now and `clear_px` when it is past it.
static func glance(since_s: float, side: float, apart_px: float, clear_px: float, held: float) -> Vector2:
	var out: float = 1.0 - pow(1.0 - clampf(since_s / ASIDE_S, 0.0, 1.0), 2.0)
	var left: float = 1.0 - clampf(since_s / CATCH_UP_S, 0.0, 1.0)
	var back: float = 3.0 if since_s < 0.09 else 0.0
	return Vector2(side * maxf(clear_px - side * apart_px, 0.0) * out, -held * left * left - back)
