extends GutTest
## hueco-entre-piedras (weather-daynight "A hollow with no cave is told as one") with exactly 1 player, offline:
## on the coast cay, its fishing village and the lighthouse key the tide's chamber lies beside a roof on rock,
## and the player speaks of a hollow in the rocks; on the reef and El Loco's key, of the cave.

const MAREAS: GDScript = preload("res://tests/unit/test_mareas.gd")
const SEEDS: int = 12

var session: CoopSession
var me: PlayerBody


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	session = MAREAS.SESSION_SCENE.instantiate() as CoopSession
	add_child_autofree(session)
	session.start()
	me = session.body(CoopSession.HOST_ID)
	me.player_input.enabled = false
	me.auto_advance = false
	me.set_physics_process(false)


func after_each() -> void:
	ChainVariants.unpin(&"coast_cay")
	WeatherManager.stop()
	NetManager.leave()


# The first island of `id` with a chamber: [what is said beside it at high tide, and then at low].
func _said(id: StringName, index: int) -> Array[String]:
	var chain := GameState.content.get_entry(&"chains", id) as ChainData
	for run_seed: int in range(1, SEEDS + 1):
		var layout := IslandSource.resolve(id, index, run_seed)["layout"] as IslandLayoutData
		var built: IslandLayout = IslandLayout.build(layout)
		if TideBand.chamber(built, TideTuning.standard(), TideBand.layout_seed(layout, index)).is_empty():
			continue
		session.terrain = built.terrain
		me.terrain = built.terrain
		session.climate.time_of_day_s = MAREAS.HIGH_S
		var keeper := TideKeeper.furnish(session, built, layout, index, chain)
		var watch := MareaWatch.new()
		add_child_autofree(watch)
		watch.set_process(false)
		watch.bind(session, CoopSession.HOST_ID, null)
		me.position = keeper.cache.position + Vector2(IslandLayout.TILE, 0.0)
		var said: Array[String] = []
		for seconds: float in [MAREAS.HIGH_S, MAREAS.LOW_S]:
			watch.last_line = ""
			session.climate.time_of_day_s = seconds
			keeper.step()
			watch.step()
			said.append(watch.last_line)
			# un-texto-a-la-vez: the next one waits for this bubble to end.
			AlbumRig.free_bubble_in(session)
		return said
	return []


func _lines(shut: StringName, open: StringName) -> Array[String]:
	var text := HudText.load_default()
	return [text.line(shut, "es"), text.line(open, "es")]


func test_solo_beside_the_guard_post_it_is_a_hollow_in_the_rocks() -> void:
	ChainVariants.pin(&"coast_cay", &"")
	assert_eq(_said(&"coast_cay", 2), _lines(&"hollow_shut", &"hollow_open"))


func test_solo_in_the_fishing_village_too() -> void:
	ChainVariants.pin(&"coast_cay", &"caserio")
	assert_eq(_said(&"coast_cay", 2), _lines(&"hollow_shut", &"hollow_open"))


func test_solo_and_by_the_lighthouse_keepers_house() -> void:
	assert_eq(_said(&"lighthouse_caridad", 5), _lines(&"hollow_shut", &"hollow_open"))


func test_solo_where_there_is_a_cave_it_is_the_cave() -> void:
	assert_eq(_said(&"reef_traps", 4), _lines(&"cave_shut", &"cave_open"))


func test_solo_and_el_locos_is_a_cave() -> void:
	assert_eq(_said(&"rock_colony", 4), _lines(&"cave_shut", &"cave_open"))


func test_no_line_of_the_hollow_names_a_cave() -> void:
	var lines: Array[String] = []
	for key: StringName in [&"hollow_shut", &"hollow_open"]:
		for locale: String in ["es", "en"]:
			lines.append(HudText.load_default().line(key, locale))
		for line: DialogueLineData in OtrosOjos.ways().pool(key):
			lines.append_array([line.text_es, line.text_en])
	assert_eq(lines.size(), 12)
	for line: String in lines:
		assert_false(line.to_lower().contains("cueva") or line.to_lower().contains("cave"), line)
		assert_between(line.length(), 1, 95, line)
