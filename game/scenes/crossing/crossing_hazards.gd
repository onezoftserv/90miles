class_name CrossingHazards
extends Node2D
## What comes down the crossing's lanes (crossing "Scrolling hazards", "Flotsam"; design.md D2, D11):
## rocks, debris and flotsam pieces, drawn where the plan, the elapsed time and the vessel's lateral
## position put them. A rock or debris is its own hand-drawn body, exactly as wide as the lane it
## hits, with a foam collar at its waterline (art-crossing-hazards D1-D3); a flotsam piece is drawn
## as loot (art-mood-pass D8): the item's own icon cut at its waterline, bobbing 1 px, with a dashed
## ring at the line, the plank its own board. Every frame steps with the plan clock (CrossingArt).
## It only reads its parent, every frame, so a client and a late joiner draw what they received;
## the crossing never names it. `Hazards` in crossing.tscn, at z −30: over the sea, under the deck.
## Open leaks are drawn by a child at z −19, just over the deck, as jets of water rising from a crack
## (crossing "Leaks"; art-crossing-hazards D4).

## la-tromba: the waterspout's drawn colours (master palette).
const WATERSPOUT_DARK: Color = Color("#696a6a")
const WATERSPOUT_LIGHT: Color = Color("#9badb7")
const WATERSPOUT_FOAM: Color = Color("#cbdbfc")
## el-sargazo: the mat's drawn colours (master palette).
const SARGASSUM_DARK: Color = Color("#8a6f30")
const SARGASSUM_GOLD: Color = Color("#d9a066")
const SARGASSUM_BLADDER: Color = Color("#fbf236")

## Leak spurts sit just over the deck and under the riders.
const SPURT_Z: int = -19
## coop-hands "Vigía": the lookout's early mark sits this far inside the sea's north edge.
const EARLY_MARK_INSET_PX: float = 6.0

## art-crossing-hazards D2-D4: the rock (32x16) and its collar (3 frames of 36x6), the debris (16x10)
## and its collar (2 frames of 18x4), and the leak's jet (3 frames of 9x12).
@export var rock_texture: Texture2D
@export var rock_surf_texture: Texture2D
@export var debris_texture: Texture2D
@export var debris_surf_texture: Texture2D
@export var spurt_texture: Texture2D

var _spurts: Node2D

var _items: Dictionary[StringName, Texture2D] = {}
## art-mood-pass D8: each item icon's part above its waterline, cut once.
var _cuts: Dictionary[StringName, Rect2i] = {}

## art-mood-pass D8: the plank (16x5) and the ring round a floating piece (2 frames of 18x5).
@export var plank_texture: Texture2D
@export var ring_texture: Texture2D


func _init() -> void:
	add_to_group(&"art_view")


func _ready() -> void:
	_spurts = Node2D.new()
	_spurts.name = "Spurts"
	_spurts.z_as_relative = false
	_spurts.z_index = SPURT_Z
	_spurts.draw.connect(_draw_spurts)
	add_child(_spurts)


func _process(_delta: float) -> void:
	queue_redraw()
	if _spurts != null:
		_spurts.queue_redraw()


## Where each open leak is drawn, in the crossing's coordinates.
func shown_leaks() -> Array[Vector2]:
	var crossing := get_parent() as Crossing
	var spots: Array[Vector2] = []
	if crossing == null or crossing.finished:
		return spots
	for leak: Dictionary in crossing.leaks.list:
		spots.append(crossing.leak_position(leak) - global_position)
	return spots


