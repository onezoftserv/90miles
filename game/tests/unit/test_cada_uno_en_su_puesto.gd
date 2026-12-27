extends GutTest
## cada-uno-en-su-puesto (ui-shell "Waiting out the hurricane is no daydream"): whoever stays under a roof while the
## hurricane blows, as the goal says, does not read "En la luna" on the others' screens. The one who just stands
## there still does. Alone there is no row to read, and nothing changes.

const CICLON: GDScript = preload("res://tests/unit/test_el_ciclon_solo.gd")
const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const CHAIN: StringName = &"storm_family"
const ME: int = 1
const LAND_S: float = 20.0
const LONG_S: float = IdleWatch.IDLE_S + 1.0
var settings_path: String = UserTmp.path("test_cada_uno_en_su_puesto_settings.cfg")


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
	ChainVariants.unpin_all()
	Journey.use(null)
	WeatherManager.stop()
	NetManager.leave()
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


func _on_the_key() -> GameShell:
	Journey.use(CICLON.storm_journey())
	ChainVariants.pin(CHAIN, &"")
	var shell := SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	shell.seed_source = func() -> int: return 1
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	shell.session.body(ME).player_input.enabled = false
	shell.island.with_creatures = false
	shell.travel.travel(shell.travel.next_id())
	await wait_until(func() -> bool: return CICLON.on_the_key(shell), LAND_S)
	if not CICLON.on_the_key(shell):
		return null
	WeatherManager.stop()
	shell.session.body(ME).player_input.enabled = false
	shell.session.body(ME).auto_advance = false
	return shell


# The host's count after `seconds` in which `body` does nothing.
func _after(session: CoopSession, body: PlayerBody, seconds: float) -> bool:
	session._step_line(0.1)
	session._step_line(seconds)
	return body.net.net_idle


func test_under_a_roof_in_the_hurricane_nobody_is_on_the_moon() -> void:
	var shell: GameShell = await _on_the_key()
	assert_not_null(shell)
	if shell == null:
		return
	var session := shell.session
	var body := session.body(ME)
	var roof: Vector2i = CICLON._roofed_cell(shell)
	var open: Vector2i = body.cell()
	assert_false(body.terrain.is_sheltered(open), "in the open")
	body.global_position = IslandLayout.cell_center(roof)
	assert_true(_after(session, body, LONG_S), "with the storm still on its way there is a raft to tie")
	session._idle.forget(ME)
	CICLON._turn(shell, CICLON.WARNING_S + 1.0)
	assert_true(HurricaneKeeper.of(session).is_blowing())
	body.global_position = IslandLayout.cell_center(roof)
	assert_false(_after(session, body, 200.0), "the goal itself says to stay there till it passes")
	body.global_position = IslandLayout.cell_center(open)
	assert_true(_after(session, body, LONG_S), "out in it, somebody has let go of the keys")
