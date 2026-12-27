extends Node
## Manual capture of the run's HUD a piece at a time and together, for the HUD changes that follow
## letra-propia, run windowed (it needs a real renderer, so never headless and never in CI):
##   godot --path game res://tests/manual/capture_hud_pieces.tscn -- --out=<dir> [--locale=en] [--large] [--only=<a,b>]
## ultima-vuelta: --then=en changes the language once the run is going, as the pause menu does: every picture must read as
## with --locale=en.
## It hosts a run alone, seats three made-up teammates beside the host and sets each scene up by hand,
## in either language and at either size of letters. It writes, in <dir>:
##   crew       everything at once: six meters, a wound, a squall, the compass, three teammates
##   talk       a speech bubble, a notice, the note over the bench and the prompt
##   card       the item card held open over the strip
##   list       the crafting list with its recipe note
##   raftlist   the raft's list at a battered raft with five fittings
##   wheel      the quick-chat wheel
##   note       the hut's note read
##   page       a page of the libreta, and the hint that one can rest here
##   npc        the first person of the island spoken to (where the island has one)
##   signs      the small signs together: a crab being studied, a dog that barks, two companions, what is heard in writing, what a teammate points at
##              and what another says out of view, the raft's arrow, a promise's candle and the hurricane's bar
##   coming     what says something is coming: the clouds of a squall, the tide at each height, the patrol boat, and
##              the crossing's strip with each thing one can ride (coming_strips)
##   phantoms   the figures of los aparecidos side by side, on the sand and in the water
##   resting_night, resting_siesta, resting_bed, resting_party, resting_shade   eyes closed: what a sleeper reads and sees
##   suertes_dared, suertes_hands   rock, paper, scissors with a friend
##   watching   a dead player among the living; and taken, only when --only names it, one the coast guard rowed away
##   sky, sky_guided   the night sky window, with her charts and on her first ask
##   said, trade, choice, piece, locker, dials   the windows people and things open, set up at the player

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const RAFT_SCENE: PackedScene = preload("res://scenes/structures/raft.tscn")
const SETTINGS_PATH: String = "user://capture_hud_pieces.cfg"
const BASE: Vector2i = Vector2i(640, 360)
const SETTLE_FRAMES: int = 30
const RUN_WAIT_S: float = 15.0
## weather-daynight: 0 s is 06:00 and one in-game hour is 30 s, so 210 s is 13:00.
const NOON_S: float = 210.0
const AT_BENCH: Vector2 = Vector2(0.0, 14.0)
const CREW: Dictionary[int, String] = {5: "Dayana", 6: "Ñico de la Loma1", 7: "Papo"}
const GEAR: Dictionary[StringName, int] = {&"knife": 1, &"coco": 3, &"driftwood": 4, &"rope": 2, &"dry_grass": 1, &"brujula_rota": 1}

var _out_dir: String = ""
var _only: PackedStringArray = []
var _shell: GameShell
var _body: PlayerBody


func _ready() -> void:
	var locale: String = "es"
	var then: String = ""
	var large: bool = false
	for arg: String in OS.get_cmdline_user_args():
		if arg.begins_with("--out="):
			_out_dir = arg.trim_prefix("--out=")
		elif arg.begins_with("--only="):
			_only = arg.trim_prefix("--only=").split(",", false)
		elif arg.begins_with("--locale="):
			locale = arg.trim_prefix("--locale=")
		elif arg.begins_with("--then="):
			then = arg.trim_prefix("--then=")
		elif arg == "--large":
			large = true
	if _out_dir.is_empty() or DisplayServer.get_name() == "headless":
		push_error("capture_hud_pieces: run windowed and pass --out=<dir>")
		get_tree().quit(1)
		return
	DirAccess.make_dir_recursive_absolute(_out_dir)
	_write_settings(locale, large)
	_shell = SHELL_SCENE.instantiate() as GameShell
	_shell.settings_path = SETTINGS_PATH
	add_child(_shell)
	await _frames(5)
	if await _begin():
		if not then.is_empty():
			_shell.settings.language = then
			_shell.apply_language()
		await _crew()
		await _talk()
		await _card()
		await _list()
		await _raft_list()
		await _wheel()
		await _note()
		await _page()
		await _npc()
		await _windows()
		await _signs()
		await _bosses()
		await _smoke()
		await _coming()
		await _phantoms()
		await _sky()
		await _heard()
		await _suertes()
		await _resting()
		await _watching()
	_shell.back_to_title()
	await _frames(2)
	get_tree().quit()


