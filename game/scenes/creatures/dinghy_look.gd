class_name DinghyLook
extends Node2D
## art-guardacostas D3 (art-pass "Patrol boat and dinghy look"): a patrol boat's dinghy, a child of the
## boat's creature node that its SquadLook makes and places at `dinghy_px` every frame. The creature
## sorts its children by y, so the dinghy sorts by its own place on the beach, not the boat's. It shows
## `row` while it is between the boat and the landing and `beached` once it lies on the landing with the
## squad ashore, mirrored by the way it last rowed. barcos-de-verdad: it is a boat its squad fits in, cut
## at its water line; drawn up on the sand it is whole and throws a shadow. la-gente-tambien: whoever sits in
## it (its crew, a DinghyCrew, or a captive) is seen from the near rail up (NearSide). Drawing only
## (`art_view`): it is placed by the look from the boat's synced state and writes nothing back.
## te-llevan-preso: whoever the squad caught sits in it (`riders`), before its crew; it keeps its bow where it was as it
## is backed out; and it is let down at the side of the launch, whole and dry until it is on the water.

const NODE_NAME: StringName = &"DinghyLook"
const ROW: StringName = &"row"
const BEACHED: StringName = &"beached"
const ROW_FPS: float = 4.0
## The boat's shadow on the sand: its half size, and its middle from the keel's.
const SHADOW_HALF: Vector2 = Vector2(22.0, 4.0)
const SHADOW_AT: Vector2 = Vector2(0.0, 1.0)
## te-llevan-preso: where the ones it takes sit, from the keel's middle with the bow toward +x: on the bottom boards,
## between the thwarts and before the crew, so nobody sits on anybody. And how far over the keel they are drawn.
const CAPTIVES: Array[Vector2] = [Vector2(-5.0, 1.0), Vector2(6.0, 1.0), Vector2(-17.0, 1.0), Vector2(17.0, 1.0)]
const CAPTIVE_LIFT_PX: float = 9.0
## The hull lying on the sand, from its keel's middle: who comes this near is at the boat.
const HULL: Rect2 = Rect2(-30.0, -13.0, 60.0, 21.0)
## Round it: a soldier who comes this near goes to a place at its side.
const ROUND: Rect2 = Rect2(-36.0, -36.0, 72.0, 50.0)
## What of it nobody walks through, and how far off that they turn its corners.
const BLOCKS: Rect2 = Rect2(-26.0, -13.0, 52.0, 21.0)
const CLEAR_PX: float = 1.0

var sprite: AnimatedSprite2D = null
## True when it shows mirrored (rowing toward -x).
var mirrored: bool = false
## Its shadow on the sand. la-gente-tambien: the near side of the hull, and who is with the boat (null: nobody).
var shadow: HullShadow = null
var near: NearSide = null
var crew: DinghyCrew = null
var riders: Array[BoatRider] = []
## te-llevan-preso: the place at the hull each soldier of its squad has come to, and where each was last drawn there.
var stands: Dictionary[int, int] = {}
var _drawn: Dictionary[int, Vector2] = {}
var _deserted: bool = false
var _comers: Array[PlayerBody] = []
var _art: GuardacostasArt = GuardacostasArt.standard()
var _last: Vector2 = Vector2.INF


func _ready() -> void:
	add_to_group(&"art_view")
	y_sort_enabled = true
	sprite = AnimatedSprite2D.new()
	sprite.name = &"Sprite"
	sprite.centered = false
	sprite.sprite_frames = _art.dinghy_frames
	shadow = HullShadow.create(SHADOW_HALF, SHADOW_AT)
	add_child(shadow)
	add_child(sprite)
	near = NearSide.along(_art.dinghy_rail)
	add_child(near)


