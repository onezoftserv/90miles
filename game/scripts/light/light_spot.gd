class_name LightSpot
extends Node2D
## A light that is lit now (la-chismosa, bengala): a lamp or torch in a player's hand, one set
## down, a beached raft's lamp, a burning flare; el-apagon: a fitting's fixed light (the resort's
## generator lighting the hotel). The session's LightKeeper keeps one node per lit
## light on every peer (the host from its simulation, a client from what the host sent), so the
## host's rules (the raid, the patrol's sight) and every peer's drawing read the same thing. A
## test may add one by hand.
## la-candela-viva: gone out, it leaves its group on that frame, as every rule reads it, and only its
## drawing stays a moment longer (`leave`): the pool dims, a flare's stick smokes. What is drawn of it
## besides its pool is a child of its own: HeldLight in the hand, LaidLight set down, FlareLook.

const GROUP: StringName = &"light_spots"
## la-candela-viva: a light gone out whose drawing still dies down. No rule reads this group.
const DYING_GROUP: StringName = &"light_spots_dying"
const TILE: float = 16.0
const FLARE_ART: SpriteFrames = preload("res://assets/art/fx/flare_burn_frames.tres")
const FLAME_ART: SpriteFrames = preload("res://assets/art/fx/hand_flame_frames.tres")
## Seconds a light's drawing lasts once it is out: its pool's, and a flare's burnt stick.
const DIES_S: float = 0.6
const FLARE_DIES_S: float = 3.6
## Seconds one beat of a fixture's stutter lasts.
const BEAT_S: float = 0.11

enum Source {
	CARRIED,
	GROUND,
	RAFT,
	FLARE,
	## el-apagon: a fitting's light where the fitting says (the generator's on the hotel's floor).
	FIXED,
}

var source: Source = Source.GROUND
## The numbers it was made with, or null for one a test added by hand.
var kind: LightKind = null
var light_radius_tiles: float = 0.0
var crab_radius_tiles: float = 0.0
var seen_tiles: float = 0.0
var glow: Color = Color.WHITE
## The body a carried light follows, else null.
var carrier: Node2D = null
## la-candela-viva: what it burns on: the item set down, the beached raft, the fitting; a flare's is the body
## that threw it; else null.
var stands_on: Node2D = null
## bengala: a burning decoy a patrol in sight goes to look at.
var decoy: bool = false
## la-candela-viva: a flare on its way to where it burns: drawn in the air, its pool not yet open.
var landing_s: float = 0.0
## The beats a fixture's light comes up with, and dies with (el-apagon; empty: a plain rise and fall).
var beats: PackedFloat32Array = []
## It is out, and only its drawing lasts.
var dying: bool = false
# la-mar-llega-primero: whether the sea had got to what it burns on when that was last there to be asked.
var _drowned: bool = false
var _age_s: float = 0.0
var _hand: HeldLight = null


func _enter_tree() -> void:
	if not dying:
		add_to_group(GROUP)


func _process(delta: float) -> void:
	if not dying and carrier != null and is_instance_valid(carrier):
		global_position = carrier.global_position
	_age_s += delta
	if dying and _age_s >= (FLARE_DIES_S if source == Source.FLARE else DIES_S + BEAT_S * beats.size()):
		queue_free()
	elif not dying and source == Source.CARRIED and _hand == null and kind != null and is_instance_valid(carrier):
		_hand = HeldLight.give(self, carrier)


## camina-parejo: how far off its place it is drawn: a carried light is in its carrier's drawn hand, though
## every rule reads the body's place.
func drawn_off() -> Vector2:
	var body := carrier as PlayerBody if is_instance_valid(carrier) else null
	return body.drawn_off if body != null else Vector2.ZERO


## Takes `kind`'s numbers.
func use_kind(of_kind: LightKind) -> void:
	if of_kind == null:
		return
	kind = of_kind
	light_radius_tiles = of_kind.light_radius_tiles
	crab_radius_tiles = of_kind.crab_radius_tiles
	seen_tiles = of_kind.seen_tiles
	glow = of_kind.glow


## la-candela-viva: what is drawn of it besides its pool: the lamp that burns where it lies, the flare.
func dress() -> void:
	if source == Source.FLARE:
		add_child(FlareLook.of(self))
	elif stands_on != null and (source == Source.GROUND or source == Source.RAFT):
		stands_on.add_child(LaidLight.of(self))


## la-candela-viva: it is out. It leaves its group now, so every rule and every list of lights reads it gone,
## and its drawing dies down and frees it; `with_beats` is the stutter a fixture dies with.
func leave(with_beats: PackedFloat32Array = []) -> void:
	if dying:
		return
	dying = true
	decoy = false
	remove_from_group(GROUP)
	add_to_group(DYING_GROUP)
	beats = with_beats
	_age_s = 0.0
	if is_instance_valid(_hand):
		_hand.queue_free()


## Whether its pool is drawn: lit and landed and not under the sea, or going out by its stutter.
func shining() -> bool:
	if dying:
		return _age_s < BEAT_S * beats.size() and not HurtCues.reduce_flashes
	return _age_s >= landing_s and not drowned()


## la-mar-llega-primero: whether the sea has got to the thing it burns on, on this peer's screen: none of it is drawn
## from then on, neither its flame nor its pool nor the clear place it opens in the night. Every rule reads it until
## the host takes the thing; the frame in which that is gone before its light says what the last one did.
func drowned() -> bool:
	if is_instance_valid(stands_on) and stands_on.has_method(&"in_sea"):
		_drowned = stands_on.call(&"in_sea")
	return _drowned


## The share of its pool this beat of its stutter shows; 1 with none. "Reducir destellos" leaves it out.
func beat() -> float:
	if beats.is_empty() or HurtCues.reduce_flashes:
		return 1.0
	return beats[mini(floori(_age_s / BEAT_S), beats.size() - 1)]


## Whether it is a flare still in the air.
func flying() -> bool:
	return not dying and _age_s < landing_s


## Whether it was lit on this very frame, and `burn_on`: with a flame that burned already in other hands.
func is_new() -> bool:
	return _age_s <= 0.0


func burn_on() -> void:
	var look := get_node_or_null(^"Look") as LightLook
	if look != null:
		look.step(INF)


## Seconds since it was lit, or since it went out.
func age_s() -> float:
	return _age_s


## The lit lights of the session `near` belongs to (of no session, for a node outside one).
static func all(near: Node) -> Array[LightSpot]:
	return _in_group(GROUP, near)


## la-candela-viva: the lights of that session gone out whose pool still stutters: for the drawing alone.
static func lingering(near: Node) -> Array[LightSpot]:
	var found: Array[LightSpot] = []
	for spot: LightSpot in _in_group(DYING_GROUP, near):
		if spot.shining():
			found.append(spot)
	return found


static func _in_group(group: StringName, near: Node) -> Array[LightSpot]:
	var found: Array[LightSpot] = []
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null:
		return found
	var mine: CoopSession = CoopSession.of(near) if near != null and is_instance_valid(near) else null
	for node: Node in tree.get_nodes_in_group(group):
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
