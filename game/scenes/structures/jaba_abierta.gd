class_name JabaAbierta
extends Node2D
## The open bundle on the ground (jaba-amarra, crafting-inventory "Sealed bundle"): a cloth spread
## out with a rope beside it, made where the player stands with the cloth in their hand. A player
## puts the whole stack in their hand on it, up to the tuning's stacks; then anyone ties it up with
## a hold and carries it off as one sealed slot. While it is empty it is picked up again for its
## cloth and rope (desbaratar). Host state; `count` reaches every client (`attach_sync`). What lies
## on it is left behind when the party sails, like fish on a rack. It draws itself.

const SYNC_NAME: StringName = &"StateSync"
const PROMPT_PUT: StringName = &"jaba_put"
const PROMPT_TIE: StringName = &"jaba_tie"
## Above the take-down point (1), which is offered once nothing is in hand to put in.
const POINT_PRIORITY: int = 2
## art-objetos: its look: the sack spread open (`open`), and one lump (`load`) per item on it, up
## to four, `ART_SLOT_PX` further right each.
const ART: SpriteFrames = preload("res://assets/art/structures/jaba_abierta_frames.tres")
const ART_FOOT_PX: float = 5.0
const ART_SLOT_PX: float = 3.0

var tuning: JabaTuning = null
var climate: ClimateState = null
## How many stacks lie on it.
var count: int = 0
## Host: the stacks themselves.
var contents: Array[InventorySlot] = []

var interactable: FoodPoint = null
var _drawn: int = -1


func _ready() -> void:
	tuning = Jaba.tuning()
	interactable = FoodPoint.new()
	interactable.priority = POINT_PRIORITY
	add_child(interactable)
	interactable.interacted.connect(_on_interacted)
	Dismantle.attach(self)


func attach_sync() -> void:
	add_child(SitePlacer.state_sync(SYNC_NAME, PackedStringArray([".:count"])))


## Picked up again for its cloth and rope only while nothing lies on it.
func can_dismantle() -> bool:
	return count <= 0


## What `by` would do: put the stack in their hand on it (while it has room), else tie it up
## (once something lies on it), else nothing.
func point_prompt(by: Node) -> StringName:
	if _puttable(by):
		return PROMPT_PUT
	return PROMPT_TIE if count > 0 else &""


func point_hold(by: Node) -> float:
	return tuning.tie_hold_s if point_prompt(by) == PROMPT_TIE else 0.0


func prompt_target(by: Node, locale: String) -> String:
	if not _puttable(by):
		return ""
	var held: ItemData = ToolVerbs.held_item(by)
	# fruta-roja: an unnamed plant in hand shows its run's look.
	return PlantLooks.shown_name(held, by, locale) if held != null else ""


## Host: `player` puts the stack in their hand on it. False, changing nothing, when it cannot go.
func put(player: PlayerBody) -> bool:
	if not _puttable(player):
		return false
	var stack: InventorySlot = player.inventory.take_stack(ToolVerbs.held_slot(player))
	if stack == null:
		return false
	contents.append(stack)
	count = contents.size()
	return true


## Host: `player` ties it up and takes it as one sealed slot; the open bundle leaves the ground.
## False, changing nothing, with nothing on it or no slot or strength to carry it.
func tie(player: PlayerBody) -> bool:
	if player == null or contents.is_empty():
		return false
	if not player.inventory.add_bundle(tuning.bundle_item_id, contents):
		return false
	contents = []
	count = 0
	if is_inside_tree() and multiplayer.is_server():
		queue_free()
	return true


func _physics_process(_delta: float) -> void:
	if count != _drawn:
		_drawn = count
		queue_redraw()


func _draw() -> void:
	PropLook.draw(self, ART, &"open", ART_FOOT_PX)
	for index: int in mini(count, 4):
		PropLook.draw(self, ART, &"load", ART_FOOT_PX, Vector2(index * ART_SLOT_PX, 0.0))


func _puttable(by: Node) -> bool:
	var player := by as PlayerBody
	if player == null or tuning == null or count >= tuning.max_stacks:
		return false
	return Jaba.packable(player.inventory, ToolVerbs.held_slot(player), tuning)


func _on_interacted(by: Node) -> void:
	var player := by as PlayerBody
	if player == null or not multiplayer.is_server():
		return
	if not put(player):
		tie(player)
