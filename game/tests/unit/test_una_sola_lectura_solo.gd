extends GutTest
## una-sola-lectura (content-data "What play asks for is read from disk once"), with exactly 1 player, offline: what the
## game asks for while it is played stays in memory. With a finished raft on the island the raft chip, the prompt and
## the raft's own points ask for the sea's numbers several times a frame, and nothing ashore was holding them, so each
## time was a read of the file: a sixth of all the game's work.

const ISLAND_SCENE: PackedScene = preload("res://scenes/levels/sandbar_island.tscn")
const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
const HUD_SCENE: PackedScene = preload("res://scenes/ui/run_hud.tscn")
const COAST_CAY: IslandLayoutData = preload("res://resources/islands/coast_cay.tres")
const FRAMES: int = 20

## A function that asks for nothing and gives back what it has just read from disk.
const READS_AGAIN: String = "\\nstatic func \\w+\\(\\) -> \\w+:\\n\\t(return|var \\w+ :=|var \\w+: \\w+ =) load\\("
## The names under which a script gives out its shared set.
const GIVES: Array[StringName] = [&"standard", &"load_default"]
## The game has more of them than this.
const MANY: int = 90


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
	WeatherManager.stop()
	NetManager.leave()


# The game's scripts with a class name.
func _scripts() -> PackedStringArray:
	var found: PackedStringArray = []
	for entry: Dictionary in ProjectSettings.get_global_class_list():
		var path := String(entry["path"])
		if path.begins_with("res://scripts/") or path.begins_with("res://scenes/"):
			found.append(path)
	return found


# todas-se-quedan: that something else on the screen happens to hold a set is no reason not to keep it.
func test_no_script_reads_its_shared_set_each_time_it_is_asked() -> void:
	var reads := RegEx.create_from_string(READS_AGAIN)
	assert_not_null(reads.search("\nstatic func standard() -> Old:\n\treturn load(PATH) as Old\n"), "what is looked for is found")
	for path: String in _scripts():
		assert_null(reads.search(FileAccess.get_file_as_string(path)), "%s reads the disk each time nobody holds its set" % path)


# The number of the object `ask` gives now; nothing holds on to it once this is back.
func _asked(ask: Callable) -> int:
	return (ask.call() as Resource).get_instance_id()


# Nobody here holds what is asked for, so a set that is not kept is gone before it is asked for again and comes back
# from the disk as another object.
func test_what_is_asked_for_is_the_same_the_second_time() -> void:
	var sets: int = 0
	for path: String in _scripts():
		if not FileAccess.get_file_as_string(path).contains("\nstatic var _standard: "):
			continue
		var script := load(path) as GDScript
		for gives: StringName in GIVES:
			if not script.has_method(gives):
				continue
			sets += 1
			var ask := Callable(script, gives)
			var first: int = _asked(ask)
			assert_eq(_asked(ask), first, path)
	assert_gt(sets, MANY, "sets looked at")
	assert_eq(_asked(Hunt.tuning), _asked(Hunt.tuning), "what hunts")


func test_solo_beside_a_finished_raft_the_seas_numbers_are_not_read_again() -> void:
	var island := ISLAND_SCENE.instantiate() as SandbarIsland
	island.layout = COAST_CAY
	add_child_autofree(island)
	var session := SESSION_SCENE.instantiate() as CoopSession
	session.terrain = island.terrain
	session.climate = island.climate
	session.spawn_points = island.spawn_points(true)
	add_child_autofree(session)
	island.with_creatures = false
	island.furnish(session)
	session.start()
	assert_eq(session.multiplayer.get_peers().size(), 0, "one player, nobody else")
	island.beach_raft(100.0)
	var raft := session.get_node_or_null("Raft") as Raft
	assert_not_null(raft, "a finished raft on the beach")
	session.body(1).global_position = raft.global_position
	var hud := HUD_SCENE.instantiate() as RunHud
	add_child_autofree(hud)
	hud.bind(session, 1, true)
	var first: int = _asked(CrossingTuning.standard)
	var again: int = 0
	for i: int in FRAMES:
		await wait_physics_frames(1)
		again += int(_asked(CrossingTuning.standard) != first)
	assert_eq(again, 0, "frames that read the sea's numbers from disk")
