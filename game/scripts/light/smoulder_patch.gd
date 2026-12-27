class_name SmoulderPatch
extends Node2D
## smouldering-scrub: a patch of scrub that smokes. One per island at most, a child of the
## session's LightKeeper on every peer (the host makes it; a client makes its copy from what the
## host sent). While it only smoulders it is a thin column; when its window runs out it flares up:
## a thick column, and on the host it joins the lit fires, so a patrol in sight sees its smoke by
## the rule it sees any fire's. Holding interact on it stamps it out (the host's hold; this node
## only reports it). Drawing here is each peer's own and changes nothing.

## Host: a player finished the hold.
signal stamped(by: Node)

const PROMPT_ID: StringName = &"stamp_out"
## la-candela-viva: its column (SmokeColumn: height, puffs in the air, seconds each lasts).
const THIN: Vector3 = Vector3(26.0, 5.0, 2.2)
const THICK: Vector3 = Vector3(60.0, 9.0, 2.8)
const THICK_UNSEEN: Vector3 = Vector3(34.0, 6.0, 2.2)
## The flames' pictures stand on a camp fire's wood; here they stand on the ground.
const FLAME_FOOT_PX: float = 5.0

## Seconds since it started (the host's clock).
var age_s: float = 0.0
## The window ran out: the smoke is thick and a patrol can see it.
var flared: bool = false:
	set(value):
		flared = value
		_show_flared()
var interactable: Interactable = Interactable.new()
var _clock_s: float = 0.0
var _flared_s: float = 0.0
var _step: int = -1
# Tiles to the sea and whether a roof is over it, asked once it flares, and the patrol's rule (SmokeTell).
var _to_sea: float = -1.0
var _roofed: bool = false
var _rule: PatrolData = null
var _smoke: SmokeColumn = SmokeColumn.new()
var _foot: Node2D = Node2D.new()


func _init() -> void:
	z_index = 2
	interactable.name = &"Interactable"
	interactable.prompt_id = PROMPT_ID
	interactable.priority = 1
	add_child(interactable)
	interactable.interacted.connect(func(by: Node) -> void: stamped.emit(by))
	_foot.material = CandelaArt.bright()
	_foot.draw.connect(_draw_foot)
	add_child(_foot)
	_smoke.foot = Vector2(0.0, -3.0)
	add_child(_smoke)


func _ready() -> void:
	_show_flared()


func _process(delta: float) -> void:
	_clock_s += delta
	if flared:
		_flared_s += delta
	if _smoke != null:
		_smoke.foot.y = -7.0 if flared else -3.0
		_feed()
	if floori(_clock_s * 6.0) != _step:
		_step = floori(_clock_s * 6.0)
		_foot.queue_redraw()


## The prompt names the smoke itself (hud_text.tres `stamp_out`).
func prompt_target(_by: Node, _locale: String) -> String:
	return ""


## la-candela-viva: the patch goes; its last smoke is left with `keeper`, where it climbs out as high over the
## rest as before, with the puff of a fire stamped or rained out (`in_rain`).
func leave_smoke(keeper: Node2D, in_rain: bool = false) -> void:
	if _smoke == null or not is_instance_valid(_smoke) or not keeper.is_inside_tree():
		return
	_smoke.reparent(keeper)
	_smoke.z_index = z_index
	_smoke.finish()
	_smoke = null
	var out: FireOut = FireOut.show_at(keeper, position, true, in_rain)
	if out != null:
		out.z_index = z_index
		out.flaming = flared
		out.position += Vector2(0.0, FLAME_FOOT_PX)


# What stands at its foot: embers in the scrub, and once it flares a flame that grows out of them.
func _draw_foot() -> void:
	var beat: int = floori(_clock_s * 6.0)
	CandelaArt.draw(_foot, &"ember_bed", 0 if HurtCues.reduce_flashes else posmod(beat / 2, 2), Vector2.ZERO)
	if not flared:
		return
	var foot := Vector2(0.0, FLAME_FOOT_PX)
	if _flared_s < 0.15:
		CandelaArt.draw(_foot, &"flame_dying", 1, foot)
	elif _flared_s < 0.4:
		CandelaArt.draw(_foot, &"flame_dying", 0, foot)
	else:
		CandelaArt.draw(_foot, &"flame_low", posmod(beat, CandelaArt.frame_count(&"flame_low")), foot)


# The column: thin and pale while it smoulders, which no boat sees; flared, thick and dark, and as tall as a
# fire's that is seen from the sea where the patrol's rule sees it, lower where it does not.
func _feed() -> void:
	var size: Vector3 = THIN
	if flared:
		size = THICK if _seen_from_sea() else THICK_UNSEEN
	_smoke.tone = SmokeColumn.Tone.DARK if flared else SmokeColumn.Tone.PALE
	_smoke.thin = 0 if flared else 1
	_smoke.height_px = size.x
	_smoke.count = int(size.y)
	_smoke.life_s = size.z


# Whether a boat would come for its smoke now: the patrol's own rule.
func _seen_from_sea() -> bool:
	var session := CoopSession.of(self)
	if session == null:
		return false
	if _to_sea < 0.0:
		_rule = PatrolData.new()
		var cell := Vector2i((position / float(IslandLayout.TILE)).floor())
		_to_sea = SmokeTell.sea_tiles(session.terrain, cell, _rule.smoke_shore_tiles_day)
		_roofed = SmokeTell.as_built(session.terrain).is_roofed(cell)
	return SmokeTell.seen_at(_to_sea, _roofed, session.climate.phase, _rule)


# Host: thick smoke is smoke like a fire's (the lit fires are what a patrol's smoke rule reads).
func _show_flared() -> void:
	if not is_inside_tree():
		return
	var host: bool = multiplayer.is_server()
	if flared and host:
		add_to_group(PlayerBody.FIRE_GROUP)
	elif is_in_group(PlayerBody.FIRE_GROUP):
		remove_from_group(PlayerBody.FIRE_GROUP)
