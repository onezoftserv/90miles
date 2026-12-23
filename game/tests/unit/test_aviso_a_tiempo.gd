extends GutTest
## aviso-a-tiempo, one player offline (no hosting, no port, no second peer): the Salud bar shows the health
## the drains on the body still take (survival-meters "The health still to be lost") and a launch prompt
## warns a player with no strength left to swim (inventory-hud "The launch's strength warning").

const METERS_SCENE: PackedScene = preload("res://scenes/ui/meters_hud.tscn")
const PLAYER_SCENE: PackedScene = preload("res://scenes/player/player.tscn")
const ST := DataEnums.Status
const M := DataEnums.Meter

var meters: SurvivalMeters
var hud: MetersHud


func before_each() -> void:
	meters = SurvivalMeters.new()
	meters.solo = true
	add_child_autofree(meters)
	hud = METERS_SCENE.instantiate() as MetersHud
	add_child_autofree(hud)
	hud.bind(meters)


func _salud() -> Vector2:
	hud.step(0.0)
	return hud.bar_for(M.HEALTH).owed_range()


func test_solo_a_bite_shows_what_it_will_still_take() -> void:
	assert_eq(_salud(), Vector2.ZERO, "nothing owed")
	meters.set_status(ST.BLEEDING, true)
	assert_eq(meters.health_owed, 12.0, "0.1 a second for 120 s")
	assert_eq(_salud(), Vector2(88.0, 100.0), "the last 12 of the fill")
	for i: int in 60:
		meters.tick(1.0, MeterContext.new())
	assert_almost_eq(meters.health_owed, 6.0, 1.0, "half of it paid")
	var before: float = meters.health - meters.health_owed
	for i: int in 60:
		meters.tick(1.0, MeterContext.new())
	assert_almost_eq(meters.health, before, 1.0, "it landed where the bar said")
	assert_eq(_salud(), Vector2.ZERO)


func test_solo_poison_adds_to_it_and_a_cure_takes_it_off() -> void:
	meters.set_status(ST.BLEEDING, true)
	meters.start_draining_status(ST.POISON, 40.0, 20.0)
	assert_eq(meters.health_owed, 32.0)
	meters.set_status(ST.POISON, false)
	assert_eq(meters.health_owed, 12.0)


func test_a_drain_never_owes_past_its_floor_but_a_spread_loss_does() -> void:
	meters.health = 10.0
	meters.start_draining_status(ST.POISON, 40.0, 50.0)
	assert_eq(meters.health_owed, 9.0, "poison leaves 1")
	meters.add_over_time(M.HEALTH, -50.0, 60.0, DeathCause.OTHER)
	meters.tick(0.0, MeterContext.new())
	assert_eq(meters.health_owed, 10.0, "this one can kill: the whole bar")
	assert_eq(_salud(), Vector2(0.0, 10.0))


func test_solo_the_launch_prompt_warns_a_tired_player_and_only_them() -> void:
	var body := PLAYER_SCENE.instantiate() as PlayerBody
	body.auto_advance = false
	add_child_autofree(body)
	var words := HudText.load_default()
	body.meters.energy = CrossingTuning.standard().launch_tired_below
	assert_true(InteractPrompt.tired_lines(body, words, "es").is_empty())
	body.meters.energy -= 1.0
	assert_eq(InteractPrompt.tired_lines(body, words, "es"), PackedStringArray(["Débil: si caes, nadas poco."]))
	for locale: String in ["es", "en"]:
		assert_lte(InteractPrompt.tired_lines(body, words, locale)[0].length(), 30, "the prompt's line")


func test_the_warnings_number_is_a_fall_and_the_sharks_threshold() -> void:
	var tuning := CrossingTuning.standard()
	assert_eq(tuning.launch_tired_below, tuning.fall_in_energy + tuning.shark_energy_threshold)
