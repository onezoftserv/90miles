extends GutTest
## el-griterio at sea, with exactly 1 player, offline (specs/audio "People and places are heard"):
## a hand-written plan with one swell, read by a WorldSounds bound to that crossing's session and
## stepped with it. The checks read what AudioManager was asked for (sfx_placed), never an audio
## device; its repeat guard reads the wall clock, so it is forgotten before each step.

# Each placed sound: [id, db_offset, pan, pitch].
var placed: Array[Array] = []


func before_each() -> void:
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	AudioManager.reset_guard()
	placed.clear()
	AudioManager.sfx_placed.connect(_on_placed)


func after_each() -> void:
	if AudioManager.sfx_placed.is_connected(_on_placed):
		AudioManager.sfx_placed.disconnect(_on_placed)
	WeatherManager.stop()
	FixtureRoutes.take_out()


func _on_placed(id: StringName, db_offset: float, pan: float, pitch: float) -> void:
	placed.append([id, db_offset, pan, pitch])


# A crossing for the one player, with the reader bound to its session and stepped with it.
func _swell_run(side: int) -> Array[Array]:
	var crossing := CrossingRig.make(self, &"raft", 1, 100.0, 60.0,
			[CrossingBeat.create(20.0, CrossingBeat.Kind.SWELL, 0, side)] as Array[RefCounted])
	var reader := WorldSounds.new()
	reader.set_process(false)
	add_child_autofree(reader)
	reader.bind(crossing.session(), CoopSession.HOST_ID)
	placed.clear()
	for i: int in 250:
		CrossingRig.run(crossing, CrossingRig.STEP_S)
		AudioManager.reset_guard()
		reader.step()
	return placed.duplicate()


func test_solo_a_swell_is_called_from_its_side_then_crashes() -> void:
	var east := _swell_run(CrossingBeat.Side.EAST)
	var ids: Array[StringName] = []
	for entry: Array in east:
		if entry[0] in [&"swell_call", &"swell_crash"]:
			ids.append(entry[0])
	assert_eq(ids, [&"swell_call", &"swell_crash"] as Array[StringName], "called once, crashes once")
	for entry: Array in east:
		if entry[0] == &"swell_call":
			assert_gt(float(entry[2]), 0.0, "an east swell is heard from the right")
	var west := _swell_run(CrossingBeat.Side.WEST)
	assert_true(west.any(func(entry: Array) -> bool: return entry[0] == &"swell_call"), "a west swell is called too")
	for entry: Array in west:
		if entry[0] == &"swell_call":
			assert_lt(float(entry[2]), 0.0, "a west swell from the left")
