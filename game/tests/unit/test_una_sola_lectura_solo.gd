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

## The sets that are not kept: whoever is made with one asks for it then and holds it from there on. A new set is
## kept (`_standard`, like the rest) instead of being added here, and one that is kept now leaves the list.
const HELD_BY_WHO_ASKS: Array[StringName] = [
	&"AlarmSoundTuning", &"ArtTuning", &"BodyArt", &"BounceTuning", &"CompanySoundTuning", &"CornerSoundTuning",
	&"CreatureMotionTuning", &"CreatureSoundTuning", &"DecorArtData", &"FoodTuning", &"FoundPageTable", &"GuardSoundTuning",
	&"HandSoundTuning", &"InlandPiecesTuning", &"IslandSoundTuning", &"ManualTuning", &"MapTuning", &"MenuSoundTuning",
	&"Nombretes", &"PartyTuning", &"RestTuning", &"RunSaveTuning", &"SeaSightTable", &"SeaSoundTuning", &"SecretTuning",
	&"ShelterArtData", &"ShoreJobsTuning", &"SmokeSignTuning", &"StructureArtData", &"TerrainArtData", &"ThreatTuning",
	&"TideTuning", &"WaterTuning",
]


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
	WeatherManager.stop()
	NetManager.leave()


func test_every_set_of_numbers_is_kept_or_held_by_who_asks() -> void:
	var sets: int = 0
	for entry: Dictionary in ProjectSettings.get_global_class_list():
		var path := String(entry["path"])
		if not path.begins_with("res://scripts/") and not path.begins_with("res://scenes/"):
			continue
		var source: String = FileAccess.get_file_as_string(path)
		if not source.contains("\nstatic func standard() -> %s:" % entry["class"]):
			continue
		sets += 1
		var kept: bool = source.contains("\nstatic var _standard: %s" % entry["class"])
		assert_ne(kept, HELD_BY_WHO_ASKS.has(StringName(entry["class"])), "%s is %s" % [entry["class"], "kept, so it leaves the list" if kept else "read from disk each time nobody holds it"])
	assert_gt(sets, HELD_BY_WHO_ASKS.size() * 2, "most of the game's sets are kept")


# The number of the object `ask` gives now; nothing holds on to it once this is back.
func _asked(ask: Callable) -> int:
	return (ask.call() as Resource).get_instance_id()


# Nobody here holds what is asked for, so a set that is not kept is gone before it is asked for again and comes back
# from the disk as another object.
func test_what_is_asked_for_in_play_is_the_same_the_second_time() -> void:
	for ask: Callable in [CrossingTuning.standard, CrossingText.standard, HabladeraTuning.standard, GestureArt.standard]:
		var first: int = _asked(ask)
		assert_eq(_asked(ask), first, String(ask.get_object().get(&"resource_path")))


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
