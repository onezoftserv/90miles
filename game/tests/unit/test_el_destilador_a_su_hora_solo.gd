extends GutTest
## el-destilador-a-su-hora with exactly 1 player, offline (ui-shell "Spoken water know-how"). Whoever was
## thirsty with a sheet of nailon and a jug said how to set up a still wherever they stood: in the middle of
## the hurricane, at night up to the neck in the water, and at sea in the last squall (run seed 5302). A
## still wants sun and sand: the tip waits for both, and is not lost.

const JUG: StringName = &"plastic_jug"
const NAILON: StringName = &"nailon"
const DAY: DataEnums.DayPhase = DataEnums.DayPhase.DAY
const NIGHT: DataEnums.DayPhase = DataEnums.DayPhase.NIGHT

var settings_path: String = UserTmp.path("test_el_destilador_a_su_hora_solo_settings.cfg")
var reef: FoodReef
var said: Array[StringName] = []


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	reef = FoodReef.new()
	said = []


func after_each() -> void:
	WeatherManager.sky.set_norte(0)
	WeatherManager.stop()
	NetManager.leave()
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


# The lone player on the reef, thirsty, with the still's parts in the bag, by day under a clear sky.
func _thirsty() -> MeterVoices:
	await reef.land(self, settings_path)
	var voices := MeterVoices.new()
	add_child_autofree(voices)
	voices.set_process(false)
	voices.bind(reef.session)
	voices.line_spoken.connect(func(_peer: int, key: StringName, _line: StringName) -> void: said.append(key))
	reef.body.inventory.add(JUG, 1)
	reef.body.inventory.add(NAILON, 1)
	reef.body.meters.thirst = 45.0
	_sky(DAY)
	return voices


func _sky(phase: DataEnums.DayPhase, rain: bool = false, sun: bool = true) -> void:
	var climate: ClimateState = reef.session.climate
	climate.phase = phase
	climate.rain = rain
	climate.direct_sun = sun


func _hush() -> void:
	for child: Node in reef.body.get_children():
		if child is SpeechBubble:
			reef.body.remove_child(child)
			child.free()


func _told(voices: MeterVoices) -> bool:
	said.clear()
	_hush()
	voices.tick(0.1)
	return said.has(MeterVoices.STILL_HINT_KEY)


func test_solo_at_night_the_tip_waits_for_the_morning() -> void:
	var voices := await _thirsty()
	_sky(NIGHT)
	assert_false(_told(voices), "no sun: nothing to set up")
	assert_false(_told(voices))
	_sky(DAY)
	assert_true(_told(voices), "said in the morning: the night did not use it up")
	assert_false(_told(voices), "once an island")


func test_solo_in_rain_fog_or_a_grey_sky_it_waits() -> void:
	var voices := await _thirsty()
	_sky(DAY, true, false)
	assert_false(_told(voices), "a squall, or the hurricane")
	_sky(DAY, false, false)
	assert_false(_told(voices), "fog")
	_sky(DAY)
	reef.session.sky.set_norte(NorteTuning.standard().cloud_from_level)
	assert_false(_told(voices), "the norte's grey sky stops a still")
	reef.session.sky.set_norte(0)
	assert_true(_told(voices))


func test_solo_in_the_water_it_waits() -> void:
	var voices := await _thirsty()
	for wet: MovementStep.Move in [MovementStep.Move.SWIM, MovementStep.Move.FLOAT, MovementStep.Move.DIVE]:
		reef.body.movement_state = wet
		assert_false(_told(voices), "nobody sets up a still up to the neck in the sea")
	reef.body.movement_state = MovementStep.Move.WALK
	assert_true(_told(voices))


func test_solo_at_sea_nobody_speaks_of_a_still() -> void:
	var voices := await _thirsty()
	var routes := reef.session.get_node(^"Routes") as IslandRoutes
	routes.departed[1] = &"raft"
	assert_true(reef.session.off_island(1), "set off on the raft")
	assert_false(_told(voices), "there is no sand to set it on")


func test_solo_at_sea_nobody_sets_up_a_catcher() -> void:
	var voices := await _thirsty()
	reef.body.meters.thirst = 90.0
	reef.body.inventory.add(&"rain_catcher_kit", 1)
	var routes := reef.session.get_node(^"Routes") as IslandRoutes
	var weather: WeatherCycle = WeatherManager.sky.weather
	weather.pending = GameState.content.get_entry(&"weather", &"squall") as WeatherData
	weather.pending_in_s = 90.0
	routes.departed[1] = &"raft"
	voices.tick(0.1)
	assert_false(said.has(MeterVoices.RAIN_HINT_KEY), "the catcher stands on sand: aboard there is nowhere for it")
	routes.departed.erase(1)
	_hush()
	voices.tick(0.1)
	assert_true(said.has(MeterVoices.RAIN_HINT_KEY), "ashore, with the same squall on its way")


func test_a_still_and_its_tip_go_by_the_same_sky() -> void:
	var norte := NorteTuning.standard()
	var now := ClimateState.new()
	now.phase = DAY
	assert_true(SolarStill.sun_out(now, 0, norte))
	assert_false(SolarStill.sun_out(null, 0, norte))
	now.rain = true
	assert_false(SolarStill.sun_out(now, 0, norte))
	now.rain = false
	now.phase = NIGHT
	assert_false(SolarStill.sun_out(now, 0, norte))
