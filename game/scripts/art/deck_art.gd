class_name DeckArt
extends RefCounted
## la-balsa-de-verdad (art-pass "The raft is as big as the people on it"): where a deck's picture meets the
## sea. The deck the rules know is 4x2 tiles and lies in the middle of every frame of a deck's sheet; the
## picture reaches past it, and each sheet says how far in its own .tres, beside its frames:
## - `metadata/hull`: what of it touches the water, from the deck's centre in px (the wake runs round it);
## - `metadata/water_row`: the frame row the sea comes up to;
## - `metadata/bow_px`: how wide the ripple before a round bow is, in the middle of it.
## A sheet that says none is drawn as before: its hull is the deck itself, and the ripple runs its whole
## width, as it does before the raft's square one. Drawing only.

const HULL: StringName = &"hull"
const WATER_ROW: StringName = &"water_row"
const BOW_PX: StringName = &"bow_px"
## A bow this many times narrower than its hull is a boat's, pointed: its sides fall back this many px for
## each px out from its middle.
const POINTED: float = 4.0
const BOW_SLOPE: float = 0.7


## The frames' hull from the deck's centre, or `deck` (its rect from its centre) when they name none.
static func hull(frames: SpriteFrames, deck: Rect2) -> Rect2:
	return frames.get_meta(HULL) if frames != null and frames.has_meta(HULL) else deck


## The frame row the sea comes up to, or `fallback` when the frames name none.
static func water_row(frames: SpriteFrames, fallback: int) -> int:
	return frames.get_meta(WATER_ROW) if frames != null and frames.has_meta(WATER_ROW) else fallback


## How wide the ripple before the bow is, or `hull_px` (the whole hull) when the frames name none.
static func bow_px(frames: SpriteFrames, hull_px: float) -> float:
	return frames.get_meta(BOW_PX) if frames != null and frames.has_meta(BOW_PX) else hull_px


## How far behind the tip of the bow the hull's edge lies `aside_px` out from its middle: a boat's falls back,
## a raft's square one and the car's do not.
static func bow_back_px(frames: SpriteFrames, hull_px: float, aside_px: float) -> float:
	return absf(aside_px) * BOW_SLOPE if bow_px(frames, hull_px) * POINTED < hull_px else 0.0
