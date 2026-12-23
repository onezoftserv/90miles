extends GutTest
## los-menus-contestan (audio "A screen answers", "Papers are heard as they are seen", "The lobby says who sits down",
## "A volume is heard by what it turns", "The run that stops says so") with exactly 1 player at this machine: what a
## screen says that no button says is heard once, and what speaks for itself is left to it. Sound only.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const LOBBY_SCENE: PackedScene = preload("res://scenes/shell/lobby_screen.tscn")
const JOIN_SCENE: PackedScene = preload("res://scenes/shell/join_screen.tscn")
const OFICIO_SCENE: PackedScene = preload("res://scenes/shell/oficio_screen.tscn")
const PINTA_SCENE: PackedScene = preload("res://scenes/shell/pinta_screen.tscn")
const RECUERDOS_SCENE: PackedScene = preload("res://scenes/shell/recuerdos_screen.tscn")
const SOUND_SCENE: PackedScene = preload("res://scenes/shell/sound_screen.tscn")
const KEYS_SCENE: PackedScene = preload("res://scenes/shell/keys_screen.tscn")
const INVITE_SCENE: PackedScene = preload("res://scenes/shell/invite_screen.tscn")
const ENDING_SCENE: PackedScene = preload("res://scenes/shell/libreta_ending.tscn")
const SUMMARY_SCENE: PackedScene = preload("res://scenes/shell/summary_screen.tscn")
const NOTE_SCENE: PackedScene = preload("res://scenes/ui/note_label.tscn")
const TUNING: MenuSoundTuning = preload("res://resources/menu_sounds.tres")
const NONE: Array[StringName] = []
const FRAME_S: float = 0.02

## Stands in for the AudioManager: what was asked for, and the bank it asks from.
class Ear extends Node:
	var bank: SoundBank = load(SoundBank.STANDARD_PATH) as SoundBank

	## The pitch of the last one.
	var pitch: float = 0.0

	func play_ui(_id: StringName, at: float = 1.0) -> void:
		pitch = at


var settings_path: String = UserTmp.path("test_los_menus_contestan_settings.cfg")
var ear: Ear
var menus: MenuSounds
var shell: GameShell
var now_s: float = 10.0


func before_each() -> void:
	now_s = 10.0
	ear = Ear.new()
	add_child_autofree(ear)
	NetManager.start_solo()


func after_each() -> void:
	RunSave.enabled = false
	RunSave.new(Perfil.path_beside(settings_path)).forget()
	get_tree().paused = false
	WeatherManager.stop()
	NetManager.leave()
	KeyBinds.apply({}, {})
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


# The game's own shell, whose menus this listens to.
func _shell() -> void:
	shell = SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	shell.port = 0
	shell.clock = func() -> float: return now_s
	add_child_autofree(shell)
	menus = shell.menu_sounds
	menus.audio = ear
	menus.clock = func() -> float: return now_s
	menus.set_process(false)
	_said()


# What was heard since the last look, a frame later.
func _said() -> Array[StringName]:
	now_s += FRAME_S
	menus.step()
	var list: Array[StringName] = menus.played.duplicate()
	menus.played.clear()
	return list


func _over(scene: PackedScene) -> Control:
	var window := scene.instantiate() as Control
	shell.add_child(window)
	return window


func _settings() -> GameSettings:
	return GameSettings.load_from(settings_path)


# --- the data -----------------------------------------------------------------------------------

func test_what_the_screens_say_is_in_the_bank() -> void:
	assert_eq(TUNING.problems(), PackedStringArray())
	var bank := load(SoundBank.STANDARD_PATH) as SoundBank
	var ids: Array[StringName] = []
	for what: MenuSoundTuning.Said in MenuSoundTuning.Said.values():
		ids.append(TUNING.said_id(what))
	ids.append_array(TUNING.samples.values())
	ids.append_array(TUNING.card_spoken_for)
	for id: StringName in ids:
		assert_not_null(bank.entry(id), "%s is in the sound bank" % id)
	for part: StringName in TUNING.samples:
		assert_true(SoundScreen.ROWS.has(part), "%s has a row in Sonido" % part)
	assert_eq([bank.entry(&"sample_ambience").bus, bank.entry(&"sample_music").bus], [SoundData.Bus.AMBIENCE, SoundData.Bus.MUSIC], "each by its own volume")


