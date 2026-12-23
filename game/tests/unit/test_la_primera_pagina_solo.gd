extends GutTest
## la-primera-pagina (a beginner's first runs, 2026-12-23), through the shell with exactly 1 player, offline:
## a press on something leaves the libreta's page alone and the page with the keys stays its whole time,
## waiting under a note; a weapon in hand names the key that hits; a tap on the card's button keeps the card
## open until the player goes on with something else; a long hold says its seconds before it starts, in the
## prompt and in the crafting list; and visions say what they do, not that Ánimo is low.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const FRAME_S: float = 0.016
const CARD: StringName = InventoryStrip.CARD_ACTION

var settings_path: String = UserTmp.path("test_la_primera_pagina_settings.cfg")
var shell: GameShell
var hud: RunHud
var body: PlayerBody
var card: LibretaCard


func before_each() -> void:
	_forget()
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
	for action: StringName in [CARD, &"use_item"]:
		Input.action_release(action)
	PlayerInput.one_press = false
	WeatherManager.sky.weather.rolls_enabled = true
	WeatherManager.stop()
	NetManager.leave()
	_forget()


func _forget() -> void:
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


func _run() -> void:
	shell = SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	shell.seed_source = func() -> int: return 3
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	WeatherManager.sky.weather.rolls_enabled = false
	hud = shell.hud
	body = shell.session.body(1)
	body.player_input.enabled = false
	body.set_physics_process(false)
	hud.prompt.set_physics_process(false)
	hud.strip.set_process(false)
	card = LibretaKeeper.of(shell.session).card
	card.set_process(false)
	assert_eq(shell.session.peer_ids().size(), 1, "exactly one player")


func _tap(keycode: Key) -> void:
	for pressed: bool in [true, false]:
		var event := InputEventKey.new()
		event.physical_keycode = keycode
		event.keycode = keycode
		event.pressed = pressed
		Input.parse_input_event(event)
		Input.flush_buffered_events()


# A place with nothing to press E on, and one beside a palm.
func _stand_clear() -> void:
	body.global_position = Vector2(-400.0, -400.0)
	hud.prompt.tick(0.1)
	assert_false(hud.prompt.offers_press(), "nothing in reach")


func _stand_by_a_palm() -> void:
	for node: Node in get_tree().get_nodes_in_group(Interactable.GROUP):
		var palm := node.get_parent() as Palm
		if palm != null and palm.coconuts > 0:
			body.global_position = palm.global_position + Vector2(0.0, 6.0)
			break
	hud.prompt.tick(0.1)
	assert_true(hud.prompt.offers_press(), "the prompt offers the palm")


# --- The page with the keys -----------------------------------------------------------------------

func test_solo_a_press_on_something_leaves_the_promise_on_show() -> void:
	_run()
	var promise: String = card.header_shown()
	card._process(LibretaCard.DISMISS_AFTER_S + 0.1)
	_stand_by_a_palm()
	_tap(KEY_E)
	assert_eq(card.header_shown(), promise, "the press was for the palm")
	_stand_clear()
	_tap(KEY_E)
	assert_eq(card.header_shown(), "Cómo se juega", "with nothing else to do it turns the page")


func test_solo_a_press_that_puts_a_note_away_leaves_the_page() -> void:
	_run()
	var promise: String = card.header_shown()
	card._process(LibretaCard.DISMISS_AFTER_S + 0.1)
	_stand_clear()
	var read := shell.session.get_node(SandbarIsland.SIGN_NAME % 0) as IslandSign
	hud.sign_note.open(read)
	assert_true(hud.list_open, "the note has the press")
	_tap(KEY_E)
	assert_false(hud.sign_note.is_open(), "E closed the note")
	assert_eq(card.header_shown(), promise, "and nothing else")


