class_name Nest
extends CreatureBrain
## A nest the night raid comes out of (island-threats "The nest grows while you stay"): it never
## moves. QUIET by day, STIRRING from the raid's warning until the raiders are home, KICKED from the
## moment a player kicks it in until the next night is over. It counts the nights it has grown
## (`nights`); a kick, a held interaction offered only while QUIET, costs the player
## ThreatTuning.kick_energy, pays the nest's `loot` (and one more round of it per
## `kick_loot_per_night` night grown) and sets the count back to 0. The host's RaidDirector reads
## `nights` for the next wave and moves the state with the day.

## Host: a player kicked the nest in.
signal kicked(by: Node2D)

enum State {
	QUIET,
	STIRRING,
	KICKED,
}

## Host: nights the nest has grown since it was last kicked in.
var nights: int = 0

# Kicked in and not yet mended: its raid's warning and end do not undo that.
var _kicked_in: bool = false


func names() -> Array[StringName]:
	return [&"QUIET", &"STIRRING", &"KICKED"]


func can_interact(_creature: Creature) -> bool:
	return state == State.QUIET


## la-cangrejera-no-tapa (player-movement "A nest is a thing"): a mound of sand, not an animal to shoo:
## the nearest wins between it and what lies beside it.
func interact_priority() -> int:
	return 0


## noisy-nests: only a quiet nest is stirred by steps; the raid and a kicked-in nest are past it.
func can_stir(_creature: Creature) -> bool:
	return state == State.QUIET


## Host: the raid's warning began.
func stir() -> void:
	enter(State.STIRRING)


## Host: the raiders are home, or the day came; a kicked nest stays kicked until `grow`.
func settle() -> void:
	if state == State.STIRRING:
		enter(State.KICKED if _kicked_in else State.QUIET)


## Host: a night ended; the nest has grown by one and a kicked nest is whole again.
func grow() -> void:
	nights += 1
	_kicked_in = false
	enter(State.QUIET)


## lo-que-cuesta: what the kick takes. Every peer asks: a client's nest has no world and reads the same file.
func energy_for(creature: Creature, _by: Node) -> float:
	if state != State.QUIET:
		return 0.0
	var threat: ThreatTuning = creature.world.threat if creature.world != null else load(ThreatTuning.STANDARD_PATH) as ThreatTuning
	return threat.kick_energy


## lo-que-cuesta: too tired to kick it in, which the host refuses.
func wait_key(creature: Creature, by: Node) -> StringName:
	var body := by as PlayerBody
	return &"no_strength" if body != null and body.meters.energy < energy_for(creature, by) else &""


## The kick: refused unless the nest is QUIET and the player has the energy.
func shoo(creature: Creature, by: Node2D) -> bool:
	var body := by as PlayerBody
	if body == null or state != State.QUIET or creature.world == null:
		return false
	var threat: ThreatTuning = creature.world.threat
	if body.meters.energy < threat.kick_energy:
		return false
	body.meters.spend_energy(threat.kick_energy)
	creature.world.record.set_flag(RunRecord.HUNTED_FLAG)
	var session := CoopSession.of(creature)
	for id: StringName in creature.data.loot:
		var count: int = creature.data.loot[id] + threat.kick_loot_per_night * nights
		var left: int = count - body.inventory.add(id, count)
		if left > 0 and session != null:
			session.spawn_pickup(id, left, creature.position)
	nights = 0
	_kicked_in = true
	enter(State.KICKED)
	kicked.emit(by)
	return true
