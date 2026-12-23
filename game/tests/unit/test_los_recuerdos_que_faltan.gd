extends GutTest
## los-recuerdos-que-faltan: the last three keepsakes (endings-progression "Keepsakes", escape-routes
## "The piece of map", survival-meters "A song on tape", crafting-inventory "The botija"): what opens
## each on the profile, and, through the shell with exactly 1 player, offline: the piece of map shows
## one hidden route once a run, the signed baseball lifts Ánimo once a day, and the casete plays a son
## for a player who is no Músico. The host and client case is in test_los_recuerdos_que_faltan_net.gd.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const MAP: StringName = &"pedazo_mapa"
const BALL: StringName = &"pelota_firmada"
const TAPE: StringName = &"casete_son"
const SWIM: StringName = &"binoculars_swim"

var settings_path: String = UserTmp.path("test_los_recuerdos_que_faltan_settings.cfg")
var perfil_path: String = UserTmp.path("test_los_recuerdos_que_faltan_perfil.cfg")


func before_each() -> void:
	_forget()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
	get_tree().paused = false
	WeatherManager.stop()
	NetManager.leave()
	_forget()


func _forget() -> void:
	for path: String in [settings_path, Perfil.path_beside(settings_path), perfil_path]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


# A solo run on the sandbar that brings `chosen`, played as `background`.
func _shell(chosen: PackedStringArray, background: StringName = &"pescador") -> GameShell:
	var saved := GameSettings.new(settings_path)
	saved.name_asked = true
	saved.background_id = background
	saved.save()
	var perfil := Perfil.load_from(Perfil.path_beside(settings_path))
	perfil.keepsakes = chosen
	perfil.chosen_keepsakes = chosen
	perfil.save()
	NetManager.start_solo()
	var shell := SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	shell.seed_source = func() -> int: return 7
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	shell.session.body(1).player_input.enabled = false
	shell.island.with_creatures = false
	return shell


static func _slot_of(body: PlayerBody, id: StringName) -> int:
	for i: int in body.inventory.slots.size():
		if body.inventory.slots[i].item_id == id:
			return i
	return -1


# --- what opens each ---------------------------------------------------------------------------------

func test_the_storm_key_opens_the_map_and_no_other_island_does() -> void:
	var perfil := Perfil.load_from(perfil_path)
	perfil.add_count(Perfil.FAMILY_COUNT % DataEnums.ChainFamily.REEF)
	assert_false(Recuerdos.earned(Recuerdos.data(MAP), perfil))
	perfil.add_count(Perfil.FAMILY_COUNT % DataEnums.ChainFamily.STORM)
	assert_true(Recuerdos.earned(Recuerdos.data(MAP), perfil))


func test_yusnavy_ashore_opens_the_ball_and_a_musicos_landing_the_tape() -> void:
	var perfil := Perfil.load_from(perfil_path)
	perfil.add_count(Perfil.NPC_LANDED_COUNT % "yunior")
	perfil.add_count(Perfil.LANDED_AS_COUNT % "pescador")
	assert_false(Recuerdos.earned(Recuerdos.data(BALL), perfil))
	assert_false(Recuerdos.earned(Recuerdos.data(TAPE), perfil))
	perfil.add_count(Perfil.NPC_LANDED_COUNT % "yusnavy")
	perfil.add_count(Perfil.LANDED_AS_COUNT % "musico")
	assert_true(Recuerdos.earned(Recuerdos.data(BALL), perfil))
	assert_true(Recuerdos.earned(Recuerdos.data(TAPE), perfil))


func test_solo_a_run_counts_its_islands_and_what_landed() -> void:
	var shell := _shell(PackedStringArray(), &"musico")
	var keeper := RecuerdosKeeper.of(shell.session)
	assert_eq(keeper.run_counts.get(Perfil.FAMILY_COUNT % DataEnums.ChainFamily.SANDBAR, 0), 1, "the first island counts")
	keeper.reached(DataEnums.ChainFamily.STORM)
	var summary := RunSummary.new()
	summary.landed = true
	summary.companion_fates = {&"yusnavy": EndingRoleData.NpcEndState.ARRIVED, &"yunior": EndingRoleData.NpcEndState.DIED}
	keeper.close_run(summary)
	var read := Perfil.load_from(Perfil.path_beside(settings_path))
	assert_eq(read.count_of(Perfil.LANDED_AS_COUNT % "musico"), 1)
	assert_eq(read.count_of(Perfil.NPC_LANDED_COUNT % "yunior"), 0, "a companion lost is not one who landed")
	for id: StringName in [MAP, BALL, TAPE]:
		assert_true(read.has_keepsake(id), "%s opened" % id)


func test_solo_a_lost_run_as_a_musico_opens_neither() -> void:
	var shell := _shell(PackedStringArray(), &"musico")
	var summary := RunSummary.new()
	summary.companion_fates = {&"yusnavy": EndingRoleData.NpcEndState.ARRIVED}
	RecuerdosKeeper.of(shell.session).close_run(summary)
	var read := Perfil.load_from(Perfil.path_beside(settings_path))
	assert_false(read.has_keepsake(BALL))
	assert_false(read.has_keepsake(TAPE))


# --- the piece of map ----------------------------------------------------------------------------------

