class_name HeavyLoad
extends Node2D
## One heavy find lying on an island or being carried (lo-pesao, player-movement "Heavy loads"): a
## drum, a truck battery, an outboard motor. It never goes in an inventory: a player holds its
## handle and it follows them for as long as interact stays held, slowly for one, at walking speed
## for two. Its keeper (HeavyLoads) decides everything on the host and tells the clients; this node
## holds the state this peer has and draws the item's icon (drawing only).

const HANDLE_NAME: StringName = &"Handle"
## The icon stands on the load's cell; two carriers lift it.
const ICON_OFFSET: Vector2 = Vector2(0.0, -6.0)
const LIFT_PX: float = 4.0

var item_id: StringName = &""
## The peers carrying it now (the host decides; clients hold what it sent).
var carriers: Array[int] = []
## Used up: put into a build, a raft job or a favour. It is hidden and nobody can take it.
var consumed: bool = false
## Host: it came to this island beside the raft (el-rumbo-puesto): the party's own, which a kept run
## gives back while it is not used up.
var brought: bool = false
## Clients: where the host last said it is.
var net_target: Vector2 = Vector2.ZERO
var handle: HeavyHandle = null
var icon: Sprite2D = null
## la-gente-tambien: how it is drawn while it is carried (drawing only).
var look: HeavyLook = null
## Host (camina-parejo D9): how far off its place it is drawn: as far as its carriers' figures are off their
## bodies. Its place, which the rules read, follows their bodies.
var drawn_off: Vector2 = Vector2.ZERO:
	set(value):
		if value == drawn_off:
			return
		drawn_off = value
		_place_icon()


static func create(load_item: StringName, at: Vector2, keeper: Node) -> HeavyLoad:
	var made := HeavyLoad.new()
	# los-trastos-del-monte: it shows through a tall picture before it (SeeThrough.PLAIN_SIGHT).
	made.add_to_group(&"in_plain_sight")
	made.item_id = load_item
	made.position = at
	made.net_target = at
	made.icon = Sprite2D.new()
	made.icon.name = "Icon"
	var item := GameState.content.get_entry(&"items", load_item) as ItemData
	made.icon.texture = item.sprite if item != null else null
	made.icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	made.icon.position = ICON_OFFSET
	made.add_child(made.icon)
	made.handle = HeavyHandle.new()
	made.handle.name = HANDLE_NAME
	made.handle.keeper = keeper
	made.add_child(made.handle)
	made.look = HeavyLook.new(made)
	made.add_child(made.look)
	return made


## Every peer: shows the state this peer holds.
func refresh() -> void:
	visible = not consumed
	if handle != null:
		handle.enabled = not consumed
	_place_icon()


## The item's name in `locale`.
func display_name(locale: String) -> String:
	var item := GameState.content.get_entry(&"items", item_id) as ItemData
	return item.get_display_name(locale) if item != null else ""


func _place_icon() -> void:
	if icon != null:
		icon.position = ICON_OFFSET - Vector2(0.0, LIFT_PX if carriers.size() >= 2 else 0.0) + drawn_off
