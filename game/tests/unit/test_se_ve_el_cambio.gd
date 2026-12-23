extends GutTest
## se-ve-el-cambio (ui-shell "Tu pinta", art-pass "A picked look" and "Layered player look"): the owner's
## "changing the gender is broken if you go back and forth" (2026-12-23): a dressed woman was drawn two pixels
## away from a dressed man, the figure dropped on the first change, one push of the stick changed the body
## several times, and a guest's window showed the look of the first seat.
## The shirt is the same on both bodies down to its hem, because the gestures draw it again on everybody; and the
## hair a body had is remembered with the window closed.

const SCREEN_SCENE: String = "res://scenes/shell/pinta_screen.tscn"
const LOBBY_SCENE: String = "res://scenes/shell/lobby_screen.tscn"
const WOMAN: String = "body_woman:2:hair_6"
const MAN: String = "body_man:2:hair_0"
## The least a facing must change, in pixels, for the change to be seen at the game's size.
const SEEN_PX: int = 20
## la-gente-se-mueve: the facings of the frame layout.
const FACINGS: int = 3
const GUEST: int = 7
## tools/art/gestures.txt: the legs are a standing figure's rows from this one on.
const LEGS_ROW: int = 25
## A woman's lashes: all that the two bodies themselves differ in.
const LASHES_PX: int = 2

var settings_path: String = UserTmp.path("test_se_ve_el_cambio.cfg")


func after_each() -> void:
	_push_stick(0.0)
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


func _window(slot: int = 0, pinta: String = "") -> PintaScreen:
	var screen := (load(SCREEN_SCENE) as PackedScene).instantiate() as PintaScreen
	add_child_autofree(screen)
	var settings := GameSettings.new(settings_path)
	settings.pinta = pinta
	screen.ask(settings, slot)
	return screen


func _push_stick(value: float) -> void:
	var motion := InputEventJoypadMotion.new()
	motion.axis = JOY_AXIS_LEFT_X
	motion.axis_value = value
	Input.parse_input_event(motion)
	Input.flush_buffered_events()


# How many pixels of facing `row`'s standing frame differ between two composed looks, in its first `rows` rows.
func _changed_px(one: Image, other: Image, row: int, rows: int = LookPart.CELL.y) -> int:
	var changed: int = 0
	for y: int in rows:
		for x: int in LookPart.CELL.x:
			var a: Color = one.get_pixel(x, row * LookPart.CELL.y + y)
			var b: Color = other.get_pixel(x, row * LookPart.CELL.y + y)
			if a != b and (a.a > 0.0 or b.a > 0.0):
				changed += 1
	return changed


func test_a_dressed_woman_is_seen_apart_from_a_dressed_man_from_every_side() -> void:
	var hairs: Array[StringName] = Pinta.HAIRS.duplicate()
	for part: LookPart in Pinta.won_parts():
		hairs.append(part.id)
	for slot: int in NetPeers.MAX_PLAYERS:
		var seat := BodyArt.standard().look_for_slot(slot)
		for hair: StringName in hairs:
			var man := LookComposer.compose(Pinta.apply(seat, Pinta.make(&"body_man", 2, hair)))
			var woman := LookComposer.compose(Pinta.apply(seat, Pinta.make(&"body_woman", 2, hair)))
			assert_eq(woman.fallbacks.size(), 0, "every part exists")
			for row: int in FACINGS:
				assert_gte(_changed_px(man.image, woman.image, row), SEEN_PX, "seat %d, %s, facing %d" % [slot, hair, row])


# Half of the gestures (talking, working, carrying) paint the shirt again from the shared drawings: a shorter one
# would grow and shrink with every word.
func test_the_shirt_is_one_for_both_down_to_its_hem() -> void:
	for slot: int in NetPeers.MAX_PLAYERS:
		var seat := BodyArt.standard().look_for_slot(slot)
		var man := LookComposer.compose(Pinta.apply(seat, MAN))
		var woman := LookComposer.compose(Pinta.apply(seat, "body_woman:2:hair_0"))
		for row: int in FACINGS:
			assert_lte(_changed_px(man.image, woman.image, row, LEGS_ROW), LASHES_PX, "seat %d, facing %d" % [slot, row])


func test_a_seat_and_a_picked_look_wear_the_same_clothes_on_the_same_body() -> void:
	for slot: int in NetPeers.MAX_PLAYERS:
		var seat := BodyArt.standard().look_for_slot(slot)
		assert_eq(seat.outfit_id, Pinta.CLOTHES[seat.body_id], "seat %d" % slot)
		assert_true(Pinta.USUAL_HAIRS[seat.body_id].has(seat.hair_id), "seat %d's hair is one of its body's" % slot)
		assert_eq(LookComposer.compose(Pinta.apply(seat, Pinta.from_look(seat))).image.get_data(), LookComposer.compose(seat).image.get_data(), "picking the seat's own look changes nothing")
	var soldier := load("res://assets/art/characters/looks/soldado_1.tres") as PlayerLookData
	assert_eq(Pinta.apply(soldier, WOMAN).outfit_id, soldier.outfit_id, "a uniform stays a uniform")


func test_solo_going_back_and_forth_ends_where_it_began() -> void:
	var screen := _window()
	var began: String = screen.shown_pinta()
	assert_eq(began, MAN)
	for i: int in 5:
		screen.step(0, 1)
		assert_eq(screen.shown_pinta(), WOMAN, "the hair of the first seats' women comes with the body")
		screen.step(0, 1 if i % 2 == 0 else -1)
		assert_eq(screen.shown_pinta(), began)
	screen.step(1, 1)
	screen.step(0, 1)
	assert_eq(screen.shown_pinta(), "body_woman:0:hair_6", "the skin stays")
	assert_eq(GameSettings.load_from(settings_path).pinta, screen.shown_pinta(), "and it is saved")


