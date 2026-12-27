class_name DinghyCrew
extends Node2D
## la-gente-tambien (art-pass "The squad comes ashore in its boat"): the soldiers with their dinghy while it is
## between the launch and its landing, a y-sorted child of the DinghyLook: on the water they sit in it and pull
## with its oars, over sand they get out and haul it. They are the looks the squad's soldiers take
## (GuardacostasArt.soldier_look, by place), so the ones who then walk off are the ones who came. Drawing only:
## there is no soldier here for any rule.
## te-llevan-preso: the ones who take the boat out start from where each of them was last drawn, at the side of the hull
## they came to, and stand as deep as the water there. se-ve-al-preso: with the water over the landing too, where nobody
## hauls: they get in from there one after another.

## The three places in the boat, bow toward +x, and those round it as they haul, from the keel's middle.
const SEATS: Array[Vector2] = [Vector2(10.0, 1.0), Vector2(1.0, 1.0), Vector2(-11.0, 1.0)]
const HAULS: Array[Vector2] = [Vector2(27.0, 2.0), Vector2(0.0, -14.0), Vector2(-27.0, 3.0)]
## How far over the keel one who sits in the boat is drawn, and how far the pull at the oars bends them.
const SEAT_LIFT_PX: float = 13.0
const PULL_PX: float = 1.0
## In or out over the side: one after another.
const OVER_S: float = 0.28
const OVER_PX: float = 6.0
const OVER_LATE_S: float = 0.18
## te-llevan-preso: how fast one who was still on their way to the hull gets to their place at it.
const WALK_PX_S: float = 80.0
## The sand it is hauled through flies at its stern.
const PUFF_EVERY_S: float = 0.22

const SHADOW: PackedScene = preload("res://scenes/art/shadow.tscn")

var figures: Array[Sprite2D] = []
var lives: Array[PersonLife] = []
## Whether they haul the boat now (they sit in it otherwise).
var hauling: bool = false
## te-llevan-preso: each soldier's place at the hull and in it (an index of HAULS and SEATS).
var places: PackedInt32Array = []
var _shadows: Array[DropShadow] = []
var _wading: Array[Wading] = []
# How far each still is from their place as they haul.
var _off: PackedVector2Array = []
var _drawn: Dictionary[int, Vector2] = {}
var _since_s: float = INF
var _puff_s: float = 0.0
var _at: Vector2 = Vector2.INF


func _init() -> void:
	name = &"Crew"
	y_sort_enabled = true
	add_to_group(&"art_view")


## Makes the `count` soldiers of a squad, sat or hauling as `on_sand` says. `stands` are the places at the hull that
## its soldiers came to, and `drawn` where each of them was last drawn, in absolute pixels.
func muster(count: int, art: GuardacostasArt, on_sand: bool, stands: Dictionary[int, int] = {}, drawn: Dictionary[int, Vector2] = {}) -> void:
	hauling = on_sand or not drawn.is_empty()
	_drawn = drawn
	for index: int in mini(count, SEATS.size()):
		var look: PlayerLookData = art.soldier_looks[index % art.soldier_looks.size()] if art != null and not art.soldier_looks.is_empty() else null
		if look == null:
			continue
		places.append(stands.get(index, index))
		_off.append(Vector2.INF)
		_wading.append(Wading.new(self))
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
		var from: Vector2 = place(places[index], mirrored, not hauling)
		var to: Vector2 = place(places[index], mirrored, hauling)
		if not _off[index].is_finite():
			_off[index] = _drawn[index] - at - place(places[index], mirrored, true) if _drawn.has(index) else Vector2.ZERO
		var stand: Vector2 = place(places[index], mirrored, true)
		_off[index] = (stand + _off[index]).move_toward(DinghyLook.way_round(stand + _off[index], stand), WALK_PX_S * delta) - stand
		var spot: Vector2 = (from.lerp(to, over) + _off[index] * out).round()
		var lift: float = roundf(SEAT_LIFT_PX * (1.0 - out) + (OVER_PX * 4.0 * over * (1.0 - over) if over < 1.0 else 0.0))
		var bow := Vector2(-1.0 if mirrored else 1.0, 0.0)
		life.heed = bow
		life.loaded = hauling and over >= 1.0 and _off[index] == Vector2.ZERO
		life.rest_in(&"sit_side" if out < 0.5 else &"idle_side", mirrored)
		if out >= 1.0:
			_wading[index].sink_in(life, self, at + spot)
		else:
			_wading[index].sink = 0
			life.afloat = false
			life.sunk_px = 0
		life.loaded = life.loaded and not life.afloat
		# se-ve-al-preso: who has not got in yet walks beside it.
		life.step(delta, at + spot if hauling or out >= 1.0 else spot)
		if out < 0.5:
			lift -= PULL_PX * float(oar % 2)
		life.draw_on(figures[index], spot)
		# Sorted by the ground it stands on, drawn that much over it.
		figures[index].offset = PlayerPose.OFFSET + Vector2(0.0, -lift)
		_shadows[index].visible = out >= 1.0
		_shadows[index].position = spot + PersonLife.SHADOW
		_wading[index].show_on(delta, figures[index], _shadows[index], at + spot, moves)
	if hauling and moves:
		_puff_s -= delta
		if _puff_s <= 0.0:
			_puff_s = PUFF_EVERY_S
			BeastFx.stamp(get_parent(), get_parent().get_parent().to_local(at) + Vector2(11.0 if mirrored else -11.0, 3.0), BeastFx.Kind.PUFF)


## The place of soldier `index` from the keel's middle: hauling, or on the thwarts.
static func place(index: int, mirrored: bool, on_sand: bool) -> Vector2:
	var spot: Vector2 = HAULS[index % HAULS.size()] if on_sand else SEATS[index % SEATS.size()]
	return Vector2(-spot.x if mirrored else spot.x, spot.y)
