class_name RopePoint
extends Interactable
## jalen-parejo: one of the raft's ropes. Holding interact pulls it for as long as the button is held. It
## only reports the press and the release; the host's CrossingRopes decides. It also draws the rope as this
## peer has it (drawing only): lying loose, or drawn over the planks and knotted, with a bar while it is
## being pulled.

const PROMPT_ID: StringName = &"pull_rope"
const ROPE: Color = Color("f4ecd0")
const ROPE_DARK: Color = Color("45283c")
const BAR: Color = Color("99e550")
## que-se-vea-de-lejos: 4 px tall, as the trolling line's two.
const BAR_SIZE: Vector2 = Vector2(12.0, 4.0)
## Over the deck, under the riders.
const ROPE_Z: int = -18
## The bar is over the riders, at their feet.
const BAR_Z: int = 20
const BAR_AT: Vector2 = Vector2(0.0, 7.0)
## A slack rope's loops and a tight one's lashing, for the west side (the east mirrors them).
const LOOSE: PackedVector2Array = [Vector2(-6, 2), Vector2(-3, -1), Vector2(0, 2), Vector2(3, 0), Vector2(1, -3), Vector2(5, -4)]
## del-agua-a-la-balsa: the loops come out of a rope in this many steps as it is pulled, and it gives a pixel at
## each tug.
const DRAWN_STEPS: float = 4.0
const TUG_S: float = 0.36
const TAUT: PackedVector2Array = [Vector2(-6, -3), Vector2(6, 3), Vector2(6, -3), Vector2(-6, 3)]

var crossing: Crossing = null
var ropes: CrossingRopes = null
var index: int = 0
var _bar: Node2D = Node2D.new()
var _ride: Vector2 = Vector2.ZERO


func _init() -> void:
	prompt_id = PROMPT_ID
	hold_time_s = 0.0
	z_index = ROPE_Z
	_bar.z_as_relative = false
	_bar.z_index = BAR_Z
	_bar.position = BAR_AT
	_bar.draw.connect(_draw_bar)
	add_child(_bar)


func _process(_delta: float) -> void:
	enabled = is_instance_valid(crossing) and not crossing.finished and crossing.integrity.intact() and not ropes.is_tight(index)
	# la-balsa-se-mece: it lies on planks that ride.
	_ride = CrossingRide.at(crossing, global_position) if is_instance_valid(crossing) else Vector2.ZERO
	_bar.position = BAR_AT + _ride
	queue_redraw()
	_bar.queue_redraw()


## A rope is taken by who stands at it, so the lashing and the paddles keep the rest of the deck.
func usable_by(by: Node) -> bool:
	return _can_pull(by) and (by as PlayerBody).global_position.distance_to(global_position) <= ropes.tuning.at_px


func _can_pull(by: Node) -> bool:
	if not is_instance_valid(crossing) or ropes == null or not by is PlayerBody:
		return false
	return crossing.rider_state(crossing.peer_of(by as PlayerBody)) == Crossing.Rider.ABOARD and crossing.integrity.intact() and not ropes.is_tight(index)


func prompt_id_for(_by: Node) -> StringName:
	return PROMPT_ID


func prompt_target(_by: Node, _locale: String) -> String:
	return ""


## sin-apretar: the pulling lasts until the rope is tight.
func lasts_while_held(by: Node, _held_s: float) -> bool:
	return _can_pull(by)


func release(by: Node) -> void:
	if is_instance_valid(crossing) and ropes != null and by is PlayerBody and crossing.multiplayer.is_server():
		ropes.let_go(crossing, crossing.peer_of(by as PlayerBody))


func _draw() -> void:
	if not is_instance_valid(crossing) or ropes == null or not crossing.integrity.intact():
		return
	draw_set_transform(_ride)
	var mirror := Vector2(-1.0 if ropes.tuning.spots[index].x > 0.0 else 1.0, 1.0)
	var tight: bool = ropes.is_tight(index)
	var line: PackedVector2Array = []
	for at: Vector2 in TAUT if tight else loops(ropes.pulled[index], ropes.hands_on(index) > 0, crossing.elapsed_s):
		line.append(at * mirror)
	if tight:
		for from: int in [0, 2]:
			draw_line(line[from] + Vector2.DOWN, line[from + 1] + Vector2.DOWN, ROPE_DARK, 1.0)
			draw_line(line[from], line[from + 1], ROPE, 1.0)
		draw_rect(Rect2(Vector2(-1.0, -1.0), Vector2(3.0, 3.0)), ROPE_DARK)
		draw_rect(Rect2(Vector2(-1.0, -1.0), Vector2(2.0, 2.0)), ROPE)
		return
	draw_polyline(line, ROPE_DARK, 2.0)
	draw_polyline(line, ROPE, 1.0)


## The slack rope pulled as far as `share`, at `now_s`: its loops flatten toward the straight line between its ends.
static func loops(share: float, pulling: bool, now_s: float) -> PackedVector2Array:
	var straight: float = floorf(clampf(share, 0.0, 1.0) * DRAWN_STEPS) / DRAWN_STEPS
	var tug := Vector2(-1.0 if pulling and fposmod(now_s, TUG_S) < TUG_S * 0.5 else 0.0, 0.0)
	var from: Vector2 = LOOSE[0]
	var to: Vector2 = LOOSE[LOOSE.size() - 1]
	var line := PackedVector2Array()
	for at: int in LOOSE.size():
		var flat: Vector2 = from.lerp(to, float(at) / float(LOOSE.size() - 1))
		line.append((LOOSE[at].lerp(flat, straight) + (tug if at > 0 and at < LOOSE.size() - 1 else Vector2.ZERO)).round())
	return line


func _draw_bar() -> void:
	if not is_instance_valid(crossing) or ropes == null or not crossing.integrity.intact() or ropes.is_tight(index) or ropes.pulled[index] <= 0.0:
		return
	var at := Vector2(-BAR_SIZE.x * 0.5, 0.0)
	_bar.draw_rect(Rect2(at - Vector2.ONE, BAR_SIZE + Vector2(2.0, 2.0)), ROPE_DARK)
	_bar.draw_rect(Rect2(at, Vector2(roundf(BAR_SIZE.x * ropes.pulled[index]), BAR_SIZE.y)), BAR)
