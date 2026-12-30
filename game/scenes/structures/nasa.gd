class_name Nasa
extends Node2D
## The baited trap (la-nasa, crafting-inventory "Trap"). A player puts the food in their hand in it
## as bait; the bait lies in the trap as food on the ground, so whatever steals food at night (the
## crab thieves, a raid) can take it, and a lit fire's light keeps them off it as it does any food.
## At dawn, bait that lay there through enough of the night has become the catch its row of the
## bait table names (or nothing, by the row's odds); bait that was stolen leaves a robbed trap.
## Host state; `state`, `bait_id`, `catch_id` and `catch_count` reach every client. It draws itself.

enum State {
	EMPTY,
	BAITED,
	FULL,
	ROBBED,
}

const SYNC_NAME: StringName = &"StateSync"
const PROMPT_BAIT: StringName = &"nasa_bait"
const PROMPT_UNBAIT: StringName = &"nasa_unbait"
const PROMPT_TAKE: StringName = &"nasa_take"
## art-objetos: its look, one frame per state (`empty`, `baited`, `full`, `full_2`, `robbed`).
const ART: SpriteFrames = preload("res://assets/art/structures/nasa_frames.tres")
const ART_FOOT_PX: float = 1.0
## la-misma-suerte: what a dawn's roll is called in the run's dice (RunDice): a trap nobody holds.
const NASA_ACT: StringName = &"nasa"

## The dice of the dawn (the row's odds, then the count), 0 to 1; a test replaces it.
static var roll: Callable = Callable()

var tuning: FoodTuning = null
var climate: ClimateState = null
var state: int = State.EMPTY
var bait_id: StringName = &""
var catch_id: StringName = &""
var catch_count: int = 0
## Host: the bait was podrido when it went in.
var bait_spoiled: bool = false
## Host: seconds of night the bait has lain in the trap.
var night_s: float = 0.0
## Host (la-practica): how many times the row's odds the bait has, from the Pesca level of whoever
## put it in.
var bait_luck: float = 1.0

var interactable: FoodPoint = null
var _bait: WorldItem = null
var _phase: int = -1
var _drawn: Array = []
# de-la-mano-al-sitio: the look drawn now (`seen`).
var _seen: StringName = &""


func _ready() -> void:
	tuning = Spoilage.tuning()
	_seen = look()
	interactable = FoodPoint.new()
	# Over the bait lying in it: the trap is pressed first.
	interactable.priority = 1
	add_child(interactable)
	interactable.interacted.connect(_on_interacted)


func attach_sync() -> void:
	add_child(SitePlacer.state_sync(SYNC_NAME, PackedStringArray([".:state", ".:bait_id", ".:catch_id", ".:catch_count"])))


## What `by` would do: take the catch; take the bait back; or bait it with the food in their hand.
func point_prompt(by: Node) -> StringName:
	match state:
		State.FULL:
			return PROMPT_TAKE
		State.BAITED:
			return PROMPT_UNBAIT
	return PROMPT_BAIT if _bait_in_hand(by) != null else &""


func point_hold(by: Node) -> float:
	match point_prompt(by):
		PROMPT_TAKE:
			return tuning.nasa_take_hold_s
		PROMPT_BAIT:
			return tuning.nasa_bait_hold_s
	return 0.0


func prompt_target(by: Node, locale: String) -> String:
	var named: ItemData = null
	match state:
		State.FULL:
			named = _item(catch_id)
		State.BAITED:
			named = _item(bait_id)
		_:
			named = _bait_in_hand(by)
	return PlantLooks.shown_name(named, self, locale)


## lo-que-espera: the line that says what the trap waits for ("" once it holds a catch).
func wait_key(by: Node) -> StringName:
	match state:
		State.EMPTY:
			return &"wait_nasa_empty" if _bait_in_hand(by) == null else &""
		State.ROBBED:
			return &"wait_nasa_robbed"
		State.BAITED:
			return &"wait_nasa_baited"
	return &""


## Host: `delta` seconds pass. Stolen bait leaves the trap robbed at once; the night is counted
## while the bait lies there; the dawn after enough of it settles the catch.
func advance(delta: float) -> void:
	var phase: int = climate.phase if climate != null else DataEnums.DayPhase.DAY
	var dawned: bool = phase == DataEnums.DayPhase.DAWN and _phase == DataEnums.DayPhase.NIGHT
	_phase = phase
	if state != State.BAITED:
		return
	if not _bait_lies():
		_bait = null
		bait_id = &""
		night_s = 0.0
		state = State.ROBBED
		return
	if phase == DataEnums.DayPhase.NIGHT:
		night_s += delta
	if dawned and night_s >= tuning.nasa_min_night_s:
		settle()


