class_name LightningView
extends Node
## los-rayos (art-pass "Lightning on screen", "The flash and the thunder"): how this peer sees and hears
## its island's lightning, from the keeper's `marked` and `fell` (the host's own strikes, a client's
## from the host's messages). A marked strike is a crackle of sparks on the ground at its spot that closes
## on it through the whole tell; a fallen one is a jagged bolt from the top of the view down to the spot,
## for the tuning's `bolt_s`. The jags come from the island and the strike's number, so every
## peer draws the same bolt. Both are drawn on a layer above the night's darkness (NightDarkness, layer
## 1) and below the HUD (3), following the view, so the storm's dark never hides them. On the fall the
## whole view flashes white and fades (not with "Reducir destellos", which also holds the crackle
## and the bolt still in one pale colour) and the thunder cracks at once,
## at full near the viewed player and at the bank's far level away. Drawing and sound only: it writes
## nothing to the session, the keeper or the bodies.
## el-tiempo-se-ve-venir: BoltArt draws the shapes; after the bolt a broken glow hangs for the tuning's
## `glow_s`, and on land the foot throws up earth and leaves a scorched spot (ScorchMarks).

const NAME: StringName = &"LightningView"
## Above NightDarkness (1), below the run's HUD (3), like KeyWestGlow.
const LAYER: int = 2
const TILE: float = 16.0
## Pixels above the top of the view where a bolt starts.
const TOP_MARGIN_PX: float = 8.0
## Each step of a bolt climbs this many pixels (inclusive) and leans this many sideways.
const STEP_PX := Vector2i(6, 10)
const LEAN_PX := Vector2i(1, 3)
## How long the foot of a bolt is drawn at most (its specks fall back by then).
const FOOT_S: float = 0.5
## A mark never told its fall is dropped this long after its tell.
const STALE_S: float = 1.0

var keeper: LightningKeeper = null
var tuning: LightningTuning = null
## Where the thunder goes: the AudioManager service unless a test hands its own.
var audio: Node = null
var bank: SoundBank = null
## A test's reduced-flashes setting: -1 reads the game's, 0 off, 1 on.
var reduce_override: int = -1
## The marked strikes still falling: strike -> {point, age_s}.
var marks: Dictionary[int, Dictionary] = {}
## The bolts being drawn: strike -> {point, left_s}.
var bolts: Dictionary[int, Dictionary] = {}
## What lasts longer than the bolt, its foot and its glow: strike -> {point, age_s, land}.
var embers: Dictionary[int, Dictionary] = {}
## The burnt spots on the ground.
var scorches: ScorchMarks = null
## Seconds of the flash left, and how many flashes and thunders this view gave (tests read them).
var flash_left_s: float = 0.0
var flashes: int = 0
## The level offset of each thunder played, in order.
var thunders: Array[float] = []

var _sky_layer: CanvasLayer = null
var _canvas: Node2D = null
var _flash_layer: CanvasLayer = null
var _flash: ColorRect = null


func _init() -> void:
	name = NAME


## Follows `lightning`'s strikes on this peer.
func bind(lightning: LightningKeeper) -> void:
	keeper = lightning
	tuning = lightning.tuning if lightning.tuning != null else LightningTuning.standard()
	if bank == null:
		var service_bank: SoundBank = _out().get(&"bank") as SoundBank
		bank = service_bank if service_bank != null else load(SoundBank.STANDARD_PATH) as SoundBank
	_sky_layer = CanvasLayer.new()
	_sky_layer.name = &"Sky"
	_sky_layer.layer = LAYER
	_sky_layer.follow_viewport_enabled = true
	add_child(_sky_layer)
	scorches = ScorchMarks.new()
	scorches.name = &"Scorches"
	scorches.sheet = tuning.scorch
	scorches.stays_s = tuning.scorch_s
	add_child(scorches)
	_canvas = Node2D.new()
	_canvas.name = &"Strikes"
	_canvas.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_canvas.draw.connect(_draw_strikes)
	_sky_layer.add_child(_canvas)
	_flash_layer = CanvasLayer.new()
	_flash_layer.name = &"Flash"
	_flash_layer.layer = LAYER
	add_child(_flash_layer)
	_flash = ColorRect.new()
	_flash.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_flash.set_anchors_preset(Control.PRESET_FULL_RECT)
	_flash.color = Color(1.0, 1.0, 1.0, 0.0)
	_flash.visible = false
	_flash_layer.add_child(_flash)
	lightning.marked.connect(_on_marked)
	lightning.fell.connect(_on_fell)


