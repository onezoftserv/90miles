class_name TeammatePointers
extends Control
## teammate-pointers, ui-shell "Off-screen teammate pointers": while a living teammate on the same
## island has their centre off screen, one 9×9 arrow points at them from where the line from the
## view's centre to them crosses the raft-site arrow's FRAME, in the same eight directions and with
## the same two kit icons, tinted green. A downed teammate's arrow is red, blinks (steady with
## reduce flashes on) and carries their name beside it. por-donde-anda: with two or more teammates to
## find, every pointer says whose it is, in the colour of its square in the crew list: the start of the name, or its first
## letter where that has no room, never the same for two of them (ShortNames). A pointer never covers a HUD window, the
## raft-site arrow or another pointer: it steps along the frame's edge until it is clear, and stays
## away where no step is. All of them go while the local player is at sea or a screen, the crafting
## list or a sign note is up. Alone there is no teammate and nothing is drawn (no companion NPC
## exists yet). Drawing only: it reads the positions and states every peer already has.
## la-pantalla-responde: a pointer nudges once the way it points when its teammate leaves the view.

const TUNING_PATH: String = "res://resources/teammate_pointer_tuning.tres"
## The name's row height in pixels.
const NAME_HEIGHT: float = 10.0
## What an accent takes over a capital, for a name that stands under its arrow.
const ACCENT_PX: float = 2.0

## The two 9×9 kit arrows (set in run_hud.tscn): straight pointing east, diagonal pointing north-east.
@export var straight: Texture2D = null
@export var diagonal: Texture2D = null

var tuning: TeammatePointerTuning = load(TUNING_PATH) as TeammatePointerTuning
var session: CoopSession = null
var local_peer: int = CoopSession.HOST_ID
## Maps a point of the world's canvas into HUD pixels (RunHud.world_to_hud).
var to_hud: Callable = func(point: Vector2) -> Vector2: return point
## Whether the HUD wants the pointers away (a screen, the crafting list or a sign note).
var held: bool = false
## The rects no pointer covers: the HUD's windows (RunHud.panel_rects) and the raft-site arrow.
var avoid: Callable = func() -> Array[Rect2]: return []
## ningun-nombre-tapao: the names over the friends' heads that are drawn (RunHud.name_rects). No name of an arrow is
## written on them, and an arrow steps off them, or to where its own name does (ni-la-flecha), if it has a place to.
## cada-flecha-su-nombre: the raft's arrow is one of these (RunHud.mate_read_rects).
var over_heads: Callable = func() -> Array[Rect2]: return []
## cada-flecha-su-nombre: and the strips of health under those names (RunHud.strip_rects), while there is a place without them.
var strips: Callable = func() -> Array[Rect2]: return []
## sin-fiarse-del-color: whether the raft's arrow shows with no picture: then a lone friend's says whose it is, or only
## their colours would tell one from the other.
var unsaid: Callable = func() -> bool: return false

var _marks: Array[Mark] = []
var _blink_s: float = 0.0
var _blink_on: bool = true
## body-tells "Death moment": the seconds left of each peer's emphasis, and how much larger an
## emphasised pointer is drawn.
var _emphasis: Dictionary[int, float] = {}
var _emphasis_scale: float = 2.0
# la-pantalla-responde: how long each teammate out of view has been so, up to the nudge's end.
var _away_s: Dictionary[int, float] = {}
const NUDGE: PackedFloat32Array = [1.0, 2.0, 2.0, 1.0]


## One pointer on show.
class Mark:
	extends RefCounted

	var peer_id: int = 0
	var rect: Rect2 = Rect2()
	var octant: int = -1
	var downed: bool = false
	var player_name: String = ""
	## The colour of the name.
	var ink: Color = Color.WHITE
	## Where the name is drawn; empty with no name.
	var name_rect: Rect2 = Rect2()
	## body-tells: drawn larger for the moment after the teammate went down.
	var emphasised: bool = false
	## la-pantalla-responde: how far along its way the arrow is drawn from its rect.
	var nudge_px: float = 0.0

	func direction() -> Vector2i:
		return SiteArrow.DIRECTIONS[octant] if octant >= 0 else Vector2i.ZERO

	func same(other: Mark) -> bool:
		return peer_id == other.peer_id and rect == other.rect and octant == other.octant \
			and downed == other.downed and player_name == other.player_name and name_rect == other.name_rect \
			and emphasised == other.emphasised and ink == other.ink and nudge_px == other.nudge_px


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_preset(Control.PRESET_FULL_RECT)