func _write_settings(locale: String, large: bool) -> void:
	var config := ConfigFile.new()
	config.set_value("player", "name", "Yuni")
	config.set_value("display", "fullscreen", false)
	config.set_value("display", "ui_scale", 1)
	config.set_value("display", "pixel_filter", 0)
	config.set_value("text", "language", locale)
	config.set_value("text", "size", Letra.Size.LARGE if large else Letra.Size.NORMAL)
	config.save(SETTINGS_PATH)


# Hosts a run alone and seats the made-up crew by the host.
func _begin() -> bool:
	_shell.port = 0
	_shell.start_host()
	await _frames(10)
	if _shell.session == null or not _shell.session.begin_run():
		push_error("capture_hud_pieces: the run did not start")
		return false
	var deadline: int = Time.get_ticks_msec() + int(RUN_WAIT_S * 1000.0)
	while (_shell.flow != GameShell.Flow.RUN or _shell.hud == null) and Time.get_ticks_msec() < deadline:
		await _frames(1)
	if _shell.hud == null:
		push_error("capture_hud_pieces: no HUD")
		return false
	WeatherManager.sky.weather.rolls_enabled = false
	WeatherManager.sky.start_at(NOON_S)
	_body = _shell.session.body(_shell.session.multiplayer.get_unique_id())
	_body.player_input.enabled = false
	for id: StringName in GEAR:
		_body.inventory.add(id, GEAR[id])
	_shell.hud.strip.select(1)
	await _place(IslandLayout.cell_center(_shell.island.built.solo_spawn))
	return true


func _crew() -> void:
	if not _wanted("crew"):
		return
	var session := _shell.session
	var step: float = -40.0
	for peer_id: int in CREW:
		session._add_player(peer_id)
		session.roster[peer_id] = CREW[peer_id]
		var mate := session.body(peer_id)
		mate.player_input.enabled = false
		mate.global_position = _body.global_position + Vector2(step, 22.0)
		step += 40.0
	session.roster_updated.emit()
	session.body(5).meters.health = 62.0
	session.body(5).meters.thirst = 41.0
	session.body(6).meters.health = 88.0
	session._dropped[6] = 60.0
	session.body(7).meters.health = 12.0
	session.body(7).meters.thirst = 8.0
	var meters := _body.meters
	meters.health = 71.0
	meters.thirst = 48.0
	meters.hunger = 23.0
	meters.energy = 90.0
	meters.morale = 55.0
	meters.heat = 63.0
	meters.set_status(DataEnums.Status.BLEEDING, true)
	WeatherManager.sky.weather.start_weather(&"squall")
	WeatherManager.sky.advance(0.01)
	await _frames(SETTLE_FRAMES * 3)
	await _save("crew")
	meters.set_status(DataEnums.Status.BLEEDING, false)
	WeatherManager.sky.weather.start_weather(WeatherCycle.DEFAULT_ID)
	var time_s: float = _shell.session.climate.time_of_day_s
	WeatherManager.sky.start_at(600.0)
	await _frames(SETTLE_FRAMES * 3)
	await _save("crew_night")
	WeatherManager.sky.start_at(time_s)
	for peer_id: int in CREW:
		session._dropped.erase(peer_id)
		session.body(peer_id).global_position = Vector2(-900.0, -900.0)
	await _frames(SETTLE_FRAMES)


func _talk() -> void:
	if not _wanted("talk"):
		return
	await _to_bench()
	var english: bool = Habla.english()
	_shell.session.say(1)
	_shell.hud.notice.show_line("The gull stole your bread. Shout at it before it gets away with it." if english else "La gaviota te robó el pan. Grítale antes de que se vaya con él.", 20.0, HudNotice.Priority.ALERT)
	NoteLabel.show_in(_shell.session, "Una brújula vieja que no mira al norte. Mira pa'l cayo que no sale en ningún mapa.", "An old compass that does not look north. It looks at the key that is on no map.")
	await _frames(SETTLE_FRAMES)
	await _save("talk")


