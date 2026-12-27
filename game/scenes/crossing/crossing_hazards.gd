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
## (crossing "Leaks"; art-crossing-hazards D4). A waterspout and a mat of sargassum have pictures of
## their own (la-mar-dibujada): the mat lies on the sea, the spout stands behind the vessel or before it.

## Leak spurts sit just over the deck and under the riders.
const SPURT_Z: int = -19
## la-mar-dibujada: a waterspout south of the deck stands before the vessel and its riders.
const NEAR_Z: int = 1
## por-donde-viene-la-ola: how far past the picture's edge a beat is still drawn: half the biggest of them to the
## sides and at the top (another raft, 96x78, and what it lies aside of its lane), and the tallest over its foot at
## the bottom (a waterspout, 88).
const REACH_PX: Vector2 = Vector2(64.0, 40.0)
const TALL_PX: float = 96.0
## coop-hands "Vigía": the lookout's early mark sits this far inside the sea's north edge.
const EARLY_MARK_INSET_PX: float = 6.0

## art-crossing-hazards D2-D4: the rock (32x28) and its collar (3 frames of 36x6), the debris (16x19)
## and its collar (2 frames of 18x4), and the leak's jet (3 frames of 9x12).
@export var rock_texture: Texture2D
@export var rock_surf_texture: Texture2D
@export var debris_texture: Texture2D
@export var debris_surf_texture: Texture2D
@export var spurt_texture: Texture2D
## la-mar-dibujada: the waterspout (6 frames of 56x88) and the sargassum (2 mats, 2 frames each, 80x24).
@export var spout_texture: Texture2D
@export var mat_texture: Texture2D

var _spurts: Node2D
var _near: Node2D
var _growth: LeakGrowth = LeakGrowth.new()

var _items: Dictionary[StringName, Texture2D] = {}
# What drawn_rects() found, and the frame it was asked in: the sail and the awning both ask.
var _rects: Array[Rect2] = []
var _rects_at: int = -1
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
	_near = Node2D.new()
	_near.name = "Near"
	_near.z_as_relative = false
	_near.z_index = NEAR_Z
	_near.draw.connect(_draw_near)
	add_child(_near)


func _process(_delta: float) -> void:
	queue_redraw()
	if _spurts != null:
		_spurts.queue_redraw()
		_near.queue_redraw()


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


## The bow's mark, its ring and its middle: whole and lit while somebody is `watching`, hollow while nobody is.
static func bow_inks(watching: bool) -> Array[Color]:
	var inks: Array[Color] = [HudStyle.CREAM, HudStyle.OUTLINE]
	if watching:
		inks = [HudStyle.SUN, HudStyle.SUN]
	return inks


# A leak: a jet of water rising from a crack, its frame from the plan clock (CrossingArt.spurt_look).
func _draw_spurts() -> void:
	var crossing := get_parent() as Crossing
	if crossing == null or crossing.finished:
		return
	# coop-hands "Vigía": the bow spot on each deck, a 3 px mark that lights while a rider is on watch, and is a ring
	# round nothing while nobody is (sin-fiarse-del-color).
	# las-manos-libres: a ring opens round it while the viewer is told of the watch.
	# (Asked by name: a type here would tie the sea's drawing to the whole HUD.)
	var hud: Node = crossing.get_node_or_null(^"Hud")
	var named: bool = hud != null and hud.has_method(&"names_the_bow") and hud.call(&"names_the_bow") == true
	for spot: Vector2 in crossing.bow_spots():
		var at: Vector2 = (spot - _spurts.global_position).round() + CrossingRide.at(crossing, spot)
		_spurts.draw_rect(Rect2(at - Vector2(2.0, 2.0), Vector2(5.0, 5.0)), HudStyle.OUTLINE)
		var inks: Array[Color] = bow_inks(crossing.lookout != 0)
		_spurts.draw_rect(Rect2(at - Vector2(1.0, 1.0), Vector2(3.0, 3.0)), inks[0])
		_spurts.draw_rect(Rect2(at, Vector2.ONE), inks[1])
		if named:
			var reach: float = 4.0 + 2.0 * float(CrossingArt.hazard_frame(0, 3, crossing.elapsed_s))
			_spurts.draw_rect(Rect2(at - Vector2(reach, reach) + Vector2(0.5, 0.5), Vector2(reach, reach) * 2.0), HudStyle.SUN, false, 1.0)
	_growth.meet(crossing.leaks.list, crossing.elapsed_s)
	for index: int in crossing.leaks.list.size():
		var look := CrossingArt.spurt_look(crossing, index)
		if look.is_empty():
			continue
		# la-balsa-se-mece: the jet rides with the planks it comes through, and a new one bursts up out of its crack.
		var size: Vector2 = look["size"]
		var up := Vector2(size.x, roundf(size.y * _growth.share(crossing.leaks.list[index]["id"], crossing.elapsed_s)))
		var at: Vector2 = Vector2(look["at"]) + Vector2(0.0, size.y - up.y) + _leak_ride(crossing, index)
		_spurts.draw_texture_rect_region(look["texture"], Rect2(at, up), Rect2(Vector2(int(look["frame"]) * size.x, 0.0), up))
	# body-tells "Leak drip": a drop over each open leak, so it reads at a glance from across the deck.
	var tells: BodyTellTuning = BodyTellTuning.standard()
	if tells != null:
		var marks: Array[Vector2] = leak_marks()
		for index: int in marks.size():
			LeakMarks.draw_drop(_spurts, marks[index] + _leak_ride(crossing, index), tells.leak_drop_color)