## body-tells "Leak drip": the top left of the drop drawn over each open leak, in this node's
## coordinates, in the leaks' order: centred over the leak, above its jet, dripping down 2 px in
## three steps of the plan clock (each leak offset by its place in the list).
func leak_marks() -> Array[Vector2]:
	var crossing := get_parent() as Crossing
	var marks: Array[Vector2] = []
	var tells: BodyTellTuning = BodyTellTuning.standard()
	if crossing == null or crossing.finished or tells == null:
		return marks
	for index: int in crossing.leaks.list.size():
		var spot: Vector2 = (crossing.leak_position(crossing.leaks.list[index]) - global_position).round()
		var drip: float = float(CrossingArt.hazard_frame(index, 3, crossing.elapsed_s))
		marks.append(Vector2(spot.x - floorf(LeakMarks.SIZE.x / 2.0), spot.y - tells.leak_drop_rise_px - LeakMarks.SIZE.y + drip))
	return marks


# A leak: a jet of water rising from a crack, its frame from the plan clock (CrossingArt.spurt_look).
func _draw_spurts() -> void:
	var crossing := get_parent() as Crossing
	if crossing == null or crossing.finished:
		return
	# coop-hands "Vigía": the bow spot on each deck, a 3 px mark that lights while a rider is on watch.
	for spot: Vector2 in crossing.bow_spots():
		var at: Vector2 = (spot - _spurts.global_position).round()
		_spurts.draw_rect(Rect2(at - Vector2(2.0, 2.0), Vector2(5.0, 5.0)), HudStyle.OUTLINE)
		_spurts.draw_rect(Rect2(at - Vector2(1.0, 1.0), Vector2(3.0, 3.0)), HudStyle.SUN if crossing.lookout != 0 else HudStyle.CREAM)
	for index: int in crossing.leaks.list.size():
		var look := CrossingArt.spurt_look(crossing, index)
		if look.is_empty():
			continue
		var size: Vector2 = look["size"]
		_spurts.draw_texture_rect_region(look["texture"], Rect2(look["at"], size), Rect2(Vector2(int(look["frame"]) * size.x, 0.0), size))
	# body-tells "Leak drip": a drop over each open leak, so it reads at a glance from across the deck.
	var tells: BodyTellTuning = BodyTellTuning.standard()
	if tells != null:
		for at: Vector2 in leak_marks():
			LeakMarks.draw_drop(_spurts, at, tells.leak_drop_color)


## The lane beats on the sea now, each as [beat, centre in the crossing's coordinates], for tests
## and the drawing alike.
func shown_beats() -> Array:
	var crossing := get_parent() as Crossing
	var shown: Array = []
	if crossing == null or crossing.plan == null or crossing.finished:
		return shown
	var sea := crossing.sea_rect()
	for item: RefCounted in crossing.plan.events:
		var beat := item as CrossingBeat
		if not beat.is_lane_beat() or not crossing.beat_shown(beat):
			continue
		var at: Vector2 = crossing.beat_center(beat)
		if sea.grow(Crossing.TILE_PX).has_point(at):
			shown.append([beat, at - global_position])
	return shown


## coop-hands "Vigía": where the lookout's early marks are drawn, in the crossing's coordinates: one
## at the sea's north edge in the lane of each rock and debris called before it shows.
func early_marks() -> Array[Vector2]:
	var crossing := get_parent() as Crossing
	var marks: Array[Vector2] = []
	if crossing == null or crossing.plan == null or crossing.finished:
		return marks
	var sea := crossing.sea_rect()
	for beat: CrossingBeat in crossing.early_beats():
		var x: float = clampf(crossing.beat_center(beat).x, sea.position.x + EARLY_MARK_INSET_PX, sea.end.x - EARLY_MARK_INSET_PX)
		marks.append(Vector2(roundf(x), sea.position.y + EARLY_MARK_INSET_PX) - global_position)
	return marks


# A small chevron pointing down the lane: sun yellow on a dark outline, the HUD's colours.
func _draw_early_mark(at: Vector2) -> void:
	for row: int in 3:
		var half: float = 3.0 - row
		draw_rect(Rect2(at + Vector2(-half - 1.0, row * 2.0 - 1.0), Vector2(half * 2.0 + 3.0, 4.0)), HudStyle.OUTLINE)
	for row: int in 3:
		var half: float = 3.0 - row
		draw_rect(Rect2(at + Vector2(-half, row * 2.0), Vector2(half * 2.0 + 1.0, 2.0)), HudStyle.SUN)