## Host: the dawn's answer for the bait in the trap: the bait is gone, and its row's catch is in
## the trap, or nothing.
func settle() -> void:
	var row: NasaRow = tuning.nasa_row(bait_id)
	_clear_bait()
	night_s = 0.0
	bait_id = &""
	var luck: float = bait_luck
	bait_luck = 1.0
	# la-misma-suerte: one dawn of one trap: whether, then how many.
	var dice: RandomNumberGenerator = RunDice.next_of_nobody(CoopSession.of(self), NASA_ACT) if row != null and not row.catch_id.is_empty() else null
	if dice == null or _roll(dice) >= row.chance * luck:
		state = State.EMPTY
		return
	var low: int = mini(row.count_min, row.count_max)
	var high: int = maxi(row.count_min, row.count_max)
	catch_count = low + mini(int(_roll(dice) * (high - low + 1)), high - low)
	if bait_spoiled:
		catch_count += tuning.nasa_spoiled_bait_extra
	catch_id = row.catch_id
	state = State.FULL if catch_count > 0 else State.EMPTY


func _physics_process(delta: float) -> void:
	if multiplayer.is_server():
		advance(delta)
	var now: Array = [state, bait_id, catch_count]
	if now != _drawn and not (state == State.BAITED and _bait_falls()):
		_drawn = now
		_seen = look()
		queue_redraw()


func _draw() -> void:
	PropLook.draw(self, ART, seen(), ART_FOOT_PX)


## de-la-mano-al-sitio: the look it is drawn with: `look`, but as it was before while its bait still falls from a hand.
func seen() -> StringName:
	return _seen


## art-objetos: what it shows now: empty, the bait in it, one catch or more, or robbed (torn open).
func look() -> StringName:
	match state:
		State.BAITED:
			return &"baited"
		State.FULL:
			return &"full_2" if catch_count > 1 else &"full"
		State.ROBBED:
			return &"robbed"
	return &"empty"


# The food in `by`'s hand, when the trap can take bait now; else null.
func _bait_in_hand(by: Node) -> ItemData:
	if state != State.EMPTY and state != State.ROBBED:
		return null
	var held: ItemData = ToolVerbs.held_item(by)
	return held if held != null and held.tags.has(DataEnums.ItemTag.FOOD) else null


# de-la-mano-al-sitio: whether the pick-up that is the bait is still on its way down here, on this peer.
func _bait_falls() -> bool:
	var session := CoopSession.of(self)
	for node: Node in session.pickups.get_children() if session != null else []:
		var lying := node as WorldItem
		if lying != null and lying.fly_left_s > 0.0 and lying.item_id == bait_id and lying.position.distance_to(position) < 1.0:
			return true
	return false


func _bait_lies() -> bool:
	return is_instance_valid(_bait) and not _bait.is_queued_for_deletion() and _bait.count > 0


func _clear_bait() -> void:
	if _bait_lies():
		_bait.interactable.enabled = false
		_bait.queue_free()
	_bait = null


func _roll(dice: RandomNumberGenerator) -> float:
	return roll.call() as float if roll.is_valid() else dice.randf()


func _item(id: StringName) -> ItemData:
	return GameState.content.get_entry(&"items", id) as ItemData if not id.is_empty() else null


## no-te-cabe: the catch, or the bait coming out.
func bag_item(by: Node) -> StringName:
	match point_prompt(by):
		PROMPT_TAKE:
			return catch_id
		PROMPT_UNBAIT:
			return bait_id
	return &""


func _on_interacted(by: Node) -> void:
	var player := by as PlayerBody
	if player == null or not multiplayer.is_server():
		return
	match point_prompt(player):
		PROMPT_TAKE:
			var took: int = player.inventory.add(catch_id, catch_count)
			catch_count -= took
			# la-practica: the catch collected is Pesca practice.
			if took > 0:
				Practica.award(player, DataEnums.Skill.FISHING, PracticaTuning.NASA_CATCH)
			if catch_count <= 0:
				catch_id = &""
				catch_count = 0
				state = State.EMPTY
		PROMPT_UNBAIT:
			if player.inventory.add(bait_id, 1, -1, _bait.spoil_left_s if is_instance_valid(_bait) else -1.0) > 0:
				_clear_bait()
				bait_id = &""
				night_s = 0.0
				state = State.EMPTY
		PROMPT_BAIT:
			_put_bait(player)


# One unit of the food in hand goes in, and lies there as food on the ground.
func _put_bait(player: PlayerBody) -> void:
	var held: ItemData = _bait_in_hand(player)
	var slot: int = ToolVerbs.held_slot(player)
	if held == null:
		return
	bait_spoiled = Spoilage.state_at(player, slot) == Spoilage.State.PODRIDO
	var fresh: float = player.inventory.slots[slot].spoil_left_s if held.spoil_s > 0.0 else -1.0
	if player.inventory.take_from_slot(slot, 1) < 1:
		return
	var session := CoopSession.of(self)
	if session != null:
		_bait = session.spawn_pickup(held.id, 1, position, 0.0, Vector2.INF, player)
	else:
		_bait = CoopSession.WORLD_ITEM_SCENE.instantiate() as WorldItem
		_bait.item_id = held.id
		_bait.count = 1
		_bait.position = position
		get_parent().add_child(_bait)
	if _bait != null:
		_bait.spoil_left_s = fresh
	bait_id = held.id
	bait_luck = Practica.fishing_factor(player)
	night_s = 0.0
	catch_id = &""
	catch_count = 0
	state = State.BAITED
