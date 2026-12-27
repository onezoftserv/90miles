class_name CreatureMood
extends Node2D
## What a creature's mood looks like on every peer (the `Mood` child of creature.tscn, in
## `art_view`): drawing only, read from the synced creature and never written to it.
## - noisy-nests: the step its stir meter stands at (`Creature.stir_level`): a rustle (shaking
##   marks beside it), alert (a yellow mark over it), swarm (two red marks, blinking).
## - sueno-acumulado: asleep (`Creature.asleep`): three rising Z.
## - perro-flaco: a bark (`Creature.voice_serial` grew): rings and a "¡JAU!" toward where it faces;
##   hungry (its brain's HUNGRY state): three grey dots.
## - A creature with no sprite frames and a `drawn_shape` is drawn here from simple shapes (the two
##   dogs, the hutía, the gull colony) until it has art; a sleeping one lies flat.
## It plays the stir sounds of its StirData for a creature on this peer's screen.

const HEAD_Y: float = -16.0
const OUTLINE: Color = Color(0.13333334, 0.1254902, 0.20392157)
const RUSTLE: Color = Color(0.9, 0.85, 0.7)
const ALERT: Color = Color(0.9843137, 0.9490196, 0.21176471)
const SWARM: Color = Color(0.85, 0.2, 0.2)
const SLEEP: Color = Color(0.79607843, 0.85882353, 0.98823529)
const HUNGRY: Color = Color(0.6, 0.6, 0.65)
const BLINK_S: float = 0.2
## Seconds a bark stays drawn.
const BARK_S: float = 0.7
const BARK_TEXT: String = "¡JAU!"
## lo-chiquito: how tall the word's plate is, and how far it rises as it fades out of hearing.
const BARK_PLATE_PX: float = 11.0
const BARK_RISE_PX: float = 3.0
const HUNGRY_STATE: StringName = &"hungry"
const HEAR_PX: Vector2 = Vector2(320.0, 180.0)
const DOG: Color = Color(0.72, 0.56, 0.36)
const DOG_DARK: Color = Color(0.42, 0.3, 0.2)
const TIED_DOG: Color = Color(0.3, 0.27, 0.25)
const TIED_DOG_DARK: Color = Color(0.16, 0.14, 0.14)
const ROPE: Color = Color(0.85, 0.75, 0.5)
const HUTIA: Color = Color(0.45, 0.33, 0.24)
const HUTIA_DARK: Color = Color(0.27, 0.19, 0.14)
const TWIG: Color = Color(0.4, 0.22, 0.19)
const GULL: Color = Color(0.95, 0.95, 0.95)
const GULL_WING: Color = Color(0.6, 0.62, 0.68)
const BEAK: Color = Color(0.95, 0.7, 0.2)
## la-morena: the eel's skin, its spots, and the bubbles over its hole.
const EEL: Color = Color(0.36, 0.42, 0.2)
const EEL_SPOT: Color = Color(0.82, 0.78, 0.45)
const BUBBLE: Color = Color(0.86, 0.95, 1.0, 0.85)
## la-aguaviva: the float, its crest and its threads.
const FLOAT: Color = Color(0.55, 0.75, 0.98, 0.9)
const CREST: Color = Color(0.78, 0.5, 0.92)
const THREAD: Color = Color(0.55, 0.35, 0.85, 0.8)
const BOB_S: float = 1.6
## las-picuas: a slim silver fish with a dark back and a streak behind it while it darts.
const PICUA: Color = Color(0.82, 0.86, 0.9)
const PICUA_BACK: Color = Color(0.35, 0.42, 0.5)
const STREAK: Color = Color(0.9, 0.95, 1.0, 0.5)
## la-morena: seconds one bubble takes to rise, and how many rise at once.
const BUBBLE_S: float = 1.4
const BUBBLES: int = 3

## What is drawn now (tests read these).
var level: int = 0
var sleeping: bool = false
var hungry: bool = false
var shape: StringName = &""
## Seconds of the last bark still drawn, and how many barks and stir sounds this peer has shown.
var bark_left_s: float = 0.0
var barks_shown: int = 0
var sounds_played: int = 0

var _clock_s: float = 0.0
var _serial: int = -1
var _facing_left: bool = false
# telefono-humilde: whether the last picture had anything of it: nothing after nothing is not drawn again.
var _drew: bool = false


func _ready() -> void:
	process_priority = 2


func _process(delta: float) -> void:
	step(delta)


