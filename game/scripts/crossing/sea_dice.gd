class_name SeaDice
extends RefCounted
## la-misma-mar (crossing "The run's seed deals its seas"): the dice of one crossing, dealt from the run's
## seed. A crossing is named by the run seed, the journey index of the island it leaves, its route and how
## many times the run launched that route from there before, so the same run seed meets the same seas, and a
## party sent back to try again meets another one, the same for everybody who is sent back. Host only: the
## plan goes to every client. The same with one player offline.

const SALT: String = "mar"


## The seed of the crossing by `route_id` out of island `left_index`, launched `before` times already.
static func seed_for(run_seed: int, left_index: int, route_id: StringName, before: int) -> int:
	return hash([run_seed, SALT, left_index, String(route_id), before])


## Host: the dice of the crossing `route_id` starts now from island `left_index`; counts the launch in
## `record`. `another` (tests, the run bot) deals other seas for the same run; 0 is the run's own.
static func for_launch(record: RunRecord, run_seed: int, left_index: int, route_id: StringName, another: int = 0) -> RandomNumberGenerator:
	var dice := RandomNumberGenerator.new()
	dice.seed = seed_for(run_seed, left_index, route_id, record.count_launch(left_index, route_id))
	if another != 0:
		dice.seed = hash([dice.seed, another])
	return dice


## The dice of one part of a crossing (its length, its squall, its sharks, its beats, what is added to
## them), from the one number `base` the crossing drew: what one part spends moves no other.
static func part(base: int, name: StringName) -> RandomNumberGenerator:
	var dice := RandomNumberGenerator.new()
	dice.seed = hash([base, String(name)])
	return dice
