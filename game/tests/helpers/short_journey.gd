class_name ShortJourney
extends RefCounted
## la-travesia tests: a journey of the run's first two islands (the sandbar and the coast cay). Tests
## written when a run was those two islands, and that pin what happens on a journey's LAST island
## (the run ends, the summary shows, a release ends the run), keep their meaning by running on this
## journey instead of the shipped six-island one. Call `restore` in after_each.


static func use() -> void:
	var journey := (load(Journey.PATH) as JourneyData).duplicate() as JourneyData
	journey.islands = [&"sandbar", &"coast_cay"] as Array[StringName]
	journey.island_miles = PackedInt32Array([0, 6])
	journey.act_starts = PackedInt32Array([1])
	Journey.use(journey)


static func restore() -> void:
	Journey.use(null)
