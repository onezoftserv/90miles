class_name RestPicture
extends Control
## quien-duerme (rest-and-sleep "Who sleeps is seen"): what stands over the lines while this
## player's eyes are closed: everybody of the party who rests, sat asleep in their own look at twice its
## size, by the fire they sleep by, under a bit of roof by day, or the family's bed with its net down;
## under them the day's strip, whose marker runs as the night does. A party that rests runs the world several
## times faster (RestKeeper): the fire and whoever breathes keep the viewer's own time. Drawing only.

## What stands by the sleepers.
enum By {NOTHING, FIRE, ROOF, BED}

const FIRE_ART: SpriteFrames = preload("res://assets/art/structures/fire_frames.tres")
## ultima-vuelta: the first island's hut, of which the thatch and its two posts are drawn: a roof is what gives the
## shade a siesta asks for. It was a palm, which gives none.
const ROOF_ART: Texture2D = preload("res://assets/art/structures/lean_to.png")
const THATCH: Rect2 = Rect2(0.0, 0.0, 80.0, 34.0)
## One post for the two sides: the hammock is tied to the other.
const POST: Rect2 = Rect2(69.0, 34.0, 7.0, 37.0)
const POSTS_X: Array[float] = [5.0, 69.0]
const BED_ART: SpriteFrames = preload("res://assets/art/structures/cama_familia_frames.tres")
const NAP: StringName = &"nap_down"
const LIES: StringName = &"downed"
const DRAWN_AT: float = 2.0
## The people's frame, drawn feet down on the ground line.
const FRAME_PX: float = 32.0
## Middle to middle of two sleepers side by side, and of the fire and whoever is next to it.
const APART_PX: float = 40.0
## The ground line under the feet, down from this picture's top, and the picture's size.
const GROUND_PX: float = 70.0
const SIZE_PX: Vector2 = Vector2(320.0, 90.0)
## How far down the strip stands.
const STRIP_Y: float = 82.0
## The light on the ground round a fire: half its width and height, and its colours, the inner last.
const LIGHT_PX: Array[Vector2] = [Vector2(72.0, 14.0), Vector2(46.0, 8.0)]
const LIGHT: Array[Color] = [Color("222034"), Color("45283c")]
const SHADE: Array[Color] = [Color("45283c"), Color("663931")]
const STEP_PX: float = 2.0
## How far behind the sleepers' feet the posts stand.
const ROOF_BACK_PX: float = 4.0
## Where the first z leaves the first sleeper's head, from their feet.
const HEAD_PX: Vector2 = Vector2(12.0, -44.0)

## Where the z rise from, in this picture.
var z_from: Vector2 = Vector2.ZERO
var strip: DayStripView
var _by: By = By.NOTHING
var _who: Array[Dictionary] = []
var _people: Node2D


func _init() -> void:
	size = SIZE_PX
	custom_minimum_size = SIZE_PX
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_people = Node2D.new()
	add_child(_people)
	strip = DayStripView.new()
	strip.size = Vector2(DayStripView.BOX_SIZE)
	strip.position = Vector2(floorf((SIZE_PX.x - strip.size.x) * 0.5), STRIP_Y)
	add_child(strip)


# Set before the pictures' own step of this frame: a parent goes first.
func _process(_delta: float) -> void:
	if is_visible_in_tree():
		keep_time()


## The pictures at their own pace, however fast the world runs now.
func keep_time() -> void:
	for piece: Node in _people.get_children():
		var drawn := piece as AnimatedSprite2D
		if drawn != null:
			drawn.speed_scale = EarClock.at_rate(1.0, Engine.time_scale)


## Draws the sleepers `who` ({slot, pinta}, this player first) with `by` beside them, and the day's
## strip at `time_s` since dawn (none under 0). Built again only when somebody lies down or gets up.
func show_sleepers(who: Array[Dictionary], by: By, time_s: float) -> void:
	strip.visible = time_s >= 0.0
	if strip.visible:
		strip.show_time(time_s)
	if by == _by and who == _who:
		return
	_by = by
	_who = who.duplicate(true)
	_build()
	queue_redraw()


## How many people sleep in it (la-cama: the bed holds them under its net).
func sleepers_shown() -> int:
	return _who.size()


func by_shown() -> By:
	return _by