## Reads the creature as it is now, `delta` seconds after the last step, and redraws.
func step(delta: float) -> void:
	var creature := get_parent() as Creature
	if creature == null or creature.data == null:
		return
	position = CreatureLook.offset_of(creature)
	var data: CreatureData = creature.data
	var plain: bool = data.stir == null and data.drawn_shape.is_empty() and not creature.asleep and creature.voice_serial == 0 and _serial <= 0
	_clock_s += delta
	var now: int = clampi(creature.stir_level, 0, 3)
	if now > level:
		_play(creature, now)
	level = now
	sleeping = creature.asleep
	shape = data.drawn_shape if data.sprite_frames == null else &""
	hungry = CreatureTell.state_of(creature) == HUNGRY_STATE
	if absf(creature.facing.x) > 0.01:
		_facing_left = creature.facing.x < 0.0
	else:
		_facing_left = CreatureLook.is_left(creature)
	if _serial < 0:
		_serial = creature.voice_serial
	elif creature.voice_serial != _serial:
		_serial = creature.voice_serial
		bark_left_s = BARK_S
		barks_shown += 1
	bark_left_s = maxf(bark_left_s - delta, 0.0)
	var draws: bool = (not plain or level > 0) and (not shape.is_empty() or sleeping or level > 0 or bark_left_s > 0.0 or hungry)
	if draws or _drew:
		queue_redraw()
	_drew = draws


func _draw() -> void:
	if not shape.is_empty():
		_draw_shape()
	var top := Vector2(0.0, HEAD_Y)
	if sleeping:
		_draw_sleep(top)
	elif level == 1:
		_draw_rustle()
	elif level == 2:
		_mark(top, ALERT)
	elif level >= 3:
		var colour: Color = Color.WHITE if not HurtCues.reduce_flashes and fmod(_clock_s, BLINK_S * 2.0) < BLINK_S else SWARM
		_mark(top + Vector2(-3.0, 0.0), colour)
		_mark(top + Vector2(3.0, 0.0), colour)
	if bark_left_s > 0.0:
		_draw_bark()
	elif hungry and not sleeping:
		for index: int in 3:
			var at := top + Vector2((index - 1) * CreatureTell.DOT_GAP_PX, 0.0) - CreatureTell.DOT_SIZE * 0.5
			draw_rect(Rect2(at, CreatureTell.DOT_SIZE), OUTLINE)
			draw_rect(Rect2(at + Vector2.ONE, CreatureTell.DOT_SIZE - Vector2(2.0, 2.0)), HUNGRY)


# An exclamation mark: a bar and a dot, outlined (que-se-vea-de-lejos: the windup's own).
func _mark(at: Vector2, colour: Color) -> void:
	CreatureTell.draw_exclamation(self, at + Vector2(0.0, 2.0), OUTLINE, colour)


# Short marks shaking on both sides: something moves in there.
func _draw_rustle() -> void:
	var shake: float = 1.0 if fmod(_clock_s, 0.3) < 0.15 else -1.0
	for side: float in [-1.0, 1.0]:
		var at := Vector2(side * 9.0, -6.0 + shake * side)
		# que-se-vea-de-lejos: in the outline of every other mark; cream alone was lost on the sand.
		for ink: Color in [OUTLINE, RUSTLE]:
			var wide: float = CreatureTell.STROKE_LINE_PX if ink == OUTLINE else CreatureTell.STROKE_PX
			draw_line(at, at + Vector2(side * 4.0, -2.0), ink, wide)
			draw_line(at + Vector2(0.0, 4.0), at + Vector2(side * 4.0, 4.0), ink, wide)


# Three Z rising and growing.
func _draw_sleep(top: Vector2) -> void:
	var rise: float = fmod(_clock_s, 1.5) / 1.5 * 3.0
	for index: int in 3:
		var size: float = 2.0 + index
		var at := top + Vector2(2.0 + index * 4.0, -index * 4.0 - rise)
		var points := PackedVector2Array([at, at + Vector2(size, 0.0), at + Vector2(0.0, size), at + Vector2(size, size)])
		draw_polyline(points, OUTLINE, 3.0)
		draw_polyline(points, SLEEP, 1.0)