func test_with_nobody_listening_a_screen_talks_to_no_one() -> void:
	MenuSounds.say(MenuSoundTuning.Said.REFUSED)
	var join := JOIN_SCENE.instantiate() as JoinScreen
	add_child_autofree(join)
	join.show_failed()
	assert_true(true, "and it is no error")


# --- the front door -----------------------------------------------------------------------------

func test_a_join_that_nobody_answers_and_one_that_was_no_address() -> void:
	_shell()
	shell.show_join()
	_said()
	var join := shell.screen as JoinScreen
	join.address_field.text = "una botella en el mar"
	(join.find_child("Connect", true, false) as Button).pressed.emit()
	assert_eq(_said(), [&"refuse"] as Array[StringName], "instead of the press")
	join.show_failed()
	assert_eq(_said(), [&"no_answer"] as Array[StringName])
	assert_eq(_said(), NONE, "once")
	join.show_failed("La partida está llena.", NetFailure.Reason.FULL)
	assert_eq(_said(), [&"no_answer"] as Array[StringName], "engaged")
	join.show_failed("", NetFailure.Reason.NAME_UNKNOWN)
	assert_eq(_said(), [&"refuse"] as Array[StringName], "that is nobody's name")
	join.show_failed("", NetFailure.Reason.JOIN_DROPPED)
	assert_eq(_said(), [&"line_dropped"] as Array[StringName], "it was there and it went")
	join.clipboard = func() -> String: return "  "
	join.paste()
	assert_eq(_said(), [&"refuse"] as Array[StringName], "nothing to paste")


func test_enter_in_a_field_and_the_letters_of_the_pad() -> void:
	_shell()
	var field := LineEdit.new()
	shell.add_child(field)
	field.text_submitted.emit("Yuni")
	assert_eq(_said(), [&"ui_press"] as Array[StringName])
	var letters := PadKeyboard.open(field, PadKeyboard.Kind.NAME, "¿Cómo te llamas?")
	_said()
	letters.write("a")
	assert_eq(_said(), [&"ui_press"] as Array[StringName])
	letters.delete()
	assert_eq(_said(), [&"ui_press"] as Array[StringName])
	letters.delete()
	assert_eq(_said(), NONE, "nothing left to take back")
	letters.close()


func test_the_router_answers_when_it_answers() -> void:
	_shell()
	var invite := _over(INVITE_SCENE) as InviteScreen
	var router := RouterPort.new()
	invite._router = router
	for answer: Array in [[RouterPort.State.OPEN, &"keepsake_pick"], [RouterPort.State.NO_ROUTER, &"refuse"]]:
		router.state = RouterPort.State.ASKING
		invite._show_router()
		assert_eq(_said(), NONE, "it is thinking")
		router.state = answer[0]
		invite._show_router()
		assert_eq(_said(), [answer[1]] as Array[StringName])
		invite._show_router()
		assert_eq(_said(), NONE, "said once")
	router.state = RouterPort.State.CLOSED
	invite._show_router()
	assert_eq(_said(), NONE, "closing it was one's own press")
	invite.field.text = ""
	invite.give()
	assert_eq(_said(), [&"refuse"] as Array[StringName])


# --- the windows of the title -------------------------------------------------------------------

func test_what_is_still_closed_says_no() -> void:
	_shell()
	var oficios := _over(OFICIO_SCENE) as OficioScreen
	oficios.ask(_settings())
	_said()
	var closed: Array[StringName] = OficioScreen.background_ids(GameState.content).filter(func(id: StringName) -> bool: return oficios.is_locked(id))
	assert_false(closed.is_empty(), "a new player has some to earn")
	oficios.pick(closed[0])
	assert_eq(_said(), [&"refuse"] as Array[StringName])
	var recuerdos := _over(RECUERDOS_SCENE) as RecuerdosScreen
	recuerdos.show_profile(Perfil.load_from(Perfil.path_beside(settings_path)))
	_said()
	recuerdos.toggle(Recuerdos.all()[0].id)
	assert_eq(_said(), [&"refuse"] as Array[StringName], "not found yet")
	var boost: StringName = Puntos.tuning().cost.keys()[0]
	recuerdos.buy_boost(boost)
	assert_eq(_said(), [&"refuse"] as Array[StringName], "no points")
	recuerdos.refund_boost(boost)
	assert_eq(_said(), [&"refuse"] as Array[StringName], "nothing to give back")


