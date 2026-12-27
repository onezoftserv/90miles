class_name MetersHud
extends Control
## The local player's survival HUD (survival-meters "HUD bars"): six labelled bars in the top-left
## corner and a blur over the screen (SunstrokeSight) while that player has sunstroke. It only reads one
## SurvivalMeters node, so it shows the same thing on the host and on a client. No ui-shell owns
## the 640x360 layout yet (review item 23); a later layout can move the panel.
## damage-feedback (ui-shell "Hit flash at the screen edges", "Changes show on the bars", "Drain
## glow on the health bar"; design D5, D7, D10): each frame a MeterWatch per bar sorts the bound
## body's changes. A health hit flashes the screen edges (HurtOverlay), stronger for a bigger hit
## and with a floor, at most once per flash_min_gap_s; every sorted change goes to its bar; the
## sound hook hears hits, a drain's start and jumps. Rebinding forgets the old body. Drawing only.
## hud-clarity (survival-meters "HUD bars", "Sunstroke tag on the HUD", "Bleeding tag on the HUD"):
## the rows read Salud, Sed, Hambre, Energía, Ánimo and Calor last, a thermometer; under them a status
## row shows while it applies: "Insolación" with the blur and its cooling bar (full at sunstroke_at,
## empty at sunstroke_ends_below), then "Sangrando" with the synced bleeding time's bar.
## la-travesia (ui-shell "Trend marks on the meters", "Rows that rest hide"): a MeterTrend per bar
## reads the bound body's recent rate from the same values and each bar shows its mark; the Calor
## row hides while heat is 0 and not rising, the Ánimo row while morale is `MORALE_REST` or more and
## not falling, and the window shrinks to the rows on show. Salud, Sed, Hambre and Energía always show.
## cuenta-regresiva (ui-shell "Status rows count down"): "Picao" and "Envenenao" empty with their synced time
## left too, so every timed status row counts down on every peer.
## en-un-hilo (ui-shell "Red edges on the brink"): while the bound body's Salud is nearly gone the edges
## stay red and breathe, deeper the less is left, and from higher up while a drain is taking it.
## con-el-corazon-en-la-boca (audio "A heart beats as life runs out", "Ánimo is heard"): a heart beats with that breath
## while life runs out (HeartBeat), and Ánimo that climbs into a better tier by itself is heard as a jump of it is.
## por-que-se-mueve (ui-shell "Why a meter moves", "Rows that rest hide"): beside each row a small word
## (WhyTags) says why its meter moves out of the ordinary, or why it does not come back; what the word is
## is MeterWhy's to say, asked of the body on show every `WHY_LOOK_S`. The Ánimo row, once on show, stays
## until the meter has rested a while, so it never pops in at 100 nor out as it climbs.

## que-se-vea-de-lejos (ui-shell "Large letters reach the run's windows"): with large letters the rows, the words beside
## them and the bars are laid out for them, and the window keeps its width and grows down.

## A sound cue asked of AudioManager (hurt_hit, hurt_big, hurt_drain, use_done,
## morale_up, morale_down); tests listen here.
signal hurt_cued(id: StringName)
## una-vuelta-mas: the window took a row or lost one, and what stands under it moves in the same picture.
signal window_resized
## con-el-corazon-en-la-boca: the heart was heard, so much over the bank's level.
signal heart_beat(db: float)

## Ánimo at this or more, and not falling, is at rest: its row hides.
const MORALE_REST: float = 80.0
## por-que-se-mueve: the Ánimo row stays on show this long after the meter last moved.
const MORALE_LINGER_S: float = 6.0
## How often the body on show is asked why its meters move.
const WHY_LOOK_S: float = 0.2
## A watched teammate who has moved less than this between two looks stands still.
const STILL_PX: float = 1.0
## en-la-mala (harsh review 2026-12-12: the meter voice and the squall line could not be read under
## the sunstroke blur, while the prompt stayed sharp): the speech bubbles on screen stay clear of the
## blur, up to this many at once (the shader's array), each grown by CLEAR_PAD_PX for its outline.
const BLUR_CLEAR_MAX: int = 8
## el-aviso-primero: the HUD windows the blur leaves sharp as well: the crossing's strip and its line.
const SHARP_GROUP: StringName = &"hud_sharp_under_blur"
const CLEAR_PAD_PX: float = 1.0
## las-letras-en-su-sitio: a small loss from up here is no news: Ánimo at this or more does not bring its row.
const MORALE_FULL: float = 95.0
## las-letras-en-su-sitio: a row that has come stays this long, seconds of the reader's own time, so the window
## under the eye does not grow and shrink with every step.
const ROW_STAY_S: float = 8.0

## a-la-pelota: whether what a meter gains now is told by another sound (ToldGains, from the shell): then it is seen here
## and not heard.
var gains_told: Callable = func() -> bool: return false

