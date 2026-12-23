class_name LanchaTrip
extends Node2D
## la-gente-tambien (art-pass "The smugglers come and go in their boat"): the smugglers' boat running up on the
## sand with the crew in it, who hops off, and the other way round when they shove off. A child of the session
## beside the crew's body on every peer for the second or two it takes; the crew's own figure and boat are
## hidden while it stands in for them. The host's word is not waited for: they can be talked to, or are gone,
## from the moment it says so. A crew that is there when this peer first sees the island makes no trip.

## The bow runs up on the sand, and the boat floats off again: the sounds' moments.
signal beached
signal shoved_off

const NODE_NAME: StringName = &"LanchaTrip"
const SHADOW: PackedScene = preload("res://scenes/art/shadow.tscn")
## How far out it is first seen, how long the run in takes and the run out, and how it fades far out.
const OUT_PX: float = 56.0
## The tide out and the boat high on dry sand: it is only pushed the last of the way.
const PUSH_PX: float = 18.0
const IN_S: float = 1.1
const AWAY_S: float = 1.6
const FADE_S: float = 0.45
const AWAY_FARTHER: float = 1.4
## The hop from the boat to the sand, or back.
const HOP_S: float = 0.4
const HOP_PX: float = 9.0
## The push before it floats: the boat rocks a pixel.
const PUSH_S: float = 0.35
const ROCK_S: float = 0.1
## The last of the way in the bow climbs the sand, and the water leaves its side.
const CLIMB_PX: float = 14.0
const WAKE_EVERY_S: float = 0.18
const WAKE_BEHIND_PX: float = 4.0
const FEET_PX: float = 4.0

## True while it brings them, false while it takes them.
var arriving: bool = true
var age_s: float = 0.0
var _side: float = 1.0
var _way_px: float = OUT_PX
var _body: NpcBody = null
var _look: LanchaLook = null
var _boat: Sprite2D = null
var _near: NearSide = null
var _hull_shadow: HullShadow = null
var _crew: Sprite2D = null
var _shadow: DropShadow = null
var _frames: SpriteFrames = null
var _wake_s: float = 0.0
var _landed: bool = false


## Shows the crew `body` coming ashore, or going, where this peer sees it. Returns the trip, or null when there
## is no boat to show.
static func go(body: NpcBody, comes: bool) -> LanchaTrip:
	if body == null or not body.is_inside_tree() or body.sprite == null or body.data == null:
		return null
	var look := body.get_node_or_null(NodePath(String(LanchaLook.NODE_NAME))) as LanchaLook
	var parent := body.get_parent() as Node2D
	if look == null or look.sprite == null or look.sprite.sprite_frames == null or parent == null or not parent.is_visible_in_tree():
		return null
	var before := parent.get_node_or_null(NodePath(NODE_NAME)) as LanchaTrip
	if before != null:
		before.end()
	var made := LanchaTrip.new()
	made.name = NODE_NAME
	made.arriving = comes
	made._side = float(look.side)
	made._body = body
	made._look = look
	made._frames = NpcLookData.frames_of(body.data.id)
	var art := LanchaArt.standard()
	var behind: Vector2 = body.global_position + Vector2(look.side * (art.gap_px + art.frame_width() + OUT_PX / 2.0), 0.0)
	made._way_px = OUT_PX if GroundLook.is_water(body, behind) else PUSH_PX
	made.position = body.position
	parent.add_child(made)
	made._set_out()
	return made


func _set_out() -> void:
	add_to_group(&"art_view")
	_boat = Sprite2D.new()
	_boat.centered = false
	_boat.texture = _look.sprite.sprite_frames.get_frame_texture(LanchaArt.BEACHED, 0)
	_boat.flip_h = _look.sprite.flip_h
	_boat.offset = _look.sprite.offset
	var art := LanchaArt.standard()
	_hull_shadow = HullShadow.create(art.shadow_half, art.shadow_at(int(_side)))
	add_child(_hull_shadow)
	add_child(_boat)
	_near = NearSide.along(art.rail)
	add_child(_near)
	_shadow = SHADOW.instantiate() as DropShadow
	add_child(_shadow)
	_crew = Sprite2D.new()
	_crew.centered = _body.sprite.centered
	_crew.offset = _body.sprite.offset
	_crew.texture = _body.sprite.texture
	add_child(_crew)
	if arriving:
		_stand_in(true)
	step(0.0)


func _process(delta: float) -> void:
	step(delta)


## One frame of the way in or out.
func step(delta: float) -> void:
	age_s += delta
	if arriving:
		_come(delta)
	else:
		_leave(delta)


## Over: the crew's own figure and boat show again.
func end() -> void:
	_stand_in(false)
	name = &"LanchaTripDone"
	set_process(false)
	visible = false
	queue_free()


