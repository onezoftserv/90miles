extends GutTest
## de-noche-no-hay-sol with exactly 1 player, offline (ui-shell "Words that fit the hour and the ground"). In run
## seed 5402 the norte closed the sky in the middle of the night and the player said the sun had left without
## warning; on the last buoy, all steel, with rain on its way, they said how to set up a still in the sun; and they
## told themselves that a pelican "fishes better than you".

const JUG: StringName = &"plastic_jug"
const NAILON: StringName = &"nailon"
const KIT: StringName = &"rain_catcher_kit"
const DAY: DataEnums.DayPhase = DataEnums.DayPhase.DAY
const NIGHT: DataEnums.DayPhase = DataEnums.DayPhase.NIGHT

var settings_path: String = UserTmp.path("test_de_noche_no_hay_sol_solo_settings.cfg")
var reef: FoodReef
var said: Array[StringName] = []


## One kind of ground everywhere: the buoy's steel, unless told otherwise.
class Steel:
	extends TerrainQuery
	var kind: DataEnums.Terrain = DataEnums.Terrain.STEEL_DECK

	func terrain_at(_cell: Vector2i) -> DataEnums.Terrain:
		return kind


class Quiet:
	extends Node

	func play_sfx(_id: StringName, _db_offset: float = 0.0) -> void:
		pass


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	WeatherManager.sky.set_norte(0)
	reef = FoodReef.new()
	said = []


func after_each() -> void:
	WeatherManager.sky.set_norte(0)
	WeatherManager.sky.weather.pending = null
	WeatherManager.sky.start_at(0.0)
	WeatherManager.stop()
	NetManager.leave()
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


func _land() -> void:
	await reef.land(self, settings_path)
	assert_eq(reef.session.peer_ids().size(), 1, "exactly one player")
	reef.session.climate.phase = DAY
	reef.session.climate.rain = false
	reef.session.climate.direct_sun = true


# What the player says as the norte closes the sky in `phase`, first with no run behind them.
func _closes(phase: DataEnums.DayPhase) -> String:
	var watch := NorteWatch.new()
	var quiet := Quiet.new()
	add_child_autofree(quiet)
	watch.audio = quiet
	watch.set_process(false)
	add_child_autofree(watch)
	watch.bind(reef.session, 1, null)
	reef.session.climate.phase = phase
	WeatherManager.sky.set_norte(watch.tuning.cloud_from_level)
	watch.step()
	WeatherManager.sky.set_norte(0)
	AlbumRig.free_bubble_in(reef.session)
	return watch.last_line


func test_solo_the_sky_that_closes_at_night() -> void:
	await _land()
	var tuning := NorteTuning.standard()
	var dark: Array[String] = [tuning.night_line("es"), tuning.night_line("en")]
	for line: DialogueLineData in OtrosOjos.ways().pool(&"norte_2_noche"):
		dark.append_array([line.text_es, line.text_en])
	assert_eq(dark.size(), 6, "three ways, in both languages")
	for turn: int in 3:
		assert_true(dark.has(_closes(NIGHT)), "words of the night")
	assert_false(dark.has(_closes(DAY)), "by day the sun goes, as always")
	for text: String in dark:
		assert_false(text.contains("se fue"), "no sun leaves at night: %s" % text)


func test_only_the_level_that_closes_the_sky_has_night_words() -> void:
	var tuning := NorteTuning.standard()
	assert_false(tuning.closes_at_night(tuning.cloud_from_level, false))
	assert_true(tuning.closes_at_night(tuning.cloud_from_level, true))
	assert_false(tuning.closes_at_night(tuning.cloud_from_level - 1, true))
	assert_false(tuning.closes_at_night(tuning.cloud_from_level + 1, true))


func _voices() -> MeterVoices:
	var voices := MeterVoices.new()
	add_child_autofree(voices)
	voices.set_process(false)
	voices.bind(reef.session)
	voices.line_spoken.connect(func(_peer: int, key: StringName, _line: StringName) -> void: said.append(key))
	reef.body.inventory.add(JUG, 1)
	reef.body.inventory.add(NAILON, 1)
	reef.body.meters.thirst = 45.0
	return voices


func _told(voices: MeterVoices, key: StringName) -> bool:
	said.clear()
	for child: Node in reef.body.get_children():
		if child is SpeechBubble:
			reef.body.remove_child(child)
			child.free()
	voices.tick(0.1)
	return said.has(key)


func _warn_squall() -> void:
	_warn(&"squall")


func _warn(id: StringName) -> void:
	var weather: WeatherCycle = WeatherManager.sky.weather
	weather.pending = GameState.content.get_entry(&"weather", id) as WeatherData
	weather.pending_in_s = 90.0


func test_solo_no_still_on_the_steel_of_the_buoy() -> void:
	await _land()
	var voices := _voices()
	var sand: TerrainQuery = reef.body.terrain
	reef.body.terrain = Steel.new()
	assert_false(_told(voices, MeterVoices.STILL_HINT_KEY), "steel takes no still")
	reef.body.terrain = sand
	assert_true(_told(voices, MeterVoices.STILL_HINT_KEY), "sand does")


func test_solo_no_still_with_a_squall_on_its_way() -> void:
	await _land()
	var voices := _voices()
	_warn_squall()
	assert_false(_told(voices, MeterVoices.STILL_HINT_KEY), "it would get no sun")
	WeatherManager.sky.weather.pending = null
	assert_true(_told(voices, MeterVoices.STILL_HINT_KEY))


func test_solo_no_still_with_a_hurricane_or_fog_on_its_way() -> void:
	await _land()
	var voices := _voices()
	reef.body.inventory.add(KIT, 1)
	for id: StringName in [&"huracan", &"neblina"]:
		_warn(id)
		assert_false(_told(voices, MeterVoices.STILL_HINT_KEY), "%s takes its sun" % id)
		assert_false(said.has(MeterVoices.RAIN_HINT_KEY), "and nobody sets a catcher up for %s" % id)
	WeatherManager.sky.weather.pending = null
	assert_true(_told(voices, MeterVoices.STILL_HINT_KEY))


func test_solo_no_catcher_on_the_steel_of_the_buoy_or_in_the_water() -> void:
	await _land()
	var voices := _voices()
	reef.body.inventory.add(KIT, 1)
	reef.body.meters.thirst = 90.0
	_warn_squall()
	var sand: TerrainQuery = reef.body.terrain
	var other := Steel.new()
	reef.body.terrain = other
	for kind: DataEnums.Terrain in [DataEnums.Terrain.STEEL_DECK, DataEnums.Terrain.SHALLOWS, DataEnums.Terrain.DEEP]:
		other.kind = kind
		assert_false(_told(voices, MeterVoices.RAIN_HINT_KEY))
	reef.body.terrain = sand
	assert_true(_told(voices, MeterVoices.RAIN_HINT_KEY))


func test_whoever_sees_a_creature_speaks_of_themselves() -> void:
	for id: StringName in GameState.content.list_ids(&"creatures"):
		var creature := GameState.content.get_entry(&"creatures", id) as CreatureData
		assert_false(creature.sight_line_es.contains(" que tú"), "%s: %s" % [id, creature.sight_line_es])
		assert_false(creature.sight_line_en.contains(" than you"), "%s: %s" % [id, creature.sight_line_en])
