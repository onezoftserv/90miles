extends GutTest
## el-resol with exactly 1 player, offline (ui-shell "The sun's word under a grey sky"). The norte's grey sky takes
## the sun from the still and leaves its heat to the player (run seed 3609), so the word beside Sed and Calor
## is the glare's there, and nobody's sunstroke blames a sun that is hidden.

const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
const M := DataEnums.Meter
const MARK := MeterTrend.Mark
const LAND: Vector2i = Vector2i(8, 2)
const NOON_S: float = 200.0

var session: CoopSession
var ground: GridTerrain
var body: PlayerBody


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	var holder := Node.new()
	add_child_autofree(holder)
	ground = GridTerrain.new()
	session = SESSION_SCENE.instantiate() as CoopSession
	session.terrain = ground
	session.climate = ClimateState.new()
	session.sky = WeatherManager.sky
	holder.add_child(session)
	session.start()
	await wait_process_frames(2)
	body = session.body(1)
	body.player_input.enabled = false
	body.set_physics_process(false)
	body.global_position = session.to_global(IslandLayout.cell_center(LAND))
	session.climate.phase = DataEnums.DayPhase.DAY
	session.climate.time_of_day_s = NOON_S
	session.climate.midday = true
	session.climate.direct_sun = true


func after_each() -> void:
	WeatherManager.stop()
	# The sky outlives the run: the next script's sun is out.
	WeatherManager.sky.set_norte(0)
	NetManager.leave()


# The words beside Sed and Calor for whoever stands there now.
func _words() -> Array[StringName]:
	var look := MeterWhy.of(body.meters, body)
	return [look.reason(M.THIRST, MARK.DOWN_FAST), look.reason(M.HEAT, MARK.UP)]


func test_solo_under_the_grey_sky_the_word_is_the_glares() -> void:
	assert_eq(session.peer_ids().size(), 1, "exactly one player")
	var grey: int = NorteTuning.standard().cloud_from_level
	session.sky.set_norte(grey)
	assert_eq(_words(), [MeterWhy.GLARE, MeterWhy.GLARE] as Array[StringName])
	session.sky.set_norte(grey - 1)
	assert_eq(_words(), [MeterWhy.SUN, MeterWhy.SUN] as Array[StringName], "a choppy sea is no cloud")
	session.sky.set_norte(grey)
	ground.set_shaded(Rect2i(LAND, Vector2i.ONE))
	assert_eq(_words(), [&"", &""] as Array[StringName], "a roof ends it")


func test_solo_a_sunstroke_is_the_heats() -> void:
	var lines := DeathLines.from_catalog(GameState.content, MeterVoices.CONTENT_ID)
	assert_gt(lines.count(MeterVoices.SUNSTROKE_KEY), 0)
	for nth: int in lines.count(MeterVoices.SUNSTROKE_KEY):
		var line := lines.line_for(MeterVoices.SUNSTROKE_KEY, 0, nth)
		assert_false(line.text_es.begins_with("El sol"), line.text_es)
		assert_false(line.text_en.begins_with("The sun"), line.text_en)