# Rings going out toward where it faces, and the word.
func _draw_bark() -> void:
	var side: float = -1.0 if _facing_left else 1.0
	var grown: float = 1.0 - bark_left_s / BARK_S
	var mouth := Vector2(side * 8.0, -8.0)
	for index: int in 2:
		var radius: float = 3.0 + index * 4.0 + grown * 3.0
		var from: float = -0.7 if side > 0.0 else PI - 0.7
		draw_arc(mouth, radius, from, from + 1.4, 6, OUTLINE, CreatureTell.STROKE_LINE_PX)
		draw_arc(mouth, radius, from, from + 1.4, 6, ALERT, CreatureTell.STROKE_PX)
	# lo-chiquito: the word in the game's own letters on a dark plate, so it reads on sand and on grass.
	var plate: Rect2 = bark_plate(Habla.t(BARK_TEXT))
	plate.position.y -= roundf(grown * BARK_RISE_PX)
	draw_rect(plate.grow_individual(-1.0, 0.0, -1.0, 0.0), OUTLINE)
	draw_rect(plate.grow_individual(0.0, -1.0, 0.0, -1.0), OUTLINE)
	draw_string(Letra.font(), Vector2(plate.position.x + 3.0, Letra.base_y(plate)), Habla.t(BARK_TEXT), HORIZONTAL_ALIGNMENT_LEFT, -1.0, Letra.font_px(), ALERT)


## lo-chiquito: the plate `word` is barked on, over the creature's head and about its middle.
static func bark_plate(word: String) -> Rect2:
	var wide: float = Letra.width_px(word) + 5.0
	var tall: float = BARK_PLATE_PX + Letra.row_px() - Letra.ROW_PX[Letra.Size.NORMAL]
	return Rect2(-roundf(wide * 0.5), HEAD_Y - 6.0 - tall, wide, tall)


func _draw_shape() -> void:
	match shape:
		&"dog":
			_draw_dog(DOG, DOG_DARK, false)
		&"tied_dog":
			_draw_dog(TIED_DOG, TIED_DOG_DARK, true)
		&"hutia":
			_draw_hutia()
		&"gull_colony":
			_draw_colony()
		&"morena":
			_draw_morena()
		&"aguaviva":
			_draw_aguaviva()
		&"picua":
			_draw_picua()


# A thin dog in side view, feet on the creature's position; lying flat when asleep.
func _draw_dog(coat: Color, dark: Color, tied: bool) -> void:
	var side: float = -1.0 if _facing_left else 1.0
	if tied:
		draw_rect(Rect2(-side * 12.0 - 1.0, -6.0, 2.0, 6.0), TWIG)
		draw_line(Vector2(-side * 12.0, -5.0), Vector2(-side * 3.0, -7.0), ROPE, 1.0)
	var low: float = 3.0 if sleeping else 0.0
	_box(Rect2(-6.0, -9.0 + low, 12.0, 4.0), coat)
	if not sleeping:
		for x: float in [-5.0, -3.0, 3.0, 5.0]:
			draw_rect(Rect2(x - 0.5, -5.0, 1.0, 5.0), dark)
	_box(Rect2(side * 6.0 - 2.0, -12.0 + low * 1.5, 4.0, 4.0), coat)
	draw_rect(Rect2(side * 8.0 - 1.0, -10.0 + low * 1.5, 2.0, 1.0), dark)
	draw_rect(Rect2(side * 5.0 - 0.5, -13.0 + low * 1.5, 1.0, 2.0), dark)
	var wag: float = 1.0 if level >= 2 and fmod(_clock_s, 0.2) < 0.1 else 0.0
	draw_line(Vector2(-side * 6.0, -8.0 + low), Vector2(-side * 9.0, -11.0 + low + wag), dark, 1.0)


# A round brown rodent with a short tail.
func _draw_hutia() -> void:
	var side: float = -1.0 if _facing_left else 1.0
	_box(Rect2(-5.0, -6.0, 10.0, 6.0), HUTIA)
	_box(Rect2(side * 4.0 - 2.0, -7.0, 4.0, 4.0), HUTIA)
	draw_rect(Rect2(side * 5.0, -6.0, 1.0, 1.0), OUTLINE)
	draw_rect(Rect2(side * 3.0 - 0.5, -8.0, 1.0, 1.0), HUTIA_DARK)
	draw_line(Vector2(-side * 5.0, -2.0), Vector2(-side * 8.0, -1.0), HUTIA_DARK, 1.0)