var _meters: SurvivalMeters = null
# The recent rate of each bar's meter, by DataEnums.Meter.
var _trends: Dictionary[int, MeterTrend] = {}
# las-letras-en-su-sitio: how long each row that came has been on show, by DataEnums.Meter; none for one that was
# there from the start.
var _row_s: Dictionary[int, float] = {}
var _tuning: HurtCueTuning = HurtCues.tuning()
var _watches: Dictionary[int, MeterWatch] = {}
# The value each bar's meter had on the last frame, by DataEnums.Meter.
var _last: Dictionary[int, float] = {}
var _overlay: HurtOverlay = HurtOverlay.new()
var _brink: HurtOverlay = HurtOverlay.new()
var _brink_alpha: float = 0.0
var _brink_age_s: float = 0.0
## animo-tiers (ui-shell "Ánimo veil", "Ánimo mark"): the veil over the screen by the bound body's
## Ánimo tier, and its word on the Ánimo row's label. The row also shows while the body is seeing things.
var _veil: AnimoVeil = AnimoVeil.new()
## la-promesa (ui-shell "Promise mark"): the mark inside the Salud row's bar.
var _promise: PromiseMark = null
## en-la-mala: the rects the blur was last told to keep clear.
var _clear_rects: Array[Rect2] = []
var _flash_peak: float = 0.0
var _flash_age_s: float = 0.0
var _since_flash_start_s: float = INF
var _flashes_started: int = 0
# el-animo-se-oye: Ánimo fell at once this frame, and the tier last seen (-1 for none yet).
var _disheartened: bool = false
var _animo_tier: int = -1
var _draining: bool = false
var _since_drain_s: float = INF
# los-rincones: seconds of the listener's own time since the drain was last heard. con-el-corazon-en-la-boca: and since
# morale_up was, or another sound in its place.
var _drain_heard_s: float = INF
var _animo_up_s: float = INF
# con-el-corazon-en-la-boca: seconds until a drain that has begun is heard, below 0 with none to tell.
var _drain_due_s: float = -1.0
var _heart: HeartBeat = HeartBeat.new(_tuning)
## por-que-se-mueve: the words beside the rows; the key each row says and the arrow it says it for; how long
## each meter's arrow still speaks of a sudden change, which its own float told; how long the body on show has
## been still; and how long the Ánimo row has had nothing to show.
var _why: WhyTags = WhyTags.new()
# The words' text, held: each look asks for it, and a table nobody holds is read from the disk every time.
var _text: HudText = HudText.load_default()
var _why_keys: Dictionary[int, StringName] = {}
var _why_marks: Dictionary[int, MeterTrend.Mark] = {}
## How long ago a reason was last found for each row's word: an arrow remembers what has just ended for as
## long as its window, and so does its word, no more.
var _why_since_s: Dictionary[int, float] = {}
## al-despertar: what the rest just ended did to each meter.
var _bill: WakingBill = WakingBill.new()
var _dark_look: bool = false
var _sudden_s: Dictionary[int, float] = {}
var _look_left_s: float = 0.0
var _still_s: float = 0.0
# How long Sed has fallen faster than what this look knows explains: what is left is a poison or the sea water drunk.
var _salt_s: float = 0.0
# Where the body on show was at the last look: a client is not told what a teammate's hands do, only where
# they are.
var _last_place: Vector2 = Vector2.INF
var _morale_rested_s: float = INF
## que-se-vea-de-lejos: whether an open window stands over this one were its foot at `y` (RunHud's: the bench's list, a
## trade). Then its rows are in small letters, so none is hidden.
var foot_covered: Callable = func(_y: float) -> bool: return false
# The size of letters the rows are laid out for.
var _letters: Letra.Size = Letra.Size.NORMAL

@onready var _panel: PanelContainer = $Panel
@onready var _bars_box: VBoxContainer = $Panel/Bars
@onready var _blur: SunstrokeSight = $Blur
@onready var _sun_row: StatusRow = $Panel/Bars/Sunstroke
@onready var _bleeding_row: StatusRow = $Panel/Bars/Bleeding
## empapao: "Mojao", with the synced wetness as its bar.
@onready var _soaked_row: StatusRow = $Panel/Bars/Soaked
## la-aguaviva: "Picao" while a man o' war's sting burns (thirst drains faster).
@onready var _stung_row: StatusRow = $Panel/Bars/Stung
## cae-mal: "Envenenao" while bad food's poison drains health, "Quemao" while the guao's burn does.
@onready var _poisoned_row: StatusRow = $Panel/Bars/Poisoned
@onready var _burnt_row: StatusRow = $Panel/Bars/Burnt


## The meters this panel shows, or null (none bound, or their body is gone: the panel can outlive
## its player under the host-lost screen, and a freed object must never reach a typed parameter).
func shown() -> SurvivalMeters:
	return _meters if is_instance_valid(_meters) else null


