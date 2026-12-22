extends GutTest
## comodidad: text size, screen shake, flashes and holding to break free, kept with the other settings
## and read at once. 1 player throughout: each option shapes this install's screen or its own intents.

const PLAYER: PackedScene = preload("res://scenes/player/player.tscn")
const COMFORT: PackedScene = preload("res://scenes/shell/comfort_screen.tscn")
const LONG: String = "Aquí descansa la balsa de los que salieron de noche y no llegaron: si pasas, deja una vela y sigue pa'l norte sin mirar atrás."

var settings_path: String = UserTmp.path("test_comodidad_settings.cfg")


func after_each() -> void:
	Letra.size = Letra.Size.NORMAL
	HurtCues.reduce_flashes = false
	HurtCues.shake_share = 1.0
	PlayerInput.hold_to_break_free = false
	Input.action_release(&"interact")
	if FileAccess.file_exists(settings_path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(settings_path))


func test_the_window_saves_each_choice_at_once() -> void:
	var screen := COMFORT.instantiate() as ComfortScreen
	add_child_autofree(screen)
	screen.ask(GameSettings.new(settings_path))
	watch_signals(screen)
	screen.size_picker.item_selected.emit(1)
	screen.shake_picker.item_selected.emit(1)
	screen.reduce_flashes_box.button_pressed = true
	screen.hold_box.button_pressed = true
	assert_signal_emit_count(screen, "changed", 4)
	var kept := GameSettings.load_from(settings_path)
	assert_eq(kept.text_size, Letra.Size.LARGE)
	assert_eq(kept.screen_shake, GameSettings.Shake.SOFT)
	assert_true(kept.reduce_flashes)
	assert_true(kept.hold_to_break_free)


func test_a_file_from_before_keeps_the_shake_off_with_the_flashes() -> void:
	var config := ConfigFile.new()
	config.set_value("display", "reduce_flashes", true)
	config.save(settings_path)
	assert_eq(GameSettings.load_from(settings_path).screen_shake, GameSettings.Shake.NONE)
	config.set_value("display", "screen_shake", 9)
	config.set_value("text", "size", "grande")
	config.set_value("play", "hold_to_break_free", 1)
	config.save(settings_path)
	var broken := GameSettings.load_from(settings_path)
	assert_eq(broken.screen_shake, GameSettings.Shake.FULL)
	assert_eq(broken.text_size, Letra.Size.NORMAL)
	assert_false(broken.hold_to_break_free)


func test_large_text_is_taller_and_breaks_where_the_small_one_does() -> void:
	var label := Label.new()
	add_child_autofree(label)
	Letra.size = Letra.Size.LARGE
	Letra.dress(label)
	assert_eq(label.get_theme_font_size(&"font_size"), Letra.LARGE_FONT_PX)
	assert_between(Letra.width_px(LONG) / HudStyle.text_px(LONG), 1.2, 1.8, "half as wide again")
	for row: String in Letra.wrap(LONG, 400.0):
		assert_lte(Letra.width_px(row), 400.0)
	assert_eq(" ".join(Letra.wrap(LONG, 400.0)), LONG, "no word lost")
	Letra.size = Letra.Size.NORMAL
	Letra.dress(label)
	assert_false(label.has_theme_font_override(&"font"), "back to its theme's")


func test_every_line_of_talk_fits_its_card_in_large_text() -> void:
	Letra.size = Letra.Size.LARGE
	var most: int = NpcTalkPanel.MAX_LINES + ScenePanel.EXTRA_LARGE_LINES
	var read: int = 0
	for file: String in ResourceLoader.list_directory("res://resources/dialogue"):
		var talk: Resource = load("res://resources/dialogue/" + file)
		for line: String in _texts_of(talk):
			read += 1
			assert_lte(ScenePanel.wrap_count(line), ScenePanel.MAX_LINES + ScenePanel.EXTRA_LARGE_LINES, line)
	assert_gt(read, 100)
	assert_lt(NpcTalkPanel.BOTTOM - Letra.ROW_PX[Letra.Size.LARGE] * (most + 2) - 8.0, 200.0)


