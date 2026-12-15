class_name KeyWestGlow
extends CanvasLayer
## las-noventa-millas (art-pass "The glow"): on an island of the final family, a warm band of light on
## the north edge of this peer's screen, Key West's glow over the last stretch of sea: none by day,
## faint at dawn and dusk, strongest at night, and none while this peer's player rides a crossing. It
## sits above the night's darkness and below the run's HUD, reads this peer's own sky and island and
## writes nothing. Drawing only.

## Above the night's darkness (1), below the run's HUD (3).
const LAYER: int = 2
## The band's depth from the top of the screen, in view pixels (the view is 640×360), drawn in
## steps that fade downward.
const BAND_PX: float = 48.0
const BAND_STEPS: int = 6
## The glow's colours, from the master palette: orange at the edge, yellow in its heart.
const EDGE: Color = Color("#df7126")
const HEART: Color = Color("#fbf236")
## The glow's strength in each phase of the day (none by day).
const STRENGTHS: Dictionary[DataEnums.DayPhase, float] = {
	DataEnums.DayPhase.DAWN: 0.2,
	DataEnums.DayPhase.DAY: 0.0,
	DataEnums.DayPhase.DUSK: 0.3,
	DataEnums.DayPhase.NIGHT: 0.55,
}
## How fast it follows the phase, in strength per second.
const FADE_PER_S: float = 0.25

var session: CoopSession = null
var sky: WorldSky = null
## The family (a DataEnums.ChainFamily) of the island the party is on: the shell hands
## IslandTravel.chain_family. Without it the glow never shows.
var family_source: Callable = Callable()
## How strong the glow is now, 0 to 1 (tests read it).
var strength: float = 0.0

var _band: Control = Control.new()


static func make(for_session: CoopSession, family: Callable) -> KeyWestGlow:
	var made := KeyWestGlow.new()
	made.session = for_session
	made.family_source = family
	return made


func _init() -> void:
	name = &"KeyWestGlow"
	layer = LAYER
	_band.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_band.set_anchors_preset(Control.PRESET_FULL_RECT)
	_band.draw.connect(_draw_band)
	_band.visible = false
	add_child(_band)


func _ready() -> void:
	if sky == null:
		sky = WeatherManager.sky


func _process(delta: float) -> void:
	var target: float = target_strength()
	var now: float = move_toward(strength, target, FADE_PER_S * delta)
	if is_equal_approx(now, strength) and _band.visible == (now > 0.0):
		return
	strength = now
	_band.visible = strength > 0.0
	_band.queue_redraw()


## How strong the glow is heading for now: the phase's strength on the final bar, else 0.
func target_strength() -> float:
	if sky == null or not family_source.is_valid() or int(family_source.call()) != DataEnums.ChainFamily.FINAL:
		return 0.0
	if _rides_a_crossing():
		return 0.0
	return STRENGTHS.get(sky.clock.phase(), 0.0)


func _rides_a_crossing() -> bool:
	if session == null or not is_instance_valid(session) or not session.is_inside_tree():
		return false
	var peer: int = session.multiplayer.get_unique_id()
	return session.body(peer) != null and Crossing.ridden_by(session, peer) != null


func _draw_band() -> void:
	var width: float = _band.size.x
	var step_px: float = ceilf(BAND_PX / float(BAND_STEPS))
	for i: int in BAND_STEPS:
		# Strongest at the top edge, fading in even steps (no smooth gradient: the game is pixel art).
		var share: float = float(BAND_STEPS - i) / float(BAND_STEPS)
		var ink: Color = EDGE.lerp(HEART, share * 0.5)
		ink.a = strength * share * 0.6
		_band.draw_rect(Rect2(0.0, float(i) * step_px, width, step_px), ink)