func test_a_key_is_taken_refused_or_left() -> void:
	_shell()
	var keys := _over(KEYS_SCENE) as KeysScreen
	keys.ask(_settings())
	_said()
	keys.wait_for(&"use_item", true)
	_said()
	keys._take("k%d" % KEY_ESCAPE)
	assert_eq(_said(), [&"refuse"] as Array[StringName], "the game keeps that one")
	assert_eq(keys.waiting, &"use_item")
	keys._take("k%d" % KEY_T)
	assert_eq(_said(), [&"ui_toggle"] as Array[StringName])
	keys.wait_for(&"use_item", true)
	var click := InputEventMouseButton.new()
	click.button_index = MOUSE_BUTTON_LEFT
	click.pressed = true
	keys._input(click)
	assert_eq(_said(), [&"ui_back"] as Array[StringName], "never mind")


func test_a_shirt_is_heard_as_it_is_tried_on() -> void:
	_shell()
	var pinta := _over(PINTA_SCENE) as PintaScreen
	pinta.ask(_settings())
	_said()
	pinta.step(0, 1)
	assert_eq(_said(), [&"ui_toggle"] as Array[StringName])


func test_a_volume_is_heard_by_what_it_turns() -> void:
	_shell()
	var sound := _over(SOUND_SCENE) as SoundScreen
	sound.ask(_settings())
	_said()
	sound.step(&"ambience", -1)
	assert_eq(_said(), [&"sample_ambience"] as Array[StringName])
	sound.step(TUNING.voices_part, -1)
	assert_eq(_said(), [HabladeraTuning.standard().player_sound(0)] as Array[StringName], "the player's own voice")
	assert_almost_eq(ear.pitch, HabladeraTuning.standard().player_pitch(0), 0.001, "as high as they talk")
	# mijo-y-mija: a woman in the same seat tries her own.
	shell.settings.pinta = "body_woman:0:hair_6"
	shell.apply_own_look()
	sound.step(TUNING.voices_part, -1)
	assert_eq(_said(), [HabladeraTuning.standard().player_sound(0)] as Array[StringName])
	assert_almost_eq(ear.pitch, HablaVoice.of_player(0, true).pitch, 0.001, "as high as she talks")
	assert_gt(HablaVoice.of_player(0, true).pitch, HablaVoice.of_player(0, false).pitch)
	sound.step(&"music", -1)
	assert_eq(_said(), NONE, "the title's tune is playing: it is the sample")
	get_tree().paused = true
	sound.step(&"music", -1)
	assert_eq(_said(), [&"sample_music"] as Array[StringName], "a paused run's is not")
	get_tree().paused = false
	sound.downs[&"effects"].pressed.emit()
	assert_eq(_said(), [&"ui_press"] as Array[StringName], "the effects are heard by the press itself")


func test_the_voices_are_tried_with_the_look_worn_in_the_run() -> void:
	_shell()
	(shell.screen as TitleScreen).solo_requested.emit()
	shell.session.body(CoopSession.HOST_ID).look_slot = 2
	var sound := _over(SOUND_SCENE) as SoundScreen
	sound.ask(_settings())
	_said()
	sound.step(TUNING.voices_part, -1)
	assert_eq(_said(), [HablaVoice.of_player(2).id] as Array[StringName])


func _push(way: StringName) -> void:
	var event := InputEventAction.new()
	event.action = way
	event.pressed = true
	menus._input(event)