# Every Spanish and English line of a dialogue resource, however deep.
func _texts_of(resource: Resource, seen: Dictionary = {}) -> PackedStringArray:
	var out: PackedStringArray = []
	if resource == null or seen.has(resource):
		return out
	seen[resource] = true
	if resource is DialogueLineData:
		out.append((resource as DialogueLineData).text_es)
		out.append((resource as DialogueLineData).text_en)
	for property: Dictionary in resource.get_property_list():
		if not int(property["usage"]) & PROPERTY_USAGE_STORAGE:
			continue
		var value: Variant = resource.get(property["name"])
		if value is Resource and not value is Script:
			out.append_array(_texts_of(value as Resource, seen))
		elif value is Array:
			for item: Variant in value:
				if item is Resource:
					out.append_array(_texts_of(item as Resource, seen))
	return out


func test_the_libreta_card_grows_with_its_text() -> void:
	var card := (load("res://scenes/ui/libreta_card.tscn") as PackedScene).instantiate() as LibretaCard
	add_child_autofree(card)
	card.show_page("Día 2 · Milla 20", LONG)
	var small: Rect2 = card.card_rect()
	card.clear()
	Letra.size = Letra.Size.LARGE
	card.show_page("Día 2 · Milla 20", LONG)
	var large: Rect2 = card.card_rect()
	assert_gt(large.size.y, small.size.y)
	assert_almost_eq(large.get_center().x, small.get_center().x, 1.0, "about the same middle")
	assert_true(large.encloses(card.text_label.get_global_rect().grow(-4.0)))
	card.clear()
	card.show_page("Día 2 · Milla 20", LONG, -1.0, true)
	assert_almost_eq(card.card_rect().end.y, LibretaCard.SEA_BOTTOM_Y, 0.1, "at sea it stands on its bottom edge")


func test_holding_taps_only_while_something_grips_the_player() -> void:
	var body := PLAYER.instantiate() as PlayerBody
	add_child_autofree(body)
	var input: PlayerInput = body.player_input
	Input.action_press(&"interact")
	PlayerInput.hold_to_break_free = true
	assert_eq(await _presses(input), 0, "free: a hold is a hold")
	body.gripped = true
	assert_between(await _presses(input), 3, 5, "gripped: a press or more in every second")
	PlayerInput.hold_to_break_free = false
	assert_eq(await _presses(input), 0, "off: the player taps")


# New presses in a second of intents.
func _presses(input: PlayerInput) -> int:
	var count: int = 0
	var was: bool = true
	for _tick: int in 60:
		await get_tree().physics_frame
		var held: bool = input.build_intent().interact_held
		if held and not was:
			count += 1
		was = held
	return count


func test_nothing_blinks_with_the_flashes_reduced() -> void:
	HurtCues.reduce_flashes = true
	for t: float in [0.0, 0.35, 0.7, 1.05]:
		assert_eq(CrossingCutterLook.frame_index(CrossingCutter.Phase.CHASE, t), 0, "the siren stays lit")
		assert_true(PatrolHorizon.chip_lit(t, 10.0))
	HurtCues.reduce_flashes = false
	assert_eq(CrossingCutterLook.frame_index(CrossingCutter.Phase.CHASE, 0.35), 1)


func test_a_blow_shows_its_spark_and_no_white_with_the_flashes_reduced() -> void:
	var struck := StruckThing.new()
	add_child_autofree(struck)
	var flash := HitFlash.new()
	struck.add_child(flash)
	flash._process(0.0)
	HurtCues.reduce_flashes = true
	struck.hit_serial = 1
	flash._process(0.01)
	assert_eq(struck.modulate, Color.WHITE)
	HurtCues.reduce_flashes = false
	struck.hit_serial = 2
	flash._process(0.01)
	assert_eq(struck.modulate, HitFlash.BRIGHT)
	for child: Node in get_children():
		if child is HitSpark:
			child.free()


class StruckThing:
	extends Node2D
	var hit_serial: int = 0


func test_a_bubble_is_as_tall_as_its_line_at_either_size() -> void:
	for text_size: Letra.Size in [Letra.Size.NORMAL, Letra.Size.LARGE]:
		Letra.size = text_size
		var bubble := (load("res://scenes/ui/speech_bubble.tscn") as PackedScene).instantiate() as SpeechBubble
		bubble.text = "Dos bancos y un canal por el medio... Aquí alguien se va a mojar."
		add_child_autofree(bubble)
		await wait_process_frames(2)
		# The last row needs no room under it.
		var spare: float = bubble.label.size.y - bubble.label.get_line_count() * Letra.row_px() + bubble.label.get_theme_constant(&"line_spacing")
		assert_between(spare, 0.0, Letra.row_px() - 1.0, "whole rows, and no empty one")
