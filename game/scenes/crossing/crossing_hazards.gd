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

## Leak spurts sit just over the deck and under the riders.
const SPURT_Z: int = -19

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


# A leak: a jet of water rising from a crack, its frame from the plan clock (CrossingArt.spurt_look).
func _draw_spurts() -> void:
	var crossing := get_parent() as Crossing
	if crossing == null or crossing.finished:
		return
	for index: int in crossing.leaks.list.size():
		var look := CrossingArt.spurt_look(crossing, index)
		if look.is_empty():
			continue
		var size: Vector2 = look["size"]
		_spurts.draw_texture_rect_region(look["texture"], Rect2(look["at"], size), Rect2(Vector2(int(look["frame"]) * size.x, 0.0), size))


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


func _draw() -> void:
	var crossing := get_parent() as Crossing
	if crossing == null:
		return
	for pair: Array in shown_beats():
		var beat := pair[0] as CrossingBeat
		match beat.kind:
			CrossingBeat.Kind.ROCK, CrossingBeat.Kind.DEBRIS:
				_draw_hazard(crossing, beat)
			CrossingBeat.Kind.FLOTSAM:
				_draw_piece(beat)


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
		"ring": ring_texture,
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
	if not _items.has(id):
		var item := GameState.content.get_entry(&"items", id) as ItemData
		_items[id] = item.sprite if item != null else null
	return _items[id]