func _card() -> void:
	if not _wanted("card"):
		return
	_shell.hud.notice.clear()
	var strip := _shell.hud.strip
	strip.select(1)
	strip.card.show_card(strip.card_text(1), HudText.item_picture(_body.inventory.slots[1].item_id))
	strip.set_process(false)
	await _frames(4)
	await _save("card")
	strip.set_process(true)
	await _frames(4)


func _list() -> void:
	if not _wanted("list"):
		return
	await _to_bench()
	await _press()
	await _save("list")
	_shell.hud.craft_list.close()
	await _frames(4)


# The raft's list: a battered raft with five fittings.
func _raft_list() -> void:
	if not _wanted("raftlist"):
		return
	var raft := RAFT_SCENE.instantiate() as Raft
	raft.name = RaftChip.RAFT_NAME.get_name(0)
	_shell.session.add_child(raft)
	raft.recipe_id = &"raft"
	raft.max_integrity = 100.0
	raft.integrity = 48.0
	raft.fittings = [&"raft_clavazon", &"raft_defensas", &"raft_toldo", &"raft_vela", &"raft_farol"] as Array[StringName]
	raft.global_position = _body.global_position - raft.work_offset()
	await _frames(8)
	_shell.hud.craft_list.open_raft(raft)
	await _frames(8)
	await _save("raftlist")
	_shell.hud.craft_list.close()
	raft.queue_free()
	await _frames(4)


func _wheel() -> void:
	if not _wanted("wheel") or _shell.hud.wheel == null:
		return
	_shell.hud.wheel.open()
	_shell.hud.wheel.set_process(false)
	_shell.hud.wheel.aim(Vector2.RIGHT * 40.0)
	await _frames(4)
	await _save("wheel")
	_shell.hud.wheel.release()
	_shell.hud.wheel.set_process(true)
	await _frames(4)


func _note() -> void:
	if not _wanted("note"):
		return
	for node: Node in _shell.island.find_children("*", "Interactable", true, false) + _shell.session.find_children("*", "Interactable", true, false):
		if node is IslandSign:
			await _place((node as Node2D).global_position + Vector2(0.0, 12.0))
			await _press()
			await _save("note")
			var bar: StormBar = _shell.hud.storm_bar
			bar.set_process(false)
			bar.title = "El ciclón" if not Habla.english() else "The hurricane"
			bar.line = "La mar sigue subiendo." if not Habla.english() else "The sea is still rising."
			bar.share = 0.6
			bar.shown = true
			bar.visible = true
			bar.plate.face = (load("res://resources/hurricane_tuning.tres") as HurricaneTuning).bar_face
			bar.draw_as(true)
			await _frames(4)
			await _save("note_in_the_storm")
			bar.set_process(true)
			_shell.hud.sign_note.close()
			await _frames(4)
			return


func _page() -> void:
	if not _wanted("page"):
		return
	await _place(IslandLayout.cell_center(_shell.island.built.solo_spawn))
	var english: bool = Habla.english()
	var card := _shell.hud.find_child("LibretaCard", true, false) as LibretaCard
	card.clear()
	card.show_page("Day 2 · Mile 6" if english else "Día 2 · Milla 6", "The coast is behind us and it still smells of coffee. Nobody looks back twice." if english else "La costa se quedó atrás y todavía huele a café. Nadie mira pa'trás dos veces.", 60.0)
	await _frames(SETTLE_FRAMES * 2)
	await _save("page")
	card.clear()


func _npc() -> void:
	if not _wanted("npc"):
		return
	for node: Node in _shell.session.find_children("*", "NpcBody", true, false):
		await _place((node as Node2D).global_position + Vector2(0.0, 14.0))
		await _press()
		await _save("npc")
		return


# A companion that says how it is and does nothing else.
class Told:
	extends Node2D
	var state: Dictionary = {}

	func _ready() -> void:
		add_to_group(CompanionState.GROUP)

	func companion_state() -> Dictionary:
		return state