func _ready() -> void:
	_panel.resized.connect(window_resized.emit)
	_brink.name = &"BrinkEdge"
	_brink.reach = _tuning.brink_edge_px
	add_child(_brink)
	move_child(_brink, _blur.get_index() + 1)
	add_child(_overlay)
	move_child(_overlay, _blur.get_index() + 1)
	add_child(_veil)
	move_child(_veil, _blur.get_index() + 1)
	_veil.row = bar_for(DataEnums.Meter.MORALE)
	add_child(_why)
	move_child(_why, _panel.get_index())
	_promise = PromiseMark.new()
	_promise.row = bar_for(DataEnums.Meter.HEALTH)
	_promise.bind(shown())
	# empapao: the row's drop is drawn from pixels (SoakLook), and its word is the water's blue.
	_soaked_row.icon.texture = SoakLook.icon()
	_soaked_row.word.add_theme_color_override(&"font_color", SoakLook.BLUE)
	# en-la-mala: Picao, Envenenao and Quemao get icons drawn the same way (StatusIcons).
	_stung_row.icon.texture = StatusIcons.sting()
	_poisoned_row.icon.texture = StatusIcons.poison()
	_burnt_row.icon.texture = StatusIcons.burn()
	# en-la-mala: this panel's own blur material, so the clear rects it sets are its own.
	_blur.material = (_blur.material as ShaderMaterial).duplicate() as ShaderMaterial
	AudioManager.sfx_played.connect(_on_heard)
	_dress()


func _process(delta: float) -> void:
	step(delta)


# Every row for the letters it has now, as close as a list's.
func _dress() -> void:
	_letters = letters()
	_bars_box.add_theme_constant_override(&"separation", int(Letra.LIST_ROW_PX[_letters] - Letra.ROW_PX[_letters]))
	for child: Node in _bars_box.get_children():
		child.call(&"dress", _letters)


## The size of its letters now: the player's, or small ones while a window would stand over its last rows.
func letters() -> Letra.Size:
	return Letra.Size.NORMAL if Letra.is_large() and foot_covered.call(_large_foot_px()) else Letra.size


## The window's place were its foot at `y`.
func window_down_to(y: float) -> Rect2:
	var place: Rect2 = _panel.get_global_rect()
	return Rect2(place.position, Vector2(place.size.x, y - place.position.y))


# Where the window's foot is with the rows of now in large letters.
func _large_foot_px() -> float:
	var rows: int = 0
	for child: Node in _bars_box.get_children():
		rows += int((child as Control).visible)
	var edges: float = _panel.get_theme_stylebox(&"panel").get_minimum_size().y
	return _panel.global_position.y + edges + rows * Letra.LIST_ROW_PX[Letra.Size.LARGE] + Letra.ROW_PX[Letra.Size.LARGE] - Letra.LIST_ROW_PX[Letra.Size.LARGE]


## Shows `meters` from now on and stops following the node bound before. With null the bars keep
## their last values and the blur is hidden.
func bind(meters: SurvivalMeters) -> void:
	_unbind()
	_forget()
	_meters = meters
	_trends.clear()
	_row_s.clear()
	_veil.bind(meters)
	if _promise != null:
		_promise.bind(meters)
	if meters == null:
		_blur.settle(false)
		_sun_row.set_active(false)
		_bleeding_row.set_active(false)
		_soaked_row.set_active(false)
		_stung_row.set_active(false)
		_poisoned_row.set_active(false)
		_burnt_row.set_active(false)
		for bar: MeterBar in bars():
			bar.show_trend(MeterTrend.Mark.NONE)
		return
	var whose := meters.get_parent() as PlayerBody
	for row: StatusRow in [_sun_row, _bleeding_row, _soaked_row, _stung_row, _poisoned_row, _burnt_row]:
		row.say_of(whose.is_woman() if whose != null else Habla.woman)
	for bar: MeterBar in bars():
		_trends[bar.meter] = MeterTrend.for_meter(bar.meter, meters.tuning)
		bar.show_trend(MeterTrend.Mark.NONE)
	meters.meter_changed.connect(_on_meter_changed)
	meters.sunstroke_changed.connect(_on_sunstroke_changed)
	meters.statuses_changed.connect(_on_statuses_changed)
	for bar: MeterBar in bars():
		bar.show_value(meters.value(bar.meter))
	_blur.settle(meters.sunstroke)
	_sun_row.set_active(meters.sunstroke)
	_bleeding_row.set_active(meters.has_status(DataEnums.Status.BLEEDING))
	_soaked_row.set_active(meters.has_status(DataEnums.Status.SOAKED))
	_stung_row.set_active(meters.has_status(DataEnums.Status.STUNG))
	_poisoned_row.set_active(meters.has_status(DataEnums.Status.POISON))
	_burnt_row.set_active(meters.has_status(DataEnums.Status.SUNBURN))
	for row: StatusRow in [_sun_row, _bleeding_row, _soaked_row, _stung_row, _poisoned_row, _burnt_row]:
		row.settle()
	_fill_status_rows()
	_refresh_rows()


## The recent rate of `meter` on the bound body, or null before a bind.
func trend_for(meter: DataEnums.Meter) -> MeterTrend:
	return _trends.get(meter)