func _draw() -> void:
	var crossing := get_parent() as Crossing
	if crossing == null:
		return
	for mark: Vector2 in early_marks():
		_draw_early_mark(mark)
	for pair: Array in shown_beats():
		var beat := pair[0] as CrossingBeat
		match beat.kind:
			CrossingBeat.Kind.ROCK, CrossingBeat.Kind.DEBRIS:
				if beat.is_waterspout():
					_draw_waterspout(crossing, beat)
				elif beat.is_sargassum():
					_draw_sargassum(crossing, beat)
				else:
					_draw_hazard(crossing, beat)
			CrossingBeat.Kind.FLOTSAM:
				_draw_piece(beat)


# la-tromba: a waterspout drawn from simple shapes in the master palette: a grey column narrowing to
# the sky, its spray ring at the base turning with the crossing clock. Drawing only.
func _draw_waterspout(crossing: Crossing, beat: CrossingBeat) -> void:
	var base: Vector2 = to_local(crossing.to_global(crossing.beat_center(beat)))
	var width: float = crossing.beat_width_tiles(beat) * Crossing.TILE_PX
	var rows: int = 10
	for row: int in rows:
		var half: float = lerpf(width * 0.18, width * 0.5, float(row) / float(rows - 1))
		var wobble: float = sin(crossing.elapsed_s * 3.0 + row * 0.7) * 2.0
		var y: float = base.y - (rows - row) * 6.0
		draw_rect(Rect2(base.x - half * 0.35 + wobble, y, half * 0.7, 6.0), WATERSPOUT_DARK)
		draw_rect(Rect2(base.x - half * 0.2 + wobble, y, half * 0.25, 6.0), WATERSPOUT_LIGHT)
	var spin: int = int(crossing.elapsed_s * 8.0) % 4
	for i: int in 6:
		var angle: float = TAU * float(i) / 6.0 + spin * 0.4
		draw_rect(Rect2(base + Vector2(cos(angle) * width * 0.5, sin(angle) * width * 0.18) - Vector2(2, 2), Vector2(4, 3)), WATERSPOUT_FOAM)


# el-sargazo: a sargassum mat drawn from simple shapes in the master palette: olive and gold clumps
# across its width, a few bladders catching the light. Drawing only.
func _draw_sargassum(crossing: Crossing, beat: CrossingBeat) -> void:
	var centre: Vector2 = to_local(crossing.to_global(crossing.beat_center(beat)))
	var width: float = crossing.beat_width_tiles(beat) * Crossing.TILE_PX
	var clumps: int = int(width / 5.0)
	for i: int in clumps:
		var x: float = centre.x - width * 0.5 + i * 5.0
		var y: float = centre.y - 4.0 + float((i * 7) % 5)
		draw_rect(Rect2(x, y, 6.0, 4.0), SARGASSUM_DARK)
		draw_rect(Rect2(x + 1.0, y + 1.0, 3.0, 2.0), SARGASSUM_GOLD)
		if i % 3 == 0:
			draw_rect(Rect2(x + 4.0, y - 1.0, 2.0, 2.0), SARGASSUM_BLADDER)


# art-crossing-hazards D1-D3: a rock or debris body, then its collar over its base.
func _draw_hazard(crossing: Crossing, beat: CrossingBeat) -> void:
	var look := CrossingArt.hazard_look(crossing, beat)
	if look.is_empty():
		return
	draw_texture(look["texture"], look["at"])
	var frame: Vector2 = look["surf_size"]
	draw_texture_rect_region(look["surf"], Rect2(look["surf_at"], frame), Rect2(Vector2(int(look["surf_frame"]) * frame.x, 0.0), frame))


