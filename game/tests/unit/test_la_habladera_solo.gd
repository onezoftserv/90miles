extends GutTest
## la-habladera end to end with exactly 1 player, offline (specs/audio "People talk with an instrument"): the talk
## panel says each line as it shows, a press hushes it, the narrator is not heard; in the solo run's own world a
## call over a head and a line over the player's are said from where they stand, start and ending; and the voices
## have a level of their own. The checks read what AudioManager was asked for, never an audio device.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const NPC_SCENE: PackedScene = preload("res://scenes/npc/npc.tscn")
const TILE: float = 16.0
const FRAME_S: float = 1.0 / 60.0

var settings_path: String = UserTmp.path("test_la_habladera_solo.cfg")
var shell: GameShell = null
var sounds: WorldSounds = null
var body: PlayerBody = null
# Each note heard: [id, db_offset, pan, pitch].
var heard: Array[Array] = []


func before_each() -> void:
	AudioManager.stop_loops()
	AudioManager.reset_guard()
	heard.clear()
	AudioManager.sfx_placed.connect(_on_placed)


func after_each() -> void:
	AudioManager.sfx_placed.disconnect(_on_placed)
	AudioManager.stop_loops()
	AudioBuses.set_share(AudioBuses.TALK, 1.0)
	WeatherManager.stop()
	NetManager.leave()
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


func _on_placed(id: StringName, db_offset: float, pan: float, pitch: float) -> void:
	if String(id).begins_with("habla_"):
		heard.append([id, db_offset, pan, pitch])


func _ids() -> Array[StringName]:
	var found: Array[StringName] = []
	for note: Array in heard:
		if not found.has(note[0]):
			found.append(note[0])
	return found


func _npc(id: StringName) -> NpcData:
	return GameState.content.get_entry(&"npcs", id) as NpcData


func _line(text: String, speaker: StringName = &"", emotion: DataEnums.Emotion = DataEnums.Emotion.NEUTRAL) -> DialogueLineData:
	var line := DialogueLineData.new()
	line.id = &"test_line"
	line.speaker_id = speaker
	line.text_es = text
	line.emotion = emotion
	return line


func _panel() -> NpcTalkPanel:
	var panel := NpcTalkPanel.new()
	add_child_autofree(panel)
	panel.set_process(false)
	return panel


# Frames of `seconds`, with the bank's repeat guard, which reads the wall clock, forgotten before each.
func _run(step: Callable, seconds: float) -> void:
	for _i: int in ceili(seconds / FRAME_S):
		AudioManager.reset_guard()
		step.call(FRAME_S)


func _start_solo() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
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
	sounds.set_process(false)
	heard.clear()


func test_the_panel_says_a_line_as_it_shows() -> void:
	var panel := _panel()
	var text: String = "Yo tuve un bote así, y mira cómo terminó."
	panel.play(_npc(&"ramon"), [_line(text)])
	_run(panel.step, 0.3)
	var early: int = heard.size()
	assert_between(early, 1, 4, "it has only begun")
	_run(panel.step, text.length() / CaptureScene.REVEAL_CHARS_PER_S)
	assert_eq(heard.size(), Habladera.of(text).syllables.size(), "every note of it, once")
	assert_eq(_ids(), [_npc(&"ramon").talk_sound_id] as Array[StringName], "on Ramón's instrument")
	assert_almost_eq(float(heard[-1][3]), _npc(&"ramon").talk_pitch, 0.001, "and home on his own note")
	_run(panel.step, 0.5)
	assert_eq(heard.size(), Habladera.of(text).syllables.size(), "then he is quiet while you read")


func test_a_press_hushes_them_and_the_next_line_is_said() -> void:
	var panel := _panel()
	panel.play(_npc(&"fefa"), [_line("Aquí no se puede acampar sin permiso del Comité, compañero."), _line("¿Tú me oíste?")])
	_run(panel.step, 0.3)
	panel.press()
	heard.clear()
	_run(panel.step, 0.5)
	assert_eq(heard, [] as Array[Array], "shown whole, it is not said on")
	panel.press()
	_run(panel.step, 0.6)
	assert_gt(heard.size(), 0, "the next line is")
	assert_gt(float(heard[-1][3]), _npc(&"fefa").talk_pitch * 1.4, "and asks")


func test_another_voice_in_a_talk_and_the_narrator() -> void:
	var panel := _panel()
	panel.play(_npc(&"tomas"), [_line("Pasa un rato sin que nadie diga na'.", &"narrator"), _line("Yo lo oí todo.", &"caridad")])
	_run(panel.step, 1.2)
	assert_eq(heard, [] as Array[Array], "what is told is not said")
	panel.press()
	_run(panel.step, 0.8)
	assert_eq(_ids(), [_npc(&"caridad").talk_sound_id] as Array[StringName], "Caridad's own line on her own instrument")


