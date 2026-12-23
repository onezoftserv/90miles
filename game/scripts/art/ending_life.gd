class_name EndingLife
extends Node
## de-una-pantalla-a-otra (endings-progression "The ending's picture lives"; design D6): what moves in an
## ending's picture while its scene is read. The people breathe, each out of step with the next; the palms
## give a pixel to the breeze; one lamp of the coast goes out for a moment now and then; by day a gull
## crosses over them with its shadow under it; and a place that is all water (the cutter's deck) rides the
## swell. Everything is found in the picture that was built (its figures, its palms by their file, its
## lamps, its ground, its hour), so a new drawing of it lives the same. Whole pixels and few steps; each is
## a pure function of the seconds since the picture came up and an index, so host and clients agree. The
## album's stamps have none of it: they are photos.

## A gull came into the picture.
signal gull_crossed

const NODE_NAME: StringName = &"Life"
## The island's own breath: a pixel up for this long, then a pixel down (BounceTuning).
const BREATH_HALF_S: float = 0.9
## From one figure's breath to the next one's.
const BREATH_APART_S: float = 0.37
## Where a figure grows its pixel, from the top of what is drawn of it: at the chest, so the head and the
## shoulders rise whole and the feet stay.
const CHEST: float = 0.6
## A palm's crown leans a pixel for this long, then stands; the crown is the part over CROWN.
const SWAY_HALF_S: float = 1.3
const SWAY_APART_S: float = 0.55
const CROWN: float = 0.5
const PALM_FILE: String = "palm"
## Twice a second one lamp, never the same twice running, is out for this long.
const LAMP_EVERY_S: float = 0.5
const LAMP_OUT_S: float = 0.2
## A gull crosses every GULL_EVERY_S, the first soon after the picture comes up; a pixel a frame.
const GULL_FRAMES: SpriteFrames = preload("res://assets/art/creatures/galleguito_frames.tres")
const GULL_ANIMATION: StringName = &"hover_side"
const GULL_EVERY_S: float = 10.0
const GULL_FIRST_S: float = 1.6
const GULL_PX_PER_S: float = 60.0
const GULL_FPS: float = 10.0
## The heights (px from the top) it crosses at, in turn, and how far under it its shadow falls.
const GULL_LANES: PackedFloat32Array = [24.0, 38.0, 16.0]
const GULL_UP_PX: float = 30.0
const GULL_MARGIN_PX: float = 24.0
## Darker than this is night: the gulls sleep.
const DAY_LUMINANCE: float = 0.55
## The swell of the capture's sea (CaptureSea).
const SWELL_HALF_S: float = 1.3

## Seconds since the picture came up.
var clock_s: float = 0.0
# Per figure: {sprite, still, breath, offset}; per palm the same, `breath` being its leaning drawing.
var _people: Array[Dictionary] = []
var _palms: Array[Dictionary] = []
var _lamps: EndingPicture.Lamps = null
var _gull: Node2D = null
var _bird: Sprite2D = null
# What rides the swell, when the whole place is afloat.
var _afloat: Array[Node2D] = []


## Gives `picture`, already built, its life. Once.
static func give(picture: EndingPicture) -> EndingLife:
	var life := EndingLife.new()
	life.name = NODE_NAME
	life._find(picture)
	picture.add_child(life)
	life.show_at(0.0)
	return life


func _process(delta: float) -> void:
	show_at(clock_s + delta)


## The picture as it stands `seconds` after it came up.
func show_at(seconds: float) -> void:
	clock_s = seconds
	for index: int in _people.size():
		_turn(_people[index], breathes_in(index, seconds))
	for index: int in _palms.size():
		_turn(_palms[index], leans(index, seconds))
	if _lamps != null:
		_lamps.out = -1 if HurtCues.reduce_flashes else lamp_out(_lamps.points.size(), seconds)
	if _gull != null:
		_fly(seconds)
	for part: Node2D in _afloat:
		part.position.y = swell_px(seconds)


## Whether figure `index` stands a pixel taller now.
static func breathes_in(index: int, seconds: float) -> bool:
	return posmod(floori((seconds + index * BREATH_APART_S) / BREATH_HALF_S), 2) == 1


## Whether palm `index` leans now.
static func leans(index: int, seconds: float) -> bool:
	return posmod(floori((seconds + index * SWAY_APART_S) / SWAY_HALF_S), 2) == 1


## Which of `count` lamps is out now, or -1.
static func lamp_out(count: int, seconds: float) -> int:
	if count < 2 or fposmod(seconds, LAMP_EVERY_S) >= LAMP_OUT_S:
		return -1
	# Steps of one and two thirds of the row: no two running are the same or side by side.
	var turn: int = floori(seconds / LAMP_EVERY_S)
	var step: int = maxi(1, floori(count * 0.618))
	while step > 1 and _shares_a_factor(step, count):
		step -= 1
	return posmod(turn * step, count)


## Pixels the place has gone down with the swell now.
static func swell_px(seconds: float) -> float:
	return float(posmod(floori(seconds / SWELL_HALF_S), 2))


## Where the gull of crossing `turn` is after `seconds` of it, across the view: it goes one way and the
## next one comes back.
static func gull_x(turn: int, seconds: float) -> float:
	var gone: float = seconds * GULL_PX_PER_S - GULL_MARGIN_PX
	return roundf(EndingArtData.VIEW.x - gone if posmod(turn, 2) == 1 else gone)


static func _shares_a_factor(a: int, b: int) -> bool:
	while b != 0:
		var rest: int = a % b
		a = b
		b = rest
	return a > 1


