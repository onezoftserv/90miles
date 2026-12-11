extends GutTest
## guardacostas-capture, group 12 (design.md §14, spec "Capture cues"), solo and host plus client: the
## rope mark over a captive on both peers (gone once freed), the "[E] Soltar" prompt hidden while a
## soldier is within 3 tiles of the captive, the squad's landing, spot and leaving calls in formal
## Spanish in call windows over a soldier (art-guardacostas D6), the same spot call on both peers, the
## open eye filling under a soldier's sight, and the soldier and dinghy
## drawn from the synced state.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const HUD_SCENE: PackedScene = preload("res://scenes/ui/run_hud.tscn")
const ISLAND_SCENE: PackedScene = preload("res://scenes/levels/sandbar_island.tscn")
var settings_path: String = UserTmp.path("test_capture_cues_settings.cfg")
const TIMEOUT_S: float = 6.0
const TILE: float = 16.0

var net: NetHarness = null
var huds: Array[RunHud] = []
var patrol: PatrolData


func before_each() -> void:
	patrol = (GameState.content.get_entry(&"creatures", &"patrol_boat") as CreatureData).patrol
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
	for hud: RunHud in huds:
		if is_instance_valid(hud):
			hud.queue_free()
	huds.clear()
	if net != null:
		net.teardown()
		net = null
	WeatherManager.stop()
	NetManager.leave()
	if FileAccess.file_exists(settings_path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(settings_path))
	# The profile beside it carries levels and keepsakes from run to run.
	if FileAccess.file_exists(Perfil.path_beside(settings_path)):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(Perfil.path_beside(settings_path)))


func _setup(session: CoopSession) -> void:
	var island := ISLAND_SCENE.instantiate() as SandbarIsland
	island.with_creatures = false
	session.get_parent().add_child(island)
	session.terrain = island.terrain
	session.climate = island.climate
	session.spawn_points = island.spawn_points(false)
	island.furnish(session)
	var travel := IslandTravel.new()
	travel.name = "Travel"
	session.add_child(travel)
	travel.setup(session, island)


func _hud(session: CoopSession, peer: int) -> RunHud:
	var hud := HUD_SCENE.instantiate() as RunHud
	add_child(hud)
	huds.append(hud)
	hud.bind(session, peer, false)
	return hud


func _pair() -> Array[CoopSession]:
	net = NetHarness.new(self)
	var host := net.add_host(_setup)
	var client := await net.join(_setup)
	assert_not_null(client)
	assert_true(await net.settle())
	net.silence_input()
	return [host, client] as Array[CoopSession]


# --- the rope mark ----------------------------------------------------------------------------------

# Spec "The rope mark".
func test_both_peers_show_the_rope_mark_over_a_captive_and_neither_once_freed() -> void:
	var pair := await _pair()
	var host := pair[0]
	var client := pair[1]
	var id: int = net.peer_id(client)
	var host_hud := _hud(host, CoopSession.HOST_ID)
	var client_hud := _hud(client, id)
	CaptureRules.capture(host.body(id), host.body(CoopSession.HOST_ID), patrol)
	var roped := func() -> bool:
		host_hud.marks.tick()
		client_hud.marks.tick()
		return host_hud.marks.has_rope(host.body(id)) and client_hud.marks.has_rope(client.body(id))
	assert_true(await wait_until(roped, TIMEOUT_S), "the rope mark over the captive on both peers")
	assert_eq(host_hud.marks.rope_rect(host.body(id)).size, BodyMarks.MARK_SIZE, "7×5")
	CaptureRules.release(host.body(id))
	var gone := func() -> bool:
		host_hud.marks.tick()
		client_hud.marks.tick()
		return not host_hud.marks.has_rope(host.body(id)) and not client_hud.marks.has_rope(client.body(id))
	assert_true(await wait_until(gone, TIMEOUT_S), "gone on both peers once freed")


# --- the prompt -------------------------------------------------------------------------------------

