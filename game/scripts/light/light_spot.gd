class_name LightSpot
extends Node2D
## A light that is lit now (la-chismosa, bengala): a lamp or torch in a player's hand, one set
## down, a beached raft's lamp, a burning flare; el-apagon: a fitting's fixed light (the resort's
## generator lighting the hotel). The session's LightKeeper keeps one node per lit
## light on every peer (the host from its simulation, a client from what the host sent), so the
## host's rules (the raid, the patrol's sight) and every peer's drawing read the same thing. A
## test may add one by hand.

const GROUP: StringName = &"light_spots"
const TILE: float = 16.0
const FLARE_ART: SpriteFrames = preload("res://assets/art/fx/flare_burn_frames.tres")
const FLAME_ART: SpriteFrames = preload("res://assets/art/fx/hand_flame_frames.tres")
## The flare's frame stands with its foot this far below the light's position.
const FLARE_FOOT_PX: float = 4.0
## Where a carried flame's frame is drawn: at the carrier's hand, as the old 2x3 flame stood.
const FLAME_AT: Vector2 = Vector2(4.0, -15.0)

enum Source {
	CARRIED,
	GROUND,
	RAFT,
	FLARE,
	## el-apagon: a fitting's light where the fitting says (the generator's on the hotel's floor).
	FIXED,
}

var source: Source = Source.GROUND
var light_radius_tiles: float = 0.0
var crab_radius_tiles: float = 0.0
var seen_tiles: float = 0.0
var glow: Color = Color.WHITE
## The body a carried light follows, else null.
var carrier: Node2D = null
## bengala: a burning decoy a patrol in sight goes to look at.
var decoy: bool = false
var _clock_s: float = 0.0


func _enter_tree() -> void:
	add_to_group(GROUP)


func _process(delta: float) -> void:
	if carrier != null and is_instance_valid(carrier):
		global_position = carrier.global_position
	_clock_s += delta
	if source == Source.FLARE or source == Source.CARRIED:
		queue_redraw()


# Drawing only: a flare's spark on the ground (seen by day too), a flame at a carrier's hand
# (art-lo-que-falta: frames of fx/flare_burn.png and fx/hand_flame.png, the hand's flame tinted by
# the light's glow).
func _draw() -> void:
	var beat: bool = HurtCues.reduce_flashes or fposmod(_clock_s, 0.2) < 0.1
	if source == Source.FLARE:
		PropLook.draw(self, FLARE_ART, &"burn_a" if beat else &"burn_b", FLARE_FOOT_PX)
	elif source == Source.CARRIED:
		var flame: Texture2D = PropLook.frame_of(FLAME_ART, &"flame_a" if beat else &"flame_b")
		if flame != null:
			draw_texture(flame, FLAME_AT + drawn_off(), glow)


## camina-parejo: how far off its place it is drawn: a carried light is in its carrier's drawn hand, though
## every rule reads the body's place.
func drawn_off() -> Vector2:
	var body := carrier as PlayerBody if is_instance_valid(carrier) else null
	return body.drawn_off if body != null else Vector2.ZERO


## Takes `kind`'s numbers.
func use_kind(kind: LightKind) -> void:
	if kind == null:
		return
	light_radius_tiles = kind.light_radius_tiles
	crab_radius_tiles = kind.crab_radius_tiles
	seen_tiles = kind.seen_tiles
	glow = kind.glow


## The lit lights of the session `near` belongs to (of no session, for a node outside one).
static func all(near: Node) -> Array[LightSpot]:
	var found: Array[LightSpot] = []
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null:
		return found
	var mine: CoopSession = CoopSession.of(near) if near != null and is_instance_valid(near) else null
	for node: Node in tree.get_nodes_in_group(GROUP):
		if not is_instance_valid(node) or node.is_queued_for_deletion():
			continue
		var spot := node as LightSpot
		if spot != null and CoopSession.of(spot) == mine:
			found.append(spot)
	return found


## The most a patrol's light term may use for a player standing at `at_px`: the largest
## `seen_tiles` among the lights whose pool covers that point, 0 in no light.
static func seen_tiles_at(near: Node, at_px: Vector2) -> float:
	var best: float = 0.0
	for spot: LightSpot in all(near):
		if spot.seen_tiles > best and spot.global_position.distance_to(at_px) <= spot.light_radius_tiles * TILE:
			best = spot.seen_tiles
	return best


## Whether `body` has a lit light in hand.
static func carried_by(body: Node2D) -> bool:
	for spot: LightSpot in all(body):
		if spot.source == Source.CARRIED and spot.carrier == body:
			return true
	return false
