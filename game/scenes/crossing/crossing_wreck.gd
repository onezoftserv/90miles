class_name CrossingWreck
extends Node2D
## la-balsa-se-mece (art-pass "A broken vessel goes down in stages"): a hull that this player sees break is not
## gone in a frame. The raft comes apart in two halves that go under from the break outward, a board snaps
## across, a boat or the car goes down by one end, La Vieja dives; water boils where they went. Of a raft its
## planks, a tube and the sail's rag come up and are left behind; as long as the wreck can be floated again a few
## of them stay, to say so. The crossing's rules have already sunk the deck: nobody can stand on any of this.
## It reads each hull's integrity and draws. Whoever comes in after it broke sees only what still floats.
## `Wreck` in crossing.tscn, at the deck's z.

## Hull `at` broke up (session coordinates), and the water closed over it. For sound.
signal broke_up(at: Vector2)
signal went_under(at: Vector2)

const STEP_S: float = SeaThrows.STEP_S
const KICK: float = 0.9
## The frame a broken hull is drawn from, and the row the sea comes up to in it.
const FRAME: StringName = &"breaking"
const WATER_ROW: int = 27
const STRIP_PX: int = 4
const FOAM: Color = Color("cbdbfc")
const BREAK: Color = Color("45283c")
## `restos.png`: its frames, one size, and which is which.
const PIECES: int = 6
const LONG: int = 0
const SHORT: int = 1
const LOG: int = 2
const TUBE: int = 3
const RAG: int = 4
## `burbujas.png`: its frames, and the order they are shown in.
const BUBBLES: int = 4
const BOIL: Array[int] = [0, 1, 0, 1, 2, 3]
const BOIL_HOLD: int = 2


## How a kind of hull goes down: seconds until it starts to, seconds it takes, how far one end leads the other in
## px (positive: the east end), and the px its halves part (0: it stays in one).
class Going:
	extends RefCounted
	var wait_s: float
	var sink_s: float
	var lead_px: float
	var part_px: float

	func _init(wait: float, sink: float, lead: float, part: float) -> void:
		wait_s = wait
		sink_s = sink
		lead_px = lead
		part_px = part


## One hull going down.
class Loss:
	extends RefCounted
	var index: int = 0
	var center: Vector2 = Vector2.ZERO
	var texture: Texture2D = null
	var going: Going = null
	var age_s: float = 0.0
	var under: bool = false


## One piece afloat: a frame of `restos.png`, where it came up, when, the way it is carried, and when it goes
## under again (INF: it stays as long as the raft can be floated).
class Piece:
	extends RefCounted
	var frame: int = 0
	var at: Vector2 = Vector2.ZERO
	var up_s: float = 0.0
	var speed: Vector2 = Vector2.ZERO
	var down_s: float = INF


## The wreckage (6 frames of 20x9) and the bubbles (4 frames of 32x12).
@export var pieces_texture: Texture2D
@export var bubbles_texture: Texture2D

var losses: Array[Loss] = []
var afloat: Array[Piece] = []

var _clock_s: float = 0.0
var _whole: Dictionary[int, bool] = {}
var _drawn: int = -1
var _met: bool = false


func _init() -> void:
	add_to_group(&"art_view")


func _process(delta: float) -> void:
	step(delta)


