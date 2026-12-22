class_name MirrorHailLook
extends Node2D
## el-espejo-brilla: the mirror's light. While a player hails a carrier by day with the mirror (the fishing
## boat at noon), the glass shows over their head, catches the sun and throws it on the carrier's side, on
## and off as the wrist turns (SightingArt "Mirror"). The `MirrorHail` child of a RouteSighting, in
## `art_view`. It reads what this peer already holds: the hold itself where the world is authoritative,
## and the row the host sends of a teammate's work on a client (WorkShown), so every screen shows it.
## With "Reducir destellos" (HurtCues.reduce_flashes) the light stays on, small, and never blinks.
## Drawing only: it writes nothing, sends nothing, and whether the boat stops is the route's own roll.

const NODE_NAME: StringName = &"MirrorHail"
## The glass turned away from the sun, catching it, and full in it.
const AWAY: StringName = &"away"
const SMALL: StringName = &"small"
const FULL: StringName = &"full"
## Over the players and the carrier.
const HAIL_Z: int = 5
## The light opens small for this share of the time it shows.
const OPENING_SHARE: float = 0.25

var data: SightingArt = SightingArt.standard()
## Whose mirror shows, or null.
var hailer: PlayerBody = null
## Seconds this hail has lasted.
var hail_s: float = 0.0


static func create() -> MirrorHailLook:
	var look := MirrorHailLook.new()
	look.name = NODE_NAME
	return look


func _init() -> void:
	add_to_group(&"art_view")
	z_index = HAIL_Z
	visible = false


func _process(delta: float) -> void:
	step(delta)


## One frame: who hails now, and the light as their wrist turns.
func step(delta: float) -> void:
	var now: PlayerBody = _hailing()
	hail_s = hail_s + delta if now != null and now == hailer else 0.0
	hailer = now
	visible = hailer != null
	if visible:
		queue_redraw()


## How the glass shows now: AWAY, SMALL as it catches the sun, or FULL.
func glass() -> StringName:
	if hailer == null:
		return AWAY
	if HurtCues.reduce_flashes:
		return SMALL
	var turn: float = fposmod(hail_s, data.mirror_turn_s) / data.mirror_turn_s
	if turn >= data.mirror_lit_share:
		return AWAY
	return SMALL if turn < data.mirror_lit_share * OPENING_SHARE else FULL


## Where the glass is, in this node's pixels: over the hailer's head, on the carrier's side.
func hand() -> Vector2:
	if hailer == null:
		return Vector2.ZERO
	var feet: Vector2 = to_local(hailer.global_position)
	var towards: float = -1.0 if feet.x > 0.0 else 1.0
	return (feet + Vector2(data.mirror_hand_px.x * towards, data.mirror_hand_px.y)).round()


## The patch of sun on the carrier, where it is drawn, in this node's pixels.
func patch() -> Rect2:
	var carrier := get_parent().get_node_or_null(NodePath(RouteSightingLook.NODE_NAME)) as RouteSightingLook
	return Rect2(data.mirror_patch.position + (carrier.shift if carrier != null else Vector2.ZERO), data.mirror_patch.size)


func _draw() -> void:
	if hailer == null:
		return
	var look: StringName = glass()
	var at: Vector2 = hand()
	if look != AWAY:
		var lit: Rect2 = patch()
		var air := Color(data.mirror_light, data.mirror_beam)
		draw_colored_polygon(PackedVector2Array([at, lit.position, Vector2(lit.position.x, lit.end.y)]), air)
		draw_colored_polygon(PackedVector2Array([at, Vector2(lit.end.x, lit.position.y), lit.position]), air)
		draw_rect(lit, data.mirror_light)
	var drawn: Texture2D = PropLook.frame_of(data.mirror, look)
	if drawn != null:
		draw_texture(drawn, (at - drawn.get_size() * 0.5).floor())


# The player whose hold on this carrier is a hail with the mirror, or null.
func _hailing() -> PlayerBody:
	var sighting := get_parent() as RouteSighting
	if sighting == null or data == null or not sighting.shown() or not data.hails_by_mirror(sighting.route) or not _in_the_sun(sighting.climate):
		return null
	var session := CoopSession.of(sighting)
	if session == null:
		return null
	for node: Node in session.players.get_children():
		var body := node as PlayerBody
		if body == null or body.is_queued_for_deletion() or body.inventory == null:
			continue
		if _holds(body, sighting) and body.inventory.count_id(data.mirror_item) > 0:
			return body
	return null


static func _in_the_sun(climate: ClimateState) -> bool:
	return climate != null and climate.phase == DataEnums.DayPhase.DAY and ConditionCheck.weather_is_clear(climate.weather_id)


static func _holds(body: PlayerBody, sighting: RouteSighting) -> bool:
	if WorkShown.hold_under_way(body.interaction_hold, body):
		return body.interaction_hold.target == sighting
	var shown: WorkShown = body.work_shown
	return shown.active() and shown.prompt_id == sighting.prompt_id and shown.at.distance_to(sighting.global_position) <= WorkFx.SHOWN_MATCH_PX
