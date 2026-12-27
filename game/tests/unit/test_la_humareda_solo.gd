extends GutTest
## la-humareda with exactly 1 player, offline, through the game shell (island-generation "Someone else's
## signal fire"; guardacostas-stealth "The guard busy at someone else's fire"). The run starts on the
## sandbar; with the signal fire's set piece pinned to stand, the lone player crosses to the coast cay
## (island 2) with its creatures and its patrol, the boats held still by hand. Lit at its moment, the
## fire stands on the far point and the player reads where the smoke rose. Walking there and holding the
## fire's own put-out 2 s puts it out before any boat docked for it: they read that it went unseen, and
## 45 s on no boat is brought sooner. On another stay, the raft built by day is seen at the launch until
## a boat docks for the fire: then the guard is busy with the point and the lone player puts to sea.
## Pinned to stand or not, the coast cay's pick-ups and creatures are the same. Nothing needs a teammate.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const PIECE: StringName = &"others_fire"
const FLAG: StringName = &"set_piece:others_fire:lit"
const COAST: StringName = &"coast_cay"
const RUN_SEED: int = 3
const LAND_S: float = 20.0
const STEP_S: float = 0.1
const TILE: float = 16.0
## Two in the afternoon (DayClock: 06:00 at 0 s, 30 s an hour).
const DAY_S: float = 240.0
var settings_path: String = UserTmp.path("test_la_humareda_solo_settings.cfg")
var words: HudText = HudText.load_default()


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.weather.rolls_enabled = false
	WeatherManager.sky.start_at(DAY_S)
	ChainVariants.pin(COAST, &"")


func after_each() -> void:
	SetPieceSites.hold_off()
	ChainVariants.unpin_all()
	WeatherManager.sky.weather.rolls_enabled = true
	WeatherManager.stop()
	NetManager.leave()
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


# A solo shell landed on the coast cay at 14:00, the signal fire pinned to stand (`pinned`) from the
# crossing on, the lone player's input and frames off, the island's boats built and then held still (no
# frames of their own); the keeper's frames off (the test steps it). Null when it did not land there.
func _on_the_coast_cay(pinned: bool = true) -> GameShell:
	var shell := SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	shell.seed_source = func() -> int: return RUN_SEED
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	shell.session.body(1).player_input.enabled = false
	assert_null(Humareda.of(shell.session), "nothing on the sandbar: the pin comes with the crossing")
	SetPieceSites.pin(PIECE, pinned)
	assert_eq(shell.travel.next_id(), COAST)
	shell.travel.travel(shell.travel.next_id())
	await wait_until(func() -> bool: return _on_the_coast_now(shell), LAND_S)
	if not _on_the_coast_now(shell):
		return null
	WeatherManager.stop()
	WeatherManager.sky.start_at(DAY_S)
	var body := shell.session.body(1)
	body.player_input.enabled = false
	body.auto_advance = false
	await wait_physics_frames(3)
	body.set_physics_process(false)
	for boat: Creature in LaunchSight.boats_of(shell.session):
		boat.set_physics_process(false)
		(boat.brain as PatrolRoute).enter(PatrolRoute.State.AWAY)
	var keeper := Humareda.of(shell.session)
	if keeper != null:
		keeper.set_physics_process(false)
	return shell


static func _on_the_coast_now(shell: GameShell) -> bool:
	return shell.travel != null and shell.travel.history.current_index() == 2 and is_instance_valid(shell.island) and shell.island.layout.chain_family == DataEnums.ChainFamily.COAST and shell.session.body(1) != null


# One step of STEP_S for the lone player, the keeper and the prompt, as the host's frames would.
static func _step(shell: GameShell, keeper: Humareda) -> void:
	shell.session.body(1).advance(STEP_S)
	keeper.step(STEP_S)
	shell.hud.prompt.tick(STEP_S)


# The lone player at the raft site, the keeper's moment now: the fire lit from there.
static func _light_from_the_raft(shell: GameShell, keeper: Humareda) -> void:
	var body := shell.session.body(1)
	body.global_position = IslandLayout.cell_center(shell.island.built.raft_site)
	keeper.light_in_s = 0.0
	keeper.step(STEP_S)