# la-morena: bubbles rising over its hole while it hides; its spotted head out of the water as it
# rises (growing with the windup) and while it sinks back.
func _draw_morena() -> void:
	var creature := get_parent() as Creature
	var state: StringName = CreatureTell.state_of(creature) if creature != null else &""
	for index: int in BUBBLES:
		var t: float = fmod(_clock_s / BUBBLE_S + float(index) / BUBBLES, 1.0)
		var at := Vector2((index - 1) * 2.5, -1.0 - t * 6.0)
		var colour := BUBBLE
		colour.a *= 1.0 - t
		draw_rect(Rect2(at - Vector2(0.5, 0.5), Vector2(1.0, 1.0)), colour)
	if state == &"hidden" or state.is_empty():
		return
	var out: float = 1.0
	if state == &"rise" and creature != null:
		out = clampf(creature.windup, 0.15, 1.0)
	var side: float = -1.0 if _facing_left else 1.0
	var height: float = 3.0 + 7.0 * out
	_box(Rect2(-2.0, -height, 4.0, height), EEL)
	_box(Rect2(-2.0 + side * 1.0, -height - 2.0, 5.0, 3.0), EEL)
	draw_rect(Rect2(side * 2.0, -height - 1.0, 1.0, 1.0), OUTLINE)
	draw_rect(Rect2(-1.0, -height * 0.6, 1.0, 1.0), EEL_SPOT)
	draw_rect(Rect2(0.0, -height * 0.3, 1.0, 1.0), EEL_SPOT)


# A blue float with a pink crest bobbing on the water, its threads trailing under it; drawn in
# short while it rests after a sting.
func _draw_aguaviva() -> void:
	var creature := get_parent() as Creature
	var resting: bool = creature != null and CreatureTell.state_of(creature) == &"rest"
	var bob: float = sin(_clock_s / BOB_S * TAU) * 1.0
	var length: float = 3.0 if resting else 7.0
	for index: int in 3:
		var x: float = -3.0 + index * 3.0
		var sway: float = sin(_clock_s * 2.0 + index) * 1.0
		draw_line(Vector2(x, -2.0 + bob), Vector2(x + sway, -2.0 + bob + length), THREAD, 1.0)
	_box(Rect2(-4.0, -6.0 + bob, 8.0, 4.0), FLOAT)
	draw_rect(Rect2(-2.0, -7.0 + bob, 5.0, 1.0), CREST)


# A slim silver fish seen from above the water, head towards where it faces; a streak behind it
# while it darts.
func _draw_picua() -> void:
	var creature := get_parent() as Creature
	var state: StringName = CreatureTell.state_of(creature) if creature != null else &""
	var side: float = -1.0 if _facing_left else 1.0
	if state == &"dart":
		draw_line(Vector2(-side * 4.0, -3.0), Vector2(-side * 9.0, -3.0), STREAK, 1.0)
	_box(Rect2(-4.0, -4.0, 8.0, 2.0), PICUA)
	draw_rect(Rect2(-4.0, -4.0, 8.0, 1.0), PICUA_BACK)
	draw_rect(Rect2(-side * 5.0 - 0.5, -5.0, 1.0, 4.0), PICUA_BACK)
	draw_rect(Rect2(side * 3.0 - 0.5, -3.5, 1.0, 1.0), OUTLINE)


# A ring of twigs with three gulls sitting on it; they stand up as it stirs.
func _draw_colony() -> void:
	_box(Rect2(-9.0, -3.0, 18.0, 4.0), TWIG)
	var up: float = 2.0 if level >= 2 else 0.0
	for x: float in [-6.0, 0.0, 6.0]:
		var at := Vector2(x, -4.0 - up)
		_box(Rect2(at.x - 2.0, at.y - 2.0, 4.0, 3.0 + up), GULL)
		draw_rect(Rect2(at.x - 2.0, at.y, 3.0, 1.0), GULL_WING)
		draw_rect(Rect2(at.x + 2.0, at.y - 1.0, 1.0, 1.0), BEAK)


func _box(rect: Rect2, colour: Color) -> void:
	draw_rect(rect.grow(1.0), OUTLINE)
	draw_rect(rect, colour)


# The sound of the step it has just risen to, for a creature on this peer's screen.
func _play(creature: Creature, now: int) -> void:
	var rules: StirData = creature.data.stir
	if rules == null:
		return
	var id: StringName = &""
	if now >= 3:
		id = rules.swarm_sound_id
	elif now >= 1:
		id = rules.rustle_sound_id
	if id.is_empty() or not _on_screen(creature):
		return
	sounds_played += 1
	AudioManager.play_sfx(id)


func _on_screen(creature: Creature) -> bool:
	var session := CoopSession.of(creature)
	if session == null:
		return true
	var ear: Variant = EarSpot.at(session, multiplayer.get_unique_id())
	if ear == null:
		return false
	var gap: Vector2 = (creature.global_position - (ear as Vector2)).abs()
	return gap.x <= HEAR_PX.x and gap.y <= HEAR_PX.y
