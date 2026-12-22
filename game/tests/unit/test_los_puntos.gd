extends GutTest
## los-puntos (endings-progression "Experiencia points"): a run banks a point per island reached
## (at most 12), points buy ranks of boosts on the Recuerdos page that stay until given back, and
## through the shell with exactly 1 player, offline: the bought boosts are on the player from the
## start. Every profile here is a scratch file, wiped.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const PAGE_SCENE: PackedScene = preload("res://scenes/shell/recuerdos_screen.tscn")
const TOLERANCE: float = 0.0001

var settings_path: String = UserTmp.path("test_los_puntos_settings.cfg")
var perfil_path: String = UserTmp.path("test_los_puntos_perfil.cfg")


func before_each() -> void:
	_forget()
	GameState.experiencia_level = 0
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
	get_tree().paused = false
	GameState.experiencia_level = 0
	WeatherManager.stop()
	NetManager.leave()
	_forget()


func _forget() -> void:
	for path: String in [settings_path, Perfil.path_beside(settings_path), perfil_path]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


func test_the_table_is_whole() -> void:
	assert_eq(Puntos.tuning().problems(), PackedStringArray())
	assert_eq(Puntos.tuning().boosts.size(), 5)


func test_islands_bank_points_up_to_12() -> void:
	var perfil := Perfil.load_from(perfil_path)
	assert_eq(Puntos.earn(perfil, 3), 3)
	assert_eq(Puntos.earn(perfil, 6), 6)
	assert_eq(Puntos.earn(perfil, 6), 3, "only room for 3")
	assert_eq(perfil.puntos, 12)
	perfil.save()
	assert_eq(Perfil.load_from(perfil_path).puntos, 12)


# la-medida (2026-12-12): one rank of the water cup, the rope and the tanned hide; two of Aguante.
func test_the_top_ranks() -> void:
	var t := Puntos.tuning()
	assert_eq(t.max_rank, {&"aguante": 2, &"chispa": 1, &"cuero": 1, &"pomo": 1, &"soga": 1} as Dictionary[StringName, int])


func test_buying_ranks_costs_points_and_stops_at_the_top() -> void:
	var perfil := Perfil.load_from(perfil_path)
	perfil.puntos = 5
	assert_true(Puntos.buy(perfil, &"aguante"))
	assert_true(Puntos.buy(perfil, &"aguante"))
	assert_false(Puntos.buy(perfil, &"aguante"), "two ranks only")
	assert_eq(perfil.puntos, 1)
	assert_false(Puntos.buy(perfil, &"soga"), "not enough points")
	assert_false(Puntos.buy(perfil, &"no_such_boost"))
	assert_true(Puntos.refund(perfil, &"aguante"))
	assert_eq(perfil.puntos, 3)
	var read := Perfil.load_from(perfil_path)
	assert_eq(Puntos.rank(read, &"aguante"), 1, "saved")
	assert_eq(read.puntos, 3)


func test_the_host_keeps_known_boosts_within_their_ranks() -> void:
	var kept: Dictionary[StringName, int] = Puntos.checked(PackedStringArray(["aguante:2", "soga:9", "chispa:1", "nada:1", "aguante:1", "pomo:x", "cuero:0", "pomo:2"]))
	assert_eq(kept, {&"aguante": 2, &"chispa": 1} as Dictionary[StringName, int], "la-medida: pomo has one rank now")


func test_the_page_buys_and_gives_back() -> void:
	var perfil := Perfil.load_from(perfil_path)
	perfil.puntos = 4
	perfil.save()
	var page := PAGE_SCENE.instantiate() as RecuerdosScreen
	add_child_autofree(page)
	page.show_profile(perfil)
	assert_eq(page.points.text, "Puntos: 4")
	var at: int = Puntos.tuning().boosts.find(&"soga")
	assert_eq(page.boost_buttons()[at].text, "Soga 0/1")
	page.boost_buttons()[at].pressed.emit()
	assert_eq(page.boost_buttons()[at].text, "Soga 1/1")
	assert_eq(page.points.text, "Puntos: 2")
	assert_eq(page.hint.text, "Ya es tuyo. Con − te devuelven 2 puntos.")
	assert_true(page.refund_boost(&"soga"))
	assert_eq(page.points.text, "Puntos: 4")


func _shell() -> GameShell:
	var saved := GameSettings.new(settings_path)
	saved.name_asked = true
	saved.save()
	NetManager.start_solo()
	var shell := SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	shell.seed_source = func() -> int: return 7
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	shell.session.body(1).player_input.enabled = false
	shell.island.with_creatures = false
	return shell


func test_solo_bought_boosts_are_on_the_player_from_the_start() -> void:
	var perfil := Perfil.load_from(Perfil.path_beside(settings_path))
	perfil.boost_ranks = {"aguante": 2, "cuero": 1, "soga": 1, "chispa": 1} as Dictionary[String, int]
	perfil.experiencia_level = 1
	perfil.save()
	var shell := _shell()
	var player: PlayerBody = shell.session.body(1)
	assert_eq(shell.session.peer_ids().size(), 1, "exactly one player")
	assert_almost_eq(player.meters.downed_bonus_s, 25.0, TOLERANCE, "5 s of Experiencia and 20 s of Aguante")
	assert_almost_eq(player.meters.thirst_boost_factor, 0.95, TOLERANCE)
	assert_eq(player.inventory.count_id(&"rope"), 1)
	assert_eq(player.inventory.count_id(&"flint_steel"), 1)
	Puntos.apply(player, {&"soga": 1} as Dictionary[StringName, int])
	assert_eq(player.inventory.count_id(&"rope"), 1, "once a run")


func test_solo_a_run_banks_its_islands() -> void:
	var shell := _shell()
	var summary := RunSummary.new()
	summary.islands_reached = 4
	LibretaKeeper.of(shell.session).close_run(summary)
	assert_eq(summary.points_earned, 4)
	assert_eq(summary.points_banked, 4)
	assert_eq(Perfil.load_from(Perfil.path_beside(settings_path)).puntos, 4)
	assert_string_contains(SummaryScreen.POINTS % [4, 4], "+4")