func _signs() -> void:
	if not _wanted("signs"):
		return
	var session := _shell.session
	var hud := _shell.hud
	await _place(IslandLayout.cell_center(_shell.island.built.solo_spawn) + Vector2(-60.0, 0.0))
	hud.notice.clear()
	(hud.find_child("LibretaCard", true, false) as LibretaCard).clear()
	var told: Array[Dictionary] = [
		{"npc_id": &"ramon", "has_meters": true, "health": 34.0, "thirst": 21.0, "hunger": 60.0},
		{"npc_id": &"marisol", "has_meters": true, "health": 82.0, "thirst": 70.0, "hunger": 15.0},
	]
	for state: Dictionary in told:
		var one := Told.new()
		one.state = state
		session.add_child(one)
		one.global_position = _body.global_position + Vector2(30.0, 10.0)
	for peer_id: int in [5, 7]:
		if session.body(peer_id) == null:
			session._add_player(peer_id)
			session.roster[peer_id] = CREW[peer_id]
			session.body(peer_id).player_input.enabled = false
	session.body(5).global_position = _body.global_position + Vector2(500.0, 40.0)
	session.body(7).global_position = _body.global_position + Vector2(40.0, 24.0)
	var dog := Creature.make(GameState.content.get_entry(&"creatures", &"stray_dog") as CreatureData)
	session.entities.add_child(dog)
	dog.process_mode = Node.PROCESS_MODE_DISABLED
	dog.global_position = _body.global_position + Vector2(-26.0, 22.0)
	var notes := ApuntesKeeper.of(session)
	notes.set_process(false)
	var crab := Creature.make(GameState.content.get_entry(&"creatures", &"land_crab") as CreatureData)
	session.entities.add_child(crab)
	crab.global_position = _body.global_position + Vector2(-64.0, 6.0)
	crab.process_mode = Node.PROCESS_MODE_DISABLED
	notes.apuntes._watched_s[&"land_crab"] = notes.table.watch_s * 0.7
	notes.watching.append(crab)
	notes.queue_redraw()
	_body.meters.health_max = 75.0
	_body.meters.promise = SurvivalMeters.Promise.OWED
	WrittenSounds.on = true
	await _frames(SETTLE_FRAMES)
	session.party_pointed.emit(7, session.to_local(_body.global_position + Vector2(70.0, -30.0)))
	(hud.party_marks._add(5, false, "¡Corre!" if not Habla.english() else "Run!", 20.0) as PartyMarks.Shout).follows = session.body(5)
	hud.storm_bar.set_process(false)
	hud.storm_bar.title = "El ciclón" if not Habla.english() else "The hurricane"
	hud.storm_bar.line = "La mar sigue subiendo." if not Habla.english() else "The sea is still rising."
	hud.storm_bar.share = 0.6
	hud.storm_bar.shown = true
	hud.storm_bar.visible = true
	hud.storm_bar.plate.face = (load("res://resources/hurricane_tuning.tres") as HurricaneTuning).bar_face
	hud.storm_bar.draw_as(true)
	await _frames(40)
	AudioManager.play_sfx_at(&"thunder", 0.0, 0.7)
	AudioManager.play_sfx_at(&"dog_bark", 0.0, -0.6)
	var mood := dog.find_child("Mood", true, false) as CreatureMood
	mood.bark_left_s = CreatureMood.BARK_S * 0.5
	mood.visible = true
	mood.queue_redraw()
	await _frames(4)
	await _save("signs")
	WrittenSounds.on = false


# la-cara-del-jefe: each boss's window: calm, about to hurt, and out of the fight.
func _bosses() -> void:
	if not _wanted("bosses"):
		return
	await _place(IslandLayout.cell_center(_shell.island.built.solo_spawn))
	(_shell.hud.find_child("LibretaCard", true, false) as LibretaCard).clear()
	_shell.hud.storm_bar.shown = false
	_shell.hud.storm_bar.visible = false
	for id: StringName in [&"el_tigre", &"el_viejo"]:
		var boss := Creature.make(GameState.content.get_entry(&"creatures", id) as CreatureData)
		_shell.session.entities.add_child(boss)
		boss.global_position = _body.global_position + Vector2(-96.0, 24.0)
		boss.process_mode = Node.PROCESS_MODE_DISABLED
		var bar := boss.get_node(NodePath(String(BossBar.NODE_NAME))) as BossBar
		for moment: Array in [["calm", 0.9, 0.0, false], ["strikes", 0.6, 0.5, false], ["furious", 0.3, 0.0, false], ["out", 0.2, 0.0, true]]:
			boss.health_left = float(boss.data.health) * moment[1]
			boss.windup = moment[2]
			boss.asleep = moment[3]
			_body.player_input.enabled = true
			# Its window is for whoever plays, and comes in its own time (BigBarCue).
			for i: int in 30:
				bar._process(0.05)
			await _frames(4)
			await _save("boss_%s_%s" % [id, moment[0]])
			_body.player_input.enabled = false
		boss.queue_free()
		await _frames(2)


