extends GutTest
## la-jaba-en-la-mano: on a phone the bag's slots are as wide as the glass has room for, a finger slides along
## them and rests on one to read its card, and on a 16:9 screen no button covers what is read. Everything here
## is 1 player, offline.

const FRAME_SCENE: PackedScene = preload("res://scenes/phone/phone_frame.tscn")
const WIDE_PHONE: Vector2 = Vector2(2400.0, 1080.0)
const SHORT_PHONE: Vector2 = Vector2(1920.0, 1080.0)
## The screens a phone may have, in its pixels, with what a camera hole takes at the right of the second.
const SCREENS: Array[Vector2] = [Vector2(2400.0, 1080.0), Vector2(2340.0, 1080.0), Vector2(2160.0, 1080.0), Vector2(1920.0, 1080.0), Vector2(1600.0, 720.0), Vector2(1280.0, 720.0), Vector2(2560.0, 1600.0), Vector2(2048.0, 1536.0)]
const HOLE_PX: float = 110.0
## The bag alone, with a belt, and with everything that widens it.
const COUNTS: Array[int] = [12, 14, 16]

var settings_path: String = UserTmp.path("test_la_jaba_en_la_mano.cfg")
var window_size: Vector2i = Vector2i.ZERO
var frame: PhoneFrame = null
var strip: InventoryStrip = null


func before_each() -> void:
	window_size = get_window().size
	FingerChecks.clear_glass(get_tree(), true)
	NetManager.start_solo()


func after_each() -> void:
	FingerChecks.clear_glass(get_tree(), false)
	TouchNames.on = false
	PlayerInput.one_press = false
	Letra.size = Letra.Size.NORMAL
	Habla.set_locale("es")
	get_window().size = window_size
	get_tree().paused = false
	NetManager.leave()
	WeatherManager.stop()
	RunSave.new(Perfil.path_beside(settings_path)).forget()
	for path: String in [settings_path, settings_path + ".bak", Perfil.path_beside(settings_path), Perfil.path_beside(settings_path) + ".bak"]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


# A run of one on a phone, on its feet, with something in the first three slots.
func _run(screen: Vector2) -> void:
	get_window().size = Vector2i(screen)
	frame = FRAME_SCENE.instantiate() as PhoneFrame
	frame.settings_path = settings_path
	add_child_autofree(frame)
	await _frames(2)
	(frame.shell.screen as TitleScreen).solo_requested.emit()
	await FingerChecks.loaded(frame)
	strip = frame.shell.hud.strip
	for id: StringName in [&"soga", &"coco", &"madera_costa"]:
		strip.body.inventory.add(id, 1)
	await _frames(3)


func _frames(count: int) -> void:
	for index: int in count:
		await get_tree().process_frame


func _touch(at: Vector2, down: bool, finger: int = 0) -> void:
	var event := InputEventScreenTouch.new()
	event.index = finger
	event.position = frame.picture.position + at * frame.fit.scale
	event.pressed = down
	Input.parse_input_event(event)
	await _frames(2)


func _slide(at: Vector2, finger: int = 0) -> void:
	var event := InputEventScreenDrag.new()
	event.index = finger
	event.position = frame.picture.position + at * frame.fit.scale
	Input.parse_input_event(event)
	await _frames(2)


func _slot(index: int) -> Vector2:
	return frame.bag.slot_rect(index, strip.slot_count()).get_center()


func _rest() -> void:
	await get_tree().create_timer(TouchBag.HOLD_S + 0.1, true).timeout
	await _frames(1)


# The first slot that holds something, and the first that holds nothing.
func _filled(from: int = 0) -> int:
	for index: int in range(from, strip.slot_count()):
		if not strip.body.inventory.slots[index].is_empty():
			return index
	return -1


func _empty() -> int:
	for index: int in strip.slot_count():
		if strip.body.inventory.slots[index].is_empty():
			return index
	return -1


# --- the row ----------------------------------------------------------------------------------------