# How far the planks a leak is in are drawn from their place now (CrossingRide).
func _leak_ride(crossing: Crossing, index: int) -> Vector2:
	return CrossingRide.at(crossing, crossing.leak_position(crossing.leaks.list[index]))


## The lane beats drawn now, each as [beat, centre in the crossing's coordinates], for tests
## and the drawing alike: every one with some of it in the picture.
func shown_beats() -> Array:
	var crossing := get_parent() as Crossing
	var shown: Array = []
	if crossing == null or crossing.plan == null or crossing.finished:
		return shown
	var picture: Rect2 = CrossingArt.picture(crossing).grow_individual(REACH_PX.x, REACH_PX.y, REACH_PX.x, TALL_PX)
	for item: RefCounted in crossing.plan.events:
		var beat := item as CrossingBeat
		if not beat.is_lane_beat() or not crossing.beat_shown(beat):
			continue
		var at: Vector2 = crossing.beat_center(beat)
		if picture.has_point(at):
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
	# la-balsa-se-mece: what floats slides with the sea after the big swell's shove (CrossingRide).
	draw_set_transform(Vector2(CrossingRide.slip_px(crossing), 0.0))
	for mark: Vector2 in early_marks():
		_draw_early_mark(mark)
	for pair: Array in shown_beats():
		var beat := pair[0] as CrossingBeat
		match beat.kind:
			CrossingBeat.Kind.ROCK, CrossingBeat.Kind.DEBRIS:
				if beat.is_waterspout() or beat.is_sargassum():
					_draw_drift(self, CrossingArt.drift_look(crossing, beat), false)
				else:
					_draw_hazard(crossing, beat)
			CrossingBeat.Kind.FLOTSAM:
				_draw_piece(beat)


# la-mar-dibujada: the waterspouts south of the deck, over the vessel and its riders.
func _draw_near() -> void:
	var crossing := get_parent() as Crossing
	if crossing == null:
		return
	_near.draw_set_transform(Vector2(CrossingRide.slip_px(crossing), 0.0))
	for pair: Array in shown_beats():
		var beat := pair[0] as CrossingBeat
		if beat.is_waterspout():
			_draw_drift(_near, CrossingArt.drift_look(crossing, beat), true)


# la-mar-dibujada: a waterspout or a mat of sargassum on `canvas`, when it is on that side of the deck.
static func _draw_drift(canvas: CanvasItem, look: Dictionary, near: bool) -> void:
	if look.is_empty() or bool(look["near"]) != near:
		return
	var region: Rect2 = look["region"]
	canvas.draw_texture_rect_region(look["texture"], Rect2(look["at"], region.size), region)