func _come(delta: float) -> void:
	var left: float = 1.0 - clampf(age_s / IN_S, 0.0, 1.0)
	var out: float = roundf(_way_px * left * left)
	_float(out)
	_boat.modulate.a = _quarters(age_s / FADE_S)
	_crew.modulate.a = _boat.modulate.a
	if out > 0.0:
		_wake(delta, out)
	elif not _landed:
		_landed = true
		beached.emit()
		BeastFx.stamp(self, position + Vector2(_side * LanchaArt.standard().gap_px, 2.0), BeastFx.Kind.PUFF)
	_carry(_side * out, clampf((age_s - IN_S) / HOP_S, 0.0, 1.0), true)
	if age_s >= IN_S + HOP_S:
		_touch_down()
		end()


func _leave(delta: float) -> void:
	var gone_s: float = age_s - HOP_S - PUSH_S
	var share: float = clampf(gone_s / AWAY_S, 0.0, 1.0)
	var out: float = roundf(_way_px * AWAY_FARTHER * share * share)
	if gone_s < 0.0 and age_s > HOP_S:
		out = 1.0 if floori(age_s / ROCK_S) % 2 == 0 else 0.0
	_float(out)
	if gone_s >= 0.0:
		if not _landed:
			_landed = true
			shoved_off.emit()
		_wake(delta, out)
	_boat.modulate.a = _quarters((AWAY_S - gone_s) / FADE_S)
	_crew.modulate.a = _boat.modulate.a
	_carry(_side * out, 1.0 - clampf(age_s / HOP_S, 0.0, 1.0), false)
	if gone_s >= AWAY_S:
		end()


# The hull `out` pixels from where it lies on the sand: cut at the water, which leaves it as the bow climbs.
func _float(out: float) -> void:
	_boat.position.x = _side * out
	var art := LanchaArt.standard()
	var climbed: float = 1.0 - clampf(out / CLIMB_PX, 0.0, 1.0)
	var dry: bool = _way_px < OUT_PX or climbed >= 1.0
	var line: float = art.top_px + roundf(lerpf(float(art.water_row), float(_boat.texture.get_height()), climbed))
	BoatAfloat.put(_boat, BoatAfloat.UNCUT_Y if dry else line)
	_hull_shadow.visible = dry
	_hull_shadow.position.x = art.shadow_at(int(_side)).x + _side * out


# The crew: in the boat at `ashore` 0, on their own spot at 1, over the gunwale between.
func _carry(boat_x: float, ashore: float, lands: bool) -> void:
	var seat: Vector2 = LanchaArt.standard().aboard_at(int(_side)) + Vector2(boat_x, 0.0)
	var at: Vector2 = seat.lerp(Vector2.ZERO, ashore)
	_crew.position = Vector2(at.x, at.y - HOP_PX * 4.0 * ashore * (1.0 - ashore)).round()
	_shadow.position = Vector2(at.x, PersonLife.SHADOW.y).round()
	_shadow.visible = ashore > 0.3
	# In the boat its side hides their legs.
	_near.show_of(_boat.texture, _boat.position, _boat.offset, _boat.flip_h, _boat.material)
	_near.modulate.a = _boat.modulate.a
	var over: bool = ashore <= 0.4
	if over != (_near.get_index() > _crew.get_index()):
		move_child(_near, -1 if over else _crew.get_index())
	var inland: bool = lands or ashore > 0.0
	var pose: StringName = &"idle_side" if ashore >= 1.0 or ashore <= 0.0 else &"walk_side"
	if _frames != null and _frames.has_animation(pose):
		_crew.texture = _frames.get_frame_texture(pose, 0)
	# They look where they go: at the sand as they land, at the boat as they board it, out to sea once off.
	_crew.flip_h = (_side > 0.0) == (inland and lands)


func _touch_down() -> void:
	if not is_instance_valid(_body):
		return
	if GroundLook.is_dry(_body, _body.global_position):
		BeastFx.stamp(_body, _body.position + Vector2(0.0, FEET_PX), BeastFx.Kind.PUFF)
	if _body.life != null:
		_body.life.bounce.kick(_body.life.bounce.tuning.stop_kick)


# White water at the stern as it comes and goes.
func _wake(delta: float, out: float) -> void:
	_wake_s -= delta
	if _wake_s > 0.0:
		return
	_wake_s = WAKE_EVERY_S
	var art := LanchaArt.standard()
	var stern := Vector2(_side * (art.gap_px + art.frame_width() - 6.0 + out), 1.0)
	BeastFx.stamp(self, position + stern, BeastFx.Kind.SPLASH if GroundLook.is_water(self, global_position + stern) else BeastFx.Kind.PUFF, WAKE_BEHIND_PX)


# The crew's own figure and boat, away while this one stands in for them.
func _stand_in(on: bool) -> void:
	if is_instance_valid(_look):
		_look.visible = not on
	if is_instance_valid(_body):
		_body.sprite.visible = not on
		var shadow := _body.get_node_or_null(^"Shadow") as CanvasItem
		if shadow != null:
			shadow.visible = not on


static func _quarters(share: float) -> float:
	return clampf(ceilf(share * 4.0) / 4.0, 0.0, 1.0)
