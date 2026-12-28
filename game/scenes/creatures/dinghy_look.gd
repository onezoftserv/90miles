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
## se-ve-al-preso: whoever is freed gets out over a dry side of it, and stands beside it until they walk (`stand_out`).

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
## se-ve-al-preso: the sides one who is freed gets out over, the nearest first, and how near to somebody else is too near.
const WAYS_OUT: Array[Vector2i] = [Vector2i.DOWN, Vector2i.UP, Vector2i.LEFT, Vector2i.RIGHT]
const ELBOW_PX: float = 14.0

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
	if not _through(from, to, BLOCKS):
		return to
	var past: PackedVector2Array = way_past(from, to, BLOCKS.grow(CLEAR_PX), BLOCKS)
	# At the first corner already: on to the next.
	return past[0] if from.distance_to(past[0]) > 0.5 or past.size() == 1 else past[1]


## se-ve-al-preso: the way from `from` to `to`, both beside what `blocks` it, without the first of them: straight there,
## or by the corners of `round_it` that make it the shortest.
static func way_past(from: Vector2, to: Vector2, round_it: Rect2, blocks: Rect2) -> PackedVector2Array:
	if not _through(from, to, blocks):
		return [to]
	var corners: PackedVector2Array = [round_it.position, Vector2(round_it.end.x, round_it.position.y), round_it.end, Vector2(round_it.position.x, round_it.end.y)]
	var best: PackedVector2Array = [to]
	var best_px: float = INF
	for first: Vector2 in corners:
		if _through(from, first, blocks):
			continue
		for last: Vector2 in corners:
			var way_px: float = from.distance_to(first) + first.distance_to(last) + last.distance_to(to)
			if way_px < best_px and not _through(first, last, blocks) and not _through(last, to, blocks):
				best = [first, to] if last == first else [first, last, to]
				best_px = way_px
	return best


# Whether the straight way from `from` to `to` goes through `blocks`.
static func _through(from: Vector2, to: Vector2, blocks: Rect2) -> bool:
	var enters: float = 0.0
	var leaves: float = 1.0
	for axis: int in 2:
		var way: float = to[axis] - from[axis]
		var low: float = blocks.position[axis] - from[axis]
		var high: float = blocks.end[axis] - from[axis]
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
## then: a guest draws them a step behind. Freed ashore, they get out (se-ve-al-preso: over a side, the way they got in).
## hasta-la-lancha: on its way out it has whoever was set down in it at the landing, for a peer as well that `came_late`,
## when it had pushed off.
func step_riders(delta: float, boat: Creature, takes: bool, came_late: bool = false) -> void:
	for index: int in range(riders.size() - 1, -1, -1):
		var rider: BoatRider = riders[index]
		if is_instance_valid(rider) and rider.holds():
			continue
		if is_instance_valid(rider):
			if _climbs_out(rider, delta):
				continue
			rider.leave(self if lies_there() else null)
		riders.remove_at(index)
	for node: Node in boat.get_tree().get_nodes_in_group(PlayerBody.GROUP):
		var body := node as PlayerBody
		if body == null or body.multiplayer != boat.multiplayer or not (body.captive or body.taken) or body.captive_aboard or BoatRider.of(body) != null:
			continue
		var rowed: bool = boat.squad_state == PatrolRoute.Squad.ROWING_OUT and (body.led_away or (body.taken and came_late)) and BoatRider.was_set_down(body, boat)
		if body.left_island and not body.led_away and not rowed:
			continue
		if not body.taken and not rowed and not (takes and HULL.has_point(body.global_position + body.drawn_off - global_position)):
			continue
		var made := BoatRider.board(body, self, false, rowed and global_position.distance_to(body.global_position) > BoatRider.NEAR_PX)
		if made != null:
			made.place = BoatRider.free_place(riders)
			riders.append(made)
			_comers.erase(body)
	_let_come(boat)
	for rider: BoatRider in riders:
		if not rider.holds():
			continue
		var seat: Vector2 = CAPTIVES[rider.place % CAPTIVES.size()]
		rider.sit(delta, global_position + Vector2(-seat.x if mirrored else seat.x, seat.y), CAPTIVE_LIFT_PX)


