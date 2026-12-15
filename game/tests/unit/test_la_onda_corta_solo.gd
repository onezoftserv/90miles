extends GutTest
## la-onda-corta with exactly 1 player, offline (no hosting, no port, no second peer), through the game
## shell (island-generation "The radio cave's battery", "El Loco's radio"; npcs-dialogue "Found texts").
## On a line of the sandbar, the rocky key and a reef, the rocky key drawn as its bird colony on run seed 2
## and the radio contest pinned to stand: the truck battery lies 2 tiles from El Loco's cave with nothing
## sent; at the cave mouth the lone player sees "Sintonizar el radio", and a 3 s hold reads that it is
## dead; they drag the battery beside it and let go, and read El Loco's quip once; a hold plays the third
## broadcast (seed 2: the fishing report) on their note label with 10 Ánimo; at once it is only static;
## an hour of clock later the fourth plays and the Ánimo stays; after the first and the second, nothing
## is left; and at 21:00, with the Miami contest on the air, tuning is not offered. The radio, the heavy
## finds, the contest and the player are stepped by hand. Nothing needs a teammate.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const PIEDRA_SOLO: GDScript = preload("res://tests/unit/test_la_piedra_solo.gd")
const CHAIN: StringName = &"rock_colony"
const PIECE: StringName = &"radio_contest"
const CAVE: StringName = &"cueva_de_la_radio"
const BATTERY: StringName = &"wreck_battery"
const MORALE := DataEnums.Meter.MORALE
## Island 2 of the test's line is the rocky key on this seed (as in test_la_candela_del_farallon_solo.gd),
## and seed 2 starts the radio at its third broadcast.
const RUN_SEED: int = 2
const LAND_S: float = 20.0
const STEP_S: float = 0.1
## A hold of 3 s, in steps, with one to spare.
const HOLD_STEPS: int = 31
var settings_path: String = UserTmp.path("test_la_onda_corta_solo_settings.cfg")
var words: HudText = HudText.load_default()


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	Journey.use(PIEDRA_SOLO._piedra_journey())
	ChainVariants.pin(CHAIN, &"")
	SetPieceSites.pin(PIECE, true)


func after_each() -> void:
	SetPieceSites.hold_off()
	ChainVariants.unpin_all()
	Journey.use(null)
	WeatherManager.stop()
	NetManager.leave()
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


# A solo shell on the rocky key with the sky's clock stopped, and the lone player, the radio, the heavy
# finds and the contest stepped by the test. Null when the travel did not land there.
func _on_the_rock() -> GameShell:
	var shell := SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	shell.seed_source = func() -> int: return RUN_SEED
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	shell.session.body(1).player_input.enabled = false
	shell.island.with_creatures = false
	assert_null(_radio(shell), "no radio on the sandbar")
	assert_eq(shell.travel.next_id(), CHAIN)
	shell.travel.travel(shell.travel.next_id())
	await wait_until(func() -> bool: return _on_the_rock_now(shell), LAND_S)
	if not _on_the_rock_now(shell):
		return null
	WeatherManager.stop()
	var body := shell.session.body(1)
	body.player_input.enabled = false
	body.auto_advance = false
	await wait_physics_frames(2)
	body.set_physics_process(false)
	for node: Node in [_radio(shell), HeavyLoads.of(shell.session), ConcursoKeeper.of(shell.session)]:
		if node != null:
			node.set_physics_process(false)
	return shell


static func _on_the_rock_now(shell: GameShell) -> bool:
	return shell.travel != null and shell.travel.history.current_id() == CHAIN and is_instance_valid(shell.island) and shell.island.layout.id == StringName("%s_2" % CHAIN)


static func _radio(shell: GameShell) -> RadioSet:
	return shell.session.get_node_or_null(NodePath(RadioSet.NAME_PREFIX + String(CAVE))) as RadioSet


# One step of STEP_S for the lone player, the heavy finds, the radio, the contest and the prompt, as the
# host's frames would.
static func _step(shell: GameShell) -> void:
	shell.session.body(1).advance(STEP_S)
	HeavyLoads.of(shell.session).advance(STEP_S)
	_radio(shell).advance(STEP_S)
	var contest := ConcursoKeeper.of(shell.session)
	if contest != null:
		contest.step(STEP_S)
	shell.hud.prompt.tick(STEP_S)


# The lone player holds interact 3 s where they stand, then lets go.
static func _hold(shell: GameShell) -> void:
	var body := shell.session.body(1)
	body.intent = MoveIntent.create(Vector2.ZERO, false, false, true)
	for i: int in HOLD_STEPS:
		_step(shell)
	body.intent = MoveIntent.new()
	_step(shell)


# `seconds` of the radio's clock pass (its static runs out), nothing else moving.
static func _wait(shell: GameShell, seconds: float) -> void:
	for i: int in roundi(seconds / STEP_S):
		_radio(shell).advance(STEP_S)


