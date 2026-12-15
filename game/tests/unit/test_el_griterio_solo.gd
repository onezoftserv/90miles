extends GutTest
## el-griterio end to end with exactly 1 player, offline (specs/audio "People and places are heard",
## "The new cues never change the simulation"): a solo run started from the shell as a player starts
## it, with the WorldSounds the shell attaches. What each cue reads (a call shown, a boatman's job, a
## rite point, the smouldering patch, a trade answer, a stray's bark) is set by hand, so each check
## reads exactly what this peer would be shown. The checks read what AudioManager was asked for
## (sfx_played, sfx_placed), never an audio device; its repeat guard reads the wall clock, so it is
## forgotten before each step.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const NPC_SCENE: PackedScene = preload("res://scenes/npc/npc.tscn")
const TILE: float = 16.0

var settings_path: String = UserTmp.path("test_el_griterio_solo.cfg")
var shell: GameShell
var sounds: WorldSounds
var creature_sounds: CreatureSounds
var body: PlayerBody
# Each placed sound: [id, db_offset, pan, pitch].
var placed: Array[Array] = []
# Each sound played unplaced.
var plain: Array[StringName] = []


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	AudioManager.stop_loops()
	AudioManager.reset_guard()
	placed.clear()
	plain.clear()
	AudioManager.sfx_placed.connect(_on_placed)
	AudioManager.sfx_played.connect(_on_played)
	shell = SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	shell.seed_source = func() -> int: return 7
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	WeatherManager.stop()
	body = shell.session.body(CoopSession.HOST_ID)
	body.player_input.enabled = false
	body.auto_advance = false
	shell.island.with_creatures = false
	await wait_physics_frames(2)
	body.set_physics_process(false)
	sounds = shell.hud.get_node_or_null(^"WorldSounds") as WorldSounds
	creature_sounds = shell.hud.get_node_or_null(^"CreatureSounds") as CreatureSounds
	sounds.set_process(false)
	creature_sounds.set_process(false)
	_step()
	placed.clear()
	plain.clear()


func after_each() -> void:
	if AudioManager.sfx_placed.is_connected(_on_placed):
		AudioManager.sfx_placed.disconnect(_on_placed)
	if AudioManager.sfx_played.is_connected(_on_played):
		AudioManager.sfx_played.disconnect(_on_played)
	AudioManager.stop_loops()
	WeatherManager.stop()
	NetManager.leave()
	if FileAccess.file_exists(settings_path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(settings_path))
	if FileAccess.file_exists(Perfil.path_beside(settings_path)):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(Perfil.path_beside(settings_path)))


func _on_placed(id: StringName, db_offset: float, pan: float, pitch: float) -> void:
	placed.append([id, db_offset, pan, pitch])


func _on_played(id: StringName) -> void:
	plain.append(id)


func _placed_ids() -> Array[StringName]:
	var found: Array[StringName] = []
	for entry: Array in placed:
		found.append(entry[0])
	return found


func _step() -> void:
	AudioManager.reset_guard()
	sounds.step()
	creature_sounds.step(0.1)


# An NPC of `id` standing `tiles` east of the player, as the keeper would stand them.
func _npc(id: StringName, tiles: float = 3.0) -> NpcBody:
	var npc := NPC_SCENE.instantiate() as NpcBody
	npc.data = GameState.content.get_entry(&"npcs", id) as NpcData
	npc.name = "TestNpc_%s" % id
	shell.session.add_child(npc)
	npc.global_position = body.global_position + Vector2(tiles * TILE, 0.0)
	return npc


func test_the_shell_attaches_the_reader() -> void:
	assert_not_null(sounds, "the shell puts WorldSounds on the HUD")


func test_solo_each_person_calls_with_their_own_pitch() -> void:
	var fefa := _npc(&"fefa", 3.0)
	var garrido := _npc(&"garrido", -3.0)
	shell.session.call_shown.emit(fefa, "¡Oye!")
	AudioManager.reset_guard()
	shell.session.call_shown.emit(garrido, "Alto ahí.")
	_step()
	assert_eq(_placed_ids(), [&"voice_call", &"voice_call"] as Array[StringName], "one call each")
	assert_almost_eq(float(placed[0][3]), fefa.data.call_pitch, 0.001, "Fefa's voice")
	assert_almost_eq(float(placed[1][3]), garrido.data.call_pitch, 0.001, "Garrido's voice")
	assert_gt(float(placed[0][2]), 0.0, "Fefa from the right")
	assert_lt(float(placed[1][2]), 0.0, "Garrido from the left")
	assert_gt(fefa.data.call_pitch, garrido.data.call_pitch, "and she is higher than him")


