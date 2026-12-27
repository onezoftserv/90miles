class_name StormTaken
extends Node2D
## lo-que-el-ciclon-se-lleva (art-pass "The hurricane is seen to take what it takes"): what the hurricane takes is
## seen going: a copy of the raft's picture, or of a rain catcher's or a still's, as it stood that frame, that the
## wind lifts, breaks and drags over the ground into the nearest water, in about a second and a half. The thing
## itself has gone already and what comes in its place can be used at once: this is drawing only, made on every peer
## as its island hears that the storm is in, from the place alone, so all of them see the same wreck. Whole pixels,
## twelve steps a second, turned by quarters. Where it is off the screen nothing is made. It frees itself.

## Whatever is being taken is in it while it is: what the HUD would put over it waits (`covered`).
const GROUP: StringName = &"storm_takes"
## Longer than any of them lasts, and as long as a guest's screen waits for the host's word of what goes (`waits`).
const LONGEST_S: float = 2.0
const STEP_S: float = 1.0 / 12.0
## How far up a thing is lifted, a step each, before it lets go.
const LIFT: Array[int] = [1, 3, 6, 9, 11]
## How far the wind has moved it meanwhile.
const TUG: Array[int] = [0, 0, 1, 2, 4]
## Where the raft's picture comes apart, in its frame: the four tubes, the boards and the door between the poles'
## lashings, and the two drums.
const CUTS: Array[Rect2i] = [
	Rect2i(3, 8, 13, 23), Rect2i(3, 31, 13, 22), Rect2i(81, 8, 13, 23), Rect2i(81, 31, 13, 22), Rect2i(18, 53, 30, 11),
	Rect2i(48, 53, 31, 11), Rect2i(16, 8, 14, 45), Rect2i(30, 8, 13, 45), Rect2i(43, 8, 18, 45), Rect2i(61, 8, 13, 45), Rect2i(74, 8, 7, 45),
]
## The first six of them roll and slide over the ground; the boards after them fly.
const HEAVY: int = 6
## How far the water is looked for, in tiles, and the ways it is looked for in with the wind blowing west: each with
## the tiles it counts as farther than the wind's own.
const REACH: int = 8
const WAYS: Dictionary[Vector2i, int] = {
	Vector2i(-1, 0): 0, Vector2i(-1, 1): 2, Vector2i(-1, -1): 2, Vector2i(0, 1): 3, Vector2i(0, -1): 3, Vector2i(1, 1): 5, Vector2i(1, -1): 5, Vector2i(1, 0): 6,
}
## With no water in reach a piece is blown this far and is gone.
const BLOWN_PX: float = 150.0
## Steps a piece takes to go under, or to thin away.
const SINKS: int = 3
const DARK: Color = Color("222034")
const SHADE: Color = Color(0.133, 0.125, 0.204, 0.35)
## `restos.png` (the crossing's wreckage): its frames, and those that fly loose off a raft.
const LOOSE: Texture2D = preload("res://assets/art/sea/restos.png")
const LOOSE_FRAMES: int = 6
const LOOSE_FLY: Array[int] = [0, 1, 2, 4]
const CHIPS: Texture2D = preload("res://assets/art/sea/astillas.png")
const SEA: WaterTuning = preload("res://resources/water_tuning.tres")


## One piece on its way.
class Piece:
	var picture: Texture2D = null
	var part: Rect2 = Rect2()
	var mirrored: bool = false
	## Its middle where it stood, and where it ends, in the session's pixels.
	var from: Vector2 = Vector2.ZERO
	var to: Vector2 = Vector2.ZERO
	## The step it lets go at, and how many it is on its way.
	var starts: int = 0
	var steps: int = 9
	var hop: float = 0.0
	var hops: int = 1
	## The steps between two quarter turns (0: it does not turn), and the way it turns.
	var turns_every: int = 0
	var turn: int = 1
	var wet: bool = false
	## Whether it stood in the thing's picture (a loose board only comes out of it).
	var stood: bool = true


