class_name ForkJourney
extends RefCounted
## los-rumbos tests: a journey of three stops at miles 0, 6 and 20 on the fixture cays
## (FixtureIslands): the sandbar, then the cays, with the stop at `fork_at` a pool of `pool` offering
## two. Use with `Journey.use(ForkJourney.make(...))` and `Journey.use(null)` in after_each.


static func make(pool: Array[StringName], last: StringName = &"chain_c", fork_at: int = 2) -> JourneyData:
	var journey := (load(Journey.PATH) as JourneyData).duplicate() as JourneyData
	var islands: Array[StringName] = [&"sandbar", &"chain_b", last]
	islands[fork_at - 1] = pool[0]
	journey.islands = islands
	journey.island_miles = PackedInt32Array([0, 6, 20])
	journey.act_starts = PackedInt32Array([1])
	var stops: Array[JourneyStopData] = []
	for index: int in range(1, 4):
		var stop := JourneyStopData.new()
		var options: Array[StringName] = []
		if index == fork_at:
			options.assign(pool)
		else:
			options.append(islands[index - 1])
		stop.options = options
		stop.offered = 2
		stops.append(stop)
	journey.stops = stops
	return journey
