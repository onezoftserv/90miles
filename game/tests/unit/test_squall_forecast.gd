extends GutTest
## squall-pressure "The forecast": with exactly 1 player, offline, the run's own HUD makes that
## player say a line when the squall is felt coming, the weather window carries the hint until
## the squall falls, a far rumble plays once, and nothing in the run changes.

const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
const TUNING: SquallPressureTuning = preload("res://resources/squall_pressure.tres")


class FakeAudio:
	extends Node
	var played: Array = []

	func play_sfx(id: StringName, db_offset: float = 0.0) -> void:
		played.append([id, db_offset])


var sky: WorldSky
var session: CoopSession
var forecast: SquallForecast
var audio: FakeAudio


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	sky = WorldSky.from_catalog(GameState.content)
	sky.start_at(0.0, 31)
	session = SESSION_SCENE.instantiate() as CoopSession
	session.sky = sky
	session.climate = sky.climate
	session.world_state = {"run_seed": 31}
	add_child_autofree(session)
	session.start()
	audio = FakeAudio.new()
	add_child_autofree(audio)
	forecast = SquallForecast.new()
	forecast.audio = audio
	forecast.set_process(false)
	add_child_autofree(forecast)
	forecast.bind(session, session.multiplayer.get_unique_id(), null)


func _body() -> PlayerBody:
	return session.body(session.multiplayer.get_unique_id())


func _bubble() -> SpeechBubble:
	return _body().get_node_or_null(NodePath(CoopSession.BUBBLE_NAME)) as SpeechBubble


func _until_forecast() -> void:
	while not sky.weather.forecast:
		sky.advance(0.5)
		forecast.step()


func test_one_offline_player_says_a_line_when_the_squall_is_felt() -> void:
	assert_true(session.multiplayer.get_peers().is_empty(), "no second peer")
	forecast.step()
	assert_null(_bubble(), "nothing is said in an open sky")
	assert_eq(forecast.hint("es"), "")
	var health: float = _body().meters.health
	_until_forecast()
	var bubble: SpeechBubble = _bubble()
	assert_not_null(bubble, "the player says it")
	if bubble == null:
		return
	assert_true(Array(TUNING.lines_es).has(bubble.text), bubble.text)
	assert_eq(bubble.show_s, TUNING.line_s)
	assert_eq(audio.played, [[TUNING.forecast_sound_id, TUNING.forecast_sound_db]])
	assert_eq(forecast.hint("es"), TUNING.hint_es)
	assert_eq(forecast.hint("en"), TUNING.hint_en)
	assert_null(sky.weather.pending, "the horizon line is not up yet")
	assert_eq(_body().meters.health, health, "saying it costs nothing")
	# It is said once, not every frame.
	for i: int in 20:
		sky.advance(0.5)
		forecast.step()
	assert_eq(audio.played.size(), 1)


func test_the_hint_ends_when_the_squall_falls() -> void:
	_until_forecast()
	while sky.weather.current.id != &"squall":
		sky.advance(0.5)
		forecast.step()
	assert_eq(forecast.hint("es"), "")
	assert_false(forecast.is_forecast())


func test_english_session_speaks_english() -> void:
	session.locale = "en"
	_until_forecast()
	var bubble: SpeechBubble = _bubble()
	assert_not_null(bubble)
	if bubble != null:
		assert_true(Array(TUNING.lines_en).has(bubble.text), bubble.text)


func test_a_player_who_cannot_speak_gets_no_bubble() -> void:
	_body().meters.downed = true
	_until_forecast()
	assert_null(_bubble())
	assert_eq(audio.played.size(), 1, "the rumble still plays")
	assert_eq(forecast.hint("es"), TUNING.hint_es)


func test_no_line_twice_in_a_row() -> void:
	var said: Array[String] = []
	for i: int in 4:
		AlbumRig.free_bubble_in(session)
		_until_forecast()
		said.append(forecast.last_line)
		sky.weather.start_weather(&"squall")
		forecast.step()
		sky.weather.start_weather(&"calm")
	for i: int in range(1, said.size()):
		assert_ne(said[i], said[i - 1])


func test_the_run_hud_carries_it() -> void:
	var hud := (load("res://scenes/ui/run_hud.tscn") as PackedScene).instantiate() as RunHud
	add_child_autofree(hud)
	hud.bind(session, session.multiplayer.get_unique_id(), true)
	assert_not_null(hud.squall_forecast)
	hud.squall_forecast.audio = audio
	hud.refresh()
	assert_false(hud.weather_panel.visible, "open sky: no weather window")
	while not sky.weather.forecast:
		sky.advance(0.5)
	hud.squall_forecast.step()
	hud.refresh()
	assert_true(hud.weather_panel.visible)
	assert_eq(hud.weather_label.text, TUNING.hint_es)
	sky.weather.start_weather(&"squall")
	hud.refresh()
	assert_eq(hud.weather_label.text, "Turbonada")
