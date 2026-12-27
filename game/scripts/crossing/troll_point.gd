class_name TrollPoint
extends Interactable
## pesca-de-arrastre: where the stern line is worked, on the shared deck's stern. With the line
## aboard a hold pays it out ("Echar"); with a fish on, holding interact reels for as long as the
## button is held and letting go eases ("Recoger"). It only reports the hold, the press and the
## release; the host's CrossingTroll decides. It also draws the line as this peer has it (drawing
## only): the line trailing astern to its float, the float darting and the line red while the fish
## runs, and the fish's way in and the line's load as two small bars.
## por-donde-viene-la-ola: a line just cast runs out from where the hand's float fell (FishingLook), one whose fish was
## landed or got off runs back out, a landed fish leaves the water broken at the hook, and the bars
## lie at the feet of whoever fights it, over everybody aboard.

const CAST_ID: StringName = &"cast_line"
const REEL_ID: StringName = &"reel_line"
const LINE: Color = Color("cbdbfc")
const LINE_TAUT: Color = Color("d95763")
const SPLASH: Color = Color("ffffff")
const OUTLINE: Color = Color("222034")
## The drops a landed fish throws off as it comes out.
const DROPS: int = 5
const BAR_IN: Color = Color("99e550")
## How far astern the float trails with the line out, and with the fish at the deck.
const TRAIL_PX: float = 56.0
## por-donde-viene-la-ola: how far astern a cast falls, and how long the float takes from there to where it trails, and
## from the deck back out.
const CAST_PX: float = 40.0
const OUT_S: float = 0.4
const BACK_OUT_S: float = 0.5
const FLOAT_BOB_S: float = 0.5
const NEAR_PX: float = 10.0
## The float stops this far behind the hull that is drawn.
const ASTERN_PX: float = 5.0
## The two bars (que-se-vea-de-lejos: 4 px tall, not 2), the lower one's outline on the upper one's.
const BAR_SIZE: Vector2 = Vector2(16.0, 4.0)
## Under the riders, over the deck.
const LINE_Z: int = -18
## The bars are over the riders, at the feet of who holds the line, as the ropes' is (RopePoint).
const BARS_Z: int = 20
const BARS_AT: Vector2 = Vector2(0.0, 8.0)
const BARS_APART_PX: float = 5.0
## suelta-al-caer: how long past the cast's own hold its press waits for the host's answer.
const ANSWER_S: float = 0.5

var crossing: Crossing = null
var troll: CrossingTroll = null

var _bars: Node2D = Node2D.new()
var _marks: SeaMarks = null
# The state drawn last (-1: none yet), how far astern the float was drawn in it, and who fought the fish last.
var _seen: int = -1
var _last_px: float = 0.0
var _fighter: int = 0
# The float runs out from here for this long, and since when (INF: it does not).
var _run_from_px: float = 0.0
var _run_s: float = OUT_S
var _ran_s: float = INF


func _init() -> void:
	z_index = LINE_Z
	_bars.name = &"Bars"
	_bars.z_as_relative = false
	_bars.z_index = BARS_Z
	_bars.draw.connect(_draw_bars)
	add_child(_bars)


func _process(delta: float) -> void:
	step(EarClock.s(delta))


## por-donde-viene-la-ola: one frame of its drawing.
func step(delta: float) -> void:
	if troll != null and is_instance_valid(crossing):
		_ran_s += delta
		if troll.state != _seen:
			_turn(_seen)
			_seen = troll.state
		_last_px = float_at().y
		_fighter = troll.reeler if troll.reeler != 0 else (_fighter if troll.state == CrossingTroll.State.FIGHT else 0)
		_bars.position = _feet()
	if _marks != null:
		_marks.step(delta)
	queue_redraw()
	_bars.queue_redraw()


# What the line did as its state changed from `before`: whoever only now sees it finds it as it is.
func _turn(before: int) -> void:
	_ran_s = INF
	if troll.state != CrossingTroll.State.OUT or before < 0:
		return
	if before == CrossingTroll.State.IN:
		_run_from_px = CAST_PX
		_run_s = OUT_S
		_ran_s = 0.0
	elif before == CrossingTroll.State.FIGHT:
		_run_from_px = _last_px
		_run_s = BACK_OUT_S
		_ran_s = 0.0
		if troll.outcome == CrossingTroll.Outcome.LANDED:
			_break_water(hook_at())


## Where a fish brought all the way in leaves the water (global pixels).
func hook_at() -> Vector2:
	return (global_position + Vector2(CrossingRide.slip_px(crossing), _near_px())).round()


func _break_water(at: Vector2) -> void:
	if _marks == null:
		_marks = SeaMarks.new()
		_marks.drift = Vector2(0.0, crossing.tuning.scroll_tiles_per_s * Crossing.TILE_PX * crossing.route.speed_multiplier)
		add_child(_marks)
	_marks.throws.splash(at, true)
	_marks.ring(at)
	_marks.ring(at, 0.2)
	for drop: int in DROPS:
		_marks.drop(at + Vector2(drop - DROPS / 2, -2.0), Vector2((drop - DROPS / 2) * 14.0, -70.0 - 12.0 * (drop % 3)), at.y)


# Under the feet of whoever fights the fish, as they are drawn, from this point; at the point until that is known.
func _feet() -> Vector2:
	var body := crossing.body_of(_fighter) if _fighter != 0 else null
	if body == null:
		return BARS_AT + CrossingRide.at(crossing, global_position)
	var look := body.get_node_or_null(^"Look") as PlayerLook
	return (body.global_position + body.drawn_off - global_position + BARS_AT + (look.ride_px if look != null else Vector2.ZERO)).round()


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
			var share: float = clampf(_ran_s / maxf(_run_s, 0.01), 0.0, 1.0)
			return Vector2(0.0, roundf(lerpf(_run_from_px, TRAIL_PX, share)) if share < 1.0 else TRAIL_PX)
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
	# por-donde-viene-la-ola: the very float the hand threw (FishingLook), riding up and down once it trails.
	var rides: bool = troll.state == CrossingTroll.State.OUT and _ran_s >= _run_s
	HandsArt.draw(self, &"float", 1 if rides and fposmod(crossing.elapsed_s, FLOAT_BOB_S * 2.0) >= FLOAT_BOB_S else 0, end)
	if troll.state == CrossingTroll.State.BITE or taut:
		draw_line(end + Vector2(-5.0, -2.0), end + Vector2(-3.0, -4.0), SPLASH, 1.0)
		draw_line(end + Vector2(5.0, -2.0), end + Vector2(3.0, -4.0), SPLASH, 1.0)


func _draw_bars() -> void:
	if troll == null or not is_instance_valid(crossing) or not crossing.integrity.intact() or troll.state != CrossingTroll.State.FIGHT:
		return
	var at := Vector2(-BAR_SIZE.x * 0.5, 0.0)
	_bar(at, troll.progress, BAR_IN)
	_bar(at + Vector2(0.0, BARS_APART_PX), troll.tension, LINE_TAUT)


func _bar(at: Vector2, share: float, fill: Color) -> void:
	_bars.draw_rect(Rect2(at - Vector2.ONE, BAR_SIZE + Vector2(2.0, 2.0)), OUTLINE)
	_bars.draw_rect(Rect2(at, Vector2(roundf(BAR_SIZE.x * clampf(share, 0.0, 1.0)), BAR_SIZE.y)), fill)
