class_name WorkChips
extends Node2D
## las-manos-en-la-obra D4 (art-pass "Work leaves its chips"): what a tick of work throws off the thing worked:
## chips of two pixels in its material's colours, up and out, that fall, land on the ground round it and lie
## there while the work goes on, so a dig or a felled trunk leaves its litter. One node a peer, under WorkFx:
## the flying ones are drawn over the bodies, the lying ones on the ground. Its random numbers are its own.
## Drawing only.

## The ground's z under WorkFx's own (WorkFx.CHIPS_Z): with the footprints and the trail marks.
const GROUND_Z: int = -1
## A chip is this wide in the air and lies this flat.
const FLYING: Vector2 = Vector2(2.0, 2.0)
const LYING: Vector2 = Vector2(2.0, 1.0)
## Round the thing's own ground line, how far up and down the chips land.
const FLOOR_SPREAD_PX: float = 4.0


class Chip extends RefCounted:
	var at: Vector2 = Vector2.ZERO
	var velocity: Vector2 = Vector2.ZERO
	var floor_y: float = 0.0
	var left_s: float = 0.0
	var lying: bool = false
	var colour: Color = Color.WHITE
	# The worked thing's instance id: its litter stays while it is worked.
	var of: int = 0


var chips: Array[Chip] = []
## Seconds a chip lies once the work that threw it has stopped (WorkFxTuning.chip_life_s).
var lie_s: float = 0.45
var _rng := RandomNumberGenerator.new()
var _litter := Node2D.new()


func _init() -> void:
	name = &"Chips"
	_litter.name = &"Litter"
	_litter.draw.connect(_draw_litter)
	add_child(_litter)


func _ready() -> void:
	_rng.randomize()
	_litter.z_index = GROUND_Z - (get_parent() as Node2D).z_index


## A tick's chips fly off `thing` in one of `colours` each, by `tuning`'s numbers.
func throw(thing: Node2D, colours: PackedColorArray, tuning: WorkFxTuning) -> void:
	if colours.is_empty():
		return
	lie_s = tuning.chip_life_s
	var at: Vector2 = thing.global_position
	for i: int in _rng.randi_range(tuning.chips_min, maxi(tuning.chips_max, tuning.chips_min)):
		if chips.size() >= tuning.chips_cap:
			_drop_oldest_lying()
			if chips.size() >= tuning.chips_cap:
				return
		var chip := Chip.new()
		chip.of = thing.get_instance_id()
		# To either side in turn, so they clear whoever stands before it.
		var side: float = 1.0 if i % 2 == 0 else -1.0
		chip.at = at + Vector2(side * _rng.randf_range(1.0, 5.0), -tuning.chip_rise_px)
		chip.velocity = Vector2(side * _rng.randf_range(0.35, 1.0) * tuning.chip_side_px_s,
			-_rng.randf_range(tuning.chip_up_min_px_s, tuning.chip_up_max_px_s))
		chip.floor_y = at.y + _rng.randf_range(-1.0, FLOOR_SPREAD_PX)
		chip.colour = colours[_rng.randi_range(0, colours.size() - 1)]
		chips.append(chip)


## One frame: the chips fly and land; the litter of a thing in `worked` (by instance id) stays.
func step(delta: float, worked: Dictionary[int, Node2D], gravity: float) -> void:
	if chips.is_empty():
		return
	var kept: Array[Chip] = []
	var flew: bool = false
	for chip: Chip in chips:
		if chip.lying:
			if not worked.has(chip.of):
				chip.left_s -= delta
		else:
			flew = true
			chip.velocity.y += gravity * delta
			chip.at += chip.velocity * delta
			if chip.velocity.y > 0.0 and chip.at.y >= chip.floor_y:
				chip.at.y = chip.floor_y
				chip.lying = true
				chip.left_s = lie_s
		if not chip.lying or chip.left_s > 0.0:
			kept.append(chip)
	if flew or kept.size() != chips.size():
		queue_redraw()
		_litter.queue_redraw()
	chips = kept


func clear() -> void:
	chips.clear()
	queue_redraw()
	_litter.queue_redraw()


func _drop_oldest_lying() -> void:
	for i: int in chips.size():
		if chips[i].lying:
			chips.remove_at(i)
			return


func _draw() -> void:
	for chip: Chip in chips:
		if not chip.lying:
			draw_rect(Rect2(to_local(chip.at).floor(), FLYING), chip.colour)


func _draw_litter() -> void:
	for chip: Chip in chips:
		if chip.lying:
			_litter.draw_rect(Rect2(_litter.to_local(chip.at).floor(), LYING), chip.colour)
