extends Node
## How often the people of the game repeat themselves from run to run (nadie-empieza-de-cero). One player, offline,
## on one profile, plays run after run: on each island they talk twice with everybody who stands there,
## take along the first two rescued balseros they meet, talk once with each companion on every island after
## that and give each a meal and a drink. Nobody fights, starves or sails: only what is said is counted.
## So that people have something to talk about (se-corrio-la-bola), the run's seed gives an island in two or
## three its rain, fog or heat, two runs in five a capture and one in seven a broken raft.
##   godot --headless --path game res://tests/manual/voices_census.tscn -- --from=1 --runs=10
## `--from` is the first run's seed, and the profile is wiped before it. Prints one row a line heard:
##   VOZ|<first seed>|<run>|<island>|<npc>|<state>|<line id>
## and one a run: RUN|<first seed>|<run>|<seed>|<companions>. `tools/text/voices.py` plays several profiles
## at once and adds them up.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const ISLANDS: int = 6
const TALKS: int = 2
const MATES: int = 2
const MEAL: StringName = &"pescado_salao"
const DRINK: StringName = &"coco"
## Of ten islands: the weather over each.
const SKIES: Array[StringName] = [&"calm", &"squall", &"calm", &"neblina", &"calm", &"squall", &"calm", &"caloron", &"calm", &"calm"]
const CAUGHT_FLAG: StringName = &"ya_hay_acta"

var _from: int = 1
var _runs: int = 10
var _settings: String = ""
var _run: int = 0
var _shell: GameShell


func _ready() -> void:
	for arg: String in OS.get_cmdline_user_args():
		if arg.begins_with("--from="):
			_from = int(arg.trim_prefix("--from="))
		elif arg.begins_with("--runs="):
			_runs = int(arg.trim_prefix("--runs="))
	_settings = "user://voices_census_%d.cfg" % _from
	_wipe()
	await get_tree().process_frame
	for run: int in _runs:
		_run = run + 1
		await _play(_from + run)
	_wipe()
	get_tree().quit()


func _wipe() -> void:
	for path: String in [_settings, Perfil.path_beside(_settings)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


func _play(run_seed: int) -> void:
	NetManager.start_solo()
	_shell = SHELL_SCENE.instantiate() as GameShell
	_shell.settings_path = _settings
	_shell.seed_source = func() -> int: return run_seed
	get_tree().root.add_child(_shell)
	(_shell.screen as TitleScreen).solo_requested.emit()
	var keeper: NpcKeeper = null
	for island: int in range(1, ISLANDS + 1):
		for i: int in 1200:
			await get_tree().process_frame
			if _shell.travel.history.current_index() == island and _shell.session.terrain != null:
				break
		await _physics(8)
		WeatherManager.stop()
		if keeper == null:
			keeper = NpcKeeper.of(_shell.session)
			keeper.heard.connect(_on_heard)
		_fresh_player()
		_what_happened(run_seed, island)
		await _meet_everybody(keeper)
		await _mind_companions(keeper)
		if island < ISLANDS:
			_board(keeper.companions)
			var offers: Array = Array(Journey.offers(island + 1, run_seed))
			_shell.travel.travel(offers[(run_seed * 7 + (island - 1) * 3) % offers.size()])
	print("RUN|%d|%d|%d|%s" % [_from, _run, run_seed, ",".join(PackedStringArray(keeper.companions.members.keys()))])
	LibretaKeeper.close(_shell.session, RunSummary.new())
	_shell.queue_free()
	await _physics(2)
	NetManager.leave()


func _on_heard(id: StringName, line_ids: Array[StringName], _first: bool) -> void:
	var talk := NpcKeeper.of(_shell.session).talk_of(id)
	for line_id: StringName in line_ids:
		var entry := talk.entry_of(line_id)
		print("VOZ|%d|%d|%d|%s|%s|%s" % [_from, _run, _shell.travel.history.current_index(), id, entry.state if entry != null else &"", line_id])


# The weather of the island, and what the party has been through by now.
func _what_happened(run_seed: int, island: int) -> void:
	var record := _shell.session.run_record
	_shell.session.climate.weather_id = SKIES[(run_seed * 3 + island * 7) % SKIES.size()]
	if island == 3 and run_seed % 5 < 2:
		record.set_flag(CAUGHT_FLAG)
	if island == 4 and run_seed % 7 == 0:
		record.set_flag(NewsKeeper.BROKE_FLAG)


func _fresh_player() -> void:
	var body := _shell.session.body(1)
	body.player_input.enabled = false
	body.meters.health = 100.0
	body.meters.thirst = 100.0
	body.meters.hunger = 100.0
	for index: int in body.inventory.slots.size():
		body.inventory.take_stack(index)


func _meet_everybody(keeper: NpcKeeper) -> void:
	var body := _shell.session.body(1)
	for id: StringName in keeper.cells_placed():
		for turn: int in TALKS:
			var standing := keeper.body_of(id)
			if standing == null:
				break
			body.global_position = standing.global_position + Vector2(8.0, 0.0)
			standing.interactable.use(body)
			keeper.panel.close()
			if standing.data.companion != null and keeper.companions.members.size() < MATES:
				var peer: int = _shell.session.multiplayer.get_unique_id()
				var line: StringName = keeper.choices.offer_of(peer).get("line", &"")
				if keeper.choices.decide(peer, id, line, &"come"):
					await _physics(3)
					break
		await _physics(1)
	await _physics(3)


# A companion who joined on this island has just said its piece: the talk is for the islands after.
func _mind_companions(keeper: NpcKeeper) -> void:
	var body := _shell.session.body(1)
	for id: StringName in keeper.companions.members:
		var member: CompanionKeeper.Member = keeper.companions.members[id]
		if member.where != CompanionKeeper.Where.ISLAND or not is_instance_valid(member.body) or not member.state.alive:
			continue
		member.state.hunger = 60.0
		member.flask = 1.0
		member.state.flask = 0.1
		body.global_position = member.body.global_position + Vector2(8.0, 0.0)
		for thing: StringName in [&"", MEAL, DRINK] as Array[StringName]:
			_fresh_player()
			if not thing.is_empty():
				body.inventory.add(thing, 1)
				body.held_slot = 0
			keeper.companions.used(member.body, body)
			keeper.panel.close()
	await _physics(1)


# The crossing left out: every companion ashore is aboard, and lands beside the player.
func _board(companions: CompanionKeeper) -> void:
	for id: StringName in companions.members:
		var member: CompanionKeeper.Member = companions.members[id]
		if member.where == CompanionKeeper.Where.ISLAND and member.state.alive and is_instance_valid(member.body):
			member.where = CompanionKeeper.Where.ABOARD
			member.riders = [1] as Array[int]
			member.state.statuses.clear()
			companions.call(&"_free_body", member)


func _physics(count: int) -> void:
	for i: int in count:
		await get_tree().physics_frame