## Whether `meter`'s row is on show now: Calor only above 0 or rising, Ánimo only under MORALE_REST
## or falling, every other row always.
func row_shown(meter: DataEnums.Meter) -> bool:
	var bar := bar_for(meter)
	if bar == null:
		return false
	if bar.visible and _row_s.get(meter, ROW_STAY_S) < ROW_STAY_S:
		return true
	var trend: MeterTrend = _trends.get(meter)
	match meter:
		DataEnums.Meter.HEAT:
			return bar.bar.value > MeterBar.EPSILON or (trend != null and trend.rising())
		DataEnums.Meter.MORALE:
			if not bar.visible and bar.bar.value >= MORALE_FULL and not _morale_marked():
				return false
			# animo-tiers: forced visions at a resting Ánimo still show the row, which names them.
			var seeing: bool = _meters != null and is_instance_valid(_meters) and _meters.hallucinating
			# luto: the row stays on show while a death holds Ánimo under its ceiling.
			var mourning: bool = _meters != null and is_instance_valid(_meters) and Luto.carries(_meters)
			# por-que-se-mueve: a fall too slow for an arrow (an oficio's manía at 100) is not shown until it is
			# under the rest mark, and a row on show does not leave while the meter still climbs. al-despertar: nor
			# while it says what a rest did to it.
			var sinks: bool = trend != null and (trend.mark() == MeterTrend.Mark.DOWN or trend.mark() == MeterTrend.Mark.DOWN_FAST)
			return bar.bar.value < MORALE_REST - MeterBar.EPSILON or sinks or seeing or mourning or _morale_rested_s < MORALE_LINGER_S or _bill.change_of(DataEnums.Meter.MORALE) != 0
	return true


# las-letras-en-su-sitio: whether something besides its value holds the Ánimo row on show: visions, a mourning, what
# a rest did to it, or what takes from it until somebody does something and is told beside it: a night alone in the
# dark, a friend who is down.
func _morale_marked() -> bool:
	return _bill.change_of(DataEnums.Meter.MORALE) != 0 or why_key(DataEnums.Meter.MORALE) in [MeterWhy.ALONE, MeterWhy.FALLEN] or (is_instance_valid(_meters) and (_meters.hallucinating or Luto.carries(_meters)))


## The rows on show, top to bottom.
func shown_bars() -> Array[MeterBar]:
	var rows: Array[MeterBar] = []
	for bar: MeterBar in bars():
		if bar.visible:
			rows.append(bar)
	return rows


## The rows, top to bottom.
func bars() -> Array[MeterBar]:
	var rows: Array[MeterBar] = []
	for child: Node in _bars_box.get_children():
		var bar := child as MeterBar
		if bar != null:
			rows.append(bar)
	return rows


## The row showing `meter`, or null.
func bar_for(meter: DataEnums.Meter) -> MeterBar:
	for bar: MeterBar in bars():
		if bar.meter == meter:
			return bar
	return null


func blurred() -> bool:
	return _blur.on


## One frame of the hit, drain and change cues: each bar's meter is sorted, the flash fades and the
## drain is timed. _process calls it; tests step it by hand.
func step(delta: float) -> void:
	if _letters != letters():
		_dress()
	var shown_meters: SurvivalMeters = _meters if _meters != null and is_instance_valid(_meters) else null
	var jumped: bool = false
	var cheered: bool = false
	for bar: MeterBar in bars():
		if shown_meters != null:
			var jump: bool = _sort(bar, shown_meters, delta)
			if bar.meter == DataEnums.Meter.MORALE:
				cheered = jump
			else:
				jumped = jumped or jump
			_step_trend(bar, shown_meters, delta)
			if bar.meter == DataEnums.Meter.HEALTH:
				bar.show_owed(shown_meters.health_owed)
		bar.step(delta)
	if (jumped or cheered) and not gains_told.call():
		_cue(&"use_done" if jumped else &"morale_up")
	_step_animo_cue(shown_meters, cheered, EarClock.s(delta))
	_step_drain_cue(shown_meters, EarClock.s(delta))
	_step_morale_rest(shown_meters, delta)
	_step_why(shown_meters, delta)
	_fill_status_rows()
	_veil.step(delta)
	# Whoever died sees straight again, as the haze and the veil go.
	if _blur.on and shown_meters != null and shown_meters.dead:
		_blur.turn(false)
	_blur.step(delta)
	_clear_bubbles()
	if _promise != null:
		_promise.step()
	for meter: int in _row_s:
		_row_s[meter] += EarClock.s(delta)
	_refresh_rows()
	_place_why(delta)
	_step_flash(delta)
	_since_drain_s += delta
	_drain_heard_s += EarClock.s(delta)
	if _draining and _since_drain_s >= _tuning.glow_linger_s:
		_draining = false
	_step_brink(shown_meters, delta)
	_step_heart(shown_meters, EarClock.s(delta))


## en-la-mala: the rects the blur keeps clear now, in the blur's own pixels (none while it is off).
func blur_clear_rects() -> Array[Rect2]:
	return _clear_rects.duplicate()