# Spec "No prompt while a guard is near": a free player 1 tile from a captive, a soldier 2 tiles from
# the captive; the prompt shows only once the soldier is 4 tiles away.
func test_the_soltar_prompt_shows_only_while_no_soldier_is_within_3_tiles() -> void:
	var pair := await _pair()
	var host := pair[0]
	var client := pair[1]
	var id: int = net.peer_id(client)
	var hud := _hud(host, CoopSession.HOST_ID)
	var captive := host.body(id)
	CaptureRules.capture(captive, host.body(CoopSession.HOST_ID), patrol)
	captive.seat_captive(captive.global_position)
	host.body(CoopSession.HOST_ID).global_position = captive.global_position + Vector2(TILE * 0.8, 0.0)
	var soldier := Creature.make(GameState.content.get_entry(&"creatures", &"shore_soldier") as CreatureData)
	host.entities.add_child(soldier)
	soldier.position = captive.global_position + Vector2(-2.0 * TILE, 0.0)
	captive.free_handle.refresh()
	hud.prompt.tick(0.0)
	assert_false(captive.free_handle.enabled, "a guard within 3 tiles")
	assert_ne(hud.prompt.target, captive.free_handle, "no prompt while the guard is near")
	soldier.position = captive.global_position + Vector2(-4.0 * TILE, 0.0)
	captive.free_handle.refresh()
	hud.prompt.tick(0.0)
	assert_true(captive.free_handle.enabled)
	assert_eq(hud.prompt.target, captive.free_handle, "the prompt appears only then")
	var head: String = InteractPrompt.head_text(captive.free_handle, host.body(CoopSession.HOST_ID), "E", hud.prompt.text, "es")
	assert_true(head.contains("Soltar"), "[E] Soltar: %s" % head)
	assert_almost_eq(captive.free_handle.hold_time_s, 1.0, 0.000001, "a 1 s ring")


# --- the calls, the eye, the looks (solo) -------------------------------------------------------------

func _solo() -> GameShell:
	NetManager.start_solo()
	var shell := SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	shell.session.body(1).player_input.enabled = false
	return shell


# The solo run's boat, docked by a spot on land, with its squad ashore.
func _land_squad(shell: GameShell) -> Creature:
	var spawner := shell.session.get_node(NodePath(SandbarIsland.CREATURES_NAME)) as CreatureSpawner
	spawner.world.weather_override = GameState.content.get_entry(&"weather", &"calm") as WeatherData
	var boat: Creature = spawner.creatures(&"patrol_boat")[0]
	var brain := boat.brain as PatrolRoute
	brain.set_clock(patrol.horizon_warning_s + 10.0)
	boat.advance(0.0)
	var body := shell.session.body(1)
	brain.spot(body, &"sight")
	body.global_position = Vector2(2.5, 2.5) * TILE
	body.stealth_state = MovementStep.Stealth.SUBMERGED
	for i: int in 100:
		if boat.squad_state == PatrolRoute.Squad.ASHORE:
			break
		boat.advance(0.1)
	return boat


# Spec "A solo player hears the landing", and the spot and leaving calls.
func test_a_solo_player_sees_the_squads_landing_spot_and_leaving_calls_in_formal_spanish() -> void:
	var shell := _solo()
	await wait_physics_frames(2)
	var boat := _land_squad(shell)
	var look := boat.get_node(^"SquadLook") as SquadLook
	look.step(0.0)
	assert_eq(look.calls_shown, 1, "the landing call")
	assert_true(patrol.squad_land_lines_es.has(look.last_call), look.last_call)
	assert_true(look.last_caller is Creature and (look.last_caller as Creature).data.id == &"shore_soldier", "over a soldier")
	# art-guardacostas D6: in a call window over the soldier, not a speech bubble.
	assert_null(look.last_caller.get_node_or_null(NodePath(CoopSession.BUBBLE_NAME)), "no speech bubble")
	var windows: CallWindows = shell.hud.call_windows
	assert_eq(windows.count(), 1, "a call window")
	assert_eq(windows.speaker_of(0), look.last_caller, "over the soldier")
	assert_eq(windows.text_of(0), look.last_call)
	var brain := boat.brain as PatrolRoute
	var soldier: Creature = brain.soldiers[0]
	(soldier.brain as SearchCapture).spot(soldier, shell.session.body(1))
	look.step(0.0)
	assert_eq(look.calls_shown, 2, "the spot call")
	assert_true(patrol.squad_spot_lines_es.has(look.last_call))
	assert_eq(look.last_caller, soldier, "over the soldier giving chase")
	assert_eq(windows.text_of(windows.count() - 1), look.last_call, "the latest window holds the spot call")
	assert_eq(windows.speaker_of(windows.count() - 1), soldier)
	brain.plan.elapsed_s = patrol.search_duration_s
	boat.advance(0.1)
	look.step(0.0)
	assert_eq(look.calls_shown, 3, "the leaving call")
	assert_true(patrol.squad_leave_lines_es.has(look.last_call))
	for line: String in patrol.squad_land_lines_es + patrol.squad_spot_lines_es + patrol.squad_leave_lines_es:
		assert_false(line.contains("pa'") or line.contains("'tá"), "formal: %s" % line)