func _process(delta: float) -> void:
	step(delta)


## `delta` seconds of drawing: the crackles flicker, the bolts and the flash run out.
func step(delta: float) -> void:
	var drawing: bool = not marks.is_empty() or not bolts.is_empty() or not embers.is_empty()
	var tell: float = keeper.weather.warning_lead_s if keeper != null and keeper.weather != null else 1.5
	for strike: int in marks.keys():
		marks[strike]["age_s"] = float(marks[strike]["age_s"]) + delta
		if float(marks[strike]["age_s"]) > tell + STALE_S:
			marks.erase(strike)
	for strike: int in bolts.keys():
		bolts[strike]["left_s"] = float(bolts[strike]["left_s"]) - delta
		if float(bolts[strike]["left_s"]) <= 0.0:
			bolts.erase(strike)
	for strike: int in embers.keys():
		embers[strike]["age_s"] = float(embers[strike]["age_s"]) + delta
		if float(embers[strike]["age_s"]) >= maxf(tuning.bolt_s + tuning.glow_s, FOOT_S):
			embers.erase(strike)
	if flash_left_s > 0.0:
		flash_left_s = maxf(flash_left_s - delta, 0.0)
		_show_flash()
	if scorches != null:
		# la-mar-llega-primero: the sea that comes in washes a burnt spot off as it gets there.
		var sea: TideTakes = TideTakes.of(CoopSession.of(keeper)) if keeper != null and not scorches.spots.is_empty() else null
		scorches.step(delta, sea.is_over if sea != null else Callable())
	if drawing and _canvas != null:
		_canvas.queue_redraw()


## Whether the crackle of a strike shows now.
func crackling() -> bool:
	return not marks.is_empty()


## The bolt's jags, from the top of the view (`top_y`) down to `foot`, for the strike seeded `seed_value`:
## built from the foot up with the same dice, so two views with different tops draw the same bolt where
## they overlap. Whole pixels.
static func jags(foot: Vector2, top_y: float, seed_value: int) -> PackedVector2Array:
	var dice := RandomNumberGenerator.new()
	dice.seed = seed_value
	var x: float = roundf(foot.x)
	var y: float = roundf(foot.y)
	var points := PackedVector2Array([Vector2(x, y)])
	var guard: int = 0
	while y > top_y and guard < 400:
		y -= float(dice.randi_range(STEP_PX.x, STEP_PX.y))
		var lean: int = dice.randi_range(LEAN_PX.x, LEAN_PX.y)
		x += float(lean if dice.randi_range(0, 1) == 1 else -lean)
		points.append(Vector2(x, maxf(y, roundf(top_y))))
		guard += 1
	points.reverse()
	return points


## The seed of strike `strike`'s jags on island `index` (the same on every peer).
static func bolt_seed(index: int, strike: int) -> int:
	return index * 100003 + strike


## Whether "Reducir destellos" is on for this view.
func reduces_flashes() -> bool:
	if reduce_override >= 0:
		return reduce_override == 1
	return HurtCues.reduce_flashes


func _on_marked(point: Vector2, strike: int) -> void:
	marks[strike] = {"point": point, "age_s": 0.0}
	if _canvas != null:
		_canvas.queue_redraw()


