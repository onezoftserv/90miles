class_name TrapKeeper
extends Node
## el-lazo (crafting-inventory "The night a trap counts", "The dawn's catch", "A catch wears the
## trap"): the host's keeper of the traps set on the ground. A child named TrapKeeper of the session,
## made on the host the first time a trap is set (never an autoload: it ends with its session).
## Each set trap is an ordinary pick-up of its item carrying the uses it had (HandWork's SET lays
## it). The keeper counts the night it lies there and, every `trap_scan_s` of night, notes on it the
## creatures of its item's `trap_catches` that stand within `trap_reach_tiles` of it. At the step from
## night to dawn, a trap that lay through `trap_min_night_s` of night and noted a creature catches one
## of them on `trap_chance` of dawns times its setter's Pesca luck (la-nasa's rule): that creature's
## loot (its `trap_loot`, when it has one) is thrown out beside it as pick-ups with the take hold, and the trap loses `trap_wear` uses
## (none left: it is gone, the catch stays). Every trap's night and visits then start again. A trap
## whose pick-up is gone (taken back, freed with its island) is dropped at the next step. Nothing here
## is synced: the trap and its catch are pick-ups, which the pickup spawner shows every client. The
## same with exactly one player offline. A test steps it by hand (`step`).

## One trap lying on the ground.
class SetTrap:
	extends RefCounted
	## The pick-up that is the trap.
	var item: WorldItem = null
	## Its item (the creatures it catches, its uses when fresh).
	var data: ItemData = null
	## How many times `trap_chance` it has: its setter's Pesca level (Practica.fishing_factor).
	var luck: float = 1.0
	## Seconds of night it has lain there since it was set or since the last dawn.
	var night_s: float = 0.0
	## The creature ids of its list that came within reach during that night.
	var seen: Array[StringName] = []

const NODE_NAME: StringName = &"TrapKeeper"
const TILE: float = 16.0
const ITEMS: StringName = &"items"
const CREATURES: StringName = &"creatures"
## Where a catch lands from the trap (pixels), turned a sixth of a circle for each more piece.
const CATCH_THROW_PX: Vector2 = Vector2(10.0, 4.0)

## la-misma-suerte: what a dawn's roll is called in the run's dice (RunDice): a trap nobody holds.
const TRAP_ACT: StringName = &"trap"

## The dice of a dawn, 0 to 1; a test replaces it.
static var roll: Callable = Callable()

var session: CoopSession = null
var tuning: FoodTuning = null
## A test's clock and weather (null: the session's climate).
var climate: ClimateState = null

var _traps: Array[SetTrap] = []
var _phase: int = -1
var _scan_left_s: float = 0.0


## The keeper of `of_session`, made on first ask (HandWork asks on the host when a trap is set).
## Null without a session.
static func of(of_session: CoopSession) -> TrapKeeper:
	if of_session == null or not is_instance_valid(of_session):
		return null
	var keeper := of_session.get_node_or_null(NodePath(NODE_NAME)) as TrapKeeper
	if keeper == null:
		keeper = TrapKeeper.new()
		keeper.name = NODE_NAME
		keeper.session = of_session
		of_session.add_child(keeper)
	return keeper


func _ready() -> void:
	if tuning == null:
		tuning = Spoilage.tuning()


func _physics_process(delta: float) -> void:
	if multiplayer.is_server():
		step(delta)


## Host: lays a trap down: `item` is the pick-up just laid, `luck` its setter's Pesca luck.
func add_trap(item: WorldItem, luck: float = 1.0) -> void:
	if item == null or not is_instance_valid(item):
		return
	var data := GameState.content.get_entry(ITEMS, item.item_id) as ItemData
	if data == null or data.trap_catches.is_empty():
		return
	var trap := SetTrap.new()
	trap.item = item
	trap.data = data
	trap.luck = maxf(luck, 0.0)
	_traps.append(trap)


## Host: the trap that was `from` now lies as `to` (an ánima's nudge); its night goes on.
func relaid(from: WorldItem, to: WorldItem) -> void:
	for trap: SetTrap in _traps:
		if trap.item == from:
			trap.item = to


## The traps lying now.
func traps() -> Array[SetTrap]:
	_drop_gone()
	return _traps.duplicate()


## The set trap that is `item`, or null.
func trap_of(item: WorldItem) -> SetTrap:
	for trap: SetTrap in traps():
		if trap.item == item:
			return trap
	return null