func test_the_open_eye_fills_under_a_soldiers_sight() -> void:
	var shell := _solo()
	await wait_physics_frames(2)
	var boat := _land_squad(shell)
	var body := shell.session.body(1)
	var soldier: Creature = (boat.brain as PatrolRoute).soldiers[0]
	body.stealth_state = MovementStep.Stealth.VISIBLE
	body.global_position = soldier.position + soldier.facing.normalized() * 3.0 * TILE
	var spawner := shell.session.get_node(NodePath(SandbarIsland.CREATURES_NAME)) as CreatureSpawner
	spawner.watch.step(1.0)
	body.spot_shown = body.spot_fraction()
	shell.hud.marks.tick()
	assert_gt(body.spot_shown, 0.0, "the soldier's sight fills the meter")
	assert_true(shell.hud.marks.has_open_eye(body), "the open eye over the player")
	assert_almost_eq(shell.hud.marks.eye_fill(body), 0.5, 0.01, "half full after 1 s of 2")


func test_the_soldier_and_the_dinghy_are_drawn_from_the_synced_state() -> void:
	var shell := _solo()
	await wait_physics_frames(2)
	var boat := _land_squad(shell)
	var look := boat.get_node(^"SquadLook") as SquadLook
	look.step(0.0)
	assert_true(look.dinghy_visible, "the dinghy on the beach")
	assert_eq(look.dinghy_px, IslandLayout.cell_center(boat.landing))
	# art-guardacostas D3: a DinghyLook at the landing, beached.
	assert_not_null(look.dinghy)
	assert_eq(look.dinghy.global_position, look.dinghy_px)
	assert_eq(look.dinghy.animation(), DinghyLook.BEACHED)
	var soldier: Creature = (boat.brain as PatrolRoute).soldiers[0]
	var soldier_look := soldier.get_node(^"SquadLook") as SquadLook
	soldier_look.step(0.0)
	assert_false(soldier_look.dinghy_visible, "a soldier has no dinghy")
	# art-guardacostas D2: the soldier is a composed figure on an AnimatedSprite2D, standing when still.
	assert_true(soldier_look.soldier_sprite is AnimatedSprite2D)
	assert_not_null(soldier_look.soldier_sprite.sprite_frames)
	assert_eq(soldier_look.pose, PlayerPose.Pose.STANDING)
	assert_true(soldier.is_in_group(FreeHandle.SOLDIER_GROUP))


# --- the calls (host plus client) ---------------------------------------------------------------------

# The host's spawner on the sandbar by day for one player; its boat docked by a spot on land, with its
# squad ashore.
func _squad_ashore(host: CoopSession) -> Creature:
	var spawner := CreatureSpawner.new()
	spawner.name = SandbarIsland.CREATURES_NAME
	host.add_child(spawner)
	spawner.setup(host, load("res://resources/islands/sandbar.tres") as IslandLayoutData)
	spawner.party_size = 1
	spawner.world.phase = DataEnums.DayPhase.DAY
	spawner.world.weather_override = GameState.content.get_entry(&"weather", &"calm") as WeatherData
	spawner.spawn_permanent()
	var boat: Creature = spawner.creatures(&"patrol_boat")[0]
	var brain := boat.brain as PatrolRoute
	brain.set_clock(patrol.horizon_warning_s + 10.0)
	boat.advance(0.0)
	var body := host.body(CoopSession.HOST_ID)
	body.global_position = IslandLayout.cell_center(IslandLayout.build(load("res://resources/islands/sandbar.tres") as IslandLayoutData).solo_spawn)
	brain.spot(body, &"sight")
	for i: int in 100:
		if boat.squad_state == PatrolRoute.Squad.ASHORE:
			break
		boat.advance(0.1)
	assert_eq(boat.squad_state, PatrolRoute.Squad.ASHORE)
	return boat