## Places the pointers for this frame, or hides them. `delta` moves the downed blink.
func tick(delta: float = 0.0) -> void:
	var marks: Array[Mark] = []
	for peer_id: int in _emphasis.keys():
		_emphasis[peer_id] -= maxf(delta, 0.0)
		if _emphasis[peer_id] <= 0.0:
			_emphasis.erase(peer_id)
	if not held and tuning != null and is_instance_valid(session) and not session.has_left(local_peer):
		var blocked: Array[Rect2] = []
		blocked.assign(avoid.call())
		var read: Array[Rect2] = []
		read.assign(over_heads.call())
		var health: Array[Rect2] = []
		health.assign(strips.call())
		# cada-flecha-su-nombre: where the first letters of each arrow placed go.
		var letters_at: Array[Rect2] = []
		var party: Array[int] = targets()
		var named: PackedStringArray = PackedStringArray(party.map(func(peer_id: int) -> String: return session.player_name(peer_id)))
		var downed_names: PackedStringArray = ShortNames.starts_of(named, tuning.name_glyphs)
		var names_all: bool = party.size() >= 2 or unsaid.call()
		var standing_names: PackedStringArray = ShortNames.starts_of(named, tuning.standing_glyphs)
		var letters: PackedStringArray = ShortNames.letters_of(named)
		for peer_id: int in party:
			var player := session.body(peer_id)
			var point: Vector2 = to_hud.call(player.get_global_transform_with_canvas().origin)
			if SiteArrow.VIEW.has_point(point):
				_away_s.erase(peer_id)
				continue
			_away_s[peer_id] = minf(_away_s.get(peer_id, -maxf(delta, 0.0)) + maxf(delta, 0.0), 1.0)
			# sin-fiarse-del-color: with nothing blinking only the size says it, so it lasts as long as they are down.
			var large: bool = player.meters.downed and (_emphasis.has(peer_id) or HurtCues.reduce_flashes)
			var size: Vector2 = SiteArrow.ARROW_SIZE * (roundf(_emphasis_scale) if large else 1.0)
			var mark := Mark.new()
			mark.peer_id = peer_id
			mark.octant = SiteArrow.octant_of(point)
			var named_now: bool = player.meters.downed or names_all
			var says: String = (downed_names if player.meters.downed else standing_names)[party.find(peer_id)] if named_now else ""
			var letter: String = letters[party.find(peer_id)] if named_now else ""
			var rect: Rect2 = _place_of(SiteArrow.place(point, SiteArrow.frame, size), mark.direction(), says, letter, blocked, read, health, letters_at)
			if not rect.has_area():
				continue
			mark.rect = rect
			var nudged: int = floori(_away_s[peer_id] / SiteArrow.NUDGE_STEP_S + 0.01)
			mark.nudge_px = NUDGE[nudged] if nudged < NUDGE.size() else 0.0
			mark.downed = player.meters.downed
			mark.emphasised = large
			blocked.append(rect)
			if named_now:
				letters_at.append(_beside(mark, letter))
			if mark.downed:
				mark.ink = tuning.downed_name_color
				for text: String in [says, letter] as Array[String]:
					var beside: Rect2 = _beside(mark, text)
					if not _touches(beside, blocked + read):
						mark.player_name = text
						mark.name_rect = beside
						blocked.append(beside)
						read.append(beside)
						break
			marks.append(mark)
		# After every arrow has its place, so no name pushes another's arrow away.
		if names_all:
			_name_the_standing(marks, blocked + read, party, named)
	var any_downed: bool = false
	for mark: Mark in marks:
		any_downed = any_downed or mark.downed
	var blink_on: bool = true
	if any_downed and tuning != null and not HurtCues.reduce_flashes:
		_blink_s += maxf(delta, 0.0)
		blink_on = fmod(_blink_s * tuning.blink_hz, 1.0) < 0.5
	else:
		_blink_s = 0.0
	if blink_on != _blink_on or not _same(marks, _marks):
		_marks = marks
		_blink_on = blink_on
		queue_redraw()