func test_the_lone_player_puts_it_out_before_the_guard_sees_it() -> void:
	var shell: GameShell = await _on_the_coast_cay()
	assert_not_null(shell, "the lone player lands on the coast cay")
	if shell == null:
		return
	var keeper := Humareda.of(shell.session)
	assert_not_null(keeper, "the signal fire's keeper stands on the coast cay")
	if keeper == null:
		return
	assert_false(LaunchSight.boats_of(shell.session).is_empty(), "the coast cay's patrol")
	var body := shell.session.body(1)
	_light_from_the_raft(shell, keeper)
	assert_true(keeper.was_lit(), "lit at its moment")
	var fire: Fire = keeper.fire
	assert_not_null(fire)
	if fire == null:
		return
	assert_true(shell.session.run_record.has_flag(FLAG), "the run flag")
	assert_gt(keeper.fire_px.distance_to(body.position), 20.0 * TILE, "on the far point, away from the raft")
	var line: StringName = Humareda.lit_line(keeper.fire_px - body.position)
	assert_eq(keeper.said, [line] as Array[StringName], "they read where the smoke rose")
	assert_eq(shell.hud.note_label.shown_text(), words.line(line, "es"), "on their note label")
	# There, holding the fire's own put-out 2 s.
	body.global_position = fire.global_position + Vector2(TILE, 0.0)
	_step(shell, keeper)
	assert_same(shell.hud.prompt.target, fire.interactable, "the prompt offers to put it out")
	body.intent = MoveIntent.create(Vector2.ZERO, false, false, true)
	for i: int in 24:
		_step(shell, keeper)
	body.intent = MoveIntent.new()
	assert_false(fire.lit, "put out")
	_step(shell, keeper)
	assert_true(keeper.went_unseen, "before any boat docked for it")
	assert_true(keeper.said.has(Humareda.UNSEEN_LINE), "they read that it went unseen")
	assert_eq(shell.hud.note_label.shown_text(), words.line(Humareda.UNSEEN_LINE, "es"))
	keeper.step(HumaredaTuning.standard().draw_after_s)
	assert_eq(keeper.hurried, 0, "no boat brought sooner")
	for boat: Creature in LaunchSight.boats_of(shell.session):
		assert_false((boat.brain as PatrolRoute).squad_ashore(), "no squad came")
	assert_false(multiplayer.has_multiplayer_peer() and multiplayer.multiplayer_peer is ENetMultiplayerPeer, "no port opened")