func test_the_row_fits_every_screen_between_the_stick_and_the_buttons() -> void:
	var controls := TouchControls.new()
	add_child_autofree(controls)
	for screen: Vector2 in SCREENS:
		for hole: float in [0.0, HOLE_PX]:
			var fit := PhoneFit.new(screen, Rect2(Vector2.ZERO, screen - Vector2(hole, 0.0)))
			controls.lay_out(fit)
			for count: int in COUNTS:
				var called: String = "%s, hole %.0f, %d slots" % [screen, hole, count]
				var row: Rect2 = TouchBag.row_of(count, controls.bag_room(TouchBag.TOP_PX))
				var pitch: float = (row.size.x + TouchBag.GAP_PX) / count
				var least: float = StripSlot.SIZE.x + InventoryStrip.SLOT_GAP if hole == 0.0 or fit.has_bars() else TouchBag.LEAST_PITCH_PX
				assert_true(pitch >= least and pitch <= TouchBag.PITCH_PX, "%s: from one to the next %.1f" % [called, pitch])
				assert_true(Rect2(Vector2.ZERO, PhoneFit.BASE).encloses(row), "%s: on the picture %s" % [called, row])
				for id: StringName in [&"hand", &"use", &"attack", &"crouch"]:
					var made: TouchButton = controls.button(id)
					var center: Vector2 = fit.to_picture(made.center * fit.scale)
					assert_true(center.distance_to(center.clamp(row.position, row.end)) > made.radius, "%s: clear of %s" % [called, id])
				var stick: Vector2 = fit.to_picture(controls.stick_rest() * fit.scale)
				assert_true(stick.distance_to(stick.clamp(row.position, row.end)) > TouchControls.STICK_RADIUS, "%s: clear of the stick" % called)


func test_a_wide_phone_has_slots_a_finger_wide() -> void:
	await _run(WIDE_PHONE)
	var count: int = strip.slot_count()
	assert_eq(frame.bag.slot_rect(1, count).position.x - frame.bag.slot_rect(0, count).position.x, TouchBag.PITCH_PX)
	assert_eq(strip.strip_rect(), TouchBag.row_of(count, frame.bag.room), "the HUD keeps clear of the row on the glass")
	assert_false(strip.slot_view(0).is_visible_in_tree(), "the strip draws no slots under it")
	assert_false(strip.card_hint.visible, "the card has its button in sight")
	for words: Label in [strip.weight_label, strip.item_line]:
		assert_true(words.visible and not words.get_global_rect().intersects(strip.strip_rect()), "%s stands beside the row" % words.text)
	assert_true(strip.weight_label.get_global_rect().end.x <= frame.bag.room.y, "the weight is clear of the buttons")


# --- the finger -------------------------------------------------------------------------------------

func test_a_tap_picks_a_slot_and_a_slide_goes_along_them() -> void:
	await _run(WIDE_PHONE)
	await _touch(_slot(3), true)
	assert_eq(strip.selected, 3, "the slot under the finger")
	assert_eq(frame.bag.under_finger(), 3)
	await _slide(_slot(5))
	assert_eq(strip.selected, 5, "and the one it slides to")
	await _slide(_slot(6) - Vector2(0.0, 60.0))
	assert_eq(strip.selected, 6, "however high the finger strays")
	await _slide(Vector2(-40.0, 340.0))
	assert_eq(strip.selected, 0, "past the end it is the last on that side")
	await _touch(_slot(0), false)
	assert_eq(strip.selected, 0, "it stays picked")
	assert_eq(frame.bag.under_finger(), -1)
	assert_eq(frame.controls.mode, TouchControls.Mode.PLAY)


func test_a_finger_that_rests_on_a_slot_reads_its_card() -> void:
	await _run(WIDE_PHONE)
	assert_true(PlayerInput.one_press, "as a phone starts, a press of the card's button would leave it open")
	var first: int = _filled()
	var second: int = _filled(first + 1)
	await _touch(_slot(first), true)
	assert_false(strip.card_shown(), "not at once")
	await _rest()
	assert_true(strip.card_shown(), "it rests there")
	var said: PackedStringArray = strip.card.shown().lines
	await _slide(_slot(second))
	await _frames(2)
	assert_true(strip.card_shown() and strip.card.shown().lines != said, "the next one's card at once")
	await _slide(_slot(_empty()))
	assert_false(strip.card_shown(), "an empty slot has none")
	await _slide(_slot(second))
	assert_true(strip.card_shown())
	await _touch(_slot(second), false)
	assert_false(strip.card_shown(), "and it goes with the finger")


