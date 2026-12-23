class_name SetPiecePeople
extends Node2D
## la-cola (art-pass "The people of a set piece"): a set piece's look made of people: figures from the
## balseros' looks standing round its site on every peer. `gone_on` names the choices that send them on
## their way. la-gente-tambien: while they are here they live (CrowdManners): a couple dances, guests clap, a
## queue shuffles; sent away, they take what is theirs and walk off, one after the other. Drawing only: no
## talk point, no collision, nothing sent.

## The figures' looks (files of scenes/npc/looks), their places from the site in tiles and the animation
## each stands in, index by index.
@export var looks: Array[StringName] = []
@export var places: PackedVector2Array = PackedVector2Array()
@export var stances: Array[StringName] = []
## la-boda: the figures drawn mirrored, by index: they face left in a side stance.
@export var mirrored: Array[int] = []
## las-cosas-del-caserio: what they brought (an arch, a table, their jugs), each standing bottom-centre
## on its place from the site in tiles, sorted by its foot with the figures and the players.
@export var things: Array[Texture2D] = []
@export var thing_places: PackedVector2Array = PackedVector2Array()
## The choices after which nobody is left here, and nothing of theirs.
@export var gone_on: Array[StringName] = []

## la-gente-tambien: the two who dance together, the guests who clap for them, whether the figures stand in a
## queue, and the thing the music comes from (-1: none), by index.
@export var couple: Array[int] = []
@export var guests: Array[int] = []
@export var queue: bool = false
@export var radio: int = -1
## Who takes each thing along when they go, by index (-1: nobody; it goes with the last of them).
@export var thing_of: Array[int] = []

## They leave one after the other, so far, at this pace, and go out in steps over the last of the way.
const LEAVE_EVERY_S: float = 0.35
const LEAVE_TILES: int = 6
const LEAVE_TILES_S: float = 2.5
const FADE_STEPS: PackedFloat32Array = [0.75, 0.5, 0.25]
const FADE_STEP_S: float = 0.12
## The way out is looked for among the cells this near.
const STEPS: Array[Vector2i] = [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.DOWN, Vector2i.UP]

## A thing's foot is this far under the point it sorts by, as a figure's is.
const FOOT_PX: float = 5.0
## Loaded and not named: SeeThrough knows the players, whose scripts reach this one.
const SEE_THROUGH_PATH: String = "res://scenes/art/see_through.gd"

## The figures standing, and what they brought.
var figures: Array[BalseroMate] = []
var props: Array[Sprite2D] = []
## la-gente-tambien: seconds since they were sent away (-1: they are here).
var leaving_s: float = -1.0
var _clock_s: float = 0.0
var _shown: bool = false
var _notes: RadioNotes = null
var _homes: PackedVector2Array = PackedVector2Array()


func _init() -> void:
	y_sort_enabled = true


func _ready() -> void:
	for at: int in mini(looks.size(), places.size()):
		var figure := BalseroMate.new()
		figure.setup(looks[at], at, places[at] * IslandLayout.TILE)
		add_child(figure)
		if at < stances.size():
			figure.stand(stances[at], mirrored.has(at))
		figures.append(figure)
		_homes.append(figure.position)
	for at: int in mini(things.size(), thing_places.size()):
		var prop := Sprite2D.new()
		prop.name = "Thing%d" % at
		prop.texture = things[at]
		prop.centered = false
		prop.offset = StructureArt.frame_offset(things[at].get_size()) + Vector2(0.0, FOOT_PX)
		prop.position = thing_places[at] * IslandLayout.TILE
		prop.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		prop.add_to_group(&"art_view")
		add_child(prop)
		props.append(prop)
		# los-trastos-del-monte: an arch hides whoever walks behind it, and opens for them.
		(load(SEE_THROUGH_PATH) as GDScript).call(&"over", prop)
	if radio >= 0 and radio < props.size():
		_notes = RadioNotes.new()
		_notes.position = props[radio].position + Vector2(0.0, FOOT_PX - props[radio].texture.get_height())
		_notes.z_index = 1
		add_child(_notes)


## Every peer: the piece's state is `now` (empty while it is open). Seen to change while they are here, they
## walk away; first seen already over (a joiner, a return visit), nobody is here.
func show_state(now: StringName) -> void:
	var gone: bool = gone_on.has(now)
	if gone and _shown and visible and is_inside_tree():
		if leaving_s < 0.0:
			_send_away()
	else:
		visible = not gone
		leaving_s = -1.0
	_shown = true


## Every peer: the state just shown was so before this peer came: whoever is gone was never seen to go.
func settle() -> void:
	if leaving_s >= 0.0:
		leaving_s = -1.0
		visible = false


func _process(delta: float) -> void:
	if is_visible_in_tree():
		step(delta)


## la-gente-tambien: one frame of what they do together; each body's own life is its own.
func step(delta: float) -> void:
	_clock_s += delta
	if leaving_s >= 0.0:
		_go(delta)
		return
	for at: int in figures.size():
		var figure: BalseroMate = figures[at]
		if figure.life == null:
			continue
		if couple.has(at):
			_dance(figure, couple.find(at))
		elif guests.has(at):
			_attend(figure, at, guests.find(at))
		elif queue:
			_queue(figure, at)