## Shows the dinghy at `at` (session pixels, its keel's middle), `beached` or rowing. te-llevan-preso: with `backs` its
## bow stays where it was, and `aloft` it hangs at the launch's side, over the water.
func show_at(at: Vector2, beached: bool, backs: bool = false, aloft: bool = false) -> void:
	visible = true
	if _last != Vector2.INF and absf(at.x - _last.x) > 0.01 and not backs:
		mirrored = at.x < _last.x
	_last = at
	global_position = at
	if sprite == null:
		return
	sprite.flip_h = mirrored
	sprite.offset = _art.dinghy_offset(mirrored)
	shadow.visible = beached
	var row: int = _art.dinghy_water_row
	var animation: StringName = BEACHED if beached else ROW
	if sprite.sprite_frames == null or not sprite.sprite_frames.has_animation(animation):
		return
	BoatAfloat.put(sprite, BoatAfloat.UNCUT_Y if beached or aloft or row <= 0 else sprite.offset.y + float(row))
	if beached or aloft:
		if sprite.animation != animation or sprite.is_playing():
			sprite.stop()
			sprite.animation = animation
		sprite.frame = 0
	elif not sprite.is_playing() or sprite.animation != animation:
		sprite.play(animation)
	near.show_of(sprite.sprite_frames.get_frame_texture(sprite.animation, sprite.frame), Vector2.ZERO, sprite.offset, mirrored, sprite.material)


## la-gente-tambien: the `count` soldiers who row it or haul it over sand, one frame on; none with 0.
func step_crew(delta: float, count: int, on_sand: bool) -> void:
	if count <= 0:
		if crew != null:
			crew.queue_free()
			crew = null
		return
	if crew == null:
		crew = DinghyCrew.new()
		add_child(crew)
		# Before the crew: whoever sits before them is drawn over them.
		move_child(crew, near.get_index() + 1)
		crew.muster(count, _art, on_sand, stands, _drawn)
	crew.step(delta, global_position, mirrored, on_sand, sprite.frame if sprite != null else 0)


## la-gente-tambien: where soldier `index` of its squad is with the boat now, in absolute pixels.
func place_of(index: int, on_sand: bool) -> Vector2:
	return global_position + DinghyCrew.place(index, mirrored, on_sand)


## te-llevan-preso: the place at its side of soldier `index`, who is drawn at `at` (absolute px): the nearest nobody
## has, and theirs for as long as they stay with the boat, so nobody walks through the hull.
func stand_for(index: int, at: Vector2) -> Vector2:
	if not stands.has(index):
		var best: int = -1
		for place: int in DinghyCrew.HAULS.size():
			if not stands.values().has(place) and (best < 0 or at.distance_to(place_of(place, true)) < at.distance_to(place_of(best, true))):
				best = place
		stands[index] = maxi(best, 0)
	return place_of(stands[index], true)


## te-llevan-preso: where one who goes from `from` to `to` (from the keel's middle, both beside the hull) walks to next:
## straight there, or round the hull by its nearest corners.
static func way_round(from: Vector2, to: Vector2) -> Vector2:
	if BLOCKS.has_point(from):
		# Set down in the hull: out of it first, on the side they are drawn on.
		return Vector2(from.x, BLOCKS.end.y + CLEAR_PX if from.y >= BLOCKS.get_center().y else BLOCKS.position.y - CLEAR_PX)
	if not _through(from, to):
		return to
	var round_it: Rect2 = BLOCKS.grow(CLEAR_PX)
	var corners: PackedVector2Array = [round_it.position, Vector2(round_it.end.x, round_it.position.y), round_it.end, Vector2(round_it.position.x, round_it.end.y)]
	var best: Vector2 = to
	var best_px: float = INF
	for first: Vector2 in corners:
		if _through(from, first):
			continue
		for last: Vector2 in corners:
			var way_px: float = from.distance_to(first) + first.distance_to(last) + last.distance_to(to)
			if way_px < best_px and not _through(first, last) and not _through(last, to):
				# At the first corner already: on to the next.
				best = first if from.distance_to(first) > 0.5 else (last if last != first else to)
				best_px = way_px
	return best


# Whether the straight way from `from` to `to` goes through the hull.
static func _through(from: Vector2, to: Vector2) -> bool:
	var enters: float = 0.0
	var leaves: float = 1.0
	for axis: int in 2:
		var way: float = to[axis] - from[axis]
		var low: float = BLOCKS.position[axis] - from[axis]
		var high: float = BLOCKS.end[axis] - from[axis]
		if is_zero_approx(way):
			if low >= 0.0 or high <= 0.0:
				return false
			continue
		enters = maxf(enters, minf(low / way, high / way))
		leaves = minf(leaves, maxf(low / way, high / way))
	return enters < leaves