func _find(picture: EndingPicture) -> void:
	var stage := picture.get_node_or_null(NodePath(EndingPicture.STAGE_NAME)) as Node2D
	if stage == null:
		return
	for child: Node in stage.get_children():
		var figure := child.get_node_or_null(^"Sprite") as Sprite2D
		if figure != null:
			_people.append(_two_of(figure, _breath_of))
		elif child is Sprite2D and _is_palm((child as Sprite2D).texture):
			_palms.append(_two_of(child as Sprite2D, _lean_of))
	var layer: Node = picture.get_node_or_null(NodePath(EndingPicture.LAMPS_NAME))
	if layer != null and layer.get_child_count() > 0:
		_lamps = layer.get_child(0) as EndingPicture.Lamps
	if picture.art != null and picture.art.tint.get_luminance() >= DAY_LUMINANCE:
		_gull = _made_gull()
		picture.add_child(_gull)
	if _is_all_water(picture.terrain):
		_afloat.append(stage)
		var flat := picture.get_node_or_null(NodePath(EndingPicture.FLAT_NAME)) as Node2D
		if flat != null:
			_afloat.append(flat)


static func _is_palm(texture: Texture2D) -> bool:
	return texture != null and texture.resource_path.get_file().begins_with(PALM_FILE)


static func _is_all_water(ground: GridTerrain) -> bool:
	if ground == null or ground.cells.is_empty():
		return false
	for cell: Vector2i in ground.cells:
		if not ground.cells[cell] in [DataEnums.Terrain.DEEP, DataEnums.Terrain.SHALLOWS, DataEnums.Terrain.BRACKISH]:
			return false
	return true


# `sprite` as it is and its other drawing, which `draw` makes from its picture and gives the px it grew.
func _two_of(sprite: Sprite2D, draw: Callable) -> Dictionary:
	var image: Image = sprite.texture.get_image()
	if image.is_compressed():
		image.decompress()
	if sprite.region_enabled:
		image = image.get_region(Rect2i(sprite.region_rect))
	var other: Dictionary = draw.call(image, sprite.flip_h)
	return {"sprite": sprite, "still": sprite.texture, "region": sprite.region_enabled, "at": sprite.offset, "other": ImageTexture.create_from_image(other["image"]), "other_at": sprite.offset + other["grown"], "on": false}


func _turn(two: Dictionary, other: bool) -> void:
	if two["on"] == other:
		return
	two["on"] = other
	var sprite: Sprite2D = two["sprite"]
	sprite.texture = two["other"] if other else two["still"]
	sprite.offset = two["other_at"] if other else two["at"]
	sprite.region_enabled = not other and two["region"]


## A figure's breath: the row at its chest twice, so what is over it stands a pixel higher.
static func _breath_of(image: Image, _flipped: bool) -> Dictionary:
	var size: Vector2i = image.get_size()
	var used: Rect2i = image.get_used_rect()
	var chest: int = clampi(used.position.y + roundi(used.size.y * CHEST), 1, size.y - 1)
	var made := Image.create_empty(size.x, size.y + 1, false, image.get_format())
	made.blit_rect(image, Rect2i(0, 0, size.x, chest), Vector2i.ZERO)
	made.blit_rect(image, Rect2i(0, chest - 1, size.x, size.y - chest + 1), Vector2i(0, chest))
	return {"image": made, "grown": Vector2(0.0, -1.0)}


## A palm in the breeze: its crown a pixel to the east.
static func _lean_of(image: Image, flipped: bool) -> Dictionary:
	var size: Vector2i = image.get_size()
	var used: Rect2i = image.get_used_rect()
	var crown: int = used.position.y + roundi(used.size.y * CROWN)
	var made := Image.create_empty(size.x + 2, size.y, false, image.get_format())
	made.blit_rect(image, Rect2i(0, 0, size.x, crown), Vector2i(0 if flipped else 2, 0))
	made.blit_rect(image, Rect2i(0, crown, size.x, size.y - crown), Vector2i(1, crown))
	return {"image": made, "grown": Vector2(-1.0, 0.0)}


func _made_gull() -> Node2D:
	var gull := Node2D.new()
	gull.name = &"Gull"
	gull.visible = false
	var shadow := EndingPicture.SHADOW_SCENE.instantiate() as DropShadow
	shadow.size = DropShadow.Size.MEDIUM
	gull.add_child(shadow)
	_bird = Sprite2D.new()
	_bird.name = &"Bird"
	_bird.position.y = -GULL_UP_PX
	# Over whatever stands: it flies.
	_bird.z_index = 1
	gull.add_child(_bird)
	return gull


func _fly(seconds: float) -> void:
	var since: float = seconds - GULL_FIRST_S
	var turn: int = floori(since / GULL_EVERY_S)
	var flown: float = since - turn * GULL_EVERY_S
	var was_over: bool = _gull.visible
	_gull.visible = since >= 0.0 and flown * GULL_PX_PER_S < EndingArtData.VIEW.x + GULL_MARGIN_PX * 2.0
	if not _gull.visible:
		return
	if not was_over:
		gull_crossed.emit()
	_gull.position = Vector2(gull_x(turn, flown), GULL_LANES[posmod(turn, GULL_LANES.size())] + GULL_UP_PX)
	_bird.flip_h = posmod(turn, 2) == 1
	_bird.texture = GULL_FRAMES.get_frame_texture(GULL_ANIMATION, posmod(floori(flown * GULL_FPS), GULL_FRAMES.get_frame_count(GULL_ANIMATION)))