var pieces: Array[Piece] = []
var throws: SeaThrows = SeaThrows.new()
## What of the session's ground it is drawn over, from first to last.
var over: Rect2 = Rect2()

var _clock_s: float = 0.0
var _drawn: int = 0
var _last: int = 0
var _breaks_at: Array[Vector2] = []
var _seed: int = 0
var _lifts: int = LIFT.size()
var _veiled: CanvasItem = null


## The raft or the camp piece `thing` of `session` as the storm takes it, on this peer; null when it is off the
## screen or draws nothing. Call it while the thing still stands.
static func take(session: CoopSession, thing: Node2D) -> StormTaken:
	var look: Array[Node2D] = _pictures(thing)
	var still := thing as SolarStill
	if (look.is_empty() and still == null) or not _on_screen(session, thing):
		return null
	var taken := StormTaken.new()
	taken._seed = hash(Vector2i(thing.global_position.round()))
	if thing is Raft:
		taken._break_up(session, look)
	elif still != null:
		# A still has no picture of its own in the tree: it draws itself. Its drop stays behind.
		var frame: Texture2D = PropLook.frame_of(SolarStill.ART, StringName(String(still.look()).trim_suffix(SolarStill.DRIP_SUFFIX)))
		taken._tumble(session, frame, still.global_position + PropLook.top_left(frame.get_size(), SolarStill.ART_FOOT_PX), false)
	else:
		var sprite: Node2D = _largest(look)
		taken._tumble(session, _texture_of(sprite), _corner_of(sprite), _is_mirrored(sprite))
	session.add_child(taken)
	return taken


## Whether something that is being taken lies under `box` of `asker`'s screen.
static func covered(asker: Node, box: Rect2) -> bool:
	if not asker.is_inside_tree():
		return false
	for node: Node in asker.get_tree().get_nodes_in_group(GROUP):
		if (node as CanvasItem).is_visible_in_tree() and box.intersects(node.call(&"busy_rect")):
			return true
	return false


## Whether the HUD's piece in `box` of `asker`'s screen waits as `keeper`'s storm comes in: over what is being taken,
## and on a guest whose own count got there before the host's word, while nobody here knows yet what goes.
static func waits(asker: Node, keeper: HurricaneKeeper, box: Rect2) -> bool:
	var blown_s: float = keeper.elapsed_s()
	return covered(asker, box) or (blown_s >= 0.0 and blown_s < LONGEST_S and not keeper.has_broken())


func _init() -> void:
	name = "StormTaken"
	# Over whoever is there: it is off the ground.
	z_index = 1
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_to_group(&"art_view")
	add_to_group(GROUP)
	throws.small_art = SEA.small_splash_texture
	throws.chip_art = CHIPS
	throws.drift_px = 0.0


func _process(delta: float) -> void:
	step(EarClock.s(delta))


func _exit_tree() -> void:
	_unveil()


## What comes in the thing's place, `look`, is drawn once this has gone by.
func veil(look: CanvasItem) -> void:
	_veiled = look
	if look != null:
		look.visible = false


func _unveil() -> void:
	if is_instance_valid(_veiled):
		_veiled.visible = true
	_veiled = null


## Where it is drawn on the screen, from first to last.
func busy_rect() -> Rect2:
	return get_global_transform_with_canvas() * over if is_inside_tree() else Rect2()


## One frame of `delta` seconds.
func step(delta: float) -> void:
	_clock_s += delta
	var now: int = floori(_clock_s / STEP_S)
	var moved: bool = throws.step(delta)
	if now == _drawn and not moved:
		return
	if _drawn < _lifts and now >= _lifts:
		for index: int in _breaks_at.size():
			throws.splinters(_breaks_at[index], 6, StormRampTuning.standard().wind_side, _seed + index)
	# The place shows as the last piece leaves it.
	if now >= _lifts + 4:
		_unveil()
	_drawn = now
	if now > _last:
		# Only its spray is left: nothing has to wait for that.
		remove_from_group(GROUP)
		if throws.is_empty():
			queue_free()
			return
	queue_redraw()