func test_a_direction_held_down_ticks_at_a_walk() -> void:
	_shell()
	var first := Button.new()
	shell.add_child(first)
	first.grab_focus()
	_said()
	first.focus_entered.emit()
	assert_eq(_said(), NONE, "nobody moved it")
	Input.action_press(&"ui_down")
	_push(&"ui_down")
	now_s += TUNING.move_within_s * 2.0
	var ticks: int = 0
	for frame: int in 20:
		first.focus_entered.emit()
		ticks += _said().size()
	Input.action_release(&"ui_down")
	assert_between(float(ticks), 3.0, ceilf(20.0 * FRAME_S / TUNING.move_gap_s) + 1.0, "it walks, and does not buzz")
	# A list that drops down goes round and round under a held key.
	var list := PopupMenu.new()
	shell.add_child(list)
	ticks = 0
	for frame: int in 20:
		list.id_focused.emit(frame)
		ticks += _said().size()
	assert_between(float(ticks), 3.0, ceilf(20.0 * FRAME_S / TUNING.move_gap_s) + 1.0, "nor does that")


func test_the_stick_that_walks_the_player_moves_no_menu() -> void:
	_shell()
	var button := Button.new()
	shell.add_child(button)
	get_viewport().gui_release_focus()
	Input.action_press(&"ui_right")
	_push(&"ui_right")
	button.focus_entered.emit()
	assert_eq(_said(), NONE, "the run ended with the stick still over")
	now_s += 1.0
	button.focus_entered.emit()
	assert_eq(_said(), NONE)
	Input.action_release(&"ui_right")


# --- the lobby ----------------------------------------------------------------------------------

func _lobby(host: bool, rematch: bool = false) -> LobbyScreen:
	var lobby := LOBBY_SCENE.instantiate() as LobbyScreen
	lobby.is_host = host
	lobby.rematch = rematch
	shell.add_child(lobby)
	return lobby


func test_whoever_joins_hears_themselves_sit_down() -> void:
	_shell()
	var two: Dictionary[int, String] = {1: "Papo", 5: "Yuni"}
	var lobby := _lobby(false)
	assert_eq(_said(), NONE, "nobody is listed yet")
	lobby.show_roster(two)
	assert_eq(_said(), [&"seat_in"] as Array[StringName])
	assert_eq(_said(), NONE)
	lobby.free()
	_lobby(true).show_roster(two)
	assert_eq(_said(), NONE, "the host opened the door")
	_lobby(false, true).show_roster(two)
	assert_eq(_said(), NONE, "the host's call to another trip said it")


func test_a_friend_in_a_new_shirt_says_a_syllable() -> void:
	_shell()
	var lobby := _lobby(true)
	var two: Dictionary[int, String] = {1: "Yuni", 5: "Papo"}
	lobby.show_roster(two, 1, {1: [0, ""], 5: [1, ""]} as Dictionary[int, Array])
	_said()
	for shirt: String in ["1.0.0.0", "2.0.0.0", "3.0.0.0"]:
		lobby.show_roster(two, 1, {1: [0, ""], 5: [1, shirt]} as Dictionary[int, Array])
		assert_eq(_said(), NONE, "still choosing")
	now_s += TUNING.look_after_s
	assert_eq(_said(), [HablaVoice.of_player(1).id] as Array[StringName], "their own instrument, once")
	assert_eq(_said(), NONE)
	lobby.show_roster(two, 1, {1: [0, "2.0.0.0"], 5: [1, "3.0.0.0"]} as Dictionary[int, Array])
	_said()
	now_s += TUNING.look_after_s
	assert_eq(_said(), NONE, "one's own was heard in its window")
	# Two friends at the mirror, a moment apart: each says theirs.
	var three: Dictionary[int, String] = {1: "Yuni", 5: "Papo", 7: "Cuca"}
	lobby.show_roster(three, 1, {1: [0, ""], 5: [1, ""], 7: [2, ""]} as Dictionary[int, Array])
	_said()
	lobby.show_roster(three, 1, {1: [0, ""], 5: [1, "2.0.0.0"], 7: [2, ""]} as Dictionary[int, Array])
	_said()
	now_s += TUNING.look_after_s / 2.0
	lobby.show_roster(three, 1, {1: [0, ""], 5: [1, "2.0.0.0"], 7: [2, "2.0.0.0"]} as Dictionary[int, Array])
	_said()
	now_s += TUNING.look_after_s / 2.0
	assert_eq(_said(), [HablaVoice.of_player(1).id] as Array[StringName])
	now_s += TUNING.look_after_s / 2.0
	assert_eq(_said(), [HablaVoice.of_player(2).id] as Array[StringName])
	# mijo-y-mija: who becomes a woman says it as one.
	lobby.show_roster(three, 1, {1: [0, ""], 5: [1, "2.0.0.0"], 7: [2, "body_woman:0:hair_6"]} as Dictionary[int, Array])
	_said()
	now_s += TUNING.look_after_s
	assert_eq(_said(), [HablaVoice.of_player(2).id] as Array[StringName])
	assert_almost_eq(ear.pitch, HablaVoice.of_player(2, true).pitch, 0.001)