# en-la-mala: hands the blur the crossing's warning windows and the speech bubbles' plates as rects to leave sharp.
func _clear_bubbles() -> void:
	var material := _blur.material as ShaderMaterial
	if material == null:
		return
	var rects := PackedVector4Array()
	_clear_rects.clear()
	if _blur.visible and is_inside_tree():
		var to_blur: Transform2D = _blur.get_global_transform_with_canvas().affine_inverse()
		# el-aviso-primero: the crossing's strip and its warning line, before any bubble.
		for node: Node in get_tree().get_nodes_in_group(SHARP_GROUP):
			var window := node as Control
			if window == null or not window.is_visible_in_tree() or window.is_queued_for_deletion() or rects.size() >= BLUR_CLEAR_MAX:
				continue
			var sharp: Rect2 = (to_blur * (window.get_global_transform_with_canvas() * Rect2(Vector2.ZERO, window.size))).grow(CLEAR_PAD_PX)
			_clear_rects.append(sharp)
			rects.append(Vector4(sharp.position.x, sharp.position.y, sharp.size.x, sharp.size.y))
		for node: Node in get_tree().get_nodes_in_group(SpeechBubble.GROUP):
			var bubble := node as SpeechBubble
			if bubble == null or bubble.label == null or not bubble.is_visible_in_tree() or bubble.is_queued_for_deletion():
				continue
			if rects.size() >= BLUR_CLEAR_MAX:
				break
			var plate: Rect2 = (to_blur * bubble.screen_rect()).grow(CLEAR_PAD_PX)
			_clear_rects.append(plate)
			rects.append(Vector4(plate.position.x, plate.position.y, plate.size.x, plate.size.y))
	var count: int = rects.size()
	while rects.size() < BLUR_CLEAR_MAX:
		rects.append(Vector4.ZERO)
	material.set_shader_parameter(&"clear_rects", rects)
	material.set_shader_parameter(&"clear_count", count)


## The edge flash's alpha now (0 when none shows).
func flash_strength() -> float:
	return _overlay.strength()


## How many edge flashes have started since this HUD was made.
func flashes_started() -> int:
	return _flashes_started


func hurt_overlay() -> HurtOverlay:
	return _overlay


## en-un-hilo: the edge that stays while Salud is nearly gone.
func brink_overlay() -> HurtOverlay:
	return _brink


## la-promesa: the mark inside the Salud row's bar.
func promise_mark() -> PromiseMark:
	return _promise


## animo-tiers: the veil over the screen, which also sets the Ánimo row's mark.
func animo_veil() -> AnimoVeil:
	return _veil


## por-que-se-mueve: the words beside the rows.
func why_tags() -> WhyTags:
	return _why


## The red "Sangrando" word under the bars, shown while the player bleeds (status-sync): the
## bleeding row's word.
func bleeding_tag() -> Label:
	return _bleeding_row.word


## The status row for `key` (&"sunstroke", &"bleeding", &"soaked", &"stung", &"poisoned" or &"burnt"),
## or null.
func status_row(key: StringName) -> StatusRow:
	for row: StatusRow in [_sun_row, _bleeding_row, _soaked_row, _stung_row, _poisoned_row, _burnt_row]:
		if row.key == key:
			return row
	return null


## cuenta-regresiva: a status row's fill for `left_s` seconds left of `span_s`: full with no time to count
## (none synced yet, or a status that lasts until cured), else the share left.
static func time_fill(left_s: float, span_s: float) -> float:
	if left_s <= 0.0 or span_s <= 0.0:
		return 1.0
	return clampf(left_s / span_s, 0.0, 1.0)


## Where the bars panel sits on screen, in HUD coordinates.
func panel_rect() -> Rect2:
	return _panel.get_rect()


func _unbind() -> void:
	if _meters != null and is_instance_valid(_meters):
		if _meters.meter_changed.is_connected(_on_meter_changed):
			_meters.meter_changed.disconnect(_on_meter_changed)
		if _meters.sunstroke_changed.is_connected(_on_sunstroke_changed):
			_meters.sunstroke_changed.disconnect(_on_sunstroke_changed)
		if _meters.statuses_changed.is_connected(_on_statuses_changed):
			_meters.statuses_changed.disconnect(_on_statuses_changed)
	_meters = null


# Feeds `bar`'s trend this frame's value and shows its mark; a dead body has no trend.
func _step_trend(bar: MeterBar, meters: SurvivalMeters, delta: float) -> void:
	var trend: MeterTrend = _trends.get(bar.meter)
	if trend == null:
		return
	if meters.dead:
		trend.reset()
	else:
		trend.observe(meters.value(bar.meter), delta)
	bar.show_trend(trend.mark())


# por-que-se-mueve: how long the Ánimo row has had nothing to show: it moves (either way) or is low, or it rests.
func _step_morale_rest(meters: SurvivalMeters, delta: float) -> void:
	var trend: MeterTrend = _trends.get(DataEnums.Meter.MORALE)
	if meters == null or trend == null:
		return
	var climbing: bool = bar_for(DataEnums.Meter.MORALE).visible and trend.rising()
	if meters.morale < MORALE_REST or trend.mark() != MeterTrend.Mark.NONE or climbing:
		_morale_rested_s = 0.0
	else:
		_morale_rested_s += delta


