class_name ScriptedThreats
extends CrossingThreats
## The crossing's own scripted threats (crossing "Shark pass event"): a rock or debris hits the
## vessel where its lane overlaps it; a
## shark pass takes a bleeding or tired swimmer first, then an intact vessel (a shark's hit, which
## may dump its riders), else nobody.


func resolve(event: CrossingBeat, crossing: Crossing) -> void:
	match event.kind:
		CrossingBeat.Kind.ROCK:
			if crossing.beat_hits_vessel(event):
				crossing.hit_vessel(crossing.rock_hit_for(event) * crossing.hazard_factor())
				crossing.tell_hazard_held()
		CrossingBeat.Kind.DEBRIS:
			if crossing.beat_hits_vessel(event):
				if event.is_sargassum():
					crossing.tangle_in(event)
				else:
					crossing.hole_vessel(event)
		CrossingBeat.Kind.SHARK_PASS:
			if not crossing.is_shooed(event):
				_shark_pass(crossing, event)


func _shark_pass(crossing: Crossing, event: CrossingBeat) -> void:
	for peer: int in crossing.peers():
		if crossing.rider_state(peer) != Crossing.Rider.IN_WATER:
			continue
		var meters := crossing.body_of(peer).meters
		if meters.has_status(DataEnums.Status.BLEEDING) or meters.energy < crossing.tuning.shark_energy_threshold:
			crossing.bite_swimmer(peer)
			return
	crossing.hit_vessel(crossing.shark_hit_for(event), true, crossing.circled_by(event))
