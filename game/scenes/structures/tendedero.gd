class_name Tendedero
extends Node2D
## The drying rack (salpreso, crafting-inventory "Drying rack"): two sticks and a line. A player
## hangs the raw fish or lobster in their hand on it; under the day's sun, with no rain, it dries in
## the item's dry_time_s into what the item dries into (salpreso), which never spoils. What hangs
## keeps spoiling until it is dry, so fish hung at dusk can rot on the line: then it never dries, the
## rack says so and it is taken down as it is (lo-armado-cumple). A podrido catch is never hung. Host
## state; `item_id`, `count`, `dried` and `rotten` reach every client (`attach_sync`). It draws itself.

const SYNC_NAME: StringName = &"StateSync"
const PROMPT_HANG: StringName = &"rack_hang"
const PROMPT_TAKE: StringName = &"rack_take"
## art-objetos: its look: the frame (`rack`), and one hanging piece (`raw` or `dried`) drawn once
## per hung item, `ART_SLOT_PX` further right each.
const ART: SpriteFrames = preload("res://assets/art/structures/tendedero_frames.tres")
const ART_FOOT_PX: float = 0.0
const ART_SLOT_PX: float = 8.0
## The middle of the first piece, from its picture's top left.
const HANGS_PX: Vector2 = Vector2(10.0, 13.0)

var tuning: FoodTuning = null
var climate: ClimateState = null
## What hangs, how many, whether it is dry, and whether it rotted before it dried.
var item_id: StringName = &""
var count: int = 0
var dried: bool = false
var rotten: bool = false
## Host: seconds of sun still needed, and the freshness the hung stack has left.
var dry_left_s: float = 0.0
var spoil_left_s: float = 0.0

var interactable: FoodPoint = null
var _drawn: Array = []
# de-la-mano-al-sitio: how many pieces are seen on the line: those on their way from somebody's hands are not.
var _seen: int = 0
# la-candela-viva: the seconds the line has swung, and its step as last drawn.
var _swung_s: float = 0.0
var _swing: Vector2i = Vector2i.ZERO


func _ready() -> void:
	tuning = Spoilage.tuning()
	interactable = FoodPoint.new()
	add_child(interactable)
	interactable.interacted.connect(_on_interacted)


func attach_sync() -> void:
	add_child(SitePlacer.state_sync(SYNC_NAME, PackedStringArray([".:item_id", ".:count", ".:dried", ".:rotten"])))


## Whether the sun is drying now: day, no rain of any weather, none of the tuning's other wet weathers
## and no norte's grey sky (el-norte: from its cloud level on).
func sunny() -> bool:
	if climate == null or climate.phase != DataEnums.DayPhase.DAY:
		return false
	if climate.rain or tuning.rack_wet_weather_ids.has(climate.weather_id):
		return false
	return not NorteTuning.standard().clouds(_norte_level())


# el-norte: the island's norte level on the session's sky (0 with none).
func _norte_level() -> int:
	var session: CoopSession = CoopSession.of(self) if is_inside_tree() else null
	if session == null or session.sky == null:
		return 0
	return session.sky.norte


## What `by` would do: hang what is in their hand (something sound that dries, the same as what hangs,
## while there is room and nothing hung is dry or rotten), else take what hangs, else nothing.
func point_prompt(by: Node) -> StringName:
	if _hangable(by) != null:
		return PROMPT_HANG
	return PROMPT_TAKE if count > 0 else &""


func point_hold(_by: Node) -> float:
	return 0.0


func prompt_target(by: Node, locale: String) -> String:
	var hanging: ItemData = _hangable(by)
	if hanging == null:
		hanging = _item(_yield_id())
	return hanging.get_display_name(locale) if hanging != null else ""


## lo-que-espera: the line that says what the rack waits for ("" once what hangs is dry).
func wait_key(by: Node) -> StringName:
	if count <= 0:
		if _hangable(by) != null:
			return &""
		return &"wait_rack_refused" if _holds_rotten(by) else &"wait_rack_empty"
	if dried:
		return &""
	if rotten:
		return &"wait_rack_rotten"
	return &"wait_rack_sun" if sunny() else &"wait_rack_dark"


## Host: `delta` seconds pass: the hung food spoils, and dries while the sun is on it.
func advance(delta: float) -> void:
	if count <= 0 or dried or rotten:
		return
	spoil_left_s = maxf(spoil_left_s - delta, 0.0)
	rotten = spoil_left_s <= 0.0
	if rotten or not sunny():
		return
	dry_left_s -= delta
	if dry_left_s <= 0.0:
		dried = true