# art-crossing-hazards D1-D3: a rock or debris body, then its collar over its base.
func _draw_hazard(crossing: Crossing, beat: CrossingBeat) -> void:
	var look := CrossingArt.hazard_look(crossing, beat)
	if look.is_empty():
		return
	# la-balsa-se-mece: it touches the bow when it strikes, and does not slide under the planks (CrossingHits).
	var hits := CrossingHits.of(crossing)
	var shift: Vector2 = hits.shift_of(crossing, beat) if hits != null else Vector2.ZERO
	if hits != null and beat.kind == CrossingBeat.Kind.DEBRIS and hits.has_struck(crossing, beat):
		_draw_halves(look["texture"], Vector2(look["at"]) + shift, crossing.elapsed_s - beat.time_s)
		return
	draw_texture(look["texture"], Vector2(look["at"]) + shift)
	var frame: Vector2 = look["surf_size"]
	draw_texture_rect_region(look["surf"], Rect2(Vector2(look["surf_at"]) + shift, frame), Rect2(Vector2(int(look["surf_frame"]) * frame.x, 0.0), frame))


# la-balsa-se-mece: debris that has struck, in two halves that part and go under, `since_s` after it.
func _draw_halves(texture: Texture2D, at: Vector2, since_s: float) -> void:
	var step_now: int = floori(since_s / SeaThrows.STEP_S)
	var steps: int = floori(BlowPath.APART_S / SeaThrows.STEP_S)
	var size: Vector2 = texture.get_size()
	var under: float = maxf(step_now - 2.0, 0.0) * size.y / (steps - 2.0)
	if step_now >= steps or under >= size.y:
		return
	for half: int in 2:
		var part := Rect2(Vector2(half * size.x / 2.0, 0.0), Vector2(size.x / 2.0, size.y - floorf(under)))
		var apart := Vector2((half * 2 - 1) * minf(step_now + 1.0, 6.0), floorf(under) - (2.0 if step_now < 2 else 0.0))
		draw_texture_rect_region(texture, Rect2(at + part.position + apart, part.size), part)


## art-mood-pass D8: how flotsam beat `beat` is drawn now: {"texture", "region" (the part drawn),
## "at" (its texture's top left, bob included, in this node's coordinates), "bob" (0 or 1 px),
## "ring", "ring_at", "ring_frame"}. The piece is centred on its beat, as the GRAB point is, but
## for the few px that keep it clear of the hull it goes by (CrossingHits.aside_of). Empty when the beat has nothing to draw.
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
	var spot: Vector2 = crossing.beat_center(beat)
	# la-balsa-de-verdad: a hull's picture is wider than its deck in the rules, and what floats goes by beside it.
	var hits := CrossingHits.of(crossing)
	if hits != null:
		spot.x += hits.aside_of(crossing, spot.x, texture.get_width() / 2.0, crossing.elapsed_s - beat.time_s)
	var centre: Vector2 = (spot - global_position).round()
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


## la-balsa-de-verdad: where everything that comes down the lanes is drawn now, in the crossing's coordinates: what
## a sail or an awning must not hide (ClothSight).
func drawn_rects() -> Array[Rect2]:
	if _rects_at == Engine.get_process_frames():
		return _rects
	_rects_at = Engine.get_process_frames()
	var crossing := get_parent() as Crossing
	var found: Array[Rect2] = []
	var hits := CrossingHits.of(crossing)
	for pair: Array in shown_beats():
		var beat := pair[0] as CrossingBeat
		if beat.kind == CrossingBeat.Kind.FLOTSAM:
			var piece := piece_look(beat)
			if not piece.is_empty():
				found.append(Rect2(Vector2(piece["at"]) + global_position, (piece["region"] as Rect2).size))
		elif not beat.is_waterspout() and not beat.is_sargassum():
			var look := CrossingArt.hazard_look(crossing, beat)
			if not look.is_empty() and not (hits != null and hits.has_struck(crossing, beat)):
				var shift: Vector2 = hits.shift_of(crossing, beat) if hits != null else Vector2.ZERO
				found.append(Rect2(Vector2(look["at"]) + shift + global_position, (look["texture"] as Texture2D).get_size()))
	_rects = found
	return found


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