## The step it is drawn at.
func drawn_step() -> int:
	return _drawn


# A raft: its picture in pieces, what it was fitted with, and loose boards out of the middle of it.
func _break_up(session: CoopSession, look: Array[Node2D]) -> void:
	var hull: Node2D = _largest(look)
	for sprite: Node2D in look:
		var texture: Texture2D = _texture_of(sprite)
		var at: Vector2 = _corner_of(sprite) - session.global_position
		if sprite != hull:
			_add(texture, Rect2(Vector2.ZERO, texture.get_size()), at, _is_mirrored(sprite))
			continue
		var whole: Image = texture.get_image()
		for index: int in CUTS.size():
			var cut: Rect2i = CUTS[index]
			var piece: Piece = _add(ImageTexture.create_from_image(cut_out(whole, cut)), Rect2(Vector2.ZERO, cut.size + Vector2i(2, 2)), at + Vector2(cut.position) - Vector2.ONE)
			if index < HEAVY:
				piece.hop = 4.0
				piece.hops = 2
				piece.turns_every = 0 if index >= HEAVY - 2 else 3
		var size := Vector2(whole.get_size())
		var part := Vector2(LOOSE.get_width() / float(LOOSE_FRAMES), LOOSE.get_height())
		for index: int in LOOSE_FLY.size():
			var spot := Vector2(size.x * (index + 1.0) / (LOOSE_FLY.size() + 1.0), size.y / 2.0)
			var piece: Piece = _add(LOOSE, Rect2(Vector2(LOOSE_FLY[index] * part.x, 0.0), part), at + (spot - part / 2.0).round())
			piece.stood = false
			piece.hop = 26.0
			piece.turns_every = 1 + index % 2
			_breaks_at.append(at + spot)
	_send(session)


# A rain catcher or a still: in one piece, end over end.
func _tumble(session: CoopSession, texture: Texture2D, corner: Vector2, mirrored: bool) -> void:
	_lifts = 2
	var piece: Piece = _add(texture, Rect2(Vector2.ZERO, texture.get_size()), corner.round() - session.global_position, mirrored)
	piece.hop = 9.0
	piece.hops = 3
	piece.turns_every = 2
	_send(session)


func _add(picture: Texture2D, part: Rect2, corner: Vector2, mirrored: bool = false) -> Piece:
	var piece := Piece.new()
	piece.picture = picture
	piece.part = part
	piece.mirrored = mirrored
	piece.from = corner + (part.size / 2.0).floor()
	pieces.append(piece)
	return piece


# Where each goes and when: into the water that is nearest, or off with the wind.
func _send(session: CoopSession) -> void:
	var middle := Rect2(pieces[0].from, Vector2.ZERO)
	for piece: Piece in pieces:
		middle = middle.expand(piece.from)
	var way: Vector2i = way_out(session.terrain, middle.get_center(), StormRampTuning.standard().wind_side)
	over = Rect2(middle.position, middle.size)
	for index: int in pieces.size():
		var piece: Piece = pieces[index]
		var luck: float = SeaThrows.share_of(_seed, index, 3)
		var flies: bool = piece.hops == 1
		if flies and piece.stood:
			piece.hop = 10.0 + roundf(SeaThrows.share_of(_seed, index, 4) * 14.0)
			piece.turns_every = 2 + index % 3
		piece.turn = 1 if way.x > 0 or (way.x == 0 and index % 2 == 0) else -1
		piece.starts = _lifts + (index % 3 if piece.stood else 0)
		piece.steps = 7 + roundi(luck * 3.0)
		piece.to = _end_of(session.terrain, piece.from, way, luck)
		piece.wet = TerrainQuery.is_water(session.terrain.terrain_at(_cell(piece.to)))
		if piece.wet:
			throws.splash(piece.to + Vector2(0.0, 3.0), true, (piece.starts + piece.steps) * STEP_S, index % 2 == 0)
		_last = maxi(_last, piece.starts + piece.steps + SINKS)
		var reach: float = maxf(piece.part.size.x, piece.part.size.y) / 2.0
		over = over.merge(Rect2(piece.from, Vector2.ZERO).grow(reach)).merge(Rect2(piece.to, Vector2.ZERO).grow(reach))