# el-humo-se-ve: somebody's smoke at the view's edge, over sand and over the sea.
func _smoke() -> void:
	if not _wanted("smoke"):
		return
	var home: Vector2 = IslandLayout.cell_center(_shell.island.built.solo_spawn)
	await _place(home)
	(_shell.hud.find_child("LibretaCard", true, false) as LibretaCard).clear()
	# Whoever this island has is met already: the sign is Ramón's.
	for there: NpcBody in _shell.hud.smoke.unmet():
		_shell.hud.smoke._known[_shell.hud.smoke._met_key(there)] = true
	var person := (load("res://scenes/npc/npc.tscn") as PackedScene).instantiate() as NpcBody
	person.setup(GameState.content.get_entry(&"npcs", &"ramon") as NpcData, null)
	_shell.session.add_child(person)
	for side: Array in [["east", Vector2(1.0, 0.2)], ["west", Vector2(-1.0, 0.3)], ["south", Vector2(0.2, 1.0)], ["north", Vector2(-0.1, -1.0)]]:
		person.global_position = home + side[1] * 900.0
		await _frames(20)
		await _save("smoke_%s" % side[0])
	person.queue_free()
	await _frames(2)


# lo-que-viene: a strip told what to show, with no crossing under it.
class ToldStrip:
	extends CrossingHud

	var gone: float = 0.5
	var ride: int = CrossingHud.Mark.RIDES
	var far: int = CrossingHud.Mark.AHEAD
	var drifts: bool = false

	func progress() -> float:
		return gone

	func ride_cell() -> int:
		return ride

	func shore_cell() -> int:
		return far

	func shows_drift() -> bool:
		return drifts

	func drift_share() -> float:
		return 0.6

	func _refresh() -> void:
		_track_left_px = TRACK_END_PX
		_label.visible = false
		_line.visible = false
		_line_panel.visible = false
		_lay_out()


func _coming() -> void:
	if not _wanted("coming"):
		return
	await _place(IslandLayout.cell_center(_shell.island.built.solo_spawn))
	(_shell.hud.find_child("LibretaCard", true, false) as LibretaCard).clear()
	WeatherManager.sky.weather.warn_weather(&"squall")
	for i: int in TideMark.CELLS + 2:
		var tide := TideMark.new()
		tide.size = TideMark.MARK_SIZE
		tide.position = Vector2(150.0 + 32.0 * i, 60.0)
		_shell.hud.add_child(tide)
		if i < TideMark.CELLS:
			tide.show_flood(i, TideMark.CELLS - 1, i % 2 == 1)
		else:
			tide.show_tide(i == TideMark.CELLS, 0.4, false)
	var boats := PatrolHorizon.new()
	_shell.hud.add_child(boats)
	boats.set_process(false)
	for i: int in 4:
		boats._rects.append(Rect2(Vector2([150.0, 440.0, 470.0, 500.0][i], PatrolHorizon.MARK_TOP_PX), PatrolHorizon.CHIP_SIZE))
		boats._hulls.append(i % 2 == 0)
		boats._lit.append(i != 3)
		boats._steps.append(1 if i == 2 else PatrolHorizon.NOT_A_LANDING)
		boats._vigil.append(i)
	await _frames(4)
	await _save("coming")
	var strips: Array[ToldStrip] = []
	for i: int in DataEnums.Vessel.size():
		var strip := ToldStrip.new()
		strip.ride = CrossingHud.Mark.RIDES + i
		strip.gone = float(i) / float(DataEnums.Vessel.size() - 1)
		strip.far = CrossingHud.Mark.COAST if i % 3 == 2 else CrossingHud.Mark.AHEAD
		strip.drifts = i == 3
		strip.offset = Vector2(0.0, 26.0 * i)
		_shell.hud.add_child(strip)
		strips.append(strip)
	await _frames(4)
	await _save("coming_strips")
	for strip: ToldStrip in strips:
		strip.queue_free()
	boats.queue_free()


