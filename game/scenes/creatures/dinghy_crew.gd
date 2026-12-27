class_name DinghyCrew
extends Node2D
## la-gente-tambien (art-pass "The squad comes ashore in its boat"): the soldiers with their dinghy while it is
## between the launch and its landing, a y-sorted child of the DinghyLook: on the water they sit in it and pull
## with its oars, over sand they get out and haul it. They are the looks the squad's soldiers take
## (GuardacostasArt.soldier_look, by place), so the ones who then walk off are the ones who came. Drawing only:
## there is no soldier here for any rule.

## The three places in the boat, bow toward +x, and those round it as they haul, from the keel's middle.
const SEATS: Array[Vector2] = [Vector2(10.0, 1.0), Vector2(1.0, 1.0), Vector2(-11.0, 1.0)]
const HAULS: Array[Vector2] = [Vector2(27.0, 2.0), Vector2(0.0, -14.0), Vector2(-27.0, 3.0)]
## How far over the keel one who sits in the boat is drawn, and how far the pull at the oars bends them.
const SEAT_LIFT_PX: float = 13.0
const PULL_PX: float = 1.0
## In or out over the side: one after another.
const OVER_S: float = 0.28
const OVER_PX: float = 6.0
const OVER_LATE_S: float = 0.09
## The sand it is hauled through flies at its stern.
const PUFF_EVERY_S: float = 0.22

const SHADOW: PackedScene = preload("res://scenes/art/shadow.tscn")

var figures: Array[Sprite2D] = []
var lives: Array[PersonLife] = []
## Whether they haul the boat now (they sit in it otherwise).
var hauling: bool = false
var _shadows: Array[DropShadow] = []
var _since_s: float = INF
var _puff_s: float = 0.0
var _at: Vector2 = Vector2.INF


func _init() -> void:
	name = &"Crew"
	y_sort_enabled = true
	add_to_group(&"art_view")


## Makes the `count` soldiers of a squad, sat or hauling as `on_sand` says.
func muster(count: int, art: GuardacostasArt, on_sand: bool) -> void:
	hauling = on_sand
	for index: int in mini(count, SEATS.size()):
		var look: PlayerLookData = art.soldier_looks[index % art.soldier_looks.size()] if art != null and not art.soldier_looks.is_empty() else null
		if look == null:
			continue
		var shadow := SHADOW.instantiate() as DropShadow
		add_child(shadow)
		_shadows.append(shadow)
		var figure := Sprite2D.new()
		figure.name = "Soldier%d" % index
		figure.centered = false
		figure.offset = PlayerPose.OFFSET
		figure.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		add_child(figure)
		figures.append(figure)
		var life := PersonLife.new(index * 31 + 7, LookComposer.compose(look).frames)
		life.notices = false
		life.may_run = false
		lives.append(life)


## One frame: the boat is at `at` (its keel's middle), its bow toward -x when `mirrored`, over sand or not, at
## the oars' frame `oar`.
func step(delta: float, at: Vector2, mirrored: bool, on_sand: bool, oar: int) -> void:
	if on_sand != hauling:
		hauling = on_sand
		_since_s = 0.0
	_since_s += delta
	var moves: bool = _at != Vector2.INF and _at.distance_to(at) > 0.01
	_at = at
	for index: int in figures.size():
		var life: PersonLife = lives[index]
		var over: float = clampf((_since_s - index * OVER_LATE_S) / OVER_S, 0.0, 1.0)
		var out: float = over if hauling else 1.0 - over
		var from: Vector2 = place(index, mirrored, not hauling)
		var to: Vector2 = place(index, mirrored, hauling)
		var spot: Vector2 = from.lerp(to, over).round()
		var lift: float = roundf(SEAT_LIFT_PX * (1.0 - out) + (OVER_PX * 4.0 * over * (1.0 - over) if over < 1.0 else 0.0))
		var bow := Vector2(-1.0 if mirrored else 1.0, 0.0)
		life.heed = bow
		life.loaded = hauling and over >= 1.0
		life.rest_in(&"sit_side" if out < 0.5 else &"idle_side", mirrored)
		life.step(delta, at + spot if hauling else spot)
		if out < 0.5:
			lift -= PULL_PX * float(oar % 2)
		life.draw_on(figures[index], spot)
		# Sorted by the ground it stands on, drawn that much over it.
		figures[index].offset = PlayerPose.OFFSET + Vector2(0.0, -lift)
		_shadows[index].visible = out >= 1.0
		_shadows[index].position = spot + PersonLife.SHADOW
	if hauling and moves:
		_puff_s -= delta
		if _puff_s <= 0.0:
			_puff_s = PUFF_EVERY_S
			BeastFx.stamp(get_parent(), get_parent().get_parent().to_local(at) + Vector2(11.0 if mirrored else -11.0, 3.0), BeastFx.Kind.PUFF)


## The place of soldier `index` from the keel's middle: hauling, or on the thwarts.
static func place(index: int, mirrored: bool, on_sand: bool) -> Vector2:
	var spot: Vector2 = HAULS[index % HAULS.size()] if on_sand else SEATS[index % SEATS.size()]
	return Vector2(-spot.x if mirrored else spot.x, spot.y)
