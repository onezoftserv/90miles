class_name TrollPoint
extends Interactable
## pesca-de-arrastre: where the stern line is worked, on the shared deck's stern. With the line
## aboard a hold pays it out ("Echar"); with a fish on, holding interact reels for as long as the
## button is held and letting go eases ("Recoger"). It only reports the hold, the press and the
## release; the host's CrossingTroll decides. It also draws the line as this peer has it (drawing
## only): the line trailing astern to its float, the float darting and the line red while the fish
## runs, and over the point the fish's way in and the line's load as two small bars.

const CAST_ID: StringName = &"cast_line"
const REEL_ID: StringName = &"reel_line"
const LINE: Color = Color("cbdbfc")
const LINE_TAUT: Color = Color("d95763")
const FLOAT: Color = Color("fbf236")
const SPLASH: Color = Color("ffffff")
const OUTLINE: Color = Color("222034")
const BAR_IN: Color = Color("99e550")
## How far astern the float trails with the line out, and with the fish at the deck.
const TRAIL_PX: float = 56.0
const NEAR_PX: float = 10.0
## The float stops this far behind the hull that is drawn.
const ASTERN_PX: float = 5.0
## The two bars over the point (que-se-vea-de-lejos: 4 px tall, not 2), the lower one's outline on the upper one's.
const BAR_SIZE: Vector2 = Vector2(16.0, 4.0)
const BARS_FOOT_PX: float = -20.0
## Under the riders, over the deck.
const LINE_Z: int = -18
## suelta-al-caer: how long past the cast's own hold its press waits for the host's answer.
const ANSWER_S: float = 0.5

var crossing: Crossing = null
var troll: CrossingTroll = null


func _init() -> void:
	z_index = LINE_Z


func _process(_delta: float) -> void:
	queue_redraw()


func usable_by(by: Node) -> bool:
	if not is_instance_valid(crossing) or troll == null or not by is PlayerBody:
		return false
	# A line trailing with no fish on needs no hand.
	if troll.state == CrossingTroll.State.OUT:
		return false
	return troll.can_fish(crossing, by as PlayerBody)


## The cast is a hold; with a fish on the press itself takes the line.
func hold_time_for(by: Node) -> float:
	if troll != null and troll.state == CrossingTroll.State.IN:
		return _cast_hold_s(by)
	return 0.0


func prompt_id_for(_by: Node) -> StringName:
	return CAST_ID if troll != null and troll.state == CrossingTroll.State.IN else REEL_ID


func prompt_target(_by: Node, _locale: String) -> String:
	return ""


## sin-apretar: the reeling lasts while there is a fish on. suelta-al-caer: a line that parted is aboard
## again and could be cast, but the press that reeled is over.
func lasts_while_held(by: Node, held_s: float) -> bool:
	if not usable_by(by):
		return false
	if troll.state != CrossingTroll.State.IN:
		return true
	var since_cast_s: float = held_s - _cast_hold_s(by)
	return since_cast_s >= -InteractionHold.TOLERANCE_S and since_cast_s < ANSWER_S


# la-practica: each level of Pesca casts that much faster, as ashore (HandWork).
func _cast_hold_s(by: Node) -> float:
	return troll.tuning.cast_hold_s / maxf(Practica.fishing_factor(by as PlayerBody), 0.01)


func release(by: Node) -> void:
	if is_instance_valid(crossing) and troll != null and by is PlayerBody and crossing.multiplayer.is_server():
		troll.ease(crossing, crossing.peer_of(by as PlayerBody))


## Where the float is drawn now, in this node's coordinates; Vector2.ZERO with the line aboard.
func float_at() -> Vector2:
	if troll == null or not is_instance_valid(crossing):
		return Vector2.ZERO
	match troll.state:
		CrossingTroll.State.OUT:
			return Vector2(0.0, TRAIL_PX)
		CrossingTroll.State.BITE:
			return Vector2(_dart(3.0), TRAIL_PX)
		CrossingTroll.State.FIGHT:
			return Vector2(_dart(5.0) if troll.running else 0.0, lerpf(TRAIL_PX, _near_px(), troll.progress))
	return Vector2.ZERO


# How far astern the fish is at the deck: in the water behind the picture of a shared deck (la-balsa-de-verdad).
func _near_px() -> float:
	if crossing.is_board_route():
		return NEAR_PX
	return maxf(NEAR_PX, CrossingRide.drawn_rect(crossing, 0).end.y + ASTERN_PX - global_position.y)


func _dart(reach_px: float) -> float:
	return roundf(sin(crossing.elapsed_s * 14.0) * reach_px)


func _draw() -> void:
	if troll == null or not is_instance_valid(crossing) or not crossing.integrity.intact():
		return
	if troll.state == CrossingTroll.State.NONE or troll.state == CrossingTroll.State.IN:
		return
	var end: Vector2 = float_at()
	var taut: bool = troll.state == CrossingTroll.State.FIGHT and troll.running
	draw_line(CrossingRide.at(crossing, global_position), end, LINE_TAUT if taut else LINE, 1.0)
	draw_rect(Rect2(end - Vector2(2.0, 2.0), Vector2(4.0, 4.0)), OUTLINE)
	draw_rect(Rect2(end - Vector2(1.0, 1.0), Vector2(2.0, 2.0)), FLOAT)
	if troll.state == CrossingTroll.State.BITE or taut:
		draw_line(end + Vector2(-5.0, -2.0), end + Vector2(-3.0, -4.0), SPLASH, 1.0)
		draw_line(end + Vector2(5.0, -2.0), end + Vector2(3.0, -4.0), SPLASH, 1.0)
	if troll.state != CrossingTroll.State.FIGHT:
		return
	var at := Vector2(-BAR_SIZE.x * 0.5, BARS_FOOT_PX - BAR_SIZE.y * 2.0 - 2.0)
	_bar(at, troll.progress, BAR_IN)
	_bar(at + Vector2(0.0, BAR_SIZE.y + 1.0), troll.tension, LINE_TAUT)


func _bar(at: Vector2, share: float, fill: Color) -> void:
	draw_rect(Rect2(at - Vector2.ONE, BAR_SIZE + Vector2(2.0, 2.0)), OUTLINE)
	draw_rect(Rect2(at, Vector2(roundf(BAR_SIZE.x * clampf(share, 0.0, 1.0)), BAR_SIZE.y)), fill)