func _phantoms() -> void:
	if not _wanted("phantoms"):
		return
	await _place(IslandLayout.cell_center(_shell.island.built.solo_spawn) + Vector2(-60.0, 0.0))
	var view: AparecidosView = _shell.hud.aparecidos
	view.set_process(false)
	for i: int in view.tuning.figure_looks.size():
		var one := AparecidosView.new()
		_shell.hud.add_child(one)
		one.set_process(false)
		one.to_hud = view.to_hud
		var phantom := Aparecidos.Phantom.new()
		phantom.slot = i
		for water: bool in [false, true]:
			var spot := one if not water else AparecidosView.new()
			if water:
				_shell.hud.add_child(spot)
				spot.set_process(false)
				spot.to_hud = view.to_hud
			spot._shown = phantom
			spot._alpha = 1.0
			spot._on_water = water
			spot._anchor = _body.global_position + Vector2(-80.0 + 40.0 * float(i), 128.0 if water else 40.0)
			spot._place_figure(_body)
	await _frames(4)
	await _save("phantoms")


# A friend's dare to rock, paper, scissors, and the three hands, with a notice at the same time.
func _suertes() -> void:
	if not _wanted("suertes"):
		return
	var session := _shell.session
	session._add_player(5)
	session.roster[5] = CREW[5]
	session.body(5).player_input.enabled = false
	session.body(5).global_position = _body.global_position + Vector2(20.0, 0.0)
	await _frames(SETTLE_FRAMES)
	var hands := Suertes.of(session)
	hands.answer_dare(5, 1)
	_shell.hud.notice.show_line("The bag is out of fresh water." if Habla.english() else "Se acabó el agua dulce de la jaba.", 30.0, HudNotice.Priority.ALERT)
	await _frames(12)
	await _save("suertes_dared")
	hands.answer_dare(1, 5)
	await _frames(12)
	await _save("suertes_hands")
	hands.answer_hand(1, 0)
	hands.answer_hand(5, 1)
	await _frames(SETTLE_FRAMES * 6)
	session._remove_player(5)
	session.roster.erase(5)
	await _frames(SETTLE_FRAMES)


# quien-duerme: eyes closed: the night by a fire, a siesta in the shade, and two of a party asleep.
func _resting() -> void:
	if not _wanted("resting"):
		return
	var session := _shell.session
	var keeper := session.get_node(NodePath(RestKeeper.NODE_NAME)) as RestKeeper
	keeper.set_physics_process(false)
	var time_s: float = session.climate.time_of_day_s
	var fire := Node2D.new()
	session.add_child(fire)
	fire.global_position = _body.global_position + Vector2(20.0, 0.0)
	fire.add_to_group(PlayerBody.FIRE_GROUP)
	for kind: Array in [["resting_night", RestKeeper.State.SLEEP, 540.0], ["resting_siesta", RestKeeper.State.SIESTA, NOON_S], ["resting_bed", RestKeeper.State.BED, 120.0]]:
		WeatherManager.sky.start_at(kind[2])
		keeper._states = {1: kind[1]} as Dictionary[int, int]
		_body.rest_state = kind[1]
		await _frames(SETTLE_FRAMES * 3)
		await _save(kind[0])
	session._add_player(5)
	session.roster[5] = CREW[5]
	session._add_player(6)
	session.roster[6] = CREW[6]
	WeatherManager.sky.start_at(540.0)
	keeper._states = {1: RestKeeper.State.SLEEP, 5: RestKeeper.State.SLEEP} as Dictionary[int, int]
	keeper.asleep = 2
	keeper.needed = 3
	await _frames(SETTLE_FRAMES * 2)
	await _save("resting_party")
	WeatherManager.sky.start_at(NOON_S)
	keeper._states = {1: RestKeeper.State.SIESTA, 5: RestKeeper.State.SIESTA, 6: RestKeeper.State.SIESTA} as Dictionary[int, int]
	await _frames(SETTLE_FRAMES * 2)
	await _save("resting_shade")
	WeatherManager.sky.start_at(540.0)
	keeper._states = {} as Dictionary[int, int]
	await _frames(SETTLE_FRAMES)
	keeper._states = {1: RestKeeper.State.DOMINO, 5: RestKeeper.State.DOMINO} as Dictionary[int, int]
	await _frames(SETTLE_FRAMES * 2)
	await _save("resting_table")
	keeper._states = {} as Dictionary[int, int]
	_body.rest_state = 0
	for peer: int in [5, 6]:
		session._remove_player(peer)
		session.roster.erase(peer)
	fire.queue_free()
	WeatherManager.sky.start_at(time_s)
	keeper.set_physics_process(true)
	await _frames(SETTLE_FRAMES)