# por-que-se-mueve: every WHY_LOOK_S the body on show is looked at, and each row says the word MeterWhy has
# for its arrow. A sudden change moves the arrow for as long as the trend remembers it, and its float has
# told it already: no word for it. While an arrow stays, so does its word, though its cause has just ended.
func _step_why(meters: SurvivalMeters, delta: float) -> void:
	for meter: int in _sudden_s:
		_sudden_s[meter] = maxf(_sudden_s[meter] - delta, 0.0)
	# What a rest did is said for its seconds, and not to nobody: under a note they do not run.
	var unread: bool = bars().any(func(bar: MeterBar) -> bool: return _why.is_waiting(bar.meter) and _bill.change_of(bar.meter) != 0)
	_bill.step(meters.get_parent() as PlayerBody if meters != null else null, meters, EarClock.s(delta), _dark_look, unread)
	_look_left_s -= delta
	if _look_left_s > 0.0:
		return
	# What really went by since the last look: a slow frame, or a phone's thirty pictures a second, makes it longer.
	var went_s: float = WHY_LOOK_S - _look_left_s
	_look_left_s = WHY_LOOK_S
	var body: PlayerBody = meters.get_parent() as PlayerBody if meters != null else null
	if meters == null:
		return
	var look := MeterWhy.of(meters, body)
	_dark_look = look.alone_in_the_dark()
	# a-solas: whoever is alone in the run rests thirstier, and somebody may join it at any time.
	if look.context != null and _trends.has(DataEnums.Meter.THIRST):
		_trends[DataEnums.Meter.THIRST].pace_thirst(meters.tuning, look.context.lone)
	if look.context != null and body.net != null and body.net.role == PlayerNet.Role.REMOTE:
		look.context.still = look.context.still and body.global_position.distance_to(_last_place) < STILL_PX
		_last_place = body.global_position
	# As the host counts it (SurvivalMeters._breathe): hands at a job start the wait for the breath again.
	_still_s = _still_s + went_s if look.context != null and look.context.still and not look.working else 0.0
	var locale: String = CoopSession.locale_of(CoopSession.of(body)) if body != null else Habla.locale
	for bar: MeterBar in bars():
		var trend: MeterTrend = _trends.get(bar.meter)
		var mark: MeterTrend.Mark = trend.mark() if trend != null else MeterTrend.Mark.NONE
		var key: StringName = &""
		if float(_sudden_s.get(bar.meter, 0.0)) <= 0.0:
			key = _settled(bar.meter, look.reason(bar.meter, mark, trend.rate() if trend != null else 0.0, _still_s), went_s)
			_why_since_s[bar.meter] = 0.0 if key != &"" else float(_why_since_s.get(bar.meter, INF)) + went_s
			if key == &"" and mark != MeterTrend.Mark.NONE and _why_marks.get(bar.meter) == mark and _why_since_s[bar.meter] <= MeterTrend.WINDOW_S + WHY_LOOK_S and not (meters.dead or meters.downed or meters.last_stand):
				key = _why_keys.get(bar.meter, &"")
		_why_keys[bar.meter] = key
		_why_marks[bar.meter] = mark
		var woke: String = _bill.text_of(bar.meter, _text, locale)
		if not woke.is_empty():
			var up: bool = _bill.change_of(bar.meter) > 0
			_why.say(bar.meter, woke, bar.trend_mark.color_of(MeterTrend.Mark.UP if up else MeterTrend.Mark.DOWN))
			continue
		var advice: bool = MeterWhy.ADVICE.has(key)
		_why.say(bar.meter, MeterWhy.word(key, locale), HudStyle.CREAM if advice else bar.trend_mark.color_of(mark), advice)


# `key`, but for the salt and a poison, which are what is left when nothing else explains how Sed falls: said only
# once that has gone on for longer than the rate remembers, or they would be said of whoever has just left the sun, a
# job or the sea.
func _settled(meter: DataEnums.Meter, key: StringName, went_s: float) -> StringName:
	if meter != DataEnums.Meter.THIRST:
		return key
	var unexplained: bool = key == MeterWhy.SALT or key == MeterWhy.POISON
	_salt_s = _salt_s + went_s if unexplained else 0.0
	return &"" if unexplained and _salt_s <= MeterTrend.WINDOW_S + WHY_LOOK_S else key


# Each word on its row's line, out of the window's right edge.
func _place_why(delta: float) -> void:
	_why.step(delta)
	var rows: Dictionary[int, Rect2] = {}
	var right: float = _panel.position.x + _panel.size.x
	for bar: MeterBar in shown_bars():
		rows[bar.meter] = Rect2(right, _panel.position.y + _bars_box.position.y + bar.position.y, 0.0, bar.size.y)
	_why.place(rows, _letters)


## The key of the word row `meter` says now (MeterWhy), or "".
func why_key(meter: DataEnums.Meter) -> StringName:
	return _why_keys.get(meter, &"")


# Hides the rows at rest, shows the ones that are not, and keeps the window as small as its rows.
func _refresh_rows() -> void:
	for bar: MeterBar in bars():
		var shown: bool = row_shown(bar.meter)
		if bar.visible != shown:
			bar.visible = shown
			_row_s[bar.meter] = 0.0
	if _panel.size != _panel.get_combined_minimum_size():
		_panel.reset_size()