func test_solo_a_call_is_said_from_where_they_stand() -> void:
	await _start_solo()
	var npc := NPC_SCENE.instantiate() as NpcBody
	npc.data = _npc(&"eusebio")
	npc.name = "TestNpc_eusebio"
	shell.session.add_child(npc)
	npc.global_position = body.global_position + Vector2(3.0 * TILE, 0.0)
	var text: String = "¡Ahí van, ahí van, por la orilla, con una balsa hecha de puertas y de neumáticos del policlínico!"
	shell.session.call_shown.emit(npc, text)
	_run(sounds.step, 0.05)
	assert_eq(heard.size(), 1, "it starts as the window opens")
	assert_gt(float(heard[0][2]), 0.0, "from the east")
	npc.global_position = body.global_position - Vector2(3.0 * TILE, 0.0)
	_run(sounds.step, 3.0)
	assert_eq(heard.size(), HabladeraTuning.standard().call_notes, "the start of it and its ending")
	assert_lt(float(heard[-1][2]), 0.0, "and it follows who says it")
	heard.clear()
	shell.session.call_shown.emit(npc, text)
	_run(sounds.step, 0.1)
	npc.free()
	_run(sounds.step, 1.0)
	assert_lte(heard.size(), 2, "somebody gone says no more")


func test_solo_the_players_own_lines_are_said_on_their_instrument() -> void:
	await _start_solo()
	shell.session.show_bubble(body, "Tengo un hambre que me como el remo.")
	_run(sounds.step, 2.0)
	assert_eq(_ids(), [HablaVoice.of_player(body.look_slot).id] as Array[StringName])
	assert_almost_eq(float(heard[0][2]), 0.0, 0.01, "right here")
	heard.clear()
	shell.session.show_bubble(body, "Ey.", AudioStreamWAV.new())
	_run(sounds.step, 1.0)
	assert_eq(heard, [] as Array[Array], "a line with a voice of its own is left to it")


func test_solo_a_crowd_does_not_all_talk_at_once() -> void:
	await _start_solo()
	var most: int = HabladeraTuning.standard().most_at_once
	var ids: Array[StringName] = [&"ramon", &"fefa", &"garrido", &"yoyo", &"tito"]
	for i: int in ids.size():
		var npc := NPC_SCENE.instantiate() as NpcBody
		npc.data = _npc(ids[i])
		npc.name = "TestNpc_%s" % ids[i]
		shell.session.add_child(npc)
		npc.global_position = body.global_position + Vector2(TILE * (i + 1), 0.0)
		shell.session.call_shown.emit(npc, "Compadre, ven acá un momento.")
	_run(sounds.step, 2.0)
	assert_eq(_ids().size(), most, "the last ones to speak are heard")
	assert_does_not_have(_ids(), _npc(&"ramon").talk_sound_id)


func test_a_companion_a_mate_and_a_soldier_talk_too() -> void:
	var companion := CompanionBody.new()
	autofree(companion)
	companion.data = _npc(&"yunior")
	assert_eq(HablaVoice.of(companion).id, _npc(&"yunior").talk_sound_id)
	var talker := NpcBody.new()
	autofree(talker)
	talker.data = _npc(&"los_del_motor")
	var mates: Array[BalseroMate] = [BalseroMate.new(), BalseroMate.new()]
	for mate: BalseroMate in mates:
		talker.add_child(mate)
		assert_eq(HablaVoice.of(mate).id, talker.data.talk_sound_id, "the group's instrument")
	assert_ne(HablaVoice.of(mates[0]).pitch, HablaVoice.of(mates[1]).pitch, "two who argue are two")
	assert_ne(HablaVoice.of(mates[0]).pitch, HablaVoice.of(talker).pitch)
	var soldier := Creature.new()
	autofree(soldier)
	soldier.data = GameState.content.get_entry(&"creatures", &"shore_soldier") as CreatureData
	assert_true(HablaVoice.of(soldier).talks())


func test_the_voices_have_a_level_of_their_own() -> void:
	AudioBuses.set_share(AudioBuses.TALK, 0.0)
	assert_true(AudioServer.is_bus_mute(AudioServer.get_bus_index(AudioBuses.TALK)))
	assert_false(AudioServer.is_bus_mute(AudioServer.get_bus_index(AudioBuses.SFX)), "everything else is heard")
	AudioManager.play_sfx_at(&"habla_tuba", 0.0, 0.5, 1.2, 2)
	assert_eq(AudioManager.last_voice().bus, AudioBuses.TALK_PAN)
	assert_eq(AudioManager.last_voice().stream.resource_path.get_file(), "habla_tuba_i.wav", "the take it was asked for")
	assert_eq(AudioServer.get_bus_send(AudioServer.get_bus_index(AudioBuses.TALK_PAN)), AudioBuses.TALK, "from one side, under the same level")
	assert_almost_eq(AudioBuses.panner(AudioBuses.TALK).pan, 0.5, 0.001)