# Spec "A client reads the squad's call".
func test_both_peers_show_the_same_spot_call_over_the_soldier_giving_chase() -> void:
	var pair := await _pair()
	var host := pair[0]
	var client := pair[1]
	var id: int = net.peer_id(client)
	var host_hud := _hud(host, CoopSession.HOST_ID)
	var client_hud := _hud(client, id)
	var boat := _squad_ashore(host)
	var soldier: Creature = (boat.brain as PatrolRoute).soldiers[0]
	var theirs := func(node: Node) -> Node2D: return client.entities.get_node_or_null(NodePath(node.name)) as Node2D
	assert_true(await wait_until(func() -> bool: return theirs.call(soldier) != null and theirs.call(boat) != null, TIMEOUT_S), "the client has the squad")
	await wait_seconds(0.5)
	var serial: int = boat.squad_serial
	(soldier.brain as SearchCapture).spot(soldier, host.body(id))
	assert_ne(boat.squad_serial, serial, "a spot call")
	var host_look := boat.get_node(^"SquadLook") as SquadLook
	var shown := func(hud: RunHud, speaker: Node2D) -> bool:
		var windows: CallWindows = hud.call_windows
		for i: int in windows.count():
			if windows.speaker_of(i) == speaker and patrol.squad_spot_lines_es.has(windows.text_of(i)):
				return true
		return false
	assert_true(await wait_until(func() -> bool: return shown.call(host_hud, soldier), TIMEOUT_S), "the host shows the spot call over the soldier")
	assert_true(await wait_until(func() -> bool: return shown.call(client_hud, theirs.call(soldier)), TIMEOUT_S), "the client shows it over the same soldier")
	var host_text: String = ""
	var client_text: String = ""
	for i: int in host_hud.call_windows.count():
		if host_hud.call_windows.speaker_of(i) == soldier:
			host_text = host_hud.call_windows.text_of(i)
	for i: int in client_hud.call_windows.count():
		if client_hud.call_windows.speaker_of(i) == theirs.call(soldier):
			client_text = client_hud.call_windows.text_of(i)
	assert_eq(client_text, host_text, "the same line on both peers")
	assert_eq(host_text, host_look.last_call)


# art-guardacostas task 6.3 (spec "A client sees the same soldier", "A client sees the dinghy beached"):
# with a squad ashore the client draws three soldier figures in the host's looks, the dinghy beached at
# the host's landing cell and the launch at the docked boat, from the synced state alone.
func test_a_client_draws_the_squads_looks_the_beached_dinghy_and_the_docked_launch() -> void:
	var pair := await _pair()
	var host := pair[0]
	var client := pair[1]
	var boat := _squad_ashore(host)
	var soldiers: Array[Creature] = (boat.brain as PatrolRoute).soldiers
	var theirs := func(node: Node) -> Creature: return client.entities.get_node_or_null(NodePath(node.name)) as Creature
	var arrived := func() -> bool:
		var copy: Creature = theirs.call(boat)
		if copy == null or copy.squad_state != PatrolRoute.Squad.ASHORE or copy.dinghy_t < 1.0:
			return false
		for soldier: Creature in soldiers:
			if theirs.call(soldier) == null:
				return false
		return true
	assert_true(await wait_until(arrived, TIMEOUT_S), "the client has the boat ashore and the three soldiers")
	await wait_physics_frames(3)
	var art := GuardacostasArt.standard()
	var host_looks: Array[StringName] = []
	for soldier: Creature in soldiers:
		var host_look := soldier.get_node(^"SquadLook") as SquadLook
		var client_look := (theirs.call(soldier) as Creature).get_node(^"SquadLook") as SquadLook
		host_look.step(0.0)
		client_look.step(0.0)
		assert_not_null(client_look.soldier_sprite, "the client draws %s as a figure" % soldier.name)
		assert_eq(client_look.soldier_look, host_look.soldier_look, "in the host's look")
		assert_eq(client_look.soldier_look, art.soldier_look(soldier.name))
		host_looks.append(host_look.soldier_look.id)
	assert_ne(host_looks[0], host_looks[1])
	assert_ne(host_looks[1], host_looks[2])
	assert_ne(host_looks[0], host_looks[2])
	var copy: Creature = theirs.call(boat)
	var squad := copy.get_node(^"SquadLook") as SquadLook
	squad.step(0.0)
	assert_not_null(squad.dinghy, "the client draws the dinghy")
	assert_eq(squad.dinghy.animation(), DinghyLook.BEACHED, "beached")
	assert_eq(squad.dinghy.global_position, IslandLayout.cell_center(boat.landing), "at the host's landing cell")
	var patrol_look := copy.get_node(^"PatrolLook") as PatrolLook
	patrol_look.step(0.0)
	assert_true(patrol_look.hull.visible, "the launch drawn at the docked boat")
	assert_eq(copy.state_id, PatrolRoute.State.DOCKED, "docked")
	assert_lt(copy.position.distance_to(boat.position), TILE, "where the host has it")
