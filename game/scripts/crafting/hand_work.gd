class_name HandWork
extends Interactable
## enredado (crafting-inventory "The net in hand"): what the net in a player's hand does with the
## interact button where they stand, with no target and no bench. Its Crafter makes it, as its child,
## beside the ground craft point; it follows the body and is offered only to its own player:
## - THROW: a thieving creature (a raider or a night thief) within the throw range: the net lands on
##   the nearest and tangles every one around it for the tuning's seconds; the throw tears uses off
##   the net and leaves it tangled.
## - CAST: standing in the shallows: a timed hold that brings up fish, for one use and some energy.
## - UNTANGLE: the tangled net in hand: a longer hold that makes it a net again.
## It only reports the hold; the host does the work when the hold completes.

enum Verb {
	NONE,
	CAST,
	THROW,
	UNTANGLE,
}

const NODE_NAME: StringName = &"HandWork"
const PROMPTS: Dictionary[int, StringName] = {
	Verb.CAST: &"net_cast",
	Verb.THROW: &"net_throw",
	Verb.UNTANGLE: &"net_untangle",
}
## A throw is urgent: it goes before anything else in reach. The other two wait behind everything.
const THROW_PRIORITY: int = 2
const IDLE_PRIORITY: int = -1

## The dice of a cast, 0 to 1; a test replaces it.
static var roll: Callable = Callable()

var crafter: Crafter = null
var tuning: FoodTuning = null


func _init() -> void:
	name = NODE_NAME
	priority = IDLE_PRIORITY
	hold_time_s = 0.0


func _ready() -> void:
	tuning = Spoilage.tuning()
	interacted.connect(_on_held)
	_follow()


func _physics_process(_delta: float) -> void:
	var body: PlayerBody = _body()
	if body == null:
		return
	if not body.intent.interact_held:
		_follow()
	priority = THROW_PRIORITY if verb_for(body) == Verb.THROW else IDLE_PRIORITY


func usable_by(by: Node) -> bool:
	return verb_for(by) != Verb.NONE


func hold_time_for(by: Node) -> float:
	match verb_for(by):
		Verb.CAST:
			# la-practica: each level of Pesca casts the tuning's share faster.
			return tuning.cast_hold_s / Practica.fishing_factor(by as PlayerBody)
		Verb.THROW:
			return tuning.throw_hold_s
		Verb.UNTANGLE:
			return tuning.untangle_hold_s
	return hold_time_s


func prompt_id_for(by: Node) -> StringName:
	return PROMPTS.get(verb_for(by), &"")


func prompt_target(_by: Node, _locale: String) -> String:
	return ""


## What the item in `by`'s hand does here now; NONE for anyone but this point's own player, for a
## player who cannot act, and for a hand without a net.
func verb_for(by: Node) -> Verb:
	var body: PlayerBody = _body()
	if body == null or by != body or tuning == null:
		return Verb.NONE
	if body.downed or body.captive or body.left_island or body.meters.dead:
		return Verb.NONE
	var item: ItemData = ToolVerbs.held_item(body)
	if item == null:
		return Verb.NONE
	if item.id == tuning.tangled_id:
		return Verb.UNTANGLE
	if not item.capabilities.has(DataEnums.Capability.NET_FISH):
		return Verb.NONE
	if nearest_thief(body) != null:
		return Verb.THROW
	if body.terrain != null and tuning.cast_terrain.has(body.terrain.terrain_at(body.cell())):
		return Verb.CAST
	return Verb.NONE


## The nearest thieving creature of `body`'s world within the throw range that is not tangled yet.
func nearest_thief(body: PlayerBody) -> Creature:
	var best: Creature = null
	var best_px: float = tuning.throw_range_tiles * PlayerBody.TILE_SIZE
	for creature: Creature in _thieves(body):
		var distance_px: float = creature.global_position.distance_to(body.global_position)
		if creature.tangled_s <= 0.0 and distance_px <= best_px:
			best = creature
			best_px = distance_px
	return best


## Host: the hold completed.
func work(body: PlayerBody) -> Verb:
	if body == null or not is_inside_tree() or not multiplayer.is_server():
		return Verb.NONE
	var verb: Verb = verb_for(body)
	var slot: int = ToolVerbs.held_slot(body)
	match verb:
		Verb.CAST:
			_cast(body, slot)
		Verb.THROW:
			_throw(body, slot)
		Verb.UNTANGLE:
			_swap(body, slot, tuning.untangled_id)
	return verb


# One cast: the energy, one use of the net, and what the dice bring up (what fits is kept).
func _cast(body: PlayerBody, slot: int) -> void:
	var net: ItemData = ToolVerbs.held_item(body)
	body.meters.spend_energy(tuning.cast_energy)
	var caught: int = mini(_rolled_count(), maxi(net.catch_per_use, 0))
	body.inventory.spend_use(slot)
	if caught > 0:
		body.inventory.add(tuning.cast_item_id, caught)
		# la-practica: a cast that brought something up is Pesca practice.
		Practica.award(body, DataEnums.Skill.FISHING, PracticaTuning.CAST_CATCH)


func _rolled_count() -> int:
	var total: int = 0
	for weight: int in tuning.cast_weights:
		total += maxi(weight, 0)
	if total <= 0:
		return 0
	var at: float = (roll.call() as float if roll.is_valid() else randf()) * total
	for count: int in tuning.cast_weights.size():
		at -= maxi(tuning.cast_weights[count], 0)
		if at < 0.0:
			return count
	return tuning.cast_weights.size() - 1


# The net lands on the nearest thief and tangles every one around it; it tears, and what is left
# of it is a tangled net.
func _throw(body: PlayerBody, slot: int) -> void:
	var landed: Creature = nearest_thief(body)
	if landed == null:
		return
	var reach_px: float = tuning.tangle_radius_tiles * PlayerBody.TILE_SIZE
	for creature: Creature in _thieves(body):
		if creature.global_position.distance_to(landed.global_position) <= reach_px:
			creature.tangled_s = maxf(creature.tangled_s, tuning.tangle_s)
	var held := body.inventory.slots[slot]
	var net_id: StringName = held.item_id
	for i: int in tuning.throw_wear:
		if held.item_id == net_id and held.count > 0:
			body.inventory.spend_use(slot)
	# Torn to nothing, the net is gone and nothing is left to untangle.
	if held.item_id == net_id and held.count > 0:
		_swap(body, slot, tuning.tangled_id)


# The item in `slot` becomes `id`, with the uses it has left.
func _swap(body: PlayerBody, slot: int, id: StringName) -> void:
	if slot < 0 or body.inventory.item_for(id) == null:
		return
	body.inventory.slots[slot].item_id = id
	body.inventory.changed.emit()


# The living creatures of `body`'s world that steal (the night raid's raiders, the night thieves).
func _thieves(body: PlayerBody) -> Array[Creature]:
	var found: Array[Creature] = []
	for node: Node in get_tree().get_nodes_in_group(Creature.GROUP):
		var creature := node as Creature
		if creature == null or creature.is_queued_for_deletion() or creature.multiplayer != body.multiplayer:
			continue
		if creature.brain is NightRaid or creature.brain is NightThief:
			found.append(creature)
	return found


func _on_held(by: Node) -> void:
	if by == _body():
		work(by as PlayerBody)


func _body() -> PlayerBody:
	return crafter.body if crafter != null else null


func _follow() -> void:
	var body: PlayerBody = _body()
	if body != null:
		global_position = body.global_position
