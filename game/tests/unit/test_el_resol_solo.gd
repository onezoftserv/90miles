extends GutTest
## el-resol with exactly 1 player, offline (ui-shell "Heat under a grey sky"). The norte's grey sky takes the sun
## from the still and leaves it to the player (run seed 3609): they said "no sun, no water from the still" and half
## a minute later that this sun was cooking them. Under those clouds the heat is the glare's, and they say so.

const NOT_THE_SUN_ES: Array[String] = ["qué sol", "este sol", "solazo", "to' el sol"]
const LONGEST: int = 85

var settings_path: String = UserTmp.path("test_el_resol_solo_settings.cfg")
var reef: FoodReef
var voices: MeterVoices
var said: Array[StringName] = []


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	reef = FoodReef.new()
	said = []


func after_each() -> void:
	WeatherManager.stop()
	# The sky outlives the run: the next script's sun is out.
	WeatherManager.sky.set_norte(0)
	NetManager.leave()
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


func _land() -> void:
	await reef.land(self, settings_path)
	assert_eq(reef.session.peer_ids().size(), 1, "exactly one player")
	voices = MeterVoices.new()
	add_child_autofree(voices)
	voices.set_process(false)
	voices.bind(reef.session)
	voices.line_spoken.connect(func(_peer: int, key: StringName, _line: StringName) -> void: said.append(key))
	voices.tick(voices.tuning.settle_s + 0.1)


func _norte(level: int) -> void:
	reef.session.sky.set_norte(level)


# The set the player speaks from on the next frame, "" for none.
func _said(after_s: float = 0.1) -> StringName:
	said.clear()
	for child: Node in reef.body.get_children():
		if child is SpeechBubble:
			reef.body.remove_child(child)
			child.free()
	voices.tick(after_s)
	return said[0] if not said.is_empty() else &""


func _ashore_key() -> StringName:
	return MeterVoices.GLARE_KEY if reef.session.terrain.has_shade() else StringName(MeterVoices.GLARE_KEY + MeterVoices.NO_SHADE_SUFFIX)


func test_solo_under_the_grey_sky_the_heat_is_the_glares() -> void:
	await _land()
	var grey: int = NorteTuning.standard().cloud_from_level
	_norte(grey)
	reef.body.meters.heat = 60.0
	assert_eq(_said(), _ashore_key())
	reef.body.meters.heat = 80.0
	assert_eq(_said(voices.tuning.cooldown_s), _ashore_key(), "every time, as long as the sky is grey")


func test_solo_with_the_sun_out_the_usual_lines() -> void:
	await _land()
	_norte(NorteTuning.standard().cloud_from_level - 1)
	reef.body.meters.heat = 60.0
	assert_false(String(_said()).begins_with(MeterVoices.GLARE_KEY), "a choppy sea is no cloud")


func test_solo_at_sea_under_the_grey_sky() -> void:
	await _land()
	(reef.session.get_node(^"Routes") as IslandRoutes).departed[1] = &"raft"
	assert_true(reef.session.off_island(1))
	_norte(NorteTuning.standard().cloud_from_level)
	reef.body.meters.heat = 60.0
	assert_eq(_said(), StringName(MeterVoices.GLARE_KEY + MeterVoices.AT_SEA_SUFFIX))


func test_the_lines_say_the_clouds_do_not_cool_and_what_does() -> void:
	var lines := DeathLines.from_catalog(GameState.content, MeterVoices.CONTENT_ID)
	var ways_out: Dictionary[StringName, PackedStringArray] = {
		MeterVoices.GLARE_KEY: PackedStringArray(["techo", "agua", "roof", "water"]),
		StringName(MeterVoices.GLARE_KEY + MeterVoices.NO_SHADE_SUFFIX): PackedStringArray(["techo", "agua", "roof", "water"]),
		StringName(MeterVoices.GLARE_KEY + MeterVoices.AT_SEA_SUFFIX): PackedStringArray(["tierra", "tierra", "land", "land"]),
	}
	for key: StringName in ways_out:
		assert_gt(lines.count(key), 2, key)
		for nth: int in lines.count(key):
			var line := lines.line_for(key, 0, nth)
			var es: String = line.text_es.to_lower()
			var en: String = line.text_en.to_lower()
			assert_true(es.contains(ways_out[key][0]) and es.contains(ways_out[key][1]), line.text_es)
			assert_true(en.contains(ways_out[key][2]) and en.contains(ways_out[key][3]), line.text_en)
			assert_lte(line.text_es.length(), LONGEST, line.text_es)
			for sunny: String in NOT_THE_SUN_ES:
				assert_false(es.contains(sunny), line.text_es)
