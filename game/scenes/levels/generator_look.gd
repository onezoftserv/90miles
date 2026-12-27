class_name GeneratorLook
extends Node2D
## How a generator or a fixed lamp is drawn (el-apagon, el-canal-68, el-farol-del-carguero), a child of its
## Generator, which tells it each change of state and its news. la-candela-viva (art-pass "The power cut is seen"): a
## start coughs twice in dark smoke and stutters before it runs; running, the engine shakes, its bulb burns
## steady and its exhaust rises from the pipe over the roof; the cut stutters down and only then smokes black;
## stopped or out of fuel it just dims. A joiner (no news) sees it as it is. A lamp has a flame and no exhaust.
## Drawing only.

## The shares of its light it comes up with as it coughs, and goes down with when it is cut, a beat each
## (LightSpot.BEAT_S); left out with "Reducir destellos" on.
const COUGH: PackedFloat32Array = [0.0, 0.5, 0.5, 0.0, 0.0, 0.7, 0.7, 0.2, 0.0, 0.8, 1.0]
const BROWN_OUT: PackedFloat32Array = [0.6, 1.0, 0.35, 0.35, 0.7, 0.15, 0.15, 0.0]
## News this old no longer stutters a light that comes on (nightfall is no start).
const FRESH_S: float = 0.5
const SHAKE_FPS: float = 8.0
const FLAME_FPS: float = 6.0
## How far the bulb of a plant that lights another place opens the night round itself: a step of the night's own
## edge, so the bulb itself is out of it.
const BULB_PX: float = 24.0
## The engine is drawn among the figures and not over them: a pixel in front of its shed, which sorts by its
## cell's middle.
const ENGINE_FRONT_PX: float = 1.0
const EXHAUST: Vector3 = Vector3(20.0, 4.0, 1.7)
const BLACK_SMOKE: Vector3 = Vector3(24.0, 4.0, 2.4)

var smoke: SmokeColumn = SmokeColumn.new()
var _bright: Node2D = Node2D.new()
var _engine: Node2D = Node2D.new()
var _news: int = Generator.News.NONE
var _since_s: float = INF
var _clock_s: float = 0.0
var _shown: Array = []


func _init() -> void:
	name = &"GeneratorLook"
	add_to_group(WindowLights.GROUP)
	_bright.name = &"Glow"
	_bright.material = CandelaArt.bright()
	_bright.draw.connect(_draw_bright)
	smoke.tone = SmokeColumn.Tone.DARK
	smoke.thin = 1
	smoke.feeding = false
	y_sort_enabled = true
	_engine.name = &"Engine"
	_engine.position = Vector2(0.0, ENGINE_FRONT_PX)
	_engine.z_index = -1
	_engine.draw.connect(_draw_engine)
	add_child(_engine)
	add_child(smoke)
	add_child(_bright)


static func of(generator: Generator) -> GeneratorLook:
	var look := GeneratorLook.new()
	# The engine stands with the figures by its own foot (a child's place counts only under parents that sort).
	generator.y_sort_enabled = true
	generator.add_child(look)
	generator.told.connect(look._on_told)
	return look


func _process(delta: float) -> void:
	step(delta)


## `delta` seconds on.
func step(delta: float) -> void:
	_clock_s += delta
	_since_s += delta
	_step_smoke()
	var now: Array = [_generator().state, bulb(), knock(), floori(_clock_s * FLAME_FPS) if _generator().state == Generator.State.RUNNING else 0]
	if now != _shown:
		_shown = now
		queue_redraw()
		_engine.queue_redraw()
		_bright.queue_redraw()


## The beats its light comes up with if it stands now: the cough's just after a start or a fix, else none.
func starting() -> PackedFloat32Array:
	return COUGH if _news in [Generator.News.STARTED, Generator.News.FIXED] and _since_s < FRESH_S else PackedFloat32Array()


## The beats its light goes down with if it went out now: the brown-out's when it was cut, else none.
func ending() -> PackedFloat32Array:
	return BROWN_OUT if _news == Generator.News.CUT and _since_s < FRESH_S else PackedFloat32Array()


## What of the night this peer sees by its bulb, when its light stands somewhere else (WindowLights.glints).
func glints() -> Array[Vector3]:
	var found: Array[Vector3] = []
	var data: GeneratorData = _generator().data
	if data != null and not data.light_poi_id.is_empty() and bulb() == 2 and is_visible_in_tree():
		var at: Vector2 = to_global(data.lamp_offset)
		found.append(Vector3(at.x, at.y, BULB_PX))
	return found


## How bright its bulb is drawn: 0 dark, 1 half, 2 full.
func bulb() -> int:
	var running: bool = _generator().state == Generator.State.RUNNING
	var beats: PackedFloat32Array = _beats()
	if beats.is_empty():
		return 2 if running else 0
	var share: float = beats[mini(floori(_since_s / LightSpot.BEAT_S), beats.size() - 1)]
	return 0 if share < 0.3 else (1 if share < 0.75 else 2)