## One frame: the hulls that broke or rose since the last, what sinks and what floats.
func step(delta: float) -> void:
	var crossing := get_parent() as Crossing
	if crossing == null or crossing.route == null:
		return
	_clock_s += delta
	var count: int = crossing.peers().size() if crossing.is_board_route() else 1
	for index: int in count:
		var vessel: VesselIntegrity = crossing.vessel_of(crossing.peers()[index]) if crossing.is_board_route() else crossing.integrity
		var whole: bool = vessel != null and vessel.intact()
		if _whole.get(index, false) and not whole and not crossing.finished:
			_break_up(crossing, index)
		elif whole and _whole.has(index) and not _whole[index]:
			_rise(crossing, index)
		_whole[index] = whole
	if not _met:
		_met = true
		if crossing.can_refloat():
			_leave_floats(crossing.deck_center(), -10.0)
	if losses.is_empty() and afloat.is_empty():
		return
	for loss: Loss in losses:
		loss.age_s += delta
		if not loss.under and loss.age_s >= loss.going.wait_s + loss.going.sink_s:
			loss.under = true
			went_under.emit(loss.center)
	losses = losses.filter(func(loss: Loss) -> bool: return loss.age_s < loss.going.wait_s + loss.going.sink_s + BOIL.size() * BOIL_HOLD * STEP_S)
	if not crossing.can_refloat():
		# What only waited for that goes under; the rest is on its way astern already.
		for piece: Piece in afloat:
			if piece.down_s == INF:
				piece.down_s = _clock_s + 1.0
	afloat = afloat.filter(func(piece: Piece) -> bool: return _clock_s < piece.down_s + 1.0)
	var now: int = floori(_clock_s / STEP_S)
	if now != _drawn or (losses.is_empty() and afloat.is_empty()):
		_drawn = now
		queue_redraw()


## How far a hull has gone under `age_s` after it broke, in px, at `share` of its half width from its middle
## (-1 west, 1 east) and `deep` px of it over the water.
static func sunk_px(going: Going, age_s: float, share: float, deep: float) -> int:
	var gone: float = floorf(maxf(age_s - going.wait_s, 0.0) / STEP_S) * STEP_S / going.sink_s
	var lead: float = going.lead_px * (share + 1.0) / 2.0 if going.lead_px >= 0.0 else -going.lead_px * (1.0 - share) / 2.0
	if going.part_px > 0.0:
		# In two: the broken middle goes first and both ends stand up out of the sea.
		lead = going.lead_px * (1.0 - absf(share))
	return floori(maxf(gone, 0.0) * (deep + absf(going.lead_px)) - absf(going.lead_px) + lead) if gone > 0.0 else 0


func _draw() -> void:
	for loss: Loss in losses:
		if not loss.under:
			_draw_hull(loss)
		_draw_boil(loss)
	for piece: Piece in afloat:
		_draw_piece(piece)


# Hull `index` breaks up on this player's screen.
func _break_up(crossing: Crossing, index: int) -> void:
	var loss := Loss.new()
	loss.index = index
	loss.center = CrossingRide.hull_rect(crossing, index).get_center()
	loss.texture = _picture(crossing)
	loss.going = _going(crossing)
	losses.append(loss)
	var hits := CrossingHits.of(crossing)
	if hits != null and loss.going.part_px > 0.0:
		var wide: float = CrossingRide.hull_rect(crossing, index).size.x
		hits.throws.splash(loss.center + Vector2(0.0, 6.0))
		if wide > Crossing.TILE_PX:
			hits.throws.splash(loss.center + Vector2(-16.0, 10.0), true, 0.1)
			hits.throws.splash(loss.center + Vector2(17.0, 9.0), true, 0.18, true)
		hits.throws.splinters(loss.center, 10 if wide > Crossing.TILE_PX else 5, 0.0, 41 + index)
	CrossingHits.shake(crossing, index, KICK)
	if crossing.route.vessel == DataEnums.Vessel.RAFT and not crossing.is_board_route():
		_leave_floats(loss.center, _clock_s)
		_leave(SHORT, loss.center + Vector2(-4.0, -7.0), 0.5, Vector2(-7.0, 21.0), 3.4)
		_leave(LONG, loss.center + Vector2(14.0, 9.0), 0.75, Vector2(9.0, 25.0), 3.0)
		_leave(SHORT, loss.center + Vector2(-20.0, -2.0), 0.9, Vector2(-12.0, 18.0), 3.8)
		if crossing.sail.state != CrossingSail.State.NONE:
			_leave(RAG, loss.center + Vector2(3.0, 2.0), 0.6, Vector2(14.0, 15.0), 4.2)
	elif crossing.is_board_route():
		_leave(SHORT, loss.center + Vector2(-2.0, -6.0), 0.4, Vector2(-6.0, 20.0), 2.2)
		_leave(RAG, loss.center + Vector2(3.0, 5.0), 0.5, Vector2(8.0, 22.0), 2.6)
	elif crossing.route.vessel == DataEnums.Vessel.BOAT:
		_leave(LONG, loss.center + Vector2(-10.0, 2.0), 1.3, Vector2(-6.0, 20.0), 3.2)
		_leave(SHORT, loss.center + Vector2(12.0, 6.0), 1.6, Vector2(8.0, 22.0), 3.0)
	broke_up.emit(loss.center)