# Sorts `bar`'s meter this frame and hands the change on; returns whether it jumped.
func _sort(bar: MeterBar, meters: SurvivalMeters, delta: float) -> bool:
	var watch: MeterWatch = _watches.get(bar.meter)
	if watch == null:
		watch = MeterWatch.of_health() if bar.meter == DataEnums.Meter.HEALTH else MeterWatch.new(_tuning.change_margin, _tuning.steady_forget_s)
		_watches[bar.meter] = watch
	var value: float = meters.value(bar.meter)
	var old: float = _last.get(bar.meter, value)
	_last[bar.meter] = value
	var change: MeterWatch.Change = MeterWatch.sort_health(watch, meters, delta) if bar.meter == DataEnums.Meter.HEALTH else watch.observe(value, meters.dead, delta)
	if change == MeterWatch.Change.NONE:
		return false
	bar.show_change(old, value, change)
	if change == MeterWatch.Change.JUMP or change == MeterWatch.Change.HIT:
		_sudden_s[bar.meter] = MeterTrend.WINDOW_S
	if bar.meter == DataEnums.Meter.HEALTH:
		if change == MeterWatch.Change.HIT:
			_on_hit(-watch.last_change)
		elif change == MeterWatch.Change.DRAIN:
			_heart.lost(old - value)
			_on_drain()
	elif bar.meter == DataEnums.Meter.MORALE and change == MeterWatch.Change.HIT:
		_disheartened = true
	return change == MeterWatch.Change.JUMP


# el-animo-se-oye: Ánimo lost at once, or a slow fall that has just reached a lower tier, sounds once.
# The first tier seen of a body only sets where it starts. con-el-corazon-en-la-boca: a slow climb that has just reached a
# better one sounds too, unless it `jumped`, which is told already.
func _step_animo_cue(meters: SurvivalMeters, jumped: bool, delta: float) -> void:
	var tier: int = meters.animo_tier if meters != null else -1
	var dead: bool = meters == null or meters.dead
	_animo_up_s = 0.0 if jumped else _animo_up_s + delta
	if not dead and (_disheartened or (_animo_tier >= 0 and tier > _animo_tier)):
		_cue(&"morale_down")
	elif _on_their_feet(meters) and tier < _animo_tier and _animo_up_s >= _tuning.animo_up_gap_s:
		_animo_up_s = 0.0
		_cue(&"morale_up")
	_disheartened = false
	_animo_tier = -1 if dead else tier


# A health hit of `amount`: a flash scaled by the share of Salud lost, from a floor, unless one
# started too recently (then it only rises), and the hit sound.
func _on_hit(amount: float) -> void:
	_cue(&"hurt_big" if amount >= _tuning.big_hit - MeterBar.EPSILON else &"hurt_hit")
	if HurtCues.reduce_flashes:
		return
	var strength: float = lerpf(_tuning.flash_floor, 1.0, clampf(amount / _tuning.big_hit, 0.0, 1.0))
	if _since_flash_start_s >= _tuning.flash_min_gap_s:
		_flashes_started += 1
		_since_flash_start_s = 0.0
		_flash_peak = strength
	else:
		_flash_peak = maxf(_flash_now(), strength)
	_flash_age_s = 0.0


func _on_drain() -> void:
	_since_drain_s = 0.0
	if not _draining:
		_draining = true
		if _drain_heard_s >= _tuning.drain_sound_gap_s:
			# Not on top of a beat; and a heart that beat for a life running out may take this up, which it knows once it
			# has seen the pace.
			_drain_due_s = MeterTrend.WINDOW_S if _heart.dying_ago_s < _tuning.drain_sound_gap_s else maxf(_tuning.heart_after_s - _heart.beat_ago_s, 0.0)


# con-el-corazon-en-la-boca: a drain that began is told once, by its cue or by the heart, which is the same sound. One that
# is over before its turn, or whose player has fallen by then, is no news.
func _step_drain_cue(meters: SurvivalMeters, delta: float) -> void:
	if not _draining or (_drain_due_s > 0.0 and not _on_their_feet(meters)):
		_drain_due_s = -1.0
	if _drain_due_s < 0.0:
		return
	_drain_due_s = maxf(_drain_due_s - delta, 0.0)
	if _drain_due_s <= 0.0 and not _heart.ends_soon:
		_drain_due_s = -1.0
		_drain_heard_s = 0.0
		_cue(&"hurt_drain")


# The flash's strength now, 0 to 1, before the alpha.
func _flash_now() -> float:
	if _flash_peak <= 0.0:
		return 0.0
	return _flash_peak * clampf(1.0 - _flash_age_s / _tuning.flash_s, 0.0, 1.0)


func _step_flash(delta: float) -> void:
	_since_flash_start_s += delta
	var now: float = _flash_now() if not HurtCues.reduce_flashes else 0.0
	_overlay.show_strength(now * _tuning.flash_alpha)
	if _flash_peak > 0.0:
		_flash_age_s += delta
		if _flash_age_s >= _tuning.flash_s - MeterBar.EPSILON:
			_flash_peak = 0.0


