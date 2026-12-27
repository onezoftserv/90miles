extends GutTest
## la-cueva-avisa (weather-daynight "The cave's tide is told") with exactly 1 player, offline, on a
## generated reef with a cave: near its inner chamber the player says once that it is under water, and once
## that the low tide opened it; inside, that the water is coming in as the turn nears; and, caught by it,
## what it took. Far away, or with the crevice already searched, nothing is said.

const MAREAS: GDScript = preload("res://tests/unit/test_mareas.gd")

static var _built: IslandLayout = null

var session: CoopSession
var me: PlayerBody
var tuning: TideTuning
var keeper: TideKeeper
var watch: MareaWatch


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	tuning = TideTuning.standard()
	session = MAREAS.SESSION_SCENE.instantiate() as CoopSession
	add_child_autofree(session)
	session.start()
	me = session.body(CoopSession.HOST_ID)
	me.player_input.enabled = false
	me.auto_advance = false
	me.set_physics_process(false)
	for slot: InventorySlot in me.inventory.slots:
		slot.clear()
	if _built == null:
		for run_seed: int in range(1, MAREAS.REEFS + 1):
			var island := IslandLayout.build(IslandGenerator.generate(run_seed, MAREAS.REEF_INDEX, ReefSamples.chain()).layout)
			if not TideBand.chamber(island, tuning, 7).is_empty():
				_built = island
				break
	session.terrain = _built.terrain
	me.terrain = _built.terrain
	keeper = TideKeeper.new()
	keeper.name = TideKeeper.NAME
	session.add_child(keeper)
	session.climate.time_of_day_s = MAREAS.HIGH_S
	keeper.setup(session, _built, 7)
	watch = MareaWatch.new()
	add_child_autofree(watch)
	watch.set_process(false)
	watch.bind(session, CoopSession.HOST_ID, null)


func after_each() -> void:
	WeatherManager.stop()
	NetManager.leave()


# What the player says with the clock at `seconds`.
func _said_at(seconds: float) -> String:
	watch.last_line = ""
	session.climate.time_of_day_s = seconds
	keeper.step()
	watch.step()
	return watch.last_line


func _line(key: StringName) -> String:
	return watch.text.line(key, "es")


func _stand(tiles_away: int) -> void:
	me.position = keeper.cache.position + Vector2(float(tiles_away) * float(IslandLayout.TILE), 0.0)


func test_solo_the_cave_says_when_it_is_shut_and_when_it_opens() -> void:
	_stand(20)
	assert_eq(_said_at(MAREAS.HIGH_S), "", "far from it")
	_stand(4)
	assert_eq(_said_at(MAREAS.HIGH_S), _line(&"cave_shut"))
	assert_eq(_said_at(MAREAS.HIGH_S), "", "once")
	assert_eq(_said_at(MAREAS.LOW_S), "", "the first line is still being read")
	AlbumRig.free_bubble_in(session)
	assert_eq(_said_at(MAREAS.LOW_S), _line(&"cave_open"))
	AlbumRig.free_bubble_in(session)
	assert_eq(_said_at(MAREAS.LOW_S), "", "once")
	assert_eq(_said_at(tuning.turns_s[1] + 1.0), "", "and not shut again: it is known by now")


func test_solo_a_searched_crevice_is_not_told() -> void:
	_stand(4)
	keeper.cache.opened = true
	assert_eq(_said_at(MAREAS.HIGH_S), "")
	assert_eq(_said_at(MAREAS.LOW_S), "")


func test_solo_the_water_is_told_before_it_comes_and_when_it_took_something() -> void:
	var turn_s: float = tuning.turns_s[1]
	keeper.roll = func() -> float: return 0.0
	me.inventory.add(&"rope", 2)
	me.held_slot = 0
	_stand(4)
	_said_at(MAREAS.LOW_S)
	assert_eq(_said_at(turn_s - tuning.warn_s + 2.0), "", "outside the chamber the turn is no danger")
	me.position = IslandLayout.cell_center(keeper.chamber[0])
	assert_eq(_said_at(turn_s - tuning.warn_s + 3.0), _line(&"cave_get_out"))
	assert_eq(_said_at(turn_s - 1.0), "", "once a tide")
	var rope := GameState.content.get_entry(&"items", &"rope") as ItemData
	assert_eq(_said_at(turn_s + 0.5), _line(&"cave_caught_took") % rope.name_es)
	assert_eq(keeper.sent_count, 0, "solo sends nothing")


func test_solo_caught_with_empty_hands() -> void:
	_said_at(MAREAS.LOW_S)
	me.position = IslandLayout.cell_center(keeper.chamber[0])
	assert_eq(_said_at(tuning.turns_s[1] + 0.5), _line(&"cave_caught"))


func test_the_lines_fit_a_bubble_in_both_languages() -> void:
	for key: StringName in [&"cave_shut", &"cave_open", &"cave_get_out", &"cave_caught", &"cave_caught_took"]:
		for locale: String in ["es", "en"]:
			assert_between(watch.text.line(key, locale).length(), 1, 95, "%s (%s)" % [key, locale])