# The raft is lashed together and up again: what floated is in it, and the water it brings up runs off.
func _rise(crossing: Crossing, index: int) -> void:
	afloat.clear()
	losses.clear()
	var hits := CrossingHits.of(crossing)
	if hits != null:
		var rect: Rect2 = CrossingRide.hull_rect(crossing, index)
		for x: float in [rect.position.x + 6.0, rect.end.x - 6.0]:
			hits.throws.splash(Vector2(x, rect.end.y - 4.0), true, 0.05, x > rect.get_center().x)
	queue_redraw()


# The pieces that stay while the wreck can be floated again, up from `now_s` on.
func _leave_floats(center: Vector2, now_s: float) -> void:
	for row: Array in [[TUBE, Vector2(-23.0, 5.0), 0.6], [LONG, Vector2(9.0, -4.0), 0.8], [LOG, Vector2(24.0, 7.0), 1.0]]:
		var piece := Piece.new()
		piece.frame = row[0]
		piece.at = center + Vector2(row[1])
		piece.up_s = now_s + float(row[2])
		afloat.append(piece)


func _leave(frame: int, at: Vector2, wait_s: float, speed: Vector2, life_s: float) -> void:
	var piece := Piece.new()
	piece.frame = frame
	piece.at = at
	piece.up_s = _clock_s + wait_s
	piece.speed = speed
	piece.down_s = piece.up_s + life_s
	afloat.append(piece)


# The breaking frame of the hull this route's riders were on.
func _picture(crossing: Crossing) -> Texture2D:
	var art := StructureArtData.standard()
	var frames: SpriteFrames = art.board if crossing.is_board_route() else CrossingDeck.frames_for(art, crossing.route)
	return PropLook.frame_of(frames, FRAME)


static func _going(crossing: Crossing) -> Going:
	if crossing.is_board_route():
		return Going.new(0.2, 0.6, 5.0, 3.0)
	match crossing.route.vessel:
		DataEnums.Vessel.TURTLE:
			return Going.new(0.1, 0.9, 14.0, 0.0)
		DataEnums.Vessel.CAR:
			return Going.new(0.2, 1.8, 9.0, 0.0)
		DataEnums.Vessel.BOAT:
			return Going.new(0.2, 2.2, -12.0, 0.0)
	return Going.new(0.25, 1.3, 9.0, 5.0)


func _draw_hull(loss: Loss) -> void:
	if loss.texture == null:
		return
	var size: Vector2 = loss.texture.get_size()
	var origin: Vector2 = (loss.center - size / 2.0 - global_position).round()
	var apart: float = minf(floorf(loss.age_s / 0.06), loss.going.part_px)
	if loss.going.part_px > 0.0 and size.y > size.x:
		# A board snaps across: its nose and its tail each go down on their own.
		var middle: float = floorf(size.y / 2.0)
		_draw_part(loss, origin + Vector2(0.0, -apart), Rect2(0.0, 0.0, size.x, middle))
		_draw_part(loss, origin + Vector2(0.0, apart), Rect2(0.0, middle, size.x, WATER_ROW - middle))
		return
	var x: float = 0.0
	while x < size.x:
		var share: float = (x + STRIP_PX / 2.0) / size.x * 2.0 - 1.0
		var down: int = clampi(sunk_px(loss.going, loss.age_s, share, WATER_ROW), 0, WATER_ROW)
		var aside: float = signf(share) * apart
		var shown: float = WATER_ROW - down
		if shown > 0.0:
			draw_texture_rect_region(loss.texture, Rect2(origin + Vector2(x + aside, down), Vector2(STRIP_PX, shown)), Rect2(x, 0.0, STRIP_PX, shown))
			# The sea closes round it.
			if down > 0:
				draw_rect(Rect2(origin + Vector2(x + aside, WATER_ROW), Vector2(STRIP_PX - 1.0, 1.0)), FOAM)
		x += STRIP_PX
	if apart > 0.0:
		_draw_break(loss, origin + Vector2(size.x / 2.0, 0.0), apart)