# Where the arrow at `usual` that points `way` and will say `says`, or its short `letter`, goes: clear of all that is
# `blocked`, and of the names (`read`) and the `health` over the heads where it can be. ni-la-flecha: and one step more where
# only what it says would lie on one of those: whoever is down was left with an arrow and no name, beside a friend who had
# theirs. cada-flecha-su-nombre: or where its letters would lie on another arrow's (`letters_at`): of two who fell in one
# place, one arrow was nobody's.
func _place_of(usual: Rect2, way: Vector2i, says: String, letter: String, blocked: Array[Rect2], read: Array[Rect2], health: Array[Rect2], letters_at: Array[Rect2]) -> Rect2:
	var rect := Rect2()
	var none: Array[Rect2] = []
	for kept: Array[Rect2] in [read + health, read, none] as Array[Array]:
		if not rect.has_area():
			rect = clear_place(usual, blocked + kept, tuning.slide_step_px, tuning.slide_tries)
	if says.is_empty() or not rect.has_area() or _touches(rect, read):
		return rect
	if not _touches(_said_at(rect, way, says), read + health) and not _touches(_said_at(rect, way, letter), letters_at):
		return rect
	for text: String in [says, letter] as Array[String]:
		for kept: Array[Rect2] in [read + health, read] as Array[Array]:
			for n: int in tuning.slide_tries * 2 + 1:
				var moved: Rect2 = stepped(usual, n, tuning.slide_step_px, SiteArrow.frame)
				if moved.has_area() and not _touches(moved, blocked + kept) and not _touches(_said_at(moved, way, text), blocked + kept) \
						and not _touches(_said_at(moved, way, letter), letters_at):
					return moved
	return rect


func _said_at(rect: Rect2, way: Vector2i, text: String) -> Rect2:
	return name_place(rect, way, name_width(text), tuning.name_gap_px)


# por-donde-anda: whose arrow each is, for the teammates on their feet: the start of the name, or its first
# letter where that touches something, or nothing. con-nombre-y-apellido: friends who go the same way have their
# first letters, each under its own arrow, or one's name reads as the name of all.
func _name_the_standing(marks: Array[Mark], blocked: Array[Rect2], party: Array[int], named: PackedStringArray) -> void:
	var starts: PackedStringArray = ShortNames.starts_of(named, tuning.standing_glyphs)
	var letters: PackedStringArray = ShortNames.letters_of(named)
	var names: Dictionary[Mark, String] = {}
	var places: Dictionary[Mark, Rect2] = {}
	for mark: Mark in marks:
		if not mark.downed:
			names[mark] = starts[party.find(mark.peer_id)]
			places[mark] = _beside(mark, names[mark])
	for mark: Mark in names:
		mark.ink = TeammateBlock.ink_of(session.body(mark.peer_id).look_slot)
		var together: bool = names.keys().any(func(other: Mark) -> bool:
			return other != mark and (places[mark].intersects(places[other]) or places[mark].intersects(other.rect) or places[other].intersects(mark.rect)))
		for text: String in ([] if together else [names[mark]]) + [letters[party.find(mark.peer_id)]]:
			var beside: Rect2 = _beside(mark, text)
			if not text.is_empty() and not _touches(beside, blocked):
				mark.player_name = text
				mark.name_rect = beside
				blocked.append(beside)
				break


func _beside(mark: Mark, text: String) -> Rect2:
	return _said_at(mark.rect, mark.direction(), text)


## The peers a pointer may point at, the downed first, then by peer id: every other player who is
## alive, on the local player's island and drawn in the world. te-llevan-preso: whoever the guard is taking is drawn,
## and out of play.
func targets() -> Array[int]:
	var found: Array[int] = []
	if not is_instance_valid(session):
		return found
	var standing: Array[int] = []
	for peer_id: int in session.peer_ids():
		if peer_id == local_peer:
			continue
		var player := session.body(peer_id)
		if player == null or player.meters == null or player.meters.dead or session.off_island(peer_id) \
				or not player.is_inside_tree() or not player.is_visible_in_tree():
			continue
		if player.meters.downed:
			found.append(peer_id)
		else:
			standing.append(peer_id)
	found.append_array(standing)
	return found


## body-tells "Death moment": for `seconds` from now, `peer_id`'s pointer is drawn `scale` times
## larger while they are downed and out of view, so "go get them" reads at once, and what keeps clear of it
## keeps clear of all of it; a teammate in view has no pointer, and this adds none.
func emphasise(peer_id: int, seconds: float, scale: float = 2.0) -> void:
	if seconds <= 0.0:
		_emphasis.erase(peer_id)
		return
	_emphasis[peer_id] = seconds
	_emphasis_scale = maxf(scale, 1.0)


## Whether `peer_id`'s pointer is in its emphasis time now.
func emphasised(peer_id: int) -> bool:
	return _emphasis.has(peer_id)


## The pointers on show.
func pointers() -> Array[Mark]:
	return _marks


## The pointer at `peer_id`'s player, or null while there is none.
func pointer_of(peer_id: int) -> Mark:
	for mark: Mark in _marks:
		if mark.peer_id == peer_id:
			return mark
	return null