func test_a_hair_picked_by_hand_stays_on_both_bodies() -> void:
	var screen := _window(0, "body_man:1:hair_5")
	screen.step(0, 1)
	assert_eq(screen.shown_pinta(), "body_woman:1:hair_5")
	screen.step(2, 1)
	assert_eq(screen.shown_pinta(), "body_woman:1:hair_6")
	screen.step(2, 1)
	screen.step(0, 1)
	assert_eq(screen.shown_pinta(), "body_man:1:hair_7", "the one picked last, not the one he had before")
	screen.step(0, 1)
	assert_eq(screen.shown_pinta(), "body_woman:1:hair_7")
	# A usual hair of the other body, picked by hand before the body.
	screen.use_slot_look()
	for i: int in 6:
		screen.step(2, 1)
	assert_eq(screen.shown_pinta(), "body_man:2:hair_6")
	screen.step(0, 1)
	assert_eq(screen.shown_pinta(), WOMAN)
	screen.step(0, 1)
	assert_eq(screen.shown_pinta(), "body_man:2:hair_6", "back as it was left")


func test_solo_the_window_closed_and_opened_again_still_remembers_the_hair() -> void:
	var first := _window(0, "body_man:1:hair_6")
	first.step(0, 1)
	assert_eq(first.shown_pinta(), "body_woman:1:hair_6")
	var settings: GameSettings = first.settings
	first.close()
	var second := (load(SCREEN_SCENE) as PackedScene).instantiate() as PintaScreen
	add_child_autofree(second)
	second.ask(settings)
	second.step(0, 1)
	assert_eq(second.shown_pinta(), "body_man:1:hair_6", "not a man's usual hair: the one he had")


func test_the_figure_stays_on_its_feet_from_the_first_change() -> void:
	var screen := _window()
	await wait_process_frames(2)
	var stands: Vector2 = screen.preview.position
	assert_gt(stands.y, 0.0)
	for row: int in 3:
		screen.step(row, 1)
		assert_eq(screen.preview.position, stands, "row %d" % row)
	screen.use_slot_look()
	assert_eq(screen.preview.position, stands)


func test_one_push_of_the_stick_is_one_change() -> void:
	var screen := _window()
	await wait_process_frames(1)
	screen.body_button.grab_focus()
	watch_signals(screen)
	for value: float in [0.2, 0.55, 0.7, 0.9, 1.0, 0.95, 0.6, 0.3, 0.0]:
		_push_stick(value)
		await wait_process_frames(1)
	assert_signal_emit_count(screen, "changed", 1, "a push reported over several frames")
	assert_eq(screen.shown_pinta(), WOMAN)
	for value: float in [-0.4, -0.7, -1.0]:
		_push_stick(value)
	await wait_process_frames(1)
	_push_stick(0.0)
	assert_signal_emit_count(screen, "changed", 2, "a quick one, all in a frame")
	assert_eq(screen.shown_pinta(), MAN)
	assert_true(screen.body_button.has_focus(), "the stick never left the row")


func test_a_guest_sees_the_look_of_their_own_seat() -> void:
	var seat := BodyArt.standard().look_for_slot(1)
	var screen := _window(1)
	assert_eq(screen.shown_pinta(), Pinta.from_look(seat))
	assert_eq(Pinta.body_of(screen.shown_pinta()), &"body_woman")
	assert_same(screen.preview.sprite_frames, LookComposer.compose(Pinta.apply(seat, screen.shown_pinta())).frames)
	assert_eq((screen.preview.material as ShaderMaterial).get_shader_parameter(&"slot_row"), 2, "in their seat's colour")
	var began: String = screen.shown_pinta()
	screen.step(0, 1)
	assert_eq(Pinta.body_of(screen.shown_pinta()), &"body_man")
	screen.step(0, 1)
	assert_eq(screen.shown_pinta(), began, "there and back")


func test_the_lobby_opens_the_window_on_the_seat_and_follows_it() -> void:
	var lobby := (load(LOBBY_SCENE) as PackedScene).instantiate() as LobbyScreen
	lobby.settings = GameSettings.new(settings_path)
	lobby.own_id = GUEST
	add_child_autofree(lobby)
	var roster: Dictionary[int, String] = {CoopSession.HOST_ID: "Papo", 5: "Tito", GUEST: "Dayana"}
	var looks: Dictionary[int, Array] = {CoopSession.HOST_ID: [0, ""], 5: [1, ""], GUEST: [2, ""]}
	lobby.show_roster(roster, CoopSession.HOST_ID, looks)
	lobby.ask_pinta()
	assert_eq(lobby.pinta_screen.seat, 2)
	assert_eq(lobby.pinta_screen.shown_pinta(), Pinta.from_look(BodyArt.standard().look_for_slot(2)))
	roster.erase(5)
	looks.erase(5)
	looks[GUEST] = [1, ""]
	lobby.show_roster(roster, CoopSession.HOST_ID, looks)
	assert_eq(lobby.pinta_screen.seat, 1, "whoever sat before them left: they moved up")
	assert_eq(lobby.pinta_screen.shown_pinta(), Pinta.from_look(BodyArt.standard().look_for_slot(1)))
