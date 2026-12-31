extends GutTest
## que-viaje-es over ENet on localhost, whole shells (ShellHarness): the host says which trip it is and the guest does
## not argue. A guest with a full profile brings no thing into a clave or a daily, is still greeted as a friend, and
## after a clave has the profile they came with; whoever joins half way knows the trip before they can move.

const SEED: int = 7
const DATE: int = 20270314
const Kind := RunKind.Kind

var shells: ShellHarness = null


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()


func after_each() -> void:
	if shells != null:
		shells.teardown()
	shells = null
	WeatherManager.stop()
	NetManager.leave()


# A host's lobby open for a trip of `kind`.
func _host(kind: int) -> GameShell:
	shells = ShellHarness.new(self)
	var host := shells.add_host("Yuni", func() -> int: return SEED)
	shells.go_home(host)
	host.next_run = {"kind": kind, "date": DATE if kind == Kind.DAILY else 0}
	shells.host_again()
	return host


func _plant() -> String:
	for id: StringName in GameState.content.list_ids(&"items"):
		if PlantLooks.is_plant(GameState.content.get_entry(&"items", id) as ItemData):
			return String(id)
	return ""


# A guest's full profile, beside their settings.
func _fill(guest: GameShell) -> Perfil:
	var perfil := Perfil.new(Perfil.path_beside(guest.settings_path))
	perfil.runs = 7
	perfil.experiencia_level = 3
	for keepsake: KeepsakeData in Recuerdos.all().slice(0, 2):
		perfil.keepsakes.append(String(keepsake.id))
		perfil.chosen_keepsakes.append(String(keepsake.id))
	perfil.carried_xp = {int(DataEnums.Skill.FISHING): 30}
	perfil.boost_ranks = {String(Puntos.tuning().boosts[0]): 1}
	perfil.plants = [_plant()]
	perfil.album_noted = ["land_crab"]
	perfil.counts = {Conocidos.COUNT_KEY % "ramon": 3}
	perfil.guest_run = {"run": 999, "island": 2}
	assert_true(perfil.save())
	return perfil


func _guests_body(host: GameShell, guest: GameShell) -> PlayerBody:
	return host.session.body(shells.peer_id(guest))


func _check_the_guest_brought_no_thing(host: GameShell, guest: GameShell) -> void:
	var body := _guests_body(host, guest)
	assert_true(await wait_until(func() -> bool: return body.known_by.get(&"ramon", 0) == 3, 5.0), "a friend is a friend")
	assert_true(body.keepsake_ids.is_empty())
	assert_false(body.boosts_applied)
	assert_lt(Practica.of(body).xp(DataEnums.Skill.FISHING), 30)
	assert_false(IdentifyKeeper.of(host.session).known_list().has(_plant()), "the plants stay unknown to the party")
	assert_false(ApuntesKeeper.of(guest.session).apuntes.known.has("land_crab"), "slow notes")


func test_a_guest_of_a_clave_brings_nothing_and_takes_nothing_home() -> void:
	var host := _host(Kind.CLAVE)
	var guest := await shells.join_lobby("Papo")
	assert_not_null(guest)
	if guest == null:
		return
	var path: String = Perfil.path_beside(guest.settings_path)
	_fill(guest)
	var before := Perfil.load_from(path)
	assert_true(await shells.begin_run())
	assert_eq(RunKind.of(guest.session), Kind.CLAVE)
	assert_eq(RunKind.run_id(guest.session), RunKind.run_id(host.session), "one run, one name")
	await _check_the_guest_brought_no_thing(host, guest)
	RecuerdosKeeper.of(guest.session).count(Perfil.ROUTE_COUNT % "raft")
	LibretaKeeper.of(guest.session).put_aside()
	assert_eq(Perfil.load_from(path).guest_run, before.guest_run, "another run's part waits where it was")
	assert_true(await shells.land_run())
	var summary := (guest.screen as SummaryScreen)
	assert_eq(summary.experiencia_lines(), [SummaryScreen.NOT_COUNTED] as Array[String])
	var after := Perfil.load_from(path)
	for field: StringName in Perfil.FIELDS:
		if field in [&"read_lines", &"heard_lines", &"album_seen", &"album_noted", &"places"]:
			continue
		assert_eq(var_to_str(after.get(field)), var_to_str(before.get(field)), "%s changed" % field)


func test_a_guest_of_a_daily_starts_even_and_counts_the_run() -> void:
	var host := _host(Kind.DAILY)
	var guest := await shells.join_lobby("Papo")
	assert_not_null(guest)
	if guest == null:
		return
	_fill(guest)
	assert_true(await shells.begin_run())
	await _check_the_guest_brought_no_thing(host, guest)
	assert_true(await shells.land_run())
	assert_eq(Perfil.load_from(Perfil.path_beside(guest.settings_path)).runs, 8)


func test_whoever_joins_half_way_knows_the_trip() -> void:
	var host := _host(Kind.DAILY)
	assert_true(await shells.begin_run())
	host.travel.travel(Journey.island_id(2))
	await wait_process_frames(2)
	host.travel.travel(Journey.island_id(3))
	await wait_process_frames(2)
	var late := shells.add_client("Papo")
	assert_true(await shells.wait(func() -> bool:
		return late.flow == GameShell.Flow.RUN and late.session != null and late.session.body(shells.peer_id(late)) != null, ShellHarness.LOAD_S))
	assert_eq(RunKind.of(late.session), Kind.DAILY)
	assert_eq(RunKind.date(late.session), DATE)


func test_a_dead_guest_of_a_clave_is_told_it_does_not_count() -> void:
	var host := _host(Kind.CLAVE)
	var guest := await shells.join_lobby("Papo")
	assert_not_null(guest)
	if guest == null:
		return
	assert_true(await shells.begin_run())
	_guests_body(host, guest).meters.dead = true
	var own: PlayerBody = guest.session.body(shells.peer_id(guest))
	assert_true(await shells.wait(func() -> bool: return own.meters.dead))
	var menu: PauseMenu = guest.hud.pause_menu
	menu.open()
	menu.ask_abandon()
	assert_eq((menu.view as ConfirmBox).line.text, Habla.t(PauseMenu.ABANDON_LINE_UNCOUNTED))
