class_name ClingThief
extends CreatureBrain
## la-fauna-del-cruce (BESTIARY #20, the remora): it rides a crossing. It SWIMs to the vessel's
## side nearer its station and CLINGs there, just outside the planks. Every `steal_interval_s` it
## clings it takes `steal_count` of one fish it eats (`steal_item_ids`, in that order) from the rider
## aboard or tied who carries the most of them (ties go to the first in the crossing's order), unless
## that rider carries something one of its ITEM_CARRIED → NEGATE counters names. A rider within its
## INTERACT counter's reach knocks it OFF: it lets go and is gone within LEAVE_S. One blow kills it.
## It never harms anyone and never touches the vessel, the plan or the fishing line. Off a crossing
## it does nothing.

enum State {
	SWIM,
	CLING,
	OFF,
}

## Gone this long after it is knocked off.
const LEAVE_S: float = 4.0
## It clings this far outside the deck's edge.
const CLING_GAP_PX: float = 2.0
## Knocked off, it swims this many tiles away from the deck before it is gone.
const OFF_TILES: float = 4.0
const EPSILON_S: float = 0.0001

## How many times it has taken a fish (tests read it).
var thefts: int = 0
var _cling_s: float = 0.0
var _off_s: float = 0.0
var _away: Vector2 = Vector2.ZERO


func names() -> Array[StringName]:
	return [&"SWIM", &"CLING", &"OFF"]


## Knocked off, it offers nothing more.
func can_interact(_creature: Creature) -> bool:
	return state != State.OFF


func tick(creature: Creature, world: CreatureWorld, delta: float) -> void:
	if world.crossing == null:
		return
	if history.is_empty():
		enter(State.SWIM)
	match state:
		State.SWIM:
			var spot: Vector2 = cling_spot(creature, world)
			if not step_toward(creature, world, spot, creature.data.speed_tiles_s, delta):
				creature.position = spot
				enter(State.CLING)
		State.CLING:
			creature.position = cling_spot(creature, world)
			_cling_s += delta
			var interval: float = creature.data.steal_interval_s
			while interval > 0.0 and _cling_s + EPSILON_S >= (thefts + 1) * interval:
				thefts += 1
				_steal(creature, world)
		State.OFF:
			_off_s += delta
			if not step_toward(creature, world, _away, creature.data.speed_tiles_s, delta) or _off_s >= LEAVE_S:
				creature.queue_free()


## Knocked off from the deck or the water: it lets go and swims away.
func shoo(creature: Creature, _by: Node2D) -> bool:
	var world: CreatureWorld = creature.world
	if world == null or world.crossing == null or state == State.OFF:
		return false
	var side: float = signf(creature.position.x - world.deck_center().x)
	_away = creature.position + Vector2(side if side != 0.0 else 1.0, 1.0).normalized() * OFF_TILES * CreatureNav.TILE
	enter(State.OFF)
	return true


## Where it clings: just outside the deck's left or right edge, whichever its station is on, at the
## deck's middle row.
static func cling_spot(creature: Creature, world: CreatureWorld) -> Vector2:
	var deck: Rect2 = world.deck_rect()
	var left: bool = creature.nest.x < deck.get_center().x
	var x: float = deck.position.x - CLING_GAP_PX if left else deck.end.x + CLING_GAP_PX
	return Vector2(x, deck.get_center().y)


## The rider it eats from now: aboard or tied, alive, carrying a fish it eats and nothing that
## negates it; the one with the most such fish, the first in the crossing's order on a tie. Null when
## nobody qualifies.
static func victim(data: CreatureData, world: CreatureWorld) -> PlayerBody:
	var best: PlayerBody = null
	var most: int = 0
	for peer: int in world.crossing.peers():
		var body := world.crossing.body_of(peer)
		var rider_state: Crossing.Rider = world.crossing.rider_state(peer)
		if body == null or not CoopSession.is_alive(body):
			continue
		if rider_state != Crossing.Rider.ABOARD and rider_state != Crossing.Rider.TIED:
			continue
		if CreatureWorld.carries_negator(data, body):
			continue
		var count: int = 0
		for id: StringName in data.steal_item_ids:
			count += body.inventory.count_id(id)
		if count > most:
			most = count
			best = body
	return best


func _steal(creature: Creature, world: CreatureWorld) -> void:
	var body := victim(creature.data, world)
	if body == null:
		return
	var left: int = maxi(creature.data.steal_count, 1)
	for id: StringName in creature.data.steal_item_ids:
		while left > 0 and body.inventory.count_id(id) > 0:
			var stack: InventorySlot = Creature.stack_of(body.inventory, id)
			if not body.inventory.remove_id(id, 1):
				break
			creature.carry(id, 1, stack.uses_left, stack.spoil_left_s, body)
			left -= 1
	world.crossing.touch()