func _physics_process(delta: float) -> void:
	if multiplayer.is_server():
		advance(delta)
	_seen = PutFly.landed(self, item_id, count)
	var now: Array = [item_id, _seen, dried]
	if now != _drawn:
		_drawn = now
		queue_redraw()


# la-candela-viva: what hangs swings.
func _process(delta: float) -> void:
	if count <= 0:
		return
	_swung_s += delta
	var now := LineSwing.step_at(_swung_s, SmokeColumn.wind_at(global_position))
	if now != _swing:
		_swing = now
		queue_redraw()


func _draw() -> void:
	PropLook.draw(self, ART, &"rack", ART_FOOT_PX)
	var slots: int = maxi(tuning.rack_slots if tuning != null else 4, 1)
	for index: int in hung_drawn(_seen, slots):
		LineSwing.draw(self, PropLook.frame_of(ART, &"dried" if dried else &"raw"), ART_FOOT_PX, index, ART_SLOT_PX, _swing)


## de-la-mano-al-sitio: where `more` pieces come to hang after `had` of them (global pixels): the middle of theirs.
func put_spot(_id: StringName, had: int, more: int) -> Vector2:
	var picture: Texture2D = PropLook.frame_of(ART, &"raw")
	var size: Vector2 = picture.get_size() if picture != null else Vector2.ZERO
	var drawn: int = hung_drawn(had + more, maxi(tuning.rack_slots, 1))
	var middle: float = (mini(had, drawn - 1) + drawn - 1) / 2.0
	return global_position + (PropLook.top_left(size, ART_FOOT_PX, Vector2(middle * ART_SLOT_PX, 0.0)) + HANGS_PX).round()


## art-objetos: how many hung pieces are drawn: one per item, up to the rack's slots and the four the
## frame has room for.
static func hung_drawn(items: int, slots: int) -> int:
	return clampi(mini(items, slots), 0, 4)


# The item in `by`'s hand when it can be hung now, else null.
func _hangable(by: Node) -> ItemData:
	var held: ItemData = ToolVerbs.held_item(by)
	if held == null or held.dries_into.is_empty() or dried or rotten or count >= tuning.rack_slots or _holds_rotten(by):
		return null
	return held if count == 0 or held.id == item_id else null


# lo-armado-cumple: whether what `by` holds would dry had it not gone podrido.
func _holds_rotten(by: Node) -> bool:
	var body := by as PlayerBody
	var held: ItemData = ToolVerbs.held_item(by)
	if body == null or held == null or held.dries_into.is_empty():
		return false
	return Spoilage.state_at(body, ToolVerbs.held_slot(body)) == Spoilage.State.PODRIDO


# What taking gives: the dried item once dry, else what was hung.
func _yield_id() -> StringName:
	var hung: ItemData = _item(item_id)
	return hung.dries_into if dried and hung != null else item_id


func _item(id: StringName) -> ItemData:
	return GameState.content.get_entry(&"items", id) as ItemData if not id.is_empty() else null


## no-te-cabe: what comes off the line when that is what the press does.
func bag_item(by: Node) -> StringName:
	return _yield_id() if count > 0 and _hangable(by as PlayerBody) == null else &""


func _on_interacted(by: Node) -> void:
	var player := by as PlayerBody
	if player == null or not multiplayer.is_server():
		return
	var held: ItemData = _hangable(player)
	if held != null:
		var slot: int = ToolVerbs.held_slot(player)
		var freshness: float = player.inventory.slots[slot].spoil_left_s
		var hung: int = player.inventory.take_from_slot(slot, tuning.rack_slots - count)
		if hung <= 0:
			return
		spoil_left_s = freshness if count == 0 else minf(spoil_left_s, freshness)
		item_id = held.id
		count += hung
		PutFly.tell(self, player, held.id, count - hung, hung)
		# More on the line: the sun starts over for all of it.
		dry_left_s = held.dry_time_s
		return
	if count <= 0:
		return
	var took: int = player.inventory.add(_yield_id(), count, -1, -1.0 if dried else spoil_left_s)
	count -= took
	if count <= 0:
		item_id = &""
		dried = false
		rotten = false
		dry_left_s = 0.0
		spoil_left_s = 0.0