# Rowed away by the coast guard: how long until they let them go.
func _taken() -> void:
	var boat := (GameState.content.get_entry(&"creatures", &"patrol_boat") as CreatureData).patrol
	CaptureRules.capture(_body, _body, boat)
	CaptureScene.of(_shell.session).on_rowed_out([_body] as Array[PlayerBody], _body.position)
	await _frames(SETTLE_FRAMES * 4)
	await _save("taken")


# The view of a dead player among the living: who they watch, what their hands can do, and whether they return.
# The last one: the run does not go on from it.
func _watching() -> void:
	if not (_wanted("watching") or _only.has("taken")):
		return
	var session := _shell.session
	session._add_player(5)
	session.roster[5] = CREW[5]
	session.body(5).player_input.enabled = false
	session.body(5).global_position = _body.global_position + Vector2(48.0, 12.0)
	session.body(5).meters.health = 44.0
	session.roster_updated.emit()
	await _frames(4)
	if _only.has("taken"):
		await _taken()
	_body.meters._die(DeathCause.OTHER)
	await _frames(SETTLE_FRAMES * 4)
	var hud := _shell.hud
	hud.notice.show_line((load("res://resources/threat_tuning.tres") as ThreatTuning).warning_line(Habla.locale), 5.0, HudNotice.Priority.ALERT)
	# The island's own welcome, on show first, gives way after its two seconds.
	hud.notice.clear()
	await _frames(12)
	await _save("watching")


# What is heard, in writing; a candle owed on the health bar; and the wait before a run.
func _heard() -> void:
	if not _wanted("heard"):
		return
	WrittenSounds.on = true
	_body.meters.make_promise(20.0, 40.0)
	await _frames(4)
	AudioManager.play_sfx_at(&"dog_bark", -6.0, -0.7)
	AudioManager.play_sfx_at(&"thunder", -6.0, 0.7)
	await _frames(8)
	await _save("heard")
	WrittenSounds.on = false
	var waiting: Array[bool] = [true]
	_shell.load_wait.cover(func() -> bool: return waiting[0])
	await _frames(20)
	await _save("wait")
	waiting[0] = false
	await _frames(40)


func _sky() -> void:
	if not _wanted("sky"):
		return
	for mode: LeccionTuning.SkyMode in [LeccionTuning.SkyMode.CHARTS, LeccionTuning.SkyMode.GUIDED]:
		var panel := SkyPanel.new()
		_shell.hud.add_child(panel)
		var tuning := LeccionTuning.standard()
		panel.show_sky(PolarisSky.make(tuning, 4242, 17), 210.0 if mode == LeccionTuning.SkyMode.CHARTS else 60.0, mode, _body, 48.0, "Caridad")
		await _frames(8)
		await _save("sky" if mode == LeccionTuning.SkyMode.CHARTS else "sky_guided")
		panel.queue_free()


