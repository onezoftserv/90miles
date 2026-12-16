extends GutTest
## lo-que-no-suena at sea, with exactly 1 player, offline (specs/audio "What was silent is heard"):
## the stern line of a hand-written raft crossing, read by a WorldSounds bound to its session and
## stepped with it. A fish taking the line zings; the line parting twangs; a fish landed thrashes.
## The checks read what AudioManager was asked for (sfx_played), never an audio device.

const LINE: StringName = &"fishing_line"
const S := CrossingTroll.State
const O := CrossingTroll.Outcome

var tuning: TrollTuning
var played: Array[StringName] = []
var reader: WorldSounds


func before_each() -> void:
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	AudioManager.reset_guard()
	tuning = TrollTuning.standard()
	played.clear()
	AudioManager.sfx_played.connect(_on_played)


func after_each() -> void:
	if AudioManager.sfx_played.is_connected(_on_played):
		AudioManager.sfx_played.disconnect(_on_played)
	WeatherManager.stop()
	FixtureRoutes.take_out()


func _on_played(id: StringName) -> void:
	if id in [&"line_bite", &"line_snap", &"hit_fish"]:
		played.append(id)


# A raft crossing whose lone rider stands at the stern line with a fishing line, one bite at 10 s,
# and the reader bound to it.
func _fishing() -> Crossing:
	var crossing := CrossingRig.make(self, &"raft", 1, 100.0, 90.0)
	var body := crossing.body_of(1)
	for slot: InventorySlot in body.inventory.slots:
		slot.clear()
	body.inventory.add(LINE, 1)
	body.held_slot = ToolVerbs.NO_SLOT
	body.global_position = crossing.troll.point.global_position
	crossing.troll.bites = [10.0] as Array[float]
	reader = WorldSounds.new()
	reader.set_process(false)
	add_child_autofree(reader)
	reader.bind(crossing.session(), CoopSession.HOST_ID)
	return crossing


func _run(crossing: Crossing, seconds: float) -> void:
	var left: float = seconds
	while left > 0.0:
		var dt: float = minf(CrossingRig.STEP_S, left)
		CrossingRig.run(crossing, dt)
		left -= dt
		AudioManager.reset_guard()
		reader.step()


func _cast(crossing: Crossing) -> void:
	var body := crossing.body_of(1)
	CrossingRig.hold(crossing, body, tuning.cast_hold_s + 0.1)
	CrossingRig.release(crossing, body)
	reader.step()


func test_solo_a_bite_zings_and_a_parted_line_twangs() -> void:
	var crossing := _fishing()
	var body := crossing.body_of(1)
	_cast(crossing)
	assert_eq(crossing.troll.state, S.OUT, "paid out")
	_run(crossing, 10.1 - crossing.elapsed_s)
	assert_eq(crossing.troll.state, S.BITE, "a fish is on")
	assert_eq(played, [&"line_bite"] as Array[StringName], "the line zings once as it bites")
	CrossingRig.hold(crossing, body, 12.0)
	CrossingRig.release(crossing, body)
	reader.step()
	assert_eq(crossing.troll.outcome, O.SNAPPED)
	assert_eq(played, [&"line_bite", &"line_snap"] as Array[StringName], "and twangs once as it parts")
	_run(crossing, 2.0)
	assert_eq(played.size(), 2, "nothing more")


func test_solo_a_landed_fish_thrashes() -> void:
	var crossing := _fishing()
	var body := crossing.body_of(1)
	_cast(crossing)
	_run(crossing, 10.1 - crossing.elapsed_s)
	var spent: float = 0.0
	while crossing.troll.state in [S.BITE, S.FIGHT] and spent < 30.0:
		body.intent = MoveIntent.new() if crossing.troll.running else MoveIntent.create(Vector2.ZERO, false, false, true)
		_run(crossing, CrossingRig.STEP_S)
		spent += CrossingRig.STEP_S
	body.intent = MoveIntent.new()
	assert_eq(crossing.troll.outcome, O.LANDED)
	assert_eq(played, [&"line_bite", &"hit_fish"] as Array[StringName])