# --- the run that stops -------------------------------------------------------------------------

func test_a_line_that_drops_and_a_run_that_is_kept() -> void:
	_shell()
	(shell.screen as TitleScreen).solo_requested.emit()
	_said()
	var music: StringName = AudioManager.bank.title_music
	assert_eq(AudioManager.loop_target(music), 0.0, "in a run the title's tune is quiet")
	shell._on_host_lost()
	assert_eq(_said(), [&"line_dropped"] as Array[StringName])
	assert_eq(AudioManager.loop_target(music), 1.0, "and the window that says so is not silent")
	(shell.host_lost_screen.find_child("Return", true, false) as Button).pressed.emit()
	assert_eq(_said(), [&"ui_press"] as Array[StringName], "going back in is no step back")
	shell._leave_host_lost()
	await wait_process_frames(2)
	_said()
	(shell.screen as TitleScreen).solo_requested.emit()
	_said()
	shell.session.put_away = true
	shell._on_host_lost()
	assert_eq(_said(), [&"run_kept"] as Array[StringName], "the host kept it for another day")


func test_a_host_that_goes_from_the_summary_gets_up() -> void:
	_shell()
	(shell.screen as TitleScreen).solo_requested.emit()
	shell._show(SUMMARY_SCENE, GameShell.Flow.SUMMARY)
	_said()
	shell._on_host_lost()
	assert_eq(_said(), [&"seat_out"] as Array[StringName])


func test_leaving_a_run_for_later_is_heard_as_kept() -> void:
	RunSave.enabled = true
	_shell()
	(shell.screen as TitleScreen).solo_requested.emit()
	assert_true(await wait_until(func() -> bool: return not RunSaveKeeper.of(shell.session)._arrival.is_empty(), 10.0))
	var menu: PauseMenu = shell.hud.pause_menu
	menu.open()
	_said()
	menu.leave_button.pressed.emit()
	assert_eq(_said(), [&"ui_press"] as Array[StringName], "it asks first, and that is no step back")
	(menu.view as ConfirmBox).confirmed.emit()
	await wait_process_frames(1)
	assert_eq(_said(), [&"run_kept"] as Array[StringName])
	assert_eq(shell.flow, GameShell.Flow.TITLE)


func test_a_run_that_could_not_be_kept_says_no() -> void:
	_shell()
	(shell.screen as TitleScreen).solo_requested.emit()
	_said()
	shell._leave_for_later()
	assert_eq(_said(), [&"refuse"] as Array[StringName])
	assert_eq(shell.flow, GameShell.Flow.RUN, "and nobody leaves")


# --- papers -------------------------------------------------------------------------------------

func test_a_sign_is_a_paper_and_it_is_put_down() -> void:
	_shell()
	(shell.screen as TitleScreen).solo_requested.emit()
	_said()
	var note: SignNote = shell.hud.find_children("*", "SignNote", true, false)[0]
	note.opened.emit()
	assert_eq(_said(), [&"page_turn"] as Array[StringName])
	note.closed.emit()
	assert_eq(_said(), [&"note_shut"] as Array[StringName])
	note.closed.emit()
	note.opened.emit()
	assert_eq(_said(), [&"page_turn"] as Array[StringName], "the next page of the same paper is a page")


func test_the_list_of_things_to_make() -> void:
	_shell()
	(shell.screen as TitleScreen).solo_requested.emit()
	_said()
	var list: CraftList = shell.hud.find_children("*", "CraftList", true, false)[0]
	list.opened.emit()
	assert_eq(_said(), [&"choice_open"] as Array[StringName])
	list.closed.emit()
	assert_eq(_said(), [&"ui_back"] as Array[StringName])
	list.craft_sent.emit(&"vela", NodePath())
	list.closed.emit()
	assert_eq(_said(), [&"ui_press"] as Array[StringName], "sent, and not shut")