# The windows people and things open, each at a node of its own under the player.
func _windows() -> void:
	var hud := _shell.hud
	var keeper := NpcKeeper.of(_shell.session)
	await _place(IslandLayout.cell_center(_shell.island.built.solo_spawn))
	_shell.hud.notice.clear()
	(_shell.hud.find_child("LibretaCard", true, false) as LibretaCard).clear()
	_body.inventory.add(&"coco", 3)
	_hold(&"coco")
	if _wanted("said"):
		var ramon := GameState.content.get_entry(&"npcs", &"ramon") as NpcData
		var talk := NpcTalk.create(ramon, GameState.content)
		var lines: Array[DialogueLineData] = [talk.dialogue.states[0].lines[0]]
		keeper.panel.play(ramon, lines)
		for i: int in 40:
			await _frames(3)
			keeper.panel.elapsed_s = 5.0
		await _save("said")
		keeper.panel.close()
	if _wanted("trade"):
		keeper.trade.panel.show_for(GameState.content.get_entry(&"npcs", &"tito") as NpcData, TraderData.of(&"tito"), _body)
		keeper.trade.panel._move(1)
		keeper.trade.panel.show_answer("Tú sabes que yo no cojo cualquier cosa, consorte.")
		await _frames(8)
		await _save("trade")
		keeper.trade.panel.close()
	if _wanted("choice"):
		var dayana := GameState.content.get_entry(&"npcs", &"dayana") as NpcData
		for state: DialogueStateData in NpcTalk.create(dayana, GameState.content).dialogue.states:
			if not state.choices.is_empty():
				keeper.choices.panel.show_for(dayana, state.lines[0].id, state.choices, _body)
				break
		await _frames(8)
		await _save("choice")
		keeper.choices.panel.close()
	if _wanted("piece"):
		var site := SetPieceSite.new()
		site.setup(GameState.content.get_entry(&"set_pieces", &"balsa_en_la_sala") as SetPieceData, _body.cell(), null)
		_shell.session.add_child(site)
		hud.set_piece_panel.show_for(site)
		await _frames(8)
		await _save("piece")
		hud.set_piece_panel.close()
		site.queue_free()
	if _wanted("locker"):
		var locker := RaftLocker.new()
		locker.contents.slots.resize(6)
		for i: int in 6:
			locker.contents.slots[i] = InventorySlot.new()
		_shell.session.add_child(locker)
		locker.global_position = _body.global_position
		locker.contents.add(&"coco", 3)
		locker.contents.add(&"rope", 2)
		locker.contents.add(&"cloth", 4)
		hud.cajon_panel.show_for(locker)
		hud.cajon_panel._move(1)
		await _frames(8)
		await _save("locker")
		hud.cajon_panel.close()
		locker.queue_free()
	if _wanted("dials"):
		var box := DominoBox.new()
		_shell.session.add_child(box)
		box.global_position = _body.global_position
		var locks := _shell.session.find_children("*", "DominoKeeper", true, false)
		var dials: DominoDialPanel = (locks[0] as DominoKeeper).panel if not locks.is_empty() else null
		if dials == null:
			dials = DominoDialPanel.new()
			hud.add_child(dials)
			dials.bind(_shell.session, hud)
		dials.show_for(box, 4, 48.0)
		dials.turn(1)
		dials.show_result(PackedInt32Array([1, 2, 3, 4]), Vector2i(1, 2))
		await _frames(8)
		await _save("dials")
		dials.close()
		box.queue_free()


func _hold(id: StringName) -> void:
	for index: int in _body.inventory.slots.size():
		if _body.inventory.slots[index].item_id == id:
			_shell.hud.strip.select(index)
			_body.held_slot = index


func _to_bench() -> void:
	var bench := _shell.session.get_node_or_null(^"HutWorkbench") as Workbench
	if bench != null:
		await _place(bench.global_position + AT_BENCH)


# One press of the use button by the host's body.
func _press() -> void:
	_body.intent = MoveIntent.create(Vector2.ZERO, false, false, true)
	await get_tree().physics_frame
	await get_tree().physics_frame
	_body.intent = MoveIntent.new()
	await _frames(SETTLE_FRAMES)


func _wanted(file: String) -> bool:
	return _only.is_empty() or _only.has(file)


func _frames(count: int) -> void:
	for i: int in count:
		await get_tree().process_frame


func _place(at: Vector2) -> void:
	_body.global_position = at
	_body.camera.reset_smoothing()
	await _frames(SETTLE_FRAMES)


func _save(file: String) -> void:
	await RenderingServer.frame_post_draw
	var image := get_viewport().get_texture().get_image()
	if image.get_size() != BASE:
		image.resize(BASE.x, BASE.y, Image.INTERPOLATE_NEAREST)
	var path := _out_dir.path_join(file + ".png")
	print("capture_hud_pieces: %s (%s)" % [path, error_string(image.save_png(path))])