# One piece of a hull that goes straight down behind its own water line.
func _draw_part(loss: Loss, at: Vector2, region: Rect2) -> void:
	var down: float = clampf(sunk_px(loss.going, loss.age_s, 0.0, region.size.y), 0.0, region.size.y)
	if down >= region.size.y:
		return
	draw_texture_rect_region(loss.texture, Rect2(at + region.position + Vector2(0.0, down), region.size - Vector2(0.0, down)), Rect2(region.position, region.size - Vector2(0.0, down)))
	draw_rect(Rect2(at + region.position + Vector2(3.0, region.size.y), Vector2(region.size.x - 6.0, 1.0)), FOAM)


# The broken ends of the planks on both sides of the gap.
func _draw_break(loss: Loss, middle: Vector2, apart: float) -> void:
	var down: int = maxi(sunk_px(loss.going, loss.age_s, 0.0, WATER_ROW), 0)
	for row: int in range(6, WATER_ROW - down, 3):
		var long: float = 1.0 + posmod(row * 7, 3)
		draw_rect(Rect2(middle + Vector2(-apart, down + row), Vector2(minf(long, apart), 1.0)), BREAK)
		draw_rect(Rect2(middle + Vector2(apart - minf(long, apart), down + row + 1), Vector2(minf(long, apart), 1.0)), BREAK)


func _draw_boil(loss: Loss) -> void:
	if bubbles_texture == null:
		return
	var size := Vector2(bubbles_texture.get_width() / float(BUBBLES), bubbles_texture.get_height())
	var wide: float = loss.texture.get_width() if loss.texture != null else 0.0
	# At the break first, then where each end goes down.
	var places: Array[Vector3] = [Vector3(0.0, 6.0, 0.35)]
	if wide > Crossing.TILE_PX:
		places = [Vector3(0.0, 6.0, 0.3), Vector3(-18.0, 9.0, loss.going.wait_s + loss.going.sink_s * 0.7), Vector3(18.0, 8.0, loss.going.wait_s + loss.going.sink_s * 0.85)]
	for place: Vector3 in places:
		var step_now: int = floori((loss.age_s - place.z) / STEP_S)
		if step_now < 0 or step_now >= BOIL.size() * BOIL_HOLD:
			continue
		var frame: int = BOIL[step_now / BOIL_HOLD]
		draw_texture_rect_region(bubbles_texture, Rect2((loss.center + Vector2(place.x, place.y) - size / 2.0 - global_position).round(), size), Rect2(Vector2(frame * size.x, 0.0), size))


func _draw_piece(piece: Piece) -> void:
	if pieces_texture == null or _clock_s < piece.up_s:
		return
	var size := Vector2(pieces_texture.get_width() / float(PIECES), pieces_texture.get_height())
	var age: float = _clock_s - piece.up_s
	var beat: int = posmod(floori(_clock_s / 0.55) + piece.frame, 2)
	# Up out of the water in steps, and at the end under it again.
	var shown: float = minf(floorf(age / STEP_S) * 2.0 + 3.0, size.y)
	if _clock_s > piece.down_s:
		shown = size.y - floorf((_clock_s - piece.down_s) / (STEP_S * 2.0)) * 2.0
	if shown <= 1.0:
		return
	var frame: int = piece.frame + (beat if piece.frame == RAG else 0)
	var at: Vector2 = (piece.at + piece.speed * floorf(age / STEP_S) * STEP_S - Vector2(size.x / 2.0, size.y) - global_position).round()
	at.y += size.y - shown + beat
	draw_texture_rect_region(pieces_texture, Rect2(at, Vector2(size.x, shown)), Rect2(Vector2(frame * size.x, 0.0), Vector2(size.x, shown)))
	draw_rect(Rect2(at + Vector2(1.0 + beat, shown), Vector2(5.0, 1.0)), Color(FOAM, 0.75))
	draw_rect(Rect2(at + Vector2(size.x - 7.0 - beat, shown), Vector2(5.0, 1.0)), Color(FOAM, 0.75))