## The way from `at` to the water of `terrain` that is nearest within REACH tiles, a way against the wind (`wind`,
## -1 west) counting as so many tiles more; the wind's with no water in reach.
static func way_out(terrain: TerrainQuery, at: Vector2, wind: float) -> Vector2i:
	var turned: int = -1 if wind > 0.0 else 1
	var best := Vector2i(-turned, 0)
	var least: int = 100
	for way: Vector2i in WAYS:
		var to := Vector2i(way.x * turned, way.y)
		for far: int in range(1, REACH + 1):
			if not TerrainQuery.is_water(terrain.terrain_at(_cell(at) + to * far)):
				continue
			if far + WAYS[way] < least:
				least = far + WAYS[way]
				best = to
			break
	return best


# Where the piece that stood at `from` ends: a tile and more past the first water on its way.
static func _end_of(terrain: TerrainQuery, from: Vector2, way: Vector2i, luck: float) -> Vector2:
	for far: int in range(1, REACH + 4):
		if TerrainQuery.is_water(terrain.terrain_at(_cell(from) + way * far)):
			return (from + Vector2(way) * (IslandLayout.TILE * (far + 1.0) + luck * 28.0)).round()
	return (from + Vector2(way).normalized() * (BLOWN_PX + luck * 28.0)).round()


static func _cell(at: Vector2) -> Vector2i:
	return Vector2i((at / float(IslandLayout.TILE)).floor())


## The part `cut` of `whole` with one pixel round it: dark where it was joined to the rest, for a broken end has an
## outline as the rest has.
static func cut_out(whole: Image, cut: Rect2i) -> Image:
	var size: Vector2i = cut.size + Vector2i(2, 2)
	var piece := Image.create_empty(size.x, size.y, false, Image.FORMAT_RGBA8)
	var bounds := Rect2i(Vector2i.ZERO, whole.get_size())
	for y: int in size.y:
		for x: int in size.x:
			var at := Vector2i(x, y) + cut.position - Vector2i.ONE
			if not bounds.has_point(at) or whole.get_pixelv(at).a <= 0.0:
				continue
			if cut.has_point(at):
				piece.set_pixel(x, y, whole.get_pixelv(at))
				continue
			var inside: Vector2i = at.clamp(cut.position, cut.end - Vector2i.ONE)
			if absi(at.x - inside.x) + absi(at.y - inside.y) == 1 and bounds.has_point(inside) and whole.get_pixelv(inside).a > 0.0:
				piece.set_pixel(x, y, DARK)
	return piece


func _draw() -> void:
	for piece: Piece in pieces:
		_draw_piece(piece)
	throws.draw(self, Vector2.ZERO)