## Host: `delta` seconds pass. The night is counted, the creatures near each trap are looked for
## every `trap_scan_s` of it, and the step from night to dawn settles every trap.
func step(delta: float) -> void:
	_drop_gone()
	var sky: ClimateState = climate if climate != null else (session.climate if session != null else null)
	var phase: int = sky.phase if sky != null else DataEnums.DayPhase.DAY
	var dawned: bool = phase == DataEnums.DayPhase.DAWN and _phase == DataEnums.DayPhase.NIGHT
	_phase = phase
	if phase == DataEnums.DayPhase.NIGHT and not _traps.is_empty():
		for trap: SetTrap in _traps:
			trap.night_s += delta
		_scan_left_s -= delta
		if _scan_left_s <= 0.0:
			_scan_left_s = maxf(tuning.trap_scan_s, 0.05)
			scan()
	if dawned:
		dawn()


## Host: notes on each trap the living creatures of its list that stand within reach of it now.
func scan() -> void:
	if _traps.is_empty():
		return
	var reach_px: float = tuning.trap_reach_tiles * TILE
	for node: Node in get_tree().get_nodes_in_group(Creature.GROUP):
		var creature := node as Creature
		if creature == null or creature.is_queued_for_deletion() or creature.slain or creature.data == null:
			continue
		if creature.multiplayer != multiplayer:
			continue
		for trap: SetTrap in _traps:
			if trap.seen.has(creature.data.id) or not trap.data.trap_catches.has(creature.data.id):
				continue
			if creature.global_position.distance_to(trap.item.global_position) <= reach_px:
				trap.seen.append(creature.data.id)


## Host: the dawn's answer for every trap lying now; then every night and visit starts again.
func dawn() -> void:
	_drop_gone()
	for trap: SetTrap in _traps.duplicate():
		var noted: Array[StringName] = []
		for id: StringName in trap.data.trap_catches:
			if trap.seen.has(id):
				noted.append(id)
		var long_enough: bool = trap.night_s >= tuning.trap_min_night_s
		trap.night_s = 0.0
		trap.seen.clear()
		if not long_enough or noted.is_empty():
			continue
		# la-misma-suerte: one dawn of one trap: whether, then which.
		var dice: RandomNumberGenerator = RunDice.next_of_nobody(session, TRAP_ACT)
		if _roll(dice) < tuning.trap_chance * trap.luck:
			_catch(trap, noted[mini(int(_roll(dice) * noted.size()), noted.size() - 1)])


# The creature's loot thrown out beside the trap, each piece a pick-up with the take hold; then the
# trap's wear.
func _catch(trap: SetTrap, creature_id: StringName) -> void:
	var creature := GameState.content.get_entry(CREATURES, creature_id) as CreatureData
	if creature == null or session == null:
		return
	session.run_record.set_flag(RunRecord.HUNTED_FLAG)
	var at: Vector2 = trap.item.position
	var held: Dictionary[StringName, int] = creature.trap_loot if not creature.trap_loot.is_empty() else creature.loot
	var piece: int = 0
	for id: StringName in held:
		if held[id] > 0:
			session.spawn_pickup(id, held[id], at + CATCH_THROW_PX.rotated(float(piece) * TAU / 6.0), tuning.trap_take_hold_s, at)
			piece += 1
	_wear(trap)


# A catch takes the tuning's wear off a trap with a use counter; worn to nothing it is gone.
func _wear(trap: SetTrap) -> void:
	if trap.data.durability <= 0:
		return
	var left: int = trap.item.uses_left if trap.item.uses_left >= 0 else trap.data.durability
	left -= maxi(tuning.trap_wear, 0)
	if left > 0:
		trap.item.uses_left = left
		return
	trap.item.interactable.enabled = false
	trap.item.queue_free()
	_traps.erase(trap)


# Traps whose pick-up is gone (taken back, or freed with its island) are no longer counted.
func _drop_gone() -> void:
	for i: int in range(_traps.size() - 1, -1, -1):
		var trap: SetTrap = _traps[i]
		if not is_instance_valid(trap.item) or trap.item.is_queued_for_deletion() or trap.item.count <= 0:
			_traps.remove_at(i)


func _roll(dice: RandomNumberGenerator) -> float:
	return roll.call() as float if roll.is_valid() else dice.randf()
