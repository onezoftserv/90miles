class_name SunkenVaultLook
extends Node2D
## los-yates (art-pass "The six yachts"): one sunken vault as this peer draws it: the hull shut with what
## it holds showing on deck, the same hull with its hatch forced, or what the sand left out. Sorted with
## the bodies by its waterline. yates-de-verdad: as big as the people who dive to it, cut at its water
## line and see-through round whoever is behind it, as every boat is. Drawing only: it reads its keeper
## and changes nothing.

const FRAME: Vector2 = Vector2(112.0, 96.0)
## The first row of a frame that lies under water (tools/art/yachts.py WATER).
const WATER_ROW: float = 78.0
## The water line lies this many px south of the berth cell's centre.
const WATER_Y: float = 4.0
const HULL: StringName = &"Hull"

var keeper: SunkenVaults = null
var index: int = -1
## The frame drawn now (-1 before the first).
var frame: int = -1
var hull: Sprite2D = null


## Draws vault `of_index` of `of_keeper`.
func bind(of_keeper: SunkenVaults, of_index: int) -> void:
	keeper = of_keeper
	index = of_index
	refresh()


func _ready() -> void:
	# What stands behind it is only looked for once it is in the world.
	if hull != null:
		BoatAfloat.put(hull, WATER_Y)


func _process(_delta: float) -> void:
	refresh()


## Shows another frame when the vault's state asks for it.
func refresh() -> void:
	var now: int = frame_for(keeper.pois[index].sunken_vault, keeper.states[index]) if keeper != null else -1
	if now == frame:
		return
	frame = now
	if hull == null:
		hull = _new_hull()
	hull.visible = frame >= 0 and hull.texture != null
	if hull.visible:
		hull.frame = frame


## The frame of `vault` in `state`.
static func frame_for(vault: SunkenVaultData, state: int) -> int:
	match state:
		SunkenVaults.State.OPENED:
			return vault.opened_frame
		SunkenVaults.State.BURIED:
			return vault.buried_frame
	return vault.shut_frame


# The picture, its water line on the berth: a sprite, so that it can be cut there and seen through.
func _new_hull() -> Sprite2D:
	var sprite := Sprite2D.new()
	sprite.name = HULL
	sprite.centered = false
	sprite.offset = Vector2(-FRAME.x * 0.5, WATER_Y - WATER_ROW)
	sprite.texture = keeper.pois[index].sunken_vault.sheet
	if sprite.texture != null:
		sprite.hframes = maxi(1, roundi(sprite.texture.get_size().x / FRAME.x))
	add_child(sprite)
	BoatAfloat.put(sprite, WATER_Y)
	return sprite
