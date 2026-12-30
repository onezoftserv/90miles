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
## la-pesquera (crafting-inventory "The spear in hand", "The line in hand"), after the net's verbs:
## - SPEAR: a spear in hand, standing in the wading water: a timed strike, for one use and some
##   energy, that brings up a fish on the tuning's share of strikes.
## - LINE: a line in hand, with deep water near: a timed wait that brings up a fish on the tuning's
##   share of holds, for one use of the line only when one bites. The lure carried shortens it.
##   ladrones-de-pesca: a catch thief hovering over the fisher may take the bitten fish (CatchThief).
## el-lazo (crafting-inventory "Setting a trap", "The net is set only on the sand"), last:
## - SET: an item that traps in hand (the snare; the net when no thief is in range and it is not in
##   the shallows), standing on the tuning's sand: a timed hold that lays the item where the player
##   stands, with its uses, as a pick-up whose nights the session's TrapKeeper counts.
## agua-de-mar (crafting-inventory "Seawater in a cup"), after the trap:
## - SCOOP: a container in hand (the plastic jug), standing in the wading water: a short hold that
##   brings up one seawater cup; the container is not spent.
## It only reports the hold; the host does the work when the hold completes.

enum Verb {
	NONE,
	CAST,
	THROW,
	UNTANGLE,
	SPEAR,
	LINE,
	SET,
	SCOOP,
}

const NODE_NAME: StringName = &"HandWork"
## lo-que-pico: the lines said when a try ends with no fish in the bag: the spear missed, nothing bit,
## the net came up empty, or the catch lies at the fisher's feet for want of room.
const MISSED: StringName = &"fish_missed"
const NO_BITE: StringName = &"fish_no_bite"
const NET_EMPTY: StringName = &"fish_net_empty"
const NO_ROOM: StringName = &"fish_no_room"
const CATCH_LINES: Array[StringName] = [MISSED, NO_BITE, NET_EMPTY, NO_ROOM]
const PROMPTS: Dictionary[int, StringName] = {
	Verb.CAST: &"net_cast",
	Verb.THROW: &"net_throw",
	Verb.UNTANGLE: &"net_untangle",
	Verb.SPEAR: &"spear_fish",
	Verb.LINE: &"line_fish",
	Verb.SET: &"trap_set",
	Verb.SCOOP: &"sea_scoop",
}
## A throw is urgent: it goes before anything else in reach. The others wait behind everything.
const THROW_PRIORITY: int = 2
const IDLE_PRIORITY: int = -1
## lo-de-la-mano: the line works almost anywhere on a shore, so it also waits behind the other points
## that wait (a cross, a cave's cache); only the ground craft, which yields to the hand, is with it.
const LINE_PRIORITY: int = -2

## la-misma-suerte: what its rolls are called in the run's dice (RunDice).
const CAST_ACT: StringName = &"cast"
const SPEAR_ACT: StringName = &"spear"
const LINE_ACT: StringName = &"line"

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
	match verb_for(body):
		Verb.THROW:
			priority = THROW_PRIORITY
		Verb.LINE:
			priority = LINE_PRIORITY
		_:
			priority = IDLE_PRIORITY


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
		Verb.SPEAR:
			return tuning.spear_hold_s / Practica.fishing_factor(by as PlayerBody)
		Verb.LINE:
			# la-pesquera: the lure carried makes the fish bite sooner (its line-fishing rate).
			var rate: float = maxf(Equipo.factor(by, ModifierData.Stat.LINE_FISH_RATE, ModifierData.Context.ON_LAND), 0.01)
			return tuning.line_hold_s / (Practica.fishing_factor(by as PlayerBody) * rate)
		Verb.SET:
			return tuning.trap_set_hold_s
		Verb.SCOOP:
			return tuning.scoop_hold_s
	return hold_time_s


func prompt_id_for(by: Node) -> StringName:
	return PROMPTS.get(verb_for(by), &"")


## el-lazo: the trap being set is named ("Armar trampa con Lazo"); the other verbs name nothing.
func prompt_target(by: Node, locale: String) -> String:
	if verb_for(by) != Verb.SET:
		return ""
	var item: ItemData = ToolVerbs.held_item(by)
	return item.get_display_name(locale) if item != null else ""