func test_solo_the_map_shows_one_hidden_route_after_a_moment_and_only_once_a_run() -> void:
	var shell := _shell(PackedStringArray([MAP]))
	var routes: IslandRoutes = shell.session.get_node(^"Routes") as IslandRoutes
	for route: RouteData in routes.offered:
		routes.discovered[route.id] = true
	routes._clock_s = 60.0
	routes.reveal_from_keepsakes()
	assert_eq(shell.session.run_record.claims.size(), 0, "nothing hidden: kept for a later island")
	routes.discovered[SWIM] = false
	routes._clock_s = 5.0
	routes.reveal_from_keepsakes()
	assert_false(routes.is_discovered(SWIM), "not yet: the landing shows what it shows first")
	watch_signals(shell.session)
	routes._clock_s = 16.0
	shell.hud.notice.clear()
	routes.reveal_from_keepsakes()
	assert_true(routes.is_discovered(SWIM))
	# los-recuerdos-hablan: the way's own hint first, then where it came from.
	assert_true(shell.hud.notice.has_line(Recuerdos.data(MAP).acted_es), "the map says it was the map")
	assert_ne(shell.hud.notice.shown_text(), Recuerdos.data(MAP).acted_es)
	assert_signal_emitted_with_parameters(shell.session, "route_found", [SWIM])
	routes.discovered[SWIM] = false
	routes.reveal_from_keepsakes()
	assert_false(routes.is_discovered(SWIM), "once a run")


func test_solo_without_the_map_nothing_is_shown() -> void:
	var shell := _shell(PackedStringArray())
	var routes: IslandRoutes = shell.session.get_node(^"Routes") as IslandRoutes
	routes.discovered[SWIM] = false
	routes._clock_s = 60.0
	routes.reveal_from_keepsakes()
	assert_false(routes.is_discovered(SWIM))


# --- the signed baseball ---------------------------------------------------------------------------------

func test_solo_the_ball_lifts_animo_once_a_day_and_is_never_spent() -> void:
	var shell := _shell(PackedStringArray([BALL]))
	var body: PlayerBody = shell.session.body(1)
	body.meters.morale = 40.0
	assert_true(shell.session.use_for(1, _slot_of(body, BALL), 0, 0), "thrown")
	assert_almost_eq(body.meters.morale, 50.0, 0.5)
	assert_eq(shell.session.events.last_noise.source, BALL, "it sounds on every screen")
	assert_true(shell.session.use_for(1, _slot_of(body, BALL), 0, 0), "thrown again")
	assert_almost_eq(body.meters.morale, 50.0, 0.5, "once a day")
	assert_eq(body.inventory.count_id(BALL), 1, "caught again")


# --- the casete -------------------------------------------------------------------------------------------

func test_solo_a_pescadors_casete_plays_a_son_once_a_day() -> void:
	var shell := _shell(PackedStringArray([TAPE]))
	var body: PlayerBody = shell.session.body(1)
	var sabor: Sabor = Sabor.of(body)
	sabor.auto = false
	sabor.step(0.1)
	assert_false(sabor.is_musician())
	body.meters.morale = 40.0
	assert_true(shell.session.use_for(1, _slot_of(body, TAPE), 0, 0))
	assert_eq(sabor.song_id, &"son", "the tape plays its song")
	assert_eq(sabor.value, 0.0, "and there is no Sabor in it")
	sabor.step(10.0)
	assert_almost_eq(body.meters.morale, 42.0, 0.2, "0.2 a second, as the Músico's son")
	assert_false(body.has_node(NodePath(Sabor.MARK_NAME)), "no pips: they are the Músico's")
	sabor.step(60.0)
	assert_eq(sabor.song_id, &"", "it ends")
	assert_true(shell.session.use_for(1, _slot_of(body, TAPE), 0, 0), "played again the same day")
	assert_eq(sabor.song_id, &"", "only static: the batteries hold one a day")
	WeatherManager.sky.clock.day += 1
	assert_true(shell.session.use_for(1, _slot_of(body, TAPE), 0, 0))
	assert_eq(sabor.song_id, &"son", "the next day it plays")


func test_a_tape_heard_beside_someone_plays_nothing_in_their_hands() -> void:
	var shell := _shell(PackedStringArray())
	var body: PlayerBody = shell.session.body(1)
	var sabor: Sabor = Sabor.of(body)
	sabor.auto = false
	sabor.step(0.1)
	shell.session.events.make_noise(body.global_position, 8.0, TAPE)
	assert_eq(sabor.song_id, &"", "they hold no casete")


func test_solo_the_casete_brings_the_botijas_five_more() -> void:
	var shell := _shell(PackedStringArray([TAPE]))
	var body: PlayerBody = shell.session.body(1)
	var condition := ConditionData.new()
	condition.kind = ConditionData.Kind.PERK_PRESENT
	condition.perk = DataEnums.Perk.PLAYS_SONGS
	assert_true(ConditionCheck.holds(condition, body), "the casete plays songs")
	var fire := Node2D.new()
	fire.add_to_group(PlayerBody.FIRE_GROUP)
	shell.session.add_child(fire)
	fire.global_position = body.global_position + Vector2(16.0, 0.0)
	body.inventory.add(&"botija", 1)
	body.meters.morale = 40.0
	assert_true(shell.session.use_for(1, _slot_of(body, &"botija"), 0, 0))
	assert_almost_eq(body.meters.morale, 50.0, 0.5, "+5 and the songs' +5")
	body.inventory.remove_id(TAPE, 1)
	assert_false(ConditionCheck.holds(condition, body), "gone with it")
