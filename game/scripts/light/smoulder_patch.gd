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
const PUFFS: int = 5
const THIN: Color = Color(0.82, 0.82, 0.8, 0.75)
const THICK: Color = Color(0.3, 0.29, 0.28, 0.9)
const EMBER: Color = Color(0.93, 0.45, 0.13, 1.0)

## Seconds since it started (the host's clock).
var age_s: float = 0.0
## The window ran out: the smoke is thick and a patrol can see it.
var flared: bool = false:
	set(value):
		flared = value
		_show_flared()
var interactable: Interactable = Interactable.new()
var _clock_s: float = 0.0


func _init() -> void:
	z_index = 2
	interactable.name = &"Interactable"
	interactable.prompt_id = PROMPT_ID
	interactable.priority = 1
	add_child(interactable)
	interactable.interacted.connect(func(by: Node) -> void: stamped.emit(by))


func _ready() -> void:
	_show_flared()


func _process(delta: float) -> void:
	_clock_s += delta
	queue_redraw()


## The prompt names the smoke itself (hud_text.tres `stamp_out`).
func prompt_target(_by: Node, _locale: String) -> String:
	return ""


# A column of square puffs that rise, widen and thin: short and pale while it smoulders, tall and
# dark once it has flared, with a glow at its foot.
func _draw() -> void:
	var height: float = 56.0 if flared else 26.0
	var colour: Color = THICK if flared else THIN
	draw_rect(Rect2(-3.0, -2.0, 6.0, 3.0), EMBER if flared else Color(0.35, 0.3, 0.25, 1.0))
	for i: int in PUFFS:
		var t: float = fposmod(_clock_s * 0.35 + float(i) / float(PUFFS), 1.0)
		var size: float = (3.0 + 6.0 * t) * (1.5 if flared else 1.0)
		var sway: float = sin((_clock_s + float(i)) * 1.3) * 3.0 * t
		var puff := Color(colour.r, colour.g, colour.b, colour.a * (1.0 - t * 0.8))
		draw_rect(Rect2(Vector2(sway - size / 2.0, -4.0 - height * t - size / 2.0).round(), Vector2(size, size).round()), puff)


# Host: thick smoke is smoke like a fire's (the lit fires are what a patrol's smoke rule reads).
func _show_flared() -> void:
	if not is_inside_tree():
		return
	var host: bool = multiplayer.is_server()
	if flared and host:
		add_to_group(PlayerBody.FIRE_GROUP)
	elif is_in_group(PlayerBody.FIRE_GROUP):
		remove_from_group(PlayerBody.FIRE_GROUP)
