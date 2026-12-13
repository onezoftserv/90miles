class_name JourneyStopData
extends Resource
## los-rumbos: one stop of the run's journey as a pool (endings-progression "Run structure"): the
## islands (chain or handmade layout ids) the stop may hold and how many of them a run is offered.
## The run seed deals the offers (Journey.offers); a stop that offers more than one is a fork, where
## the party picks its heading (IslandTravel.heading_for). Lives inside `journey.tres`.

## The islands this stop may hold, the journey's main line (`JourneyData.islands`) among them.
@export var options: Array[StringName] = []
## The weight of each option when the seed deals the offers, parallel to `options`; empty or
## missing entries weigh 1.
@export var weights: PackedFloat32Array = PackedFloat32Array()
## How many distinct options a run is offered here (1 is a fixed stop), capped by `options`.
@export var offered: int = 2


## The weight of option `k`: its entry in `weights`, 1 when there is none, never below 0.
func weight_of(k: int) -> float:
	if k < 0 or k >= options.size():
		return 0.0
	if k >= weights.size():
		return 1.0
	return maxf(0.0, weights[k])