func test_the_landing_card_is_written_with_a_pencil() -> void:
	_shell()
	var ending := ENDING_SCENE.instantiate() as LibretaEnding
	shell.add_child(ending)
	ending.set_process(false)
	var pages: Array[Dictionary] = []
	for line: String in ["Llegaste.", "Papo también.", "El café, después."]:
		pages.append({"text": line})
	ending.play(pages)
	assert_eq(_said(), NONE, "the first line has the landing's tune")
	for i: int in 2:
		ending._step()
		assert_eq(_said(), [&"pencil_line"] as Array[StringName])
	ending._step()
	# 2026-12-23, change cada-cosa-a-su-hora: the libreta is heard shut (before: nothing), and what is said over a
	# scene's picture is no writing (before: a pencil).
	assert_eq(_said(), [&"note_shut"] as Array[StringName], "and nothing more is written")
	# The scene over its picture gives way to the libreta.
	ending.play(pages, 2, EndingPicture.new())
	_said()
	ending._step()
	assert_eq(_said(), NONE)
	ending._step()
	assert_eq(_said(), [&"page_turn"] as Array[StringName])


func test_the_storytellers_card_is_heard_unless_the_thing_itself_was() -> void:
	_shell()
	var note := NOTE_SCENE.instantiate() as NoteLabel
	shell.add_child(note)
	note.set_process(false)
	note.show_text("La marea baja a las cuatro.")
	assert_eq(_said(), NONE, "it waits for whatever it tells of")
	now_s += TUNING.card_wait_s
	assert_eq(_said(), [&"card_in"] as Array[StringName])
	now_s += 1.0
	assert_eq(_said(), NONE, "once")
	# Just after it or just before: what is told has a voice.
	for before: bool in [true, false]:
		now_s += 5.0
		if before:
			menus._on_played(&"generator_cough")
			now_s += TUNING.card_news_s / 2.0
		note.show_text("Tosió y arrancó.")
		_said()
		if not before:
			menus._on_played(&"chest_open")
		now_s += TUNING.card_wait_s
		assert_eq(_said(), NONE)
	# The radio and the motors go on and on: they are news as they come up.
	now_s += 5.0
	menus._on_loop(&"radio_concurso", 1.0)
	note.show_text("¡Y seguimos en el aire!")
	_said()
	now_s += TUNING.card_wait_s
	assert_eq(_said(), NONE)
	now_s += 5.0
	menus._on_loop(&"radio_concurso", 0.8)
	menus._on_played(&"step_sand")
	note.show_text("Aquí hubo gente.")
	now_s += TUNING.card_wait_s
	assert_eq(_said(), [&"card_in"] as Array[StringName], "a step is no news")


func test_the_card_under_a_sign_waits_as_its_words_do() -> void:
	_shell()
	var note := NOTE_SCENE.instantiate() as NoteLabel
	shell.add_child(note)
	note.set_process(false)
	note.show_text("La marea baja a las cuatro.")
	note.cover(true)
	for i: int in 5:
		now_s += TUNING.card_wait_s
		assert_eq(_said(), NONE)
	note.cover(false)
	now_s += TUNING.card_wait_s
	assert_eq(_said(), [&"card_in"] as Array[StringName])
	note.show_text("Y otra cosa.")
	note.visible = false
	now_s += TUNING.card_wait_s
	assert_eq(_said(), NONE, "a card that is gone says nothing")


func test_listening_changes_nothing() -> void:
	_shell()
	(shell.screen as TitleScreen).solo_requested.emit()
	var body: PlayerBody = shell.session.body(CoopSession.HOST_ID)
	var before: Array = [body.global_position, body.meters.hunger, body.meters.health, shell.session.get_child_count()]
	for what: MenuSoundTuning.Said in MenuSoundTuning.Said.values():
		MenuSounds.say(what)
		_said()
	assert_eq([body.global_position, body.meters.hunger, body.meters.health, shell.session.get_child_count()], before)