# se-ve-al-preso: whoever `rider` stands for is free and gets out over a side of the hull, one frame more of it; false once
# they are out, or when there is nothing to get out of or nobody to do it.
func _climbs_out(rider: BoatRider, delta: float) -> bool:
	if not lies_there() or not is_instance_valid(rider.body) or not rider.body.is_inside_tree() or rider.body.left_island:
		return false
	var here: Vector2 = rider.body.global_position + rider.body.drawn_off
	if rider.out_by == Vector2i.ZERO and not HULL.has_point(here - global_position):
		return false
	var by: Vector2i = rider.out_by if rider.out_by != Vector2i.ZERO else way_out(rider.body)
	return not rider.get_out(delta, by, beside(here, by))


## se-ve-al-preso: whether it is drawn lying on the beach, to be got out of and to stand beside.
func lies_there() -> bool:
	var squad := get_parent().get_node_or_null(^"SquadLook") as SquadLook if is_inside_tree() else null
	return visible and squad != null and squad.lies_ashore()


## se-ve-al-preso: the side of the hull `who` gets out over: a dry one, and one where nobody stands, if there are any.
func way_out(who: PlayerBody) -> Vector2i:
	var best: Vector2i = WAYS_OUT[0]
	var best_worth: int = -1
	for by: Vector2i in WAYS_OUT:
		var at: Vector2 = stand_out(global_position, by)
		var worth: int = (2 if GroundLook.is_dry(self, at) else 0) + (0 if _is_taken(at, who) else 1)
		if worth > best_worth:
			best = by
			best_worth = worth
	return best


# hasta-la-lancha: whoever sits in the boat is in nobody's way beside it.
func _is_taken(at: Vector2, who: PlayerBody) -> bool:
	for node: Node in get_tree().get_nodes_in_group(PlayerBody.GROUP):
		var other := node as PlayerBody
		var rider := BoatRider.of(other)
		if rider != null and rider.out_by == Vector2i.ZERO:
			continue
		if other != null and other != who and other.multiplayer == who.multiplayer and other.is_visible_in_tree() and (other.global_position + PlayerLook.off_of(other)).distance_to(at) < ELBOW_PX:
			return true
	return false


## se-ve-al-preso: where one who got out over the side `by` is drawn while their body is at `here` (absolute px): beside
## the hull for as long as that is in it, and where it is once it is out.
func stand_out(here: Vector2, by: Vector2i) -> Vector2:
	return beside(here, by) if BLOCKS.grow(CLEAR_PX).has_point(here - global_position) else here


## se-ve-al-preso: the place on the side `by` of the hull nearest to `here` (absolute px). Whoever is on the way out keeps
## to it wherever their body has gone meanwhile, so they never jump over the hull: from there they go round it.
func beside(here: Vector2, by: Vector2i) -> Vector2:
	var off: Vector2 = here - global_position
	var round_it: Rect2 = BLOCKS.grow(CLEAR_PX)
	var at: Vector2 = off.clamp(round_it.position, round_it.end)
	match by:
		Vector2i.UP:
			at.y = minf(off.y, round_it.position.y)
		Vector2i.LEFT:
			at.x = minf(off.x, round_it.position.x)
		Vector2i.RIGHT:
			at.x = maxf(off.x, round_it.end.x)
		_:
			at.y = maxf(off.y, round_it.end.y)
	return global_position + at


## se-ve-al-preso: whether one at `at` (absolute px) is past its picture, so it no longer opens round them.
func is_past(at: Vector2) -> bool:
	return not SeeThrough.rect_of(sprite).grow(SeeThrough.REACH).has_point(at - global_position)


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
