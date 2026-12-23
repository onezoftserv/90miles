class_name ConcursoView
extends Node
## el-concurso (design D8, D9; audio "The radio contest's music"): this peer's drawing and sound of the
## show its keeper has on the air. While it is on the air the radio's dial glows in the cave mouth and
## notes rise from it, both on a sky layer (the drone's light's), so they show at night when the show is
## on; its music is asked of the audio service each frame at a level set by the distance from this
## peer's own player to the radio, from its side of the screen, and silenced when the show is over or
## the view leaves. Drawing and sound only: it writes nothing, and nothing hears it.

const NAME: StringName = &"ConcursoView"
const TILE: float = 16.0
## The sky layer (the lightning's and the drone's light's).
const SKY_LAYER: int = 2
## Half the screen's width in pixels, for the music's side.
const HALF_VIEW_PX: float = 320.0
## The dial in the cave mouth (RadioSet.DIAL_AT), warm while the show is on.
const DIAL := Color(1.0, 0.78, 0.35, 1.0)
## The notes' cream, and where they start from the radio's point (each one a little left or right).
const NOTE := Color(1.0, 0.94, 0.78, 1.0)
const NOTE_FROM := RadioSet.AERIAL
const NOTE_SIDE_PX: float = 3.0

var keeper: ConcursoKeeper = null
var tuning: ConcursoTuning = null
## Where the music goes: the AudioManager service unless a test hands its own.
var audio: Node = null
## Seconds since the view began, for the notes and the dial.
var clock_s: float = 0.0
## The level and side the music was last asked for (tests).
var music_level: float = 0.0
var music_side: float = 0.0

var _sky: CanvasLayer = null
var _marks: Node2D = null


func _init() -> void:
	name = NAME


## Draws and plays `of_keeper`'s show.
func bind(of_keeper: ConcursoKeeper) -> void:
	keeper = of_keeper
	tuning = of_keeper.tuning if of_keeper.tuning != null else ConcursoTuning.standard()
	_sky = CanvasLayer.new()
	_sky.name = &"Sky"
	_sky.layer = SKY_LAYER
	_sky.follow_viewport_enabled = true
	add_child(_sky)
	_marks = Node2D.new()
	_marks.name = &"Marks"
	_marks.draw.connect(_draw_marks)
	_sky.add_child(_marks)


func _process(delta: float) -> void:
	step(delta)


func _exit_tree() -> void:
	_ask_music(0.0, music_side)


## `delta` seconds of drawing and sound.
func step(delta: float) -> void:
	clock_s += delta
	if _marks != null:
		_marks.queue_redraw()
	if not is_instance_valid(keeper) or not keeper.on_air():
		_ask_music(0.0, music_side)
		return
	var at: Vector2 = radio_point()
	var near: Vector2 = _own_player_at()
	if near == Vector2.INF:
		_ask_music(0.0, music_side)
		return
	_ask_music(level_at(near.distance_to(at) / TILE), clampf((at.x - near.x) / HALF_VIEW_PX, -1.0, 1.0))


## The music's level for a listener `tiles` from the radio: full within the near tiles, nothing beyond
## the far ones, a straight fade between.
func level_at(tiles: float) -> float:
	var near: float = tuning.hear_near_tiles
	var far: float = maxf(tuning.hear_far_tiles, near + 0.01)
	if tiles <= near:
		return 1.0
	if tiles >= far:
		return 0.0
	return 1.0 - (tiles - near) / (far - near)


## The radio's point (session space): the middle of its cell.
func radio_point() -> Vector2:
	return IslandLayout.cell_center(keeper.cell) if is_instance_valid(keeper) else Vector2.INF


## The notes rising now: each one's place (session space) and how faded it is (1 new, 0 gone), oldest
## first. None off the air.
func notes() -> Array[Vector3]:
	var out: Array[Vector3] = []
	if not is_instance_valid(keeper) or not keeper.on_air() or tuning == null:
		return out
	var every: float = maxf(tuning.note_every_s, 0.05)
	var life: float = maxf(tuning.note_life_s, 0.05)
	var newest: int = floori(clock_s / every)
	var count: int = ceili(life / every)
	for back: int in range(count, -1, -1):
		var born: int = newest - back
		if born < 0:
			continue
		var age: float = clock_s - float(born) * every
		if age < 0.0 or age >= life:
			continue
		var side: float = NOTE_SIDE_PX if born % 2 == 0 else -NOTE_SIDE_PX
		var t: float = age / life
		var at: Vector2 = radio_point() + NOTE_FROM + Vector2(side + sin(age * 4.0), -tuning.note_rise_px * t)
		out.append(Vector3(at.x, at.y, 1.0 - t))
	return out


func _own_player_at() -> Vector2:
	var session := CoopSession.of(keeper) if is_instance_valid(keeper) else null
	if session == null or not session.is_inside_tree():
		return Vector2.INF
	var ear: Variant = EarSpot.at(session, session.multiplayer.get_unique_id())
	return session.to_local(ear as Vector2) if ear != null else Vector2.INF


func _ask_music(level: float, side: float) -> void:
	if tuning == null:
		return
	var out: Node = audio if is_instance_valid(audio) else AudioManager
	if not is_equal_approx(side, music_side) and level > 0.0 and out.has_method(&"set_loop_pan"):
		out.call(&"set_loop_pan", tuning.loop_id, side)
		music_side = side
	if is_equal_approx(level, music_level):
		return
	music_level = level
	if out.has_method(&"set_loop_level"):
		out.call(&"set_loop_level", tuning.loop_id, level)


# The dial's glow (a slow flicker) and the notes, a pixel eighth note each: a 2×2 head, a stem and a flag.
func _draw_marks() -> void:
	if not is_instance_valid(keeper) or not keeper.on_air():
		return
	var at: Vector2 = radio_point()
	var glow := DIAL
	glow.a = 0.75 + 0.25 * sin(clock_s * 3.0)
	_marks.draw_rect(Rect2((at + RadioSet.DIAL_AT.position).floor(), RadioSet.DIAL_AT.size), glow)
	_marks.draw_rect(Rect2((at + RadioSet.DIAL_NEEDLE.position).floor(), RadioSet.DIAL_NEEDLE.size), RadioSet.NEEDLE)
	for note: Vector3 in notes():
		var color := NOTE
		color.a = note.z
		var foot := Vector2(note.x, note.y).floor()
		_marks.draw_rect(Rect2(foot + Vector2(0.0, -2.0), Vector2(2.0, 2.0)), color)
		_marks.draw_rect(Rect2(foot + Vector2(1.0, -6.0), Vector2(1.0, 4.0)), color)
		_marks.draw_rect(Rect2(foot + Vector2(2.0, -6.0), Vector2(1.0, 2.0)), color)