## How far the engine is knocked off its place now, in pixels: down on every other beat while it runs, to the
## side with each cough.
func knock() -> Vector2:
	if _generator().state != Generator.State.RUNNING:
		return Vector2.ZERO
	var beat: int = floori(_clock_s * SHAKE_FPS)
	if _coughing():
		return Vector2(1.0, 0.0) if _cough_now() else Vector2.ZERO
	return Vector2(0.0, 1.0) if posmod(beat, 2) == 0 else Vector2.ZERO


func _generator() -> Generator:
	return get_parent() as Generator


func _on_told(news: int) -> void:
	_news = news
	_since_s = 0.0 if news != Generator.News.NONE else INF


# The stutter under way in what is drawn here, empty when there is none.
func _beats() -> PackedFloat32Array:
	if HurtCues.reduce_flashes:
		return []
	var beats: PackedFloat32Array = []
	match _news:
		Generator.News.STARTED, Generator.News.FIXED:
			beats = COUGH
		Generator.News.CUT:
			beats = BROWN_OUT
	return beats if _since_s < LightSpot.BEAT_S * beats.size() else PackedFloat32Array()


func _coughing() -> bool:
	return _news in [Generator.News.STARTED, Generator.News.FIXED] and _since_s < LightSpot.BEAT_S * COUGH.size()


# Whether a cough is in its first half: three of them before it runs.
func _cough_now() -> bool:
	return fposmod(_since_s, 0.4) < 0.15


func _step_smoke() -> void:
	var generator := _generator()
	var smokes: bool = generator.data == null or generator.data.exhaust
	if generator.data != null:
		smoke.position = generator.data.exhaust_offset
	var cut: bool = generator.state == Generator.State.CUT and (_since_s > LightSpot.BEAT_S * BROWN_OUT.size() or HurtCues.reduce_flashes)
	var running: bool = generator.state == Generator.State.RUNNING and (not _coughing() or _cough_now())
	smoke.feeding = smokes and (cut or running)
	var size: Vector3 = BLACK_SMOKE if cut else EXHAUST
	smoke.height_px = size.x
	smoke.count = int(size.y)
	smoke.life_s = size.z
	smoke.thin = 0 if cut or _coughing() else 1


# In the dark with everything else: the ship's lamp and its bracket.
func _draw() -> void:
	var data: GeneratorData = _generator().data
	if data != null and data.draws_lamp:
		_draw_lamp(data.lamp_offset)


# The engine off its place.
func _draw_engine() -> void:
	var data: GeneratorData = _generator().data
	if data != null and data.engine != null and knock() != Vector2.ZERO:
		_engine.draw_texture(data.engine, data.engine_at + knock() - _engine.position)


# What burns: the bulb, the lamp's flame and the glass round it.
func _draw_bright() -> void:
	var generator := _generator()
	var data: GeneratorData = generator.data
	var at: Vector2 = data.lamp_offset if data != null else Vector2(0.0, -14.0)
	if data == null or data.exhaust:
		if bulb() > 0:
			_bright.draw_rect(Rect2(at - Vector2.ONE, Vector2(2.0, 2.0)), Color("#ffffff") if bulb() == 2 else Color("#d9a066"))
			if bulb() == 2:
				for side: Vector2 in [Vector2(-2.0, -1.0), Vector2(1.0, -1.0)]:
					_bright.draw_rect(Rect2(at + side, Vector2(1.0, 2.0)), CandelaArt.HEART)
				_bright.draw_rect(Rect2(at + Vector2(-1.0, 1.0), Vector2(2.0, 1.0)), CandelaArt.HEART)
		return
	if generator.state != Generator.State.RUNNING:
		return
	if data.draws_lamp:
		_bright.draw_rect(Rect2(at.x - 3.0, at.y - 2.0, 6.0, 4.0), CandelaArt.HEART)
	var frame: int = 0 if HurtCues.reduce_flashes else posmod(floori(_clock_s * FLAME_FPS), 2)
	CandelaArt.draw(_bright, &"wick", frame, at + Vector2(0.0, 2.0))


# A ship's lamp on its bracket, its glass round `at`.
func _draw_lamp(at: Vector2) -> void:
	draw_rect(Rect2(at.x - 4.0, at.y - 6.0, 8.0, 12.0), Generator.LAMP_OUTLINE)
	draw_rect(Rect2(at.x - 3.0, at.y - 5.0, 6.0, 2.0), Generator.LAMP_BRASS)
	draw_rect(Rect2(at.x - 3.0, at.y + 3.0, 6.0, 2.0), Generator.LAMP_BRASS)
	draw_rect(Rect2(at.x - 3.0, at.y - 2.0, 6.0, 4.0), Generator.LAMP_GLASS)
	draw_rect(Rect2(at.x - 1.0, at.y - 8.0, 2.0, 2.0), Generator.LAMP_OUTLINE)
