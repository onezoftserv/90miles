extends GutTest
## sombra-en-el-mar with exactly 1 player, offline (ui-shell "Heat at sea"). At noon in the middle of a crossing the
## lone sailor said that a palm covers nothing and that they were off to the shade (run seed 5402): there is no roof
## and no tree out there. At sea they name what there is, the awning a raft can carry and land, and what cures ashore
## they leave for the shore: nothing in the bag can be eaten, drunk or put on in the middle of a crossing.

const HEAT_SETS: Array[StringName] = [&"heat_50", &"heat_25", &"burnt", &"sunstroke"]
## What the lines of land send to, and nobody finds at sea.
const NOT_AT_SEA_ES: Array[String] = ["techo", " a la sombra", "pa' la sombra", "al agua", "chapuzón", " mata"]
const NOT_AT_SEA_EN: Array[String] = ["roof", "into the shade", "into the water", "a dip", "palm"]
## What only serves ashore, and the words that have to go with it.
const ASHORE_ES: Array[String] = ["coco", "sábila"]
const ASHORE_EN: Array[String] = ["coconut", "aloe"]
const SHORE_ES: String = "en tierra"
const SHORE_EN: String = "ashore"
const LONGEST: int = 85

var settings_path: String = UserTmp.path("test_sombra_en_el_mar_solo_settings.cfg")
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


func _sail(away: bool) -> void:
	var routes := reef.session.get_node(^"Routes") as IslandRoutes
	if away:
		routes.departed[1] = &"raft"
	else:
		routes.departed.erase(1)
	assert_eq(reef.session.off_island(1), away)


# The set the player speaks from on the next frame, "" for none.
func _said(after_s: float = 0.1) -> StringName:
	said.clear()
	for child: Node in reef.body.get_children():
		if child is SpeechBubble:
			reef.body.remove_child(child)
			child.free()
	voices.tick(after_s)
	return said[0] if not said.is_empty() else &""


func test_solo_the_heat_at_sea_has_its_own_words() -> void:
	await _land()
	_sail(true)
	reef.body.meters.heat = 60.0
	assert_eq(_said(), &"heat_50_at_sea")
	reef.body.meters.heat = 80.0
	assert_eq(_said(voices.tuning.cooldown_s), &"heat_25_at_sea")
	reef.body.meters.set_status(DataEnums.Status.SUNBURN, true)
	assert_eq(_said(), &"burnt_at_sea")


func test_solo_ashore_the_usual_ones() -> void:
	await _land()
	_sail(false)
	reef.body.meters.heat = 60.0
	assert_false(String(_said()).ends_with(MeterVoices.AT_SEA_SUFFIX))
	reef.body.meters.set_status(DataEnums.Status.SUNBURN, true)
	assert_true([&"burnt", &"burnt_no_shade"].has(_said()), "the words of land, by whether the island gives shade")


func test_no_line_said_at_sea_sends_to_what_is_not_there() -> void:
	var lines := DeathLines.from_catalog(GameState.content, MeterVoices.CONTENT_ID)
	for key: StringName in HEAT_SETS:
		var afloat := StringName(key + MeterVoices.AT_SEA_SUFFIX)
		assert_gte(lines.count(afloat), 3, "%s has its own words" % afloat)
		for nth: int in lines.count(afloat):
			var line := lines.line_for(afloat, 0, nth)
			_check(line.text_es, ASHORE_ES, SHORE_ES, NOT_AT_SEA_ES)
			_check(line.text_en, ASHORE_EN, SHORE_EN, NOT_AT_SEA_EN)
			assert_lte(line.text_es.length(), LONGEST, line.text_es)


func _check(text: String, ashore: Array[String], shore: String, absent: Array[String]) -> void:
	var low: String = text.to_lower()
	if ashore.any(func(word: String) -> bool: return low.contains(word)):
		assert_string_contains(low, shore, "it serves ashore, and the line says so: %s" % text)
	for word: String in absent:
		assert_false(low.contains(word), "%s: %s" % [word, text])


func test_solo_a_coconut_waits_for_the_shore() -> void:
	await _land()
	assert_eq(UsePlan.actor_reason(reef.body, true, 0, 0), ItemUser.Reason.AT_SEA, "so no line sends anybody to one")
	assert_eq(UsePlan.actor_reason(reef.body, false, 0, 0), ItemUser.Reason.OK, "ashore it cools as ever")