func test_a_thumb_walks_while_another_picks_and_a_slot_beside_a_button_is_the_slot() -> void:
	await _run(SHORT_PHONE)
	var rest: Vector2 = frame.fit.to_picture(frame.controls.stick_rest() * frame.fit.scale)
	await _touch(rest, true, 1)
	await _slide(rest + Vector2(30.0, 0.0), 1)
	var last: int = strip.slot_count() - 1
	await _touch(frame.bag.slot_rect(last, last + 1).end - Vector2(2.0, 14.0), true, 2)
	assert_eq(strip.selected, last, "the last slot, right beside the hand")
	assert_false(frame.controls.button(&"hand").down)
	assert_true(strip.body.intent.direction.x > 0.9, "and the walk goes on")
	await _touch(_slot(last), false, 2)
	await _touch(rest, false, 1)


# --- what stands over it ----------------------------------------------------------------------------

func test_under_a_menu_the_strip_draws_its_own() -> void:
	await _run(WIDE_PHONE)
	await _touch(_slot(1), true)
	frame.go_back()
	await _frames(6)
	assert_eq(frame.controls.mode, TouchControls.Mode.MENU, "the pause menu")
	assert_null(frame.bag.strip(), "nothing of the bag over it")
	assert_eq(frame.bag.under_finger(), -1, "the finger that was on it is on nothing")
	assert_true(strip.slot_view(0).is_visible_in_tree())
	assert_eq(strip.strip_rect().size.y, StripSlot.SIZE.y)
	frame.go_back()
	await _frames(6)
	assert_false(strip.slot_view(0).is_visible_in_tree(), "and it is back on the glass with the game")


func test_it_goes_dark_with_the_picture() -> void:
	await _run(WIDE_PHONE)
	# de-una-pantalla-a-otra: the run's own page first.
	assert_true(await wait_until(func() -> bool: return not frame.shell.fade.is_busy(), 6.0))
	await _frames(2)
	assert_eq(frame.bag.modulate.a, 1.0)
	frame.shell.fade.fade_out(Color.BLACK, 0.0)
	await _frames(3)
	assert_almost_eq(frame.bag.modulate.a, 1.0 - frame.shell.fade.alpha, 0.01)
	assert_true(frame.bag.modulate.a < 0.05, "asleep, the bag is as dark as the island")


# la-jaba-dice-que-no: the picture of what came before (the title, the lobby) is still on show while a run begins.
func test_it_comes_up_with_a_runs_first_picture_and_not_before() -> void:
	await _run(WIDE_PHONE)
	var fade: ScreenFade = frame.shell.fade
	assert_true(await wait_until(func() -> bool: return not fade.is_busy(), 6.0))
	fade.cover(Color.BLACK)
	for opening: bool in [true, false]:
		fade.opening = opening
		fade.phase = ScreenFade.Phase.OUT
		fade.alpha = 0.5
		assert_eq(frame.bag._seen(), 0.0 if opening else 0.5, "a run begins: %s" % opening)
		fade.phase = ScreenFade.Phase.IN
		assert_eq(frame.bag._seen(), 0.5, "and with the picture it comes up")
	fade._finish()


# la-jaba-dice-que-no: what the strip's own picture does (la-pantalla-responde) is done by the one on the glass.
func test_a_slot_shakes_when_it_says_no_and_dips_when_one_is_used() -> void:
	await _run(WIDE_PHONE)
	var index: int = _filled()
	var icon: Control = strip.slot_view(index).icon
	for steps: PackedFloat32Array in [HudPop.REFUSE, HudPop.DIP]:
		HudPop.play(icon, steps, Vector2.RIGHT)
		var moved: Vector2 = HudPop.offset_of(icon)
		assert_ne(moved, Vector2.ZERO)
		assert_true(frame.bag._to_draw(strip).has(moved), "drawn again though nothing in the slot changed")
		assert_true(await wait_until(func() -> bool: return HudPop.offset_of(icon) == Vector2.ZERO, 2.0))
		assert_false(frame.bag._to_draw(strip).has(moved), "and it comes to rest")