# en-un-hilo: the edge's alpha follows how little Salud is left, and breathes unless flashes are reduced.
func _step_brink(meters: SurvivalMeters, delta: float) -> void:
	var from: float = _tuning.brink_drain_at if _draining else _tuning.brink_at
	var want: float = 0.0
	if meters != null and not meters.dead and meters.health <= from:
		want = lerpf(_tuning.brink_alpha.y, _tuning.brink_alpha.x, clampf(meters.health / from, 0.0, 1.0))
	_brink_alpha = move_toward(_brink_alpha, want, _tuning.brink_rate * delta)
	# con-el-corazon-en-la-boca: in the player's own seconds, as the heart that beats with it: a night that goes by
	# several times as fast does not make it pant.
	_brink_age_s = _brink_age_s + EarClock.s(delta) if _brink_alpha > 0.0 else 0.0
	var breath: float = 0.0
	if not HurtCues.reduce_flashes and _tuning.brink_breath_s > 0.0:
		breath = _tuning.brink_breath * (0.5 - 0.5 * cos(TAU * _brink_age_s / _tuning.brink_breath_s))
	_brink.show_strength(_brink_alpha * (1.0 - breath))


# con-el-corazon-en-la-boca: the heart, by the edge as it is with nothing turned down: "Reducir destellos" is for the eyes.
func _step_heart(meters: SurvivalMeters, delta: float) -> void:
	if meters == null:
		return
	var db: float = _heart.step(meters.health, _on_their_feet(meters), _draining, _brink_age_s, delta)
	if db == HeartBeat.SILENT:
		return
	if _heart.ends_soon:
		# It is the drain that is heard.
		_drain_due_s = -1.0
	AudioManager.play_sfx_at(_tuning.heart_id, db)
	hurt_cued.emit(_tuning.heart_id)
	heart_beat.emit(db)


static func _on_their_feet(meters: SurvivalMeters) -> bool:
	return meters != null and not meters.dead and not meters.downed and not meters.last_stand


# The heart lets the other alarms of the body speak (AlarmSounds, RunSounds).
func _on_heard(id: StringName) -> void:
	if _tuning.heart_waits_for.has(id):
		_heart.hush()


func _cue(id: StringName) -> void:
	_heart.hush()
	AudioManager.play_sfx(id)
	hurt_cued.emit(id)


# Forgets the body shown: no change carries over to the next one.
func _forget() -> void:
	for watch: MeterWatch in _watches.values():
		watch.reset()
	_last.clear()
	for bar: MeterBar in bars():
		bar.clear_change()
	_flash_peak = 0.0
	_since_flash_start_s = INF
	_draining = false
	_since_drain_s = INF
	_drain_heard_s = INF
	_drain_due_s = -1.0
	_disheartened = false
	_animo_tier = -1
	_animo_up_s = INF
	_heart.reset()
	_brink_alpha = 0.0
	_why.clear()
	_bill.reset()
	_why_keys.clear()
	_why_marks.clear()
	_sudden_s.clear()
	_look_left_s = 0.0
	_still_s = 0.0
	_salt_s = 0.0
	_last_place = Vector2.INF
	_why_since_s.clear()
	_morale_rested_s = INF
	if _overlay.is_inside_tree():
		_overlay.show_strength(0.0)
		_brink.show_strength(0.0)


func _on_meter_changed(meter: DataEnums.Meter, new_value: float) -> void:
	var bar := bar_for(meter)
	if bar != null:
		bar.show_value(new_value)
		# A row at rest comes back the moment its meter moves off its rest.
		if bar.visible != row_shown(meter):
			_refresh_rows()


func _on_sunstroke_changed(active: bool) -> void:
	_blur.turn(active)
	_sun_row.set_active(active)
	_fill_status_rows()


func _on_statuses_changed(_flags: int) -> void:
	_bleeding_row.set_active(_meters != null and _meters.has_status(DataEnums.Status.BLEEDING))
	_soaked_row.set_active(_meters != null and _meters.has_status(DataEnums.Status.SOAKED))
	_stung_row.set_active(_meters != null and _meters.has_status(DataEnums.Status.STUNG))
	_poisoned_row.set_active(_meters != null and _meters.has_status(DataEnums.Status.POISON))
	_burnt_row.set_active(_meters != null and _meters.has_status(DataEnums.Status.SUNBURN))
	_fill_status_rows()


# The status rows' time bars: the sunstroke's cooling from sunstroke_at down to sunstroke_ends_below,
# and the bleeding's and the burn's synced time left.
func _fill_status_rows() -> void:
	if _meters == null or not is_instance_valid(_meters):
		return
	var tuning: SurvivalTuning = _meters.tuning
	var span: float = tuning.sunstroke_at - tuning.sunstroke_ends_below
	_sun_row.show_fill((_meters.heat - tuning.sunstroke_ends_below) / span if span > 0.0 else 0.0)
	_bleeding_row.show_fill(_meters.bleeding_left_s / tuning.bleeding_s if tuning.bleeding_s > 0.0 else 0.0)
	_soaked_row.show_fill(_meters.wetness_ratio())
	# cuenta-regresiva: the sting's synced time left over its tuned time, and the poison's over the time its
	# last dose left. A status on with no time (until cured) keeps a full bar.
	_stung_row.show_fill(time_fill(_meters.stung_left_s, tuning.stung_s))
	_poisoned_row.show_fill(time_fill(_meters.poison_left_s, _meters.poison_span_s))
	# quemao: the burn's synced time left over a day of sun burn (a guao burn shows its short time).
	_burnt_row.show_fill(clampf(_meters.burn_left_s / tuning.sunburn_s, 0.0, 1.0) if tuning.sunburn_s > 0.0 else 1.0)