## `rect` itself where it touches none of `blocked`; otherwise the nearest place along its edge of
## the frame, `step` pixels at a time and at most `tries` steps each way, that stays inside
## `frame` and touches none; an empty rect where there is no such place.
static func clear_place(rect: Rect2, blocked: Array[Rect2], step: float, tries: int, frame: Rect2 = SiteArrow.frame) -> Rect2:
	for n: int in tries * 2 + 1:
		var moved: Rect2 = stepped(rect, n, step, frame)
		if moved.has_area() and not _touches(moved, blocked):
			return moved
	return Rect2()


## The `n`th place to look at along the edge `rect` is on, the nearest first; an empty rect where it is out of `frame`.
static func stepped(rect: Rect2, n: int, step: float, frame: Rect2) -> Rect2:
	var on_side: bool = rect.position.x <= frame.position.x or rect.end.x >= frame.end.x
	var along: Vector2 = Vector2.DOWN if on_side else Vector2.RIGHT
	# 0, +1, -1, +2, -2, ...
	var steps: int = (n + 1) / 2 * (1 if n % 2 == 1 else -1)
	var moved := Rect2(rect.position + along * step * float(steps), rect.size)
	return moved if frame.encloses(moved) else Rect2()


## Where a name `width` pixels wide goes beside the arrow at `rect` pointing `direction`: on the
## arrow's inner side (towards the view's centre), `gap` pixels off, kept inside SiteArrow.FRAME.
static func name_place(rect: Rect2, direction: Vector2i, width: float, gap: float) -> Rect2:
	var frame: Rect2 = SiteArrow.frame
	var size := Vector2(ceilf(width), name_height())
	var centre: Vector2 = rect.get_center()
	var at := Vector2(centre.x - size.x / 2.0, centre.y - size.y / 2.0)
	var on_side: bool = rect.position.x <= frame.position.x or rect.end.x >= frame.end.x
	if on_side:
		at.x = rect.end.x + gap if rect.position.x <= frame.position.x else rect.position.x - gap - size.x
	elif direction.y < 0 or (direction.y == 0 and centre.y < frame.get_center().y):
		# con-ojos-frescos: the accent of a capital stands over its letter.
		at.y = rect.end.y + gap + ACCENT_PX
	else:
		at.y = rect.position.y - gap - size.y
	at = at.clamp(frame.position, (frame.end - size).max(frame.position))
	return Rect2(at.floor(), size)


## The width of `text` in the HUD's font.
func name_width(text: String) -> float:
	return Letra.width_px(text)


## que-se-vea-de-lejos: the height of a name in the letters of now.
static func name_height() -> float:
	return NAME_HEIGHT + Letra.row_px() - Letra.ROW_PX[Letra.Size.NORMAL]


static func _touches(rect: Rect2, blocked: Array[Rect2]) -> bool:
	for other: Rect2 in blocked:
		if rect.intersects(other):
			return true
	return false


static func _same(a: Array[Mark], b: Array[Mark]) -> bool:
	if a.size() != b.size():
		return false
	for i: int in a.size():
		if not a[i].same(b[i]):
			return false
	return true


func _draw() -> void:
	if tuning == null:
		return
	var font: Font = Letra.font()
	for mark: Mark in _marks:
		# As SiteArrow: even octants are the straight arrow turned from east, odd ones the diagonal
		# turned from north-east, each by whole quarter turns.
		var texture: Texture2D = straight if mark.octant % 2 == 0 else diagonal
		if texture != null:
			var quarter_turns: int = mark.octant / 2 if mark.octant % 2 == 0 else ((mark.octant + 1) / 2) % 4
			var colour: Color = tuning.tint
			if mark.downed:
				colour = tuning.downed_tint if _blink_on else Color.WHITE
			# body-tells: an emphasised pointer is the same arrow at a whole multiple of its size.
			var grown: Vector2 = mark.rect.size / SiteArrow.ARROW_SIZE
			draw_set_transform(mark.rect.get_center() + Vector2(mark.direction()) * mark.nudge_px, float(quarter_turns) * PI / 2.0, grown)
			draw_texture(texture, -SiteArrow.ARROW_SIZE / 2.0, colour)
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		if mark.name_rect.has_area():
			var base := Vector2(mark.name_rect.position.x, mark.name_rect.end.y - (0.0 if Letra.is_large() else 2.0))
			draw_string_outline(font, base, mark.player_name, HORIZONTAL_ALIGNMENT_LEFT, -1.0, Letra.font_px(), 2, HudStyle.OUTLINE)
			draw_string(font, base, mark.player_name, HORIZONTAL_ALIGNMENT_LEFT, -1.0, Letra.font_px(), mark.ink)
