extends GutTest
## con-el-mando-en-la-mano, through the shell with exactly 1 player, offline: what names a button names the one
## in the player's hand, also when they change from the keyboard to the gamepad with it on show.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const FRAME_S: float = 0.016

var settings_path: String = UserTmp.path("test_con_el_mando_en_la_mano.cfg")
var shell: GameShell
var hud: RunHud
var body: PlayerBody
var card: LibretaCard
var device_before: InputLabels.Device = InputLabels.current


func before_each() -> void:
	_forget()
	InputLabels.current = InputLabels.Device.KEYBOARD
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
	WeatherManager.sky.weather.rolls_enabled = true
	WeatherManager.stop()
	NetManager.leave()
	InputLabels.current = device_before
	_forget()


func _forget() -> void:
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


func _run() -> void:
	shell = SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	shell.seed_source = func() -> int: return 3
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	WeatherManager.sky.weather.rolls_enabled = false
	hud = shell.hud
	body = shell.session.body(1)
	body.player_input.enabled = false
	body.set_physics_process(false)
	card = LibretaKeeper.of(shell.session).card
	card.set_process(false)
	assert_eq(shell.session.peer_ids().size(), 1, "exactly one player")


func test_solo_the_page_with_the_keys_follows_the_hand() -> void:
	_run()
	card.dismiss()
	assert_string_contains(card.text_shown(), "[W][A][S][D]")
	var left_s: float = card.time_left()
	InputLabels.current = InputLabels.Device.GAMEPAD
	card._process(FRAME_S)
	assert_string_contains(card.text_shown(), "[LB]")
	assert_false(card.text_shown().contains("[W]"), card.text_shown())
	assert_almost_eq(card.time_left(), left_s - FRAME_S, 0.001, "its time goes on")
	InputLabels.current = InputLabels.Device.KEYBOARD
	card._process(FRAME_S)
	assert_string_contains(card.text_shown(), "[W][A][S][D]")


func test_solo_the_page_with_the_keys_waits_and_comes_out_in_the_hand() -> void:
	_run()
	assert_gt(card.waiting(), 0, "it waits behind the promise")
	InputLabels.current = InputLabels.Device.GAMEPAD
	card.dismiss()
	assert_string_contains(card.text_shown(), "[LB]")


func test_solo_on_the_ground_the_bag_shows_only_what_gets_you_up() -> void:
	_run()
	body.inventory.from_net([])
	for id: StringName in [&"driftwood", &"aloe", &"rain_cup"]:
		body.inventory.add(id, 1)
	body.meters.set_status(DataEnums.Status.BLEEDING, true)
	hud.strip._process(FRAME_S)
	assert_false(hud.strip.refused_now(0), "wood is wood")
	assert_true(hud.strip.cures_now(1), "it would stop the bleeding")
	body.meters.add(DataEnums.Meter.HEALTH, -body.meters.health)
	assert_true(UsePlan.may_stand_self(body, shell.session))
	assert_true(hud.strip.refused_now(0))
	assert_true(hud.strip.refused_now(1))
	assert_false(hud.strip.cures_now(1), "it does not get anybody up")
	assert_false(hud.strip.refused_now(2), "the drink does")
	hud.strip.select(1)
	var plan := UsePlan.choose(body, 1, shell.session)
	assert_eq(hud.strip.refusal_line(hud.strip.use_reason(plan, 1), 1, plan.use_index), "En el suelo na' más te levanta agua limpia, un suero o un coco que puedas abrir.")