func _build() -> void:
	for old: Node in _people.get_children():
		_people.remove_child(old)
		old.free()
	var middle: float = SIZE_PX.x * 0.5
	if _by == By.BED:
		_add_frames(_bed_frames(), Bed.LOOK_SLEPT, Vector2(middle, GROUND_PX))
		z_from = Vector2(middle + HEAD_PX.x, GROUND_PX + HEAD_PX.y)
		return
	if _by == By.ROOF:
		_people.add_child(_roof(Vector2(middle, GROUND_PX - ROOF_BACK_PX)))
	var places: Array[float] = places_of(_who.size(), _by == By.FIRE)
	if _by == By.FIRE:
		_add_frames(FIRE_ART, &"lit", Vector2(middle + places[-1], GROUND_PX + 2.0))
	for i: int in _who.size():
		var at := Vector2(middle + places[i], GROUND_PX)
		_add_person(_who[i], at)
		if i == 0:
			z_from = at + HEAD_PX


## Where each of `count` sleepers stands along the ground, from the middle, and last the fire when there
## is one: it burns in the middle of a party, the first two on its two sides.
static func places_of(count: int, fire: bool) -> Array[float]:
	var spots: int = count + (1 if fire else 0)
	var row: Array[float] = []
	for i: int in spots:
		row.append((float(i) - float(spots - 1) * 0.5) * APART_PX)
	if not fire:
		return row
	var at: int = spots / 2
	var hearth: float = row[at]
	row.remove_at(at)
	row.sort_custom(func(a: float, b: float) -> bool: return absf(a - hearth) < absf(b - hearth) or (absf(a - hearth) == absf(b - hearth) and a < b))
	row.append(hearth)
	return row


# The thatch on its posts, its foot's middle at `foot`.
func _roof(foot: Vector2) -> Node2D:
	var roof := Node2D.new()
	roof.scale = Vector2.ONE * DRAWN_AT
	roof.position = foot - Vector2(THATCH.size.x * 0.5, POST.end.y) * DRAWN_AT
	_cut(roof, THATCH, THATCH.position)
	for x: float in POSTS_X:
		_cut(roof, POST, Vector2(x, POST.position.y))
	return roof


func _cut(roof: Node2D, part: Rect2, at: Vector2) -> void:
	var piece := Sprite2D.new()
	piece.texture = ROOF_ART
	piece.centered = false
	piece.region_enabled = true
	piece.region_rect = part
	piece.position = at
	roof.add_child(piece)


func _add_person(who: Dictionary, feet: Vector2) -> void:
	var slot: int = int(who.get("slot", 0))
	var frames: SpriteFrames = LobbyCrew.figure_frames(slot, String(who.get("pinta", "")))
	var person: AnimatedSprite2D = _add_frames(frames, NAP if frames.has_animation(NAP) else LIES, feet)
	person.material = LobbyCrew.clothes_of(slot)


# mijo-y-mija: the bed with everybody's own head on it.
func _bed_frames() -> SpriteFrames:
	var frames: SpriteFrames = BED_ART.duplicate()
	frames.set_frame(Bed.LOOK_SLEPT, 0, FamilyBedLook.slept_in(_who))
	return frames


func _add_frames(frames: SpriteFrames, animation: StringName, feet: Vector2) -> AnimatedSprite2D:
	var drawn := AnimatedSprite2D.new()
	drawn.sprite_frames = frames
	drawn.scale = Vector2.ONE * DRAWN_AT
	var tall: Vector2 = frames.get_frame_texture(animation, 0).get_size()
	drawn.centered = false
	drawn.position = Vector2(feet.x - tall.x * DRAWN_AT * 0.5, feet.y - tall.y * DRAWN_AT).floor()
	drawn.play(animation)
	_people.add_child(drawn)
	return drawn


# The ground they sleep on: the fire's light, or the roof's shade, in flat rows.
func _draw() -> void:
	if _by != By.FIRE and _by != By.ROOF:
		return
	var places: Array[float] = places_of(_who.size(), _by == By.FIRE)
	var middle := Vector2(SIZE_PX.x * 0.5 + (places[-1] if _by == By.FIRE else 0.0), GROUND_PX - 2.0)
	var wide: float = maxf(float(_who.size()) - 1.0, 0.0) * APART_PX * 0.5
	var colours: Array[Color] = LIGHT if _by == By.FIRE else SHADE
	for i: int in LIGHT_PX.size():
		var reach: Vector2 = LIGHT_PX[i] + Vector2(wide, 0.0)
		var y: float = -reach.y
		while y < reach.y:
			var half: float = snappedf(reach.x * sqrt(1.0 - pow((y + 1.0) / reach.y, 2.0)), STEP_PX)
			draw_rect(Rect2(middle.x - half, middle.y + y, half * 2.0, STEP_PX), colours[i])
			y += STEP_PX