# --- a 16:9 screen ----------------------------------------------------------------------------------

func test_with_no_bars_no_button_covers_the_windows_or_another_button() -> void:
	var controls := TouchControls.new()
	add_child_autofree(controls)
	var fit := PhoneFit.new(SHORT_PHONE)
	controls.lay_out(fit)
	assert_false(fit.has_bars())
	Letra.size = Letra.Size.LARGE
	controls.place_written(true)
	for id: StringName in GameState.content.list_ids(&"recipes"):
		var recipe := GameState.content.get_entry(&"recipes", id) as RecipeData
		for locale: String in ["es", "en"]:
			var rows: PackedStringArray = RecipeNote.rows_of(recipe.get_description(locale), CraftList.window())
			var note: Rect2 = RecipeNote.rect_for(rows.size(), CraftList.window(), Letra.widest_px(rows))
			var back: TouchButton = controls.button(&"back")
			assert_true(back.center.distance_to(back.center.clamp(note.position, note.end)) > back.radius, "back is clear of the note of %s (%s)" % [id, locale])
	controls.place_written(false)
	assert_eq(RecipeNote.right_px, RecipeNote.VIEW_WIDTH_PX - RecipeNote.EDGE_PX, "a computer's note")
	for id: StringName in [&"up", &"down", &"back", &"hand"]:
		var made: TouchButton = controls.button(id)
		var center: Vector2 = made.center
		for window: Rect2 in [CraftList.window(), Rect2(97.0, 207.0, 446.0, 74.0)]:
			assert_true(center.distance_to(center.clamp(window.position, window.end)) > made.radius, "%s is clear of %s" % [id, window])
	for set_of: Array in [[&"hand", &"use", &"attack", &"crouch", &"give", &"card", &"map", &"menu", &"rest", &"chat"], [&"hand", &"back", &"up", &"down", &"left", &"right"]]:
		for i: int in set_of.size():
			for j: int in range(i + 1, set_of.size()):
				var one: TouchButton = controls.button(set_of[i])
				var other: TouchButton = controls.button(set_of[j])
				assert_true(one.center.distance_to(other.center) >= one.radius + other.radius, "%s and %s apart" % [one.id, other.id])


# The answer to the button that was just touched, whose thumb is still over it.
func test_why_nobody_sleeps_now_is_clear_of_the_rest_button() -> void:
	await _run(SHORT_PHONE)
	assert_true(Letra.is_large())
	var rest: TouchButton = frame.controls.button(&"rest")
	var left: float = frame.fit.to_picture((rest.center - Vector2(rest.radius, 0.0)) * frame.fit.scale).x
	var words: HudText = HudText.load_default()
	for locale: String in Habla.LOCALES:
		for hour: StringName in [&"rest_before_siesta", &"rest_after_siesta"]:
			for helps: StringName in [&"rest_meanwhile_eat", &"rest_meanwhile_still"]:
				var line: String = words.line(hour, locale) % ("en 45m" if locale == "es" else "in 45m") + " " + words.line(helps, locale)
				assert_lt(320.0 + Letra.width_px(line) / 2.0 + HudStyle.WORDS_PAD, left, line)


func test_the_arrows_at_the_edge_keep_clear_of_the_buttons() -> void:
	for screen: Vector2 in [SHORT_PHONE, WIDE_PHONE]:
		await _run(screen)
		var discs: Array[Rect2] = []
		for made: TouchButton in frame.controls.buttons:
			if made.shown:
				discs.append(Rect2(frame.fit.to_picture(made.center * frame.fit.scale), Vector2.ZERO).grow(made.radius))
		for turn: int in 32:
			var arrow: Rect2 = SiteArrow.place(SiteArrow.CENTRE + Vector2.from_angle(TAU * turn / 32.0) * 900.0)
			for disc: Rect2 in discs:
				assert_false(arrow.intersects(disc), "%s: the arrow %s is not under %s" % [screen, arrow, disc])
		frame.free()
		assert_eq(SiteArrow.frame, SiteArrow.FRAME, "without the phone they go where they went")
