class_name CrossingStrikeLook
extends Node2D
## el-palo-arde (art-pass "What a bolt leaves at sea"): what the bolts of the crossing's squall leave
## behind, on every peer (drawing only; it reads its parent crossing's SeaLightning). A bolt in the open
## water throws up a column that falls back into a ring and a wisp of steam, drifting down the sea as the
## water does. A bolt on the mast sets the sail on it alight: the yard burns for the tuning's
## `sea_fire_s`, then smokes for `sea_smoke_s` over what is left (SailPoint's "burnt" look). A mast whose
## sail came down in time only smokes. Its z in crossing.tscn is over the mast, under the riders.

const FIRE_SIZE: Vector2 = Vector2(32.0, 48.0)
## la-balsa-de-verdad: the row of a frame that lies on the yard, how high over the mast's foot the yard is
## (raft_sail.png), and where the fires stand along it: one flame is 28 px wide, the yard 52.
const FIRE_ROW: float = 20.0
const YARD_PX: float = 63.0
const ALONG: Array[float] = [-13.0, 13.0]
const FLAMES: int = 4
const SMOKES: int = 2
const FLAME_FPS: float = 8.0
const SMOKE_FPS: float = 2.0
## la-candela-viva: where the smoke climbs from, over the mast's foot, and the rows of its sheet's last two
## frames that are embers on the yard (the smoke over them is drawn as every smoke is).
const SMOKE_FROM: Vector2 = Vector2(0.0, -32.0)
const EMBERS: Rect2 = Rect2(0.0, 17.0, 32.0, 4.0)
const BURST_SIZE: Vector2 = Vector2(32.0, 40.0)
const BURSTS: int = 6
const BURST_FPS: float = 9.0
## Where on its frame the water meets the bolt.
const BURST_FOOT: Vector2 = Vector2(16.0, 34.0)

## The burning yard's sheet: the flames, then the smoke, FIRE_ROW of each on the yard.
@export var fire: Texture2D
## The struck water's sheet.
@export var burst: Texture2D

## The struck spots of the water still on show: {"point" (session space), "age_s", "scroll_px"}.
var falls: Array[Dictionary] = []

var _heard: SeaLightning = null
## la-candela-viva: the smoke of the burning yard, and of what is left of it, off the top of the mast.
var _smoke: SmokeColumn = SmokeColumn.new()


func _ready() -> void:
	_smoke.tone = SmokeColumn.Tone.DARK
	_smoke.height_px = 44.0
	_smoke.count = 7
	_smoke.life_s = 2.2
	_smoke.feeding = false
	add_child(_smoke)


func _process(delta: float) -> void:
	step(delta)


## One frame, `delta` seconds after the last.
func step(delta: float) -> void:
	var crossing := get_parent() as Crossing
	if crossing == null:
		return
	if crossing.lightning != null and _heard != crossing.lightning:
		_heard = crossing.lightning
		_heard.fell.connect(_on_fell)
	for fall: Dictionary in falls:
		fall["age_s"] = float(fall["age_s"]) + delta
	_smoke.feeding = fire_frame() >= 0
	if _smoke.feeding:
		var foot: Vector2 = crossing.sail.mast.global_position
		_smoke.position = to_local(foot + CrossingRide.at(crossing, foot)) + SMOKE_FROM
		_smoke.tone = SmokeColumn.Tone.DARK if fire_frame() < FLAMES else SmokeColumn.Tone.PALE
	falls = falls.filter(func(fall: Dictionary) -> bool: return float(fall["age_s"]) * BURST_FPS < BURSTS)
	queue_redraw()


## The frame of the fire's sheet over the mast now, or -1 with none: a flame while the sail burns, then
## the smoke.
func fire_frame() -> int:
	var crossing := get_parent() as Crossing
	if crossing == null or crossing.lightning == null or crossing.sail.mast == null or not crossing.integrity.intact():
		return -1
	var since: float = crossing.lightning.since_struck_s()
	if since < 0.0:
		return -1
	if crossing.lightning.mast_burns():
		return posmod(floori(since * FLAME_FPS), FLAMES)
	return FLAMES + posmod(floori(since * SMOKE_FPS), SMOKES) if crossing.lightning.mast_smokes() else -1


func _on_fell(point: Vector2, _strike: int) -> void:
	if not _heard.is_mast(point):
		falls.append({"point": point, "age_s": 0.0, "scroll_px": (get_parent() as Crossing).scroll_px()})


func _draw() -> void:
	var crossing := get_parent() as Crossing
	if crossing == null or crossing.session() == null:
		return
	for fall: Dictionary in falls:
		var drift := Vector2(0.0, crossing.scroll_px() - float(fall["scroll_px"]))
		var at: Vector2 = to_local(crossing.session().to_global(fall["point"])) + drift
		_draw_frame(burst, BURST_SIZE, mini(floori(float(fall["age_s"]) * BURST_FPS), BURSTS - 1), at - BURST_FOOT)
	var frame: int = fire_frame()
	if frame >= 0:
		var yard: Vector2 = to_local(crossing.sail.mast.global_position) + CrossingRide.at(crossing, crossing.sail.mast.global_position) - Vector2(FIRE_SIZE.x / 2.0, YARD_PX + FIRE_ROW)
		for place: int in ALONG.size():
			# Each on its own frame, so the yard burns and does not blink.
			var own: int = (frame + place * 2) % FLAMES if frame < FLAMES else FLAMES + (frame - FLAMES + place) % SMOKES
			_draw_frame(fire, FIRE_SIZE, own, yard + Vector2(ALONG[place], 0.0))


func _draw_frame(sheet: Texture2D, size: Vector2, index: int, top_left: Vector2) -> void:
	if sheet == fire and index >= FLAMES:
		draw_texture_rect_region(sheet, Rect2(top_left.floor() + EMBERS.position, EMBERS.size), Rect2(EMBERS.position + Vector2(index * size.x, 0.0), EMBERS.size))
		return
	draw_texture_rect_region(sheet, Rect2(top_left.floor(), size), Rect2(Vector2(index * size.x, 0.0), size))