# The couple go round each other and sway, each facing the other.
func _dance(figure: BalseroMate, half: int) -> void:
	var middle: Vector2 = (_homes[couple[0]] + _homes[couple[couple.size() - 1]]) / 2.0
	var at: Vector2 = CrowdManners.dance(half, _clock_s)
	figure.position = middle + at
	figure.life.sidesteps = true
	figure.life.heed = -at


# A guest claps in turn and nods on the beat, looking at the two, and now and then at who comes near.
func _attend(figure: BalseroMate, at: int, order: int) -> void:
	figure.doing = &""
	figure.life.asked = &""
	if figure.life.seen == null and CrowdManners.claps(order, _clock_s):
		figure.life.asked = BodyGesture.WORK
		figure.life.asked_frame = 1 if CrowdManners.clapped(order, _clock_s) else 0
	figure.sink_px = CrowdManners.nod(order, _clock_s) if not couple.is_empty() else 0.0
	figure.position = _homes[at]


# A queue: one at a time steps out to see how it goes, and the look runs down the line.
func _queue(figure: BalseroMate, at: int) -> void:
	figure.position = _homes[at] + Vector2(0.0, -CrowdManners.ahead(at, figures.size(), _clock_s))
	var aside: bool = CrowdManners.looks_aside(at, figures.size(), _clock_s)
	var steps_out: bool = figure.position != _homes[at]
	figure.life.sidesteps = true
	figure.life.heed = (Vector2.RIGHT if at % 2 == 0 else Vector2.LEFT) if aside else (Vector2.UP if steps_out else Vector2.ZERO)


# Everybody's way out: over the ground they stand on, away from the site, and what is theirs in their hands.
func _send_away() -> void:
	leaving_s = 0.0
	if _notes != null:
		_notes.playing = false
	for figure: BalseroMate in figures:
		figure.sink_px = 0.0
		if figure.life != null:
			figure.life.heed = Vector2.ZERO
			figure.life.sidesteps = false
			figure.life.asked = &""


func _go(delta: float) -> void:
	var before: float = leaving_s
	leaving_s += delta
	var left: int = 0
	for at: int in figures.size():
		var figure: BalseroMate = figures[at]
		var turn_s: float = at * LEAVE_EVERY_S
		if before <= turn_s and leaving_s > turn_s:
			var icon: Texture2D = null
			for thing: int in props.size():
				if thing < thing_of.size() and thing_of[thing] == at:
					icon = props[thing].texture
					props[thing].visible = false
			figure.keeps = true
			figure.walk(_way_out(figure.position), LEAVE_TILES_S, icon)
		if leaving_s <= turn_s or figure.is_walking():
			left += 1
		elif _fade(figure, delta):
			left += 1
	if left > 0:
		return
	for prop: Sprite2D in props:
		prop.visible = false
	visible = false


# Steps `figure` out of sight; true while something of it is still drawn.
func _fade(figure: BalseroMate, delta: float) -> bool:
	figure.gone_s += delta
	var step_at: int = floori(figure.gone_s / FADE_STEP_S)
	figure.visible = step_at < FADE_STEPS.size()
	if figure.visible:
		figure.modulate.a = FADE_STEPS[step_at]
	return figure.visible


# The cells from `from` (this node's space) to the farthest one from the site within LEAVE_TILES steps over
# dry ground nothing stands on; straight on with no ground known (a rig with no session).
func _way_out(from: Vector2) -> PackedVector2Array:
	var session := CoopSession.of(self)
	if session == null or session.terrain == null:
		return PackedVector2Array([from, from + Vector2(-LEAVE_TILES * IslandLayout.TILE, 0.0)])
	var origin: Vector2 = session.to_local(global_position)
	var start := Vector2i(((origin + from) / IslandLayout.TILE).floor())
	var site := Vector2i((origin / IslandLayout.TILE).floor())
	var came: Dictionary[Vector2i, Vector2i] = {start: start}
	var steps: Dictionary[Vector2i, int] = {start: 0}
	var open: Array[Vector2i] = [start]
	var best: Vector2i = start
	while not open.is_empty():
		var cell: Vector2i = open.pop_front()
		if (cell - site).length_squared() > (best - site).length_squared():
			best = cell
		if steps[cell] >= LEAVE_TILES:
			continue
		for way: Vector2i in STEPS:
			var next: Vector2i = cell + way
			var ground: DataEnums.Terrain = session.terrain.terrain_at(next)
			if came.has(next) or TerrainQuery.is_water(ground) or TerrainQuery.blocks(ground):
				continue
			came[next] = cell
			steps[next] = steps[cell] + 1
			open.append(next)
	var path := PackedVector2Array()
	while best != start:
		path.append(IslandLayout.cell_center(best) - origin)
		best = came[best]
	path.append(from)
	path.reverse()
	return path