func _draw_piece(piece: Piece) -> void:
	var age: int = _drawn - piece.starts
	if age >= piece.steps + SINKS or (not piece.stood and age < 0):
		return
	var ground: Vector2 = piece.from
	var up: float = 0.0
	var quarter: int = 0
	var tint := Color.WHITE
	if age < 0:
		# Lifted all together.
		var lift: int = mini(_drawn, LIFT.size() - 1)
		ground.x += signf(piece.to.x - piece.from.x) * TUG[lift]
		up = LIFT[lift]
	else:
		var gone: float = minf(age / float(piece.steps), 1.0)
		ground = piece.from.lerp(piece.to, gone * (0.6 + 0.4 * gone))
		up = maxf(LIFT[_lifts - 1] * (1.0 - gone * 2.0), 0.0) + absf(sin(PI * gone * piece.hops)) * piece.hop
		quarter = 0 if piece.turns_every == 0 else (mini(age, piece.steps) / piece.turns_every) * piece.turn
		if age >= piece.steps:
			tint.a = 1.0 - (age - piece.steps + 1.0) / (SINKS + 1.0)
	if up > 0.0 and age < piece.steps:
		var wide: float = floorf(piece.part.size.x * 0.4)
		draw_rect(Rect2((ground + Vector2(-wide, piece.part.size.y / 2.0 - 2.0)).round(), Vector2(wide * 2.0, 3.0)), SHADE)
	var place := Transform2D(Vector2.ZERO, Vector2.ZERO, (ground - Vector2(0.0, up)).round())
	match posmod(quarter, 4):
		0:
			place.x = Vector2.RIGHT
			place.y = Vector2.DOWN
		1:
			place.x = Vector2.DOWN
			place.y = Vector2.LEFT
		2:
			place.x = Vector2.LEFT
			place.y = Vector2.UP
		3:
			place.x = Vector2.UP
			place.y = Vector2.RIGHT
	draw_set_transform_matrix(place)
	var box := Rect2(-(piece.part.size / 2.0).floor(), piece.part.size)
	if piece.mirrored:
		box.size.x = -box.size.x
	draw_texture_rect_region(piece.picture, box, piece.part, tint)
	draw_set_transform_matrix(Transform2D.IDENTITY)


# Every picture that is drawn of `thing` now, from the back to the front.
static func _pictures(thing: Node2D) -> Array[Node2D]:
	var found: Array[Array] = []
	for node: Node in thing.find_children("*", "", true, false):
		if not (node is Sprite2D or node is AnimatedSprite2D) or not (node as Node2D).is_visible_in_tree() or node.name == &"Shadow" or _texture_of(node) == null:
			continue
		var level: int = 0
		var up: Node = node
		while up != thing and up is CanvasItem:
			level += (up as CanvasItem).z_index
			up = up.get_parent()
		found.append([level, found.size(), node])
	found.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0] or (a[0] == b[0] and a[1] < b[1]))
	var pictures: Array[Node2D] = []
	for entry: Array in found:
		pictures.append(entry[2])
	return pictures


static func _largest(look: Array[Node2D]) -> Node2D:
	var best: Node2D = look[0]
	for sprite: Node2D in look:
		if _texture_of(sprite).get_size().x * _texture_of(sprite).get_size().y > _texture_of(best).get_size().x * _texture_of(best).get_size().y:
			best = sprite
	return best


static func _texture_of(sprite: Node2D) -> Texture2D:
	if sprite is Sprite2D:
		return (sprite as Sprite2D).texture
	var lively := sprite as AnimatedSprite2D
	if lively.sprite_frames == null or not lively.sprite_frames.has_animation(lively.animation):
		return null
	return lively.sprite_frames.get_frame_texture(lively.animation, lively.frame)


# The top left corner of `sprite`'s picture on the ground, its own scale and skew left out.
static func _corner_of(sprite: Node2D) -> Vector2:
	var size: Vector2 = _texture_of(sprite).get_size()
	var corner: Vector2 = sprite.get(&"offset")
	if sprite.get(&"centered"):
		corner -= size / 2.0
	return (sprite.global_position + corner).round()


static func _is_mirrored(sprite: Node2D) -> bool:
	return sprite.get(&"flip_h")


static func _on_screen(session: CoopSession, thing: Node2D) -> bool:
	if not session.is_inside_tree():
		return false
	var at: Vector2 = thing.get_global_transform_with_canvas().origin
	return thing.get_viewport_rect().grow(CreatureLook.SCREEN_MARGIN_PX).has_point(at)
