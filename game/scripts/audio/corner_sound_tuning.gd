class_name CornerSoundTuning
extends Resource
## los-rincones: the ids and numbers of the small things of an island that made no sound (CornerSounds), saved as
## res://resources/corner_sounds.tres. Sound only: the simulation never reads it.

const STANDARD_PATH: String = "res://resources/corner_sounds.tres"

@export_group("What works by itself")
## A cup of water more in a solar still or a rain catcher.
@export var cup_id: StringName = &"cup_ready"
## A fish trap that holds its catch.
@export var trap_id: StringName = &"trap_full"
## lo-callado: what hangs on a drying rack is dry.
@export var rack_id: StringName = &"rack_ready"
## The patrol plane's box on the ground.
@export var box_id: StringName = &"box_lands"

@export_group("People")
## Somebody at the top of a lookout, seeing the island.
@export var look_id: StringName = &"look_out"
## This peer's player puts something on; taking it off is the same, lower and softer.
@export var wear_id: StringName = &"wear_on"
@export_range(-24.0, 0.0) var wear_off_db: float = -4.0
@export var wear_off_pitch: float = 0.82
## Seconds after a body is first seen before what it wears is news: a kept bag comes a moment later. And, lo-callado,
## seconds of a run before a raft taken apart is: one gone on with lands again as it was kept.
@export var settle_s: float = 2.0
## The patrol's crew in the water, again and again while they swim.
@export var swim_id: StringName = &"swim_party"
@export var swim_gap_s: Vector2 = Vector2(5.0, 11.0)

@export_group("The journey")
## The HUD's miles turn into the name of the next act.
@export var act_id: StringName = &"act_change"
## lo-callado: somebody turned the arrow post. It changes the next island for everybody, so it is never softer than
## this, and whoever is out of its hearing has it too, from no side.
@export var arrow_id: StringName = &"arrow_turn"
@export_range(-24.0, 0.0, 0.5) var arrow_far_db: float = -9.0
## lo-callado: part of the raft the party landed with is taken for the next one, told as it lands: heard from the
## raft's site, so many seconds after the screen of the arrival is gone.
@export var salvage_id: StringName = &"take_apart"
@export var salvage_after_s: float = 1.0
## lo-callado: a sunken yacht's hatch forced open. (What a set piece's choice sounds like is in its own data.)
@export var vault_id: StringName = &"find_box"

static var _standard: CornerSoundTuning = null


static func standard() -> CornerSoundTuning:
	if _standard == null:
		_standard = load(STANDARD_PATH) as CornerSoundTuning
	return _standard


## What is wrong with it, one line each.
func problems() -> PackedStringArray:
	var found: PackedStringArray = []
	if swim_gap_s.x <= 0.0 or swim_gap_s.y < swim_gap_s.x:
		found.append("the pause between two splashes must be above 0 and rise")
	for pair: Array in [["rack", rack_id], ["arrow post", arrow_id], ["old raft", salvage_id], ["sunken yacht", vault_id]]:
		if StringName(pair[1]).is_empty():
			found.append("the %s has no sound" % pair[0])
	if salvage_after_s < 0.0:
		found.append("the old raft is not heard before it is taken apart")
	if wear_off_pitch <= 0.0 or settle_s < 0.0:
		found.append("its pitch must be above 0, and its seconds not below")
	return found