## What the item in `by`'s hand does here now; NONE for anyone but this point's own player, for a
## player who cannot act, and for a hand with nothing that works here.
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
	if item.capabilities.has(DataEnums.Capability.NET_FISH):
		if nearest_thief(body) != null:
			return Verb.THROW
		if body.terrain != null and tuning.cast_terrain.has(body.terrain.terrain_at(body.cell())):
			return Verb.CAST
		return Verb.SET if can_set(body, item) else Verb.NONE
	if item.capabilities.has(DataEnums.Capability.SPEAR_FISH):
		if body.terrain != null and tuning.spear_terrain.has(body.terrain.terrain_at(body.cell())):
			return Verb.SPEAR
		return Verb.NONE
	if item.capabilities.has(DataEnums.Capability.LINE_FISH) and can_cast_line(body):
		return Verb.LINE
	if can_set(body, item):
		return Verb.SET
	if can_scoop(body, item):
		return Verb.SCOOP
	return Verb.NONE


## aqui-no (crafting-inventory "What is in hand says where"): where what `body` holds does its work, as a HudText
## refusal key, for one who is not there: the line by deep water, the spear and the net in the shallows, a trap on
## sand. Empty for anything else in hand, and where it does work.
func place_refusal(body: PlayerBody) -> StringName:
	var item: ItemData = ToolVerbs.held_item(body) if body != null else null
	if item == null or body.terrain == null or usable_by(body):
		return &""
	if item.capabilities.has(DataEnums.Capability.LINE_FISH):
		return &"hand_line" if not near_deep_water(body) else &""
	if item.capabilities.has(DataEnums.Capability.SPEAR_FISH) or item.capabilities.has(DataEnums.Capability.NET_FISH):
		return &"hand_shallows"
	return &"hand_trap" if item.capabilities.has(DataEnums.Capability.TRAP) else &""


## agua-de-mar: whether `item` holds seawater (the tuning's containers) and `body` stands in the
## water it is filled from.
func can_scoop(body: PlayerBody, item: ItemData) -> bool:
	if body == null or item == null or body.terrain == null:
		return false
	if not tuning.scoop_container_ids.has(item.id) or tuning.scoop_item_id.is_empty():
		return false
	return tuning.scoop_terrain.has(body.terrain.terrain_at(body.cell()))


## el-lazo: whether `item` traps (the TRAP capability and a creature to catch) and `body` stands on
## the sand a trap is set on.
func can_set(body: PlayerBody, item: ItemData) -> bool:
	if body == null or item == null or body.terrain == null:
		return false
	if not item.capabilities.has(DataEnums.Capability.TRAP) or item.trap_catches.is_empty():
		return false
	return tuning.trap_terrain.has(body.terrain.terrain_at(body.cell()))


## lo-de-la-mano: whether `body` can throw the line now: deep water in reach, its own feet on the
## bottom, and standing still (or already holding), so the offer does not follow a walk along the shore.
func can_cast_line(body: PlayerBody) -> bool:
	if not near_deep_water(body) or body.terrain.terrain_at(body.cell()) == DataEnums.Terrain.DEEP:
		return false
	return body.intent.interact_held or body.intent.direction == Vector2.ZERO


## la-pesquera: whether deep water lies within the tuning's reach of where `body` stands.
func near_deep_water(body: PlayerBody) -> bool:
	if body == null or body.terrain == null:
		return false
	var reach: int = maxi(tuning.line_reach_tiles, 0)
	var here: Vector2i = body.cell()
	for dy: int in range(-reach, reach + 1):
		for dx: int in range(-reach, reach + 1):
			if body.terrain.terrain_at(here + Vector2i(dx, dy)) == DataEnums.Terrain.DEEP:
				return true
	return false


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
		Verb.SPEAR:
			_strike(body, slot)
		Verb.LINE:
			_wait_line(body, slot)
		Verb.SET:
			_set_trap(body, slot)
		Verb.SCOOP:
			# agua-de-mar: one seawater cup, if it fits; the container stays in hand.
			if body.inventory.add(tuning.scoop_item_id, 1) > 0:
				_show_in_hand(body, tuning.scoop_item_id)
	return verb