## Soldier `index` stands with the boat, drawn at `at` (absolute px), or has gone from it.
func note_soldier(index: int, at: Vector2) -> void:
	_drawn[index] = at


func forget_soldier(index: int) -> void:
	stands.erase(index)
	_drawn.erase(index)


## Its squad has gone aboard: the crew takes over from them, before the word that it rows out has come (a client's
## soldiers can go first).
func desert() -> void:
	_deserted = true


func is_deserted() -> bool:
	return _deserted


## te-llevan-preso: whoever `boat` caught and who has come to its dinghy gets in, and sits there for as long as it has
## them; `takes` while anybody still can. Whoever is taken is in it by the host's word, wherever this peer draws them by
## then: a guest draws them a step behind. Freed ashore, they get out.
func step_riders(delta: float, boat: Creature, takes: bool) -> void:
	for index: int in range(riders.size() - 1, -1, -1):
		var rider: BoatRider = riders[index]
		if is_instance_valid(rider) and rider.holds():
			continue
		if is_instance_valid(rider):
			rider.leave()
		riders.remove_at(index)
	for node: Node in boat.get_tree().get_nodes_in_group(PlayerBody.GROUP):
		var body := node as PlayerBody
		if body == null or body.multiplayer != boat.multiplayer or not (body.captive or body.taken) or body.captive_aboard or BoatRider.of(body) != null:
			continue
		if body.left_island and not body.led_away:
			continue
		if not body.taken and not (takes and HULL.has_point(body.global_position + body.drawn_off - global_position)):
			continue
		var made := BoatRider.board(body, self)
		if made != null:
			riders.append(made)
	_let_come(boat)
	for index: int in riders.size():
		var seat: Vector2 = CAPTIVES[index % CAPTIVES.size()]
		riders[index].sit(delta, global_position + Vector2(-seat.x if mirrored else seat.x, seat.y), CAPTIVE_LIFT_PX)


# Whoever is led up to the hull goes in over its side, so it does not open round them on the way either.
func _let_come(boat: Creature) -> void:
	for node: Node in boat.get_tree().get_nodes_in_group(PlayerBody.GROUP):
		var body := node as PlayerBody
		if body == null or body.multiplayer != boat.multiplayer or BoatRider.of(body) != null:
			continue
		var comes: bool = CaptiveLook.is_led(body) and ROUND.has_point(body.global_position + body.drawn_off - global_position)
		if comes and not _comers.has(body):
			_comers.append(body)
			body.add_to_group(BoatAfloat.RIDES)
		elif not comes and _comers.has(body):
			_comers.erase(body)
			body.remove_from_group(BoatAfloat.RIDES)


# Its island can go in the same instant as the scene ends, before it is drawn again.
func _exit_tree() -> void:
	_forget_comers()


func _forget_comers() -> void:
	# Untyped: a freed body cannot be assigned to a typed loop variable.
	for who: Variant in _comers:
		if is_instance_valid(who) and BoatRider.of(who as PlayerBody) == null:
			(who as PlayerBody).remove_from_group(BoatAfloat.RIDES)
	_comers.clear()


## te-llevan-preso: whoever it brought goes on to somebody else's drawing (the launch's deck).
func give_riders() -> Array[BoatRider]:
	var brought: Array[BoatRider] = riders
	riders = []
	return brought


## Hides the dinghy (the squad is aboard).
func hide_dinghy() -> void:
	visible = false
	_last = Vector2.INF
	stands.clear()
	_drawn.clear()
	_deserted = false
	for rider: BoatRider in riders:
		if is_instance_valid(rider):
			rider.leave()
	riders.clear()
	_forget_comers()
	step_crew(0.0, 0, false)


## The animation on show.
func animation() -> StringName:
	return sprite.animation if sprite != null else &""
