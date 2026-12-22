class_name DeckArt
extends RefCounted
## la-balsa-de-verdad (art-pass "The raft is as big as the people on it"): where a deck's picture meets the
## sea. The deck the rules know is 4x2 tiles and lies in the middle of every frame of a deck's sheet; the
## picture reaches past it, and each sheet says how far in its own .tres, beside its frames:
## - `metadata/hull`: what of it touches the water, from the deck's centre in px (the wake runs round it);
## - `metadata/water_row`: the frame row the sea comes up to.
## A sheet that says neither (the car, a board) is drawn as before: its hull is the deck itself. Drawing
## only.

const HULL: StringName = &"hull"
const WATER_ROW: StringName = &"water_row"


## The frames' hull from the deck's centre, or `deck` (its rect from its centre) when they name none.
static func hull(frames: SpriteFrames, deck: Rect2) -> Rect2:
	return frames.get_meta(HULL) if frames != null and frames.has_meta(HULL) else deck


## The frame row the sea comes up to, or `fallback` when the frames name none.
static func water_row(frames: SpriteFrames, fallback: int) -> int:
	return frames.get_meta(WATER_ROW) if frames != null and frames.has_meta(WATER_ROW) else fallback