func test_solo_the_page_with_the_keys_stays_its_whole_time_and_waits_under_a_note() -> void:
	_run()
	card.dismiss()
	assert_eq(card.header_shown(), "Cómo se juega")
	assert_string_contains(card.text_shown(), "Espacio: pegar.", "the key that hits is on it")
	var reading_s: float = Libreta.reading_time(card.text_shown())
	card._process(LibretaCard.DISMISS_AFTER_S + 0.1)
	_stand_clear()
	_tap(KEY_E)
	assert_eq(card.header_shown(), "Cómo se juega", "a press with nothing to do does not lose it either")
	hud.sign_note.open(shell.session.get_node(SandbarIsland.SIGN_NAME % 0) as IslandSign)
	card._process(reading_s * 2.0)
	assert_false(card.visible, "it waits under the note")
	hud.sign_note.close()
	card._process(0.1)
	assert_true(card.visible, "and comes back")
	card._process(reading_s - 1.0)
	assert_true(card.is_showing(), "with all its time")
	card._process(1.0)
	assert_false(card.is_showing(), "then it goes")


# --- The key that hits ----------------------------------------------------------------------------

func test_solo_a_weapon_in_hand_names_the_key_that_hits() -> void:
	_run()
	var strip := hud.strip
	for id: StringName in [&"machete", &"coco"]:
		body.inventory.add(id, 1)
	strip.select(_slot_of(&"machete"))
	strip.refresh()
	strip._process(FRAME_S)
	assert_eq(strip.item_line.text, "Machete · [Espacio] Pegar · [G] Soltar")
	var routes := shell.session.get_node("Routes") as IslandRoutes
	routes.departed[1] = &"raft"
	strip._process(FRAME_S)
	assert_true(strip.at_sea())
	assert_false(strip.item_line.text.contains("Pegar"), "at sea nobody swings: %s" % strip.item_line.text)
	routes.departed.erase(1)
	strip.select(_slot_of(&"coco"))
	strip._process(FRAME_S)
	assert_false(strip.item_line.text.contains("Pegar"), "a coconut is no weapon: %s" % strip.item_line.text)


func _slot_of(id: StringName) -> int:
	for index: int in body.inventory.slots.size():
		if body.inventory.slots[index].item_id == id:
			return index
	return -1


# --- The item card --------------------------------------------------------------------------------

func _with_the_card() -> InventoryStrip:
	_run()
	body.inventory.add(&"coco", 3)
	hud.strip.select(_slot_of(&"coco"))
	hud.strip._process(FRAME_S)
	return hud.strip


func _card_press(strip: InventoryStrip, seconds: float) -> void:
	Input.action_press(CARD)
	for i: int in maxi(ceili(seconds / FRAME_S), 1):
		strip._process(FRAME_S)
	Input.action_release(CARD)
	strip._process(FRAME_S)


func test_solo_a_tap_keeps_the_card_open_until_the_next_one() -> void:
	var strip := _with_the_card()
	_card_press(strip, 0.1)
	assert_true(strip.card_shown(), "a tap is enough to read it")
	assert_eq(strip.card_hint.text, "[V] Cerrar", "and the chip says how to put it away")
	for i: int in 300:
		strip._process(FRAME_S)
	assert_true(strip.card_shown(), "it stays")
	_card_press(strip, 0.1)
	assert_false(strip.card_shown(), "the next tap closes it")
	assert_eq(strip.card_hint.text, "[V] Ficha")
	_card_press(strip, 1.0)
	assert_false(strip.card_shown(), "held, it goes as the button comes up")


func test_solo_going_on_with_something_else_puts_the_card_away() -> void:
	var strip := _with_the_card()
	var from: Vector2 = body.global_position
	_card_press(strip, 0.1)
	body.global_position = from + Vector2(8.0, 0.0)
	strip._process(FRAME_S)
	assert_true(strip.card_shown(), "half a step is nothing")
	body.global_position = from + Vector2(InventoryStrip.CARD_STEPS_PX + 1.0, 0.0)
	strip._process(FRAME_S)
	assert_false(strip.card_shown(), "walked away")
	_card_press(strip, 0.1)
	body.meters.health -= 0.5
	strip._process(FRAME_S)
	assert_true(strip.card_shown(), "thirst is no blow")
	body.meters.health -= 10.0
	strip._process(FRAME_S)
	assert_false(strip.card_shown(), "a blow is")
	_card_press(strip, 0.1)
	hud.notice.show_line("¡Los cangrejos vienen a comérselo to'!", 3.0, HudNotice.Priority.ALERT)
	strip._process(FRAME_S)
	assert_false(strip.card_shown(), "and so is an alert")
	_card_press(strip, 0.1)
	assert_true(strip.card_shown(), "which they know of by the next tap")
	Input.action_press(&"use_item")
	strip._process(FRAME_S)
	assert_false(strip.card_shown(), "a key that acts")