## art-mood-pass D8: how flotsam beat `beat` is drawn now: {"texture", "region" (the part drawn),
## "at" (its texture's top left, bob included, in this node's coordinates), "bob" (0 or 1 px),
## "ring", "ring_at", "ring_frame"}. The piece stays centred on its beat, so the GRAB point, which
## follows the beat, stays on it. Empty when the beat has nothing to draw.
func piece_look(beat: CrossingBeat) -> Dictionary:
	var crossing := get_parent() as Crossing
	if crossing == null or crossing.plan == null:
		return {}
	var art := ArtTuning.standard()
	var id: StringName = crossing.tuning.flotsam_piece(beat.extra)
	var plank: bool = id == CrossingTuning.PLANK_ID
	var texture: Texture2D = plank_texture if plank else _texture(id)
	if texture == null:
		return {}
	var centre: Vector2 = (crossing.beat_center(beat) - global_position).round()
	var bob: int = CrossingArt.bob(crossing.plan.index_of(beat), crossing.elapsed_s, art)
	var size: Vector2 = texture.get_size()
	var region := Rect2(Vector2.ZERO, size) if plank else Rect2(_cut(id, texture))
	var at: Vector2 = (centre - size / 2.0).floor() + Vector2(0.0, bob)
	# The line: a cut icon's last drawn row, the plank's middle row.
	var line_y: float = at.y + (floorf(size.y / 2.0) if plank else region.end.y - 1.0)
	var ring_size := Vector2.ZERO
	if ring_texture != null:
		ring_size = Vector2(ring_texture.get_width() / 2.0, ring_texture.get_height())
	return {
		"texture": texture,
		"region": region,
		"at": at,
		"bob": bob,
		"ring": ring_texture if size.x <= Crossing.TILE_PX else null,
		"ring_at": Vector2(centre.x - ring_size.x / 2.0, line_y - floorf(ring_size.y / 2.0)).floor(),
		"ring_frame": posmod(floori(crossing.elapsed_s / art.flotsam_bob_s), 2),
	}


func _draw_piece(beat: CrossingBeat) -> void:
	var look := piece_look(beat)
	if look.is_empty():
		return
	var region: Rect2 = look["region"]
	draw_texture_rect_region(look["texture"], Rect2(look["at"], region.size), region)
	var ring := look["ring"] as Texture2D
	if ring != null:
		var frame := Vector2(ring.get_width() / 2.0, ring.get_height())
		draw_texture_rect_region(ring, Rect2(look["ring_at"], frame), Rect2(Vector2(int(look["ring_frame"]) * frame.x, 0.0), frame))


func _cut(id: StringName, texture: Texture2D) -> Rect2i:
	if not _cuts.has(id):
		_cuts[id] = CrossingArt.waterline_cut(texture.get_image(), ArtTuning.standard())
	return _cuts[id]


func _texture(id: StringName) -> Texture2D:
	var encounter := EncounterTuning.of(CrossingTuning.standard(), id) if not _items.has(id) else null
	if encounter != null:
		# crossing-encounters: a castaway or a turtle is no item; it floats as its tuning draws it.
		_items[id] = encounter.float_sprite
		# la-balsa-de-al-lao: another raft, with the run's own people aboard.
		if not encounter.crew_npc.is_empty():
			var crossing := get_parent() as Crossing
			var run_seed: Variant = crossing.session().world_state.get("run_seed", 0) if crossing != null and crossing.session() != null else 0
			_items[id] = OtherRaftArt.of_group(encounter.crew_npc, run_seed if run_seed is int else 0)
	if not _items.has(id):
		# botella-al-mar: the bottle is no item; it floats with the icon its tuning names.
		var item_id: StringName = BottleTuning.standard().icon_item if id == BottleTuning.PIECE_ID else id
		var item := GameState.content.get_entry(&"items", item_id) as ItemData
		_items[id] = item.sprite if item != null else null
	return _items[id]