func test_the_lone_player_powers_el_locos_radio_and_hears_the_other_shore() -> void:
	var shell: GameShell = await _on_the_rock()
	assert_not_null(shell, "the lone player lands on the rocky key")
	if shell == null:
		return
	var radio := _radio(shell)
	var heavy := HeavyLoads.of(shell.session)
	assert_not_null(radio, "El Loco's radio stands in the cave mouth")
	assert_not_null(heavy, "the island's heavy finds")
	if radio == null or heavy == null:
		return
	var built: IslandLayout = shell.island.built
	assert_eq(radio.global_position, IslandLayout.cell_center(built.poi_cells[CAVE]), "at the cave's cell")
	# The battery, 2 tiles from the cave, laid with nothing sent.
	var batteries: Array = heavy.loads.filter(func(find: HeavyLoad) -> bool: return find.item_id == BATTERY)
	assert_eq(batteries.size(), 1, "one truck battery")
	if batteries.size() != 1:
		return
	var battery := batteries[0] as HeavyLoad
	assert_eq(HeavyLoads._apart(CreatureNav.cell_of(battery.global_position), built.poi_cells[CAVE]), 2, "2 tiles from the cave mouth")
	assert_eq(heavy.sent_count, 0, "solo: nothing sent")
	var body := shell.session.body(1)
	body.meters.set_value(MORALE, 50.0)
	# Dead: the prompt offers it, and the hold reads that it has no power.
	body.global_position = radio.global_position
	_step(shell)
	assert_same(shell.hud.prompt.target, radio, "the prompt offers the radio")
	var lines: PackedStringArray = shell.hud.prompt.lines()
	if not lines.is_empty():
		assert_string_contains(lines[0], "Sintonizar el radio")
	_hold(shell)
	assert_eq(shell.hud.note_label.shown_text(), words.line(RadioSet.DEAD_LINE, "es"), "they read that it is dead")
	assert_eq(radio.played, [] as Array[StringName], "no broadcast")
	# The battery dragged to the radio and set down: El Loco's quip, once.
	body.global_position = battery.global_position
	assert_true(heavy.take(battery, body), "the lone player takes hold of the battery")
	body.intent = MoveIntent.create(Vector2.ZERO, false, false, true)
	while body.global_position.distance_to(radio.global_position) > 0.5:
		body.global_position = body.global_position.move_toward(radio.global_position, 2.0)
		heavy.advance(STEP_S)
		radio.advance(STEP_S)
	body.intent = MoveIntent.new()
	heavy.advance(STEP_S)
	assert_true(battery.carriers.is_empty(), "let go: the battery is set down")
	assert_true(radio.powered(), "beside the radio it has power")
	_step(shell)
	assert_eq(radio.said.count(RadioSet.ALIVE_LINE), 1, "El Loco's quip once")
	assert_eq(shell.hud.note_label.shown_text(), words.line(RadioSet.ALIVE_LINE, "es"), "they read it")
	# The first broadcast: seed 2, the fishing report, 10 Ánimo.
	_step(shell)
	assert_same(shell.hud.prompt.target, radio, "standing on it, the radio before the battery's handle")
	_hold(shell)
	var report: TextEntryData = radio.data.broadcast(&"el_parte_de_pesca")
	assert_eq(radio.shown, [&"el_parte_de_pesca"] as Array[StringName], "the third broadcast")
	assert_eq(shell.hud.note_label.shown_text(), RadioSet.text_of(report)[0], "on their note label, station first")
	assert_almost_eq(body.meters.value(MORALE), 60.0, 0.01, "10 Ánimo the first time")
	# At once, only static.
	_hold(shell)
	assert_eq(shell.hud.note_label.shown_text(), words.line(RadioSet.HISS_LINE, "es"), "only static")
	assert_eq(radio.shown.size(), 1, "nothing played")
	# An hour of clock later, the fourth; the Ánimo stays.
	_wait(shell, 30.0)
	_hold(shell)
	assert_eq(radio.shown.back(), &"la_dedicatoria", "the fourth broadcast")
	assert_almost_eq(body.meters.value(MORALE), 60.0, 0.01, "the Ánimo only once a stay")
	for expected: StringName in [&"abandono", &"la_bola"]:
		_wait(shell, 30.0)
		_hold(shell)
		assert_eq(radio.shown.back(), expected, "round to the first and the second")
	_wait(shell, 30.0)
	_hold(shell)
	assert_eq(shell.hud.note_label.shown_text(), words.line(RadioSet.DONE_LINE, "es"), "nothing left")
	assert_eq(radio.played.size(), 4, "every broadcast once")
	# 21:00: the Miami contest on the air, and tuning is not offered.
	var contest := ConcursoKeeper.of(shell.session)
	assert_not_null(contest, "the contest stands (pinned)")
	if contest != null:
		WeatherManager.sky.start_at(DayClock.NIGHT_START_S + 30.0)
		contest.step(STEP_S)
		assert_true(contest.on_air(), "on the air")
		_step(shell)
		assert_false(radio.usable_by(body), "the radio is the contest's")
		assert_ne(shell.hud.prompt.target, radio, "tuning is not offered")
	assert_false(multiplayer.has_multiplayer_peer() and multiplayer.multiplayer_peer is ENetMultiplayerPeer, "no port opened")