func test_solo_a_person_with_no_call_sound_is_silent_and_far_calls_are_not_heard() -> void:
	var papo := _npc(&"papo", 2.0)
	shell.session.call_shown.emit(papo, "Ey.")
	var far := _npc(&"eusebio", sounds.tuning.hear_tiles + 4.0)
	shell.session.call_shown.emit(far, "Ya te vi.")
	_step()
	assert_eq(placed, [] as Array[Array], "nothing: Papo has no call sound and Eusebio is too far")


func test_solo_the_boatmans_motor_catches_once() -> void:
	var yoyo := _npc(&"yoyo", 4.0)
	var boatmen: BoatmanKeeper = NpcKeeper.of(shell.session).boatmen
	boatmen.set_job("yoyo", 0, false)
	_step()
	assert_eq(placed, [] as Array[Array], "first sight only seeds")
	boatmen.set_job("yoyo", 1, true)
	_step()
	_step()
	assert_eq(_placed_ids(), [&"motor_catch"] as Array[StringName], "it catches once")
	assert_gt(float(placed[0][2]), 0.0, "from Yoyo's side")
	yoyo.queue_free()


func test_solo_a_rite_rings_once_per_flower_or_cross() -> void:
	var places := AnimoPlaces.of(shell.session)
	assert_not_null(places, "the island has its places keeper")
	var point := RitePoint.new()
	shell.session.add_child(point)
	point.global_position = body.global_position + Vector2(2.0 * TILE, 0.0)
	places.points.append(point)
	_step()
	assert_eq(placed, [] as Array[Array], "first sight only seeds")
	point.flowers += 1
	_step()
	point.cross_planted = true
	_step()
	_step()
	assert_eq(_placed_ids(), [&"rite_bell", &"rite_bell"] as Array[StringName], "a flower, then a cross")
	places.points.erase(point)


func test_solo_the_scrub_crackles_as_it_starts_and_louder_as_it_flares() -> void:
	var lights := LightKeeper.of(shell.session)
	assert_not_null(lights, "the island has its light keeper")
	var patch := SmoulderPatch.new()
	shell.session.add_child(patch)
	patch.global_position = body.global_position + Vector2(0.0, 3.0 * TILE)
	lights.smoke = patch
	_step()
	patch.flared = true
	_step()
	_step()
	assert_eq(_placed_ids(), [&"smoke_crackle", &"smoke_crackle"] as Array[StringName], "as it starts and as it flares")
	assert_almost_eq(float(placed[1][1]) - float(placed[0][1]), sounds.tuning.smoke_flare_db, 0.001, "the flare is louder")
	lights.smoke = null
	patch.queue_free()


func test_solo_a_trade_taken_clinks_and_a_refusal_buzzes() -> void:
	var trade: TradeKeeper = NpcKeeper.of(shell.session).trade
	_step()
	trade.answered.emit(&"mirta", TradeRules.Answer.OK)
	AudioManager.reset_guard()
	trade.answered.emit(&"mirta", TradeRules.Answer.GIFT)
	AudioManager.reset_guard()
	trade.answered.emit(&"mirta", TradeRules.Answer.SHORT)
	assert_eq(plain, [&"trade_done", &"trade_done", &"refuse"] as Array[StringName], "this peer's own panel, unplaced")


func test_solo_a_strays_bark_is_heard_from_its_side() -> void:
	var data := GameState.content.get_entry(&"creatures", &"stray_dog") as CreatureData
	var dog := shell.session.spawn_creature(data, shell.session.to_local(body.global_position) + Vector2(-4.0 * TILE, 0.0))
	dog.set_physics_process(false)
	_step()
	placed.clear()
	dog.voice_serial += 1
	_step()
	assert_eq(_placed_ids(), [&"dog_bark"] as Array[StringName], "one bark")
	assert_lt(float(placed[0][2]), 0.0, "from the left")


func test_solo_the_cues_change_nothing_they_read() -> void:
	var fefa := _npc(&"fefa", 3.0)
	var at: Vector2 = body.global_position
	shell.session.call_shown.emit(fefa, "¡Oye!")
	for i: int in 5:
		_step()
	assert_eq(body.global_position, at, "the player stayed put")
	assert_eq(fefa.global_position, at + Vector2(3.0 * TILE, 0.0), "and Fefa")