func test_solo_with_one_press_on_the_card_stays_as_it_did() -> void:
	var strip := _with_the_card()
	PlayerInput.one_press = true
	_card_press(strip, 1.0)
	assert_true(strip.card_shown(), "however long the press was")
	body.global_position += Vector2(100.0, 0.0)
	strip._process(FRAME_S)
	assert_true(strip.card_shown(), "and only a press closes it")
	_card_press(strip, 0.1)
	assert_false(strip.card_shown())


# --- How long ------------------------------------------------------------------------------------

func test_a_hold_of_four_seconds_or_more_says_them() -> void:
	var words: HudText = HudText.load_default()
	assert_eq(InteractPrompt.with_time(PackedStringArray(["[E] Armar", "Fogatica"]), 12.0, words, "es"), PackedStringArray(["[E] Armar", "Fogatica (12 s)"]))
	assert_eq(InteractPrompt.with_time(PackedStringArray(["[E] Pescar", ""]), 7.6, words, "en"), PackedStringArray(["[E] Pescar (8 s)", ""]), "rounded up, on the verb with nothing named")
	assert_eq(InteractPrompt.with_time(PackedStringArray(["[E] Forzar", "candado (suena)"]), 8.0, words, "es")[1], "candado (suena, 8 s)")
	assert_eq(InteractPrompt.with_time(PackedStringArray(["[E] Tumbar", "coco"]), 2.0, words, "es")[1], "coco", "a short one says nothing")


func test_solo_the_fogatica_says_its_seconds_and_a_lighter_takes_them_off() -> void:
	_run()
	body.inventory.add(&"driftwood", 5)
	body.inventory.add(&"dry_grass", 3)
	var point := body.find_child(String(GroundCraft.NODE_NAME), true, false) as GroundCraft
	assert_not_null(point)
	var from: Vector2 = body.global_position
	for step: int in 400:
		body.global_position = from + Vector2(step % 20 - 10, floorf(step / 20.0) - 10.0) * IslandLayout.TILE
		point._follow()
		hud.prompt.tick(0.1)
		if hud.prompt.target == point:
			break
	assert_eq(hud.prompt.target, point, "a clear bit of sand to light it on")
	assert_eq(hud.prompt.lines(), PackedStringArray(["[E] Armar Fogatica (12 s)"]))
	body.inventory.add(&"lighter", 1)
	hud.prompt.tick(0.1)
	assert_eq(hud.prompt.lines(), PackedStringArray(["[E] Armar Fogatica"]), "a second is not worth saying")


func test_solo_the_list_says_how_long_the_work_takes_these_hands() -> void:
	_run()
	var twist := GameState.content.get_entry(&"recipes", &"rope_twist") as RecipeData
	hud.craft_list.body = body
	var said := func() -> PackedStringArray:
		var rows := PackedStringArray()
		for line: Array in hud.craft_list._detail_lines(twist):
			rows.append(line[0])
		return rows
	assert_eq(body.crafter.seconds_now(twist), body.crafter.recipe_time(twist))
	assert_true(said.call().has("Toma %d s" % ceili(body.crafter.recipe_time(twist))), "%s" % said.call())
	body.meters.energy = 0.0
	assert_true(said.call().has("Toma %d s" % ceili(body.crafter.recipe_time(twist) / twist.exhausted_work_factor)), "worn out, it says so: %s" % said.call())
	var site := GameState.content.get_entry(&"recipes", &"fire") as RecipeData
	for line: Array in hud.craft_list._detail_lines(site):
		assert_false((line[0] as String).begins_with("Toma"), "a build has its own bar")


# --- Visions -------------------------------------------------------------------------------------

func test_solo_sunstroke_says_what_the_visions_do() -> void:
	_run()
	await wait_process_frames(2)
	body.meters.morale = 100.0
	hud.notice.clear()
	body.meters.force_vision()
	await wait_process_frames(3)
	assert_eq(hud.notice.shown_text(), "'Tás viendo visiones: no to' lo que ves 'tá ahí.")
