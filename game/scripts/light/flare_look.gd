class_name FlareLook
extends Node2D
## la-candela-viva (art-pass "A flare is seen thrown"): a flare as it is seen: thrown in an arc from
## the hand of the player nearest it, turning over and over with sparks behind it, a small bounce, then burning
## where the host said it lands, spitting sparks, under a column of red smoke that a boat sees by day; out, its
## flame drops and the burnt stick smokes a moment. The light, its place and its decoy are the LightSpot's from
## its first frame: this only draws. Drawing only.

## It has come down, on a peer that saw it thrown.
signal landed

const FLIGHT_S: float = 0.35
const BOUNCE_S: float = 0.12
const ARC_PX: float = 16.0
const HAND: Vector2 = Vector2(4.0, -9.0)
## Nobody nearer than this threw it.
const THROWER_PX: float = 160.0
const FPS: float = 10.0
## The flame is the rows over the stick in the burning picture; its foot from the light's place.
const STICK_ROWS: Rect2 = Rect2(0.0, 5.0, 12.0, 7.0)
const TOP_LEFT: Vector2 = Vector2(-6.0, -8.0)
const TIP: Vector2 = Vector2(0.0, -5.0)
const SMOKE_PX: float = 48.0
const SPARKS: int = 4
const SPARK_S: float = 0.5

var spot: LightSpot = null
var smoke: SmokeColumn = SmokeColumn.new()
var _bright: Node2D = Node2D.new()
var _from: Vector2 = Vector2.INF
var _clock_s: float = 0.0
var _step: int = -1
var _flew: bool = false


func _init() -> void:
	name = &"FlareLook"
	_bright.material = CandelaArt.bright()
	_bright.draw.connect(_draw_bright)
	add_child(_bright)
	smoke.position = TIP + Vector2(0.0, -4.0)
	smoke.tone = SmokeColumn.Tone.RED
	smoke.height_px = SMOKE_PX
	smoke.count = 8
	smoke.life_s = 2.6
	smoke.feeding = false
	add_child(smoke)


static func of(of_spot: LightSpot) -> FlareLook:
	var look := FlareLook.new()
	look.spot = of_spot
	return look


func _ready() -> void:
	if spot.landing_s > 0.0:
		_from = _hand_near()
		if _from == Vector2.INF:
			spot.landing_s = 0.0


func _process(delta: float) -> void:
	_clock_s += delta
	if _flew and not spot.flying():
		landed.emit()
	_flew = spot.flying()
	if spot.dying:
		smoke.feeding = spot.age_s() < 2.4
		smoke.tone = SmokeColumn.Tone.PALE
		smoke.height_px = 16.0
		smoke.count = 2
		smoke.life_s = 1.4
		smoke.thin = 2
	else:
		smoke.feeding = not spot.flying()
	var now: int = floori(_clock_s * 30.0) if spot.flying() or spot.age_s() < spot.landing_s + BOUNCE_S else floori(_clock_s * FPS)
	if now != _step:
		_step = now
		queue_redraw()
		_bright.queue_redraw()


## Where a flare in the air is drawn now, in the world (NightDarkness opens the night round it); INF with none.
static func in_the_air(of_spot: LightSpot) -> Vector2:
	var look := of_spot.get_node_or_null(^"FlareLook") as FlareLook
	return look.to_global(look.at()) if look != null and of_spot.flying() else Vector2.INF


## Where it is drawn now, from the light's own place: whole pixels.
func at() -> Vector2:
	if spot.flying():
		var t: float = clampf(spot.age_s() / spot.landing_s, 0.0, 1.0)
		return (_from.lerp(Vector2.ZERO, t) + Vector2(0.0, -ARC_PX * 4.0 * t * (1.0 - t))).round()
	var landed_s: float = spot.age_s() - spot.landing_s
	return Vector2(0.0, -2.0) if spot.landing_s > 0.0 and not spot.dying and landed_s < BOUNCE_S else Vector2.ZERO


# The hand it left, from the light's place: the player's nearest to where it lands.
func _hand_near() -> Vector2:
	var best: Vector2 = Vector2.INF
	for node: Node in get_tree().get_nodes_in_group(PlayerBody.GROUP):
		var body := node as PlayerBody
		if body == null or CoopSession.of(body) != CoopSession.of(self) or body.meters.dead:
			continue
		var from: Vector2 = to_local(body.global_position) + HAND
		if from.length() <= THROWER_PX and (best == Vector2.INF or from.length_squared() < best.length_squared()):
			best = from
	return best


func _burn_frame() -> Texture2D:
	var still: bool = HurtCues.reduce_flashes
	return PropLook.frame_of(LightSpot.FLARE_ART, &"burn_a" if still or posmod(floori(_clock_s * FPS), 2) == 0 else &"burn_b")


# The stick, in the dark with everything else once it is out.
func _draw() -> void:
	var picture: Texture2D = _burn_frame()
	if picture == null or spot.flying():
		return
	draw_texture_rect_region(picture, Rect2(at() + TOP_LEFT + STICK_ROWS.position, STICK_ROWS.size), STICK_ROWS)


func _draw_bright() -> void:
	var picture: Texture2D = _burn_frame()
	if picture == null:
		return
	if spot.flying():
		_draw_flight(picture)
		return
	if spot.dying:
		if spot.age_s() < 0.25:
			CandelaArt.draw(_bright, &"wick", 0, TIP)
		elif spot.age_s() < 0.9:
			_bright.draw_rect(Rect2(TIP, Vector2.ONE), CandelaArt.FLAME)
		return
	_bright.draw_texture(FlameMask.flame(picture), at() + TOP_LEFT)
	for i: int in SPARKS:
		var beat: float = _clock_s / SPARK_S + float(i) / float(SPARKS)
		_draw_spark(floori(beat) * SPARKS + i, fposmod(beat, 1.0))


# In the air: the burning stick in quarter turns, sparks left on its way.
func _draw_flight(picture: Texture2D) -> void:
	var quarter: int = floori(spot.age_s() / spot.landing_s * 6.0) % 4
	var x: Vector2 = [Vector2.RIGHT, Vector2.DOWN, Vector2.LEFT, Vector2.UP][quarter]
	_bright.draw_set_transform_matrix(Transform2D(x, Vector2(-x.y, x.x), at()))
	_bright.draw_texture(picture, Vector2(-6.0, -6.0))
	_bright.draw_set_transform_matrix(Transform2D.IDENTITY)
	var t: float = spot.age_s() / spot.landing_s
	for i: int in range(1, 6):
		var then: float = t - float(i) * 0.09
		if then > 0.0:
			var behind: Vector2 = _from.lerp(Vector2.ZERO, then) + Vector2(0.0, -ARC_PX * 4.0 * then * (1.0 - then) + float(i))
			_bright.draw_rect(Rect2(behind.round(), Vector2.ONE), CandelaArt.HEART if i < 3 else CandelaArt.FLAME)


# A spark that jumps off the burning end and falls in an arc.
func _draw_spark(number: int, t: float) -> void:
	var side: float = float(CandelaArt.scatter(number, 15) - 7)
	var high: float = 4.0 + float(CandelaArt.scatter(number * 3, 5))
	var where: Vector2 = TIP + Vector2(1.0 + side * t, -high * 4.0 * t * (1.0 - t) + 5.0 * t * t)
	_bright.draw_rect(Rect2(where.round(), Vector2.ONE), CandelaArt.HEART if t < 0.5 else CandelaArt.EDGE)