func test_the_lone_player_puts_to_sea_while_the_squad_searches_the_point() -> void:
	var shell: GameShell = await _on_the_coast_cay()
	assert_not_null(shell, "the lone player lands on the coast cay")
	if shell == null:
		return
	var keeper := Humareda.of(shell.session)
	assert_not_null(keeper)
	if keeper == null:
		return
	var body := shell.session.body(1)
	_light_from_the_raft(shell, keeper)
	assert_true(keeper.was_lit())
	# The raft built on its site, and the lone player beside it.
	var site := shell.session.get_node("RaftSite") as BuildSite
	body.global_position = site.global_position
	for id: StringName in site.recipe.inputs:
		body.inventory.add(id, site.recipe.inputs[id])
	site.deposit(body)
	site.work(1.0)
	var raft := shell.session.get_node_or_null("Raft") as Raft
	assert_not_null(raft, "a raft built")
	if raft == null:
		return
	body.global_position = raft.global_position
	assert_gt(raft.global_position.distance_to(keeper.fire.global_position), 12.0 * TILE, "the raft far from the fire")
	assert_not_null(LaunchSight.seen_in(shell.session, raft.global_position), "by day the guard sees the launch")
	assert_true(LaunchSight.waits_for_dark(shell.session, raft.global_position), "the launch waits for the dark")
	# A boat docks for the fire's smoke and lands its squad.
	var boat: Creature = LaunchSight.boats_of(shell.session)[0]
	var brain := boat.brain as PatrolRoute
	brain._raise(&"smoke", keeper.fire.global_position, null)
	assert_true(brain.squad_ashore(), "the squad rows in for the fire")
	keeper.step(STEP_S)
	assert_true(keeper.busy, "the guard is busy with the point")
	assert_string_ends_with(shell.hud.note_label.shown_text(), words.line(Humareda.LIT_BUSY_LINE, "es").trim_prefix("%s"), "they read it, on from the smoke's own line")
	assert_null(LaunchSight.seen_in(shell.session, raft.global_position), "nobody watches the sea")
	# palabra-de-balsero: the squad called back by a squall goes to port, and watches nothing.
	WeatherManager.sky.weather.start_weather(&"squall")
	keeper.set_busy(false)
	assert_does_not_have(keeper.said, Humareda.WATCHING_LINE)
	WeatherManager.sky.weather.start_weather(&"calm")
	# lo-que-acaba-de-pasar: back aboard, and called by nothing else.
	var called: Vector2i = boat.called_to
	boat.called_to = LaunchSight.NO_CELL
	keeper.set_busy(true)
	keeper.set_busy(false)
	assert_has(keeper.said, Humareda.WATCHING_LINE, "under a clear sky it does")
	boat.called_to = called
	keeper.set_busy(true)
	assert_false(LaunchSight.waits_for_dark(shell.session, raft.global_position), "no waiting for the dark")
	assert_true(shell.session.start_route_for(CoopSession.HOST_ID, &"raft"), "the raft launches by day")
	assert_true(shell.session.has_left(CoopSession.HOST_ID), "the lone player is at sea")


## lo-que-acaba-de-pasar: the guard is done with the fire, and off after the player's own noise.
func test_they_do_not_watch_the_sea_again_while_another_call_has_them() -> void:
	var shell: GameShell = await _on_the_coast_cay()
	assert_not_null(shell, "the lone player lands on the coast cay")
	if shell == null:
		return
	var keeper := Humareda.of(shell.session)
	_light_from_the_raft(shell, keeper)
	var boat: Creature = LaunchSight.boats_of(shell.session)[0]
	keeper.set_busy(true)
	boat.called_to = Vector2i(CreatureNav.cell_of(keeper.fire.global_position))
	assert_true(keeper._is_lured_away(), "they are after something far from the raft")
	keeper.set_busy(false)
	assert_ne(shell.hud.note_label.shown_text(), words.line(Humareda.WATCHING_LINE, "es"), "the way out is still open")
	boat.called_to = LaunchSight.NO_CELL
	keeper.set_busy(true)
	keeper.set_busy(false)
	assert_eq(shell.hud.note_label.shown_text(), words.line(Humareda.WATCHING_LINE, "es"), "and now it is not")


func test_its_pin_moves_nothing_of_the_coast_cay() -> void:
	var lots: Array[Dictionary] = []
	for pinned: bool in [false, true]:
		var shell: GameShell = await _on_the_coast_cay(pinned)
		assert_not_null(shell, "landed (pinned %s)" % pinned)
		if shell == null:
			return
		assert_eq(Humareda.of(shell.session) != null, pinned, "the keeper stands only when pinned")
		var found: Dictionary = {}
		for node: Node in shell.session.entities.get_children():
			var item := node as WorldItem
			if item != null:
				var key := "%s@%s" % [item.item_id, SitePlacer.cell_at(item.position)]
				found[key] = int(found.get(key, 0)) + 1
		for creature: Creature in (shell.session.get_node(NodePath(SandbarIsland.CREATURES_NAME)) as CreatureSpawner).creatures():
			var key := "creature %s" % creature.data.id
			found[key] = int(found.get(key, 0)) + 1
		lots.append(found)
		shell.queue_free()
		await wait_physics_frames(2)
		SetPieceSites.hold_off()
	assert_eq(lots.size(), 2)
	if lots.size() == 2:
		assert_eq(lots[1], lots[0], "the same pick-ups and creatures")
		assert_gt(lots[0].size(), 3, "something to compare")