# las-manos-en-la-obra: every peer sees `item_id` come to `body`'s hands (out of the water where each drew
# the line: `FishingLook.caught`). Drawing only.
func _show_in_hand(body: PlayerBody, item_id: StringName) -> void:
	var session := CoopSession.of(body)
	if session != null:
		session.show_take(item_id, body.global_position, body, true)


# lo-que-pico: `count` fish for `body`: into the bag, and what does not fit at their feet, said.
func _land(body: PlayerBody, count: int) -> void:
	var short: int = count - body.inventory.add(tuning.cast_item_id, count)
	if short < count:
		_show_in_hand(body, tuning.cast_item_id)
	if short > 0:
		body.inventory.overflowed.emit(tuning.cast_item_id, short, -1, -1.0)
		body.fished.emit(NO_ROOM)


# One cast: the energy, one use of the net, and what the dice bring up.
func _cast(body: PlayerBody, slot: int) -> void:
	var net: ItemData = ToolVerbs.held_item(body)
	body.meters.spend_energy(tuning.cast_energy)
	var caught: int = mini(_rolled_count(body), maxi(net.catch_per_use, 0))
	body.inventory.spend_use(slot)
	if caught > 0:
		_land(body, caught)
		# la-practica: a cast that brought something up is Pesca practice.
		Practica.award(body, DataEnums.Skill.FISHING, PracticaTuning.CAST_CATCH)
	else:
		body.fished.emit(NET_EMPTY)


# la-pesquera: one strike of the spear: the energy and one use, caught or not, and a fish on the
# tuning's share of strikes.
func _strike(body: PlayerBody, slot: int) -> void:
	body.meters.spend_energy(tuning.spear_energy)
	body.inventory.spend_use(slot)
	if _roll(body, SPEAR_ACT) < tuning.spear_chance:
		_land(body, 1)
		# la-practica: a catch by hand in the shallows is Pesca practice, like the net's.
		Practica.award(body, DataEnums.Skill.FISHING, PracticaTuning.CAST_CATCH)
	else:
		body.fished.emit(MISSED)


# la-pesquera: one wait at the line from the shore: on the tuning's share a fish bit, one fish and
# one use of the line; no bite costs nothing.
func _wait_line(body: PlayerBody, slot: int) -> void:
	if _roll(body, LINE_ACT) >= tuning.line_chance:
		body.fished.emit(NO_BITE)
		return
	body.inventory.spend_use(slot)
	# ladrones-de-pesca: a pelican or frigatebird that watched the wait long enough may take the fish
	# off the line before it is landed.
	if CatchThief.snatch(body, tuning.cast_item_id):
		return
	_land(body, 1)
	# la-practica: a fish on the line, like the stern line's.
	Practica.award(body, DataEnums.Skill.FISHING, PracticaTuning.LINE_CATCH)


# el-lazo: the item in hand leaves its slot with the uses it has and lies where the player stands,
# a pick-up whose nights the session's keeper counts from now on.
func _set_trap(body: PlayerBody, slot: int) -> void:
	var session := CoopSession.of(body)
	if session == null or slot < 0:
		return
	var held: InventorySlot = body.inventory.slots[slot]
	var item_id: StringName = held.item_id
	var uses: int = held.uses_left
	if body.inventory.take_from_slot(slot, 1) < 1:
		return
	var laid: WorldItem = session.spawn_pickup(item_id, 1, body.position, 0.0, Vector2.INF, body)
	if laid == null:
		return
	laid.uses_left = uses
	TrapKeeper.of(session).add_trap(laid, Practica.fishing_factor(body))


# The dice of `act` by `body`, 0 to 1 (a test's `roll` when it set one).
func _roll(body: PlayerBody, act: StringName) -> float:
	return roll.call() as float if roll.is_valid() else RunDice.next(CoopSession.of(body), body, act).randf()


func _rolled_count(body: PlayerBody) -> int:
	var total: int = 0
	for weight: int in tuning.cast_weights:
		total += maxi(weight, 0)
	if total <= 0:
		return 0
	var at: float = _roll(body, CAST_ACT) * total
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