func _on_fell(point: Vector2, strike: int) -> void:
	marks.erase(strike)
	bolts[strike] = {"point": point, "left_s": tuning.bolt_s}
	var land: bool = _on_land(point)
	embers[strike] = {"point": point, "age_s": 0.0, "land": land}
	if land and scorches != null:
		scorches.add(point, _global(CoopSession.of(keeper) if keeper != null else null, point), strike)
	if not reduces_flashes():
		flash_left_s = tuning.flash_s
		flashes += 1
		_show_flash()
	var level: float = 0.0 if _near_viewer(point) else bank.thunder_far_db
	thunders.append(level)
	_out().play_sfx(&"thunder", level)
	if _canvas != null:
		_canvas.queue_redraw()


# Whether `point` (session space) is within the thunder's near reach of this peer's ears (EarSpot); with
# none, the far level.
func _near_viewer(point: Vector2) -> bool:
	if keeper == null:
		return false
	var session := CoopSession.of(keeper)
	if session == null:
		return false
	var ear: Variant = EarSpot.at(session, session.multiplayer.get_unique_id())
	if ear == null:
		return false
	return session.to_local(ear as Vector2).distance_to(point) <= tuning.thunder_near_tiles * TILE


func _out() -> Node:
	return audio if audio != null else AudioManager


# The flash's white over the view, for the seconds it has left: in the same frame as the bolt.
func _show_flash() -> void:
	if _flash == null:
		return
	var share: float = flash_left_s / tuning.flash_s if tuning.flash_s > 0.0 else 0.0
	_flash.visible = share > 0.0
	_flash.color = Color(1.0, 1.0, 1.0, tuning.flash_alpha * share)


# Whether `point` (session space) is ground a bolt can burn: on an island, and not water. A crossing's
# bolts leave their own marks (CrossingStrikeLook).
func _on_land(point: Vector2) -> bool:
	if keeper == null or keeper is SeaLightning:
		return false
	var session := CoopSession.of(keeper)
	var body: PlayerBody = session.body(session.multiplayer.get_unique_id()) if session != null and session.is_inside_tree() else null
	if body == null or body.terrain == null:
		return false
	return not TerrainQuery.is_water(body.terrain.terrain_at(Vector2i((point / TILE).floor())))


# The canvas's drawing: every crackle, every bolt and what hangs on after it, in canvas space.
func _draw_strikes() -> void:
	var session := CoopSession.of(keeper) if keeper != null else null
	var top_y: float = (_canvas.get_viewport().get_canvas_transform().affine_inverse() * Vector2.ZERO).y - TOP_MARGIN_PX
	var island: int = keeper.journey_index if keeper != null else 0
	var tell: float = keeper.weather.warning_lead_s if keeper != null and keeper.weather != null else 1.5
	var calm: bool = reduces_flashes()
	for strike: int in marks:
		BoltArt.draw_mark(_canvas, _global(session, marks[strike]["point"]), bolt_seed(island, strike), float(marks[strike]["age_s"]), tell, tuning.crackle_step_s, calm)
	for strike: int in embers:
		var foot: Vector2 = _global(session, embers[strike]["point"])
		var age_s: float = embers[strike]["age_s"]
		if not calm and age_s >= tuning.bolt_s and age_s < tuning.bolt_s + tuning.glow_s:
			BoltArt.draw_glow(_canvas, jags(foot, top_y, bolt_seed(island, strike)), strike, (age_s - tuning.bolt_s) / tuning.glow_s)
		BoltArt.draw_foot(_canvas, foot, strike, age_s, bool(embers[strike]["land"]))
	for strike: int in bolts:
		var line: PackedVector2Array = jags(_global(session, bolts[strike]["point"]), top_y, bolt_seed(island, strike))
		BoltArt.draw_bolt(_canvas, line, strike, 1.0 - float(bolts[strike]["left_s"]) / maxf(tuning.bolt_s, 0.01), calm)


static func _global(session: CoopSession, point: Vector2) -> Vector2:
	return session.to_global(point) if session != null else point
