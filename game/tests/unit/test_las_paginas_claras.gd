extends GutTest
## las-paginas-claras: the Recuerdos page points at what is new, its closed rows can be read, a boost says what
## it lacks or gives back, and a list longer than its frame shows a scroll bar. With exactly 1 player, offline.

const PAGE_SCENE: PackedScene = preload("res://scenes/shell/recuerdos_screen.tscn")
const TITLE_SCENE: PackedScene = preload("res://scenes/shell/title_screen.tscn")
const SUMMARY_SCENE: PackedScene = preload("res://scenes/shell/summary_screen.tscn")
const SOLO_ENDING: String = "ending_solo"
## What WCAG asks of small text.
const READABLE: float = 4.5

var perfil_path: String = UserTmp.path("test_las_paginas_claras.cfg")


func before_each() -> void:
	_forget()


func after_each() -> void:
	Habla.set_locale("es")
	_forget()


func _forget() -> void:
	if FileAccess.file_exists(perfil_path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(perfil_path))


# A profile whose last run opened the medal, over a photo opened runs ago.
func _won_the_medal() -> Perfil:
	var perfil := Perfil.load_from(perfil_path)
	perfil.runs = 4
	perfil.keepsakes = PackedStringArray(["foto_familia"])
	perfil.add_count(Perfil.STOOD_UP_COUNT, 1)
	assert_eq(Recuerdos.newly_unlocked(perfil), [&"medalla_caridad"] as Array[StringName])
	return perfil


func _page(perfil: Perfil) -> RecuerdosScreen:
	var page := PAGE_SCENE.instantiate() as RecuerdosScreen
	add_child_autofree(page)
	page.show_profile(perfil)
	return page


func _badged(shown: Array[Button], ids: Array[StringName]) -> Array[StringName]:
	var found: Array[StringName] = []
	for i: int in shown.size():
		if NewBadge.is_on(shown[i]):
			found.append(ids[i])
	return found


func test_solo_the_page_opens_on_what_the_last_run_won() -> void:
	_won_the_medal()
	var page := _page(Perfil.load_from(perfil_path))
	assert_eq(_badged(page.buttons(), page.ids), [&"medalla_caridad"] as Array[StringName], "saved with the profile")
	assert_true(page.buttons()[page.ids.find(&"medalla_caridad")].has_focus())
	assert_string_contains(page.effect.text, Habla.field(Recuerdos.data(&"medalla_caridad"), "effect"))
	assert_true(Perfil.load_from(perfil_path).unseen.is_empty(), "it has been looked at")
	var again := _page(Perfil.load_from(perfil_path))
	assert_eq(_badged(again.buttons(), again.ids), [] as Array[StringName])
	assert_true(again.buttons()[again.ids.find(&"foto_familia")].has_focus(), "then on the first one that can come")


func test_solo_a_new_ending_waits_behind_its_own_button() -> void:
	var perfil := Perfil.load_from(perfil_path)
	perfil.runs = 1
	assert_true(perfil.keep_ending(SOLO_ENDING))
	var page := _page(perfil)
	assert_true(NewBadge.is_on(page.turn_button), "the badge says where")
	assert_eq(perfil.unseen, PackedStringArray([SOLO_ENDING]), "this side does not show it")
	page.turn_page(true)
	assert_eq(_badged(page.ending_buttons(), page.ending_ids), [StringName(SOLO_ENDING)] as Array[StringName])
	assert_true(page.ending_buttons()[page.ending_ids.find(StringName(SOLO_ENDING))].has_focus())
	assert_false(NewBadge.is_on(page.turn_button))
	assert_true(Perfil.load_from(perfil_path).unseen.is_empty())
	page.turn_page(false)
	page.turn_page(true)
	assert_true(page.ending_buttons()[page.ending_ids.find(StringName(SOLO_ENDING))].has_focus(), "marked while the page is open")


func test_solo_with_nothing_read_the_endings_open_on_the_first() -> void:
	var page := _page(Perfil.load_from(perfil_path))
	assert_true(page.buttons()[0].has_focus())
	page.turn_page(true)
	assert_true(page.ending_buttons()[0].has_focus())
	assert_false(NewBadge.is_on(page.turn_button))


func test_the_title_says_something_waits_in_recuerdos() -> void:
	var title := TITLE_SCENE.instantiate() as TitleScreen
	add_child_autofree(title)
	var recuerdos := title.get_node(^"Menu/Recuerdos") as Button
	title.show_goal(_won_the_medal())
	assert_true(NewBadge.is_on(recuerdos))
	var perfil := Perfil.load_from(perfil_path)
	perfil.look_at([&"medalla_caridad"])
	title.show_goal(perfil)
	assert_false(NewBadge.is_on(recuerdos))


func test_two_windows_what_one_looked_at_the_other_need_not() -> void:
	_won_the_medal()
	var here := Perfil.load_from(perfil_path)
	var there := Perfil.load_from(perfil_path)
	there.look_at([&"medalla_caridad"])
	assert_true(here.keep_ending(SOLO_ENDING))
	assert_eq(Perfil.load_from(perfil_path).unseen, PackedStringArray([SOLO_ENDING]))


func test_solo_a_boost_says_what_it_lacks_and_what_it_gives_back() -> void:
	var tuning := Puntos.tuning()
	var boost: StringName = &"soga"
	var cost: int = tuning.cost[boost]
	var perfil := Perfil.load_from(perfil_path)
	perfil.puntos = cost - 1
	var page := _page(perfil)
	var at: int = tuning.boosts.find(boost)
	var buy: Button = page.boost_buttons()[at]
	var back := buy.get_parent().get_child(1) as Button
	buy.grab_focus()
	assert_eq(page.hint.text, "Cuesta %d puntos. Te falta uno." % cost)
	assert_eq(buy.theme_type_variation, RecuerdosScreen.LOCKED_LOOK)
	assert_true(back.disabled, "nothing to give back")
	assert_eq(back.focus_mode, Control.FOCUS_NONE)
	perfil.puntos = 0
	page.describe_boost(boost)
	assert_eq(page.hint.text, "Cuesta %d puntos. Te faltan %d." % [cost, cost])
	perfil.puntos = cost
	perfil.save()
	page.describe_boost(boost)
	assert_string_contains(page.hint.text, "Lo que compras se queda")
	buy.pressed.emit()
	assert_eq(page.hint.text, "Ya es tuyo. Con − te devuelven %d puntos." % cost)
	assert_eq(String(buy.theme_type_variation), "")
	back.grab_focus()
	back.pressed.emit()
	assert_eq(perfil.puntos, cost)
	assert_true(back.disabled)
	assert_true(buy.has_focus(), "the focus is never left on a dead button")


func test_solo_with_every_boost_bought_the_points_say_so() -> void:
	var perfil := Perfil.load_from(perfil_path)
	# One short of a full bank, which says so instead (cada-cosa-su-nombre).
	perfil.puntos = 11
	for boost: StringName in Puntos.tuning().boosts:
		perfil.boost_ranks[String(boost)] = Puntos.tuning().max_rank[boost]
	assert_eq(_page(perfil).points.text, "Puntos: 11. Gástalos en la balsa.")
	for ware: RaftWare in LaBalsa.wares().all():
		perfil.raft_wares.append(String(ware.id))
	assert_eq(_page(perfil).points.text, "Puntos: 11. Ya lo compraste todo.")
	perfil.boost_ranks.erase("soga")
	assert_eq(_page(perfil).points.text, "Puntos: 11")


func test_a_closed_row_can_be_read() -> void:
	var page := _page(Perfil.load_from(perfil_path))
	var closed: Button = page.buttons()[0]
	assert_eq(closed.theme_type_variation, RecuerdosScreen.LOCKED_LOOK)
	var row := closed.get_theme_stylebox(&"normal") as StyleBoxTexture
	var paper: Color = (page.get_node(^"Panel") as PanelContainer).get_theme_stylebox(&"panel").texture.get_image().get_pixel(5, 5)
	var plate: Color = row.texture.get_image().get_pixel(5, 5)
	var behind: Color = paper.lerp(plate, row.modulate_color.a)
	for ink: StringName in [&"font_color", &"font_focus_color", &"font_hover_color"]:
		assert_gt(_contrast(closed.get_theme_color(ink), behind), READABLE, ink)


func test_a_list_longer_than_its_frame_shows_a_bar() -> void:
	var made := RunSummary.new()
	made.islands_reached = 2
	for i: int in 12:
		made.entries.append({"name": "Yuni", "dead": true, "cause": &"thirst", "cause_label": "sed", "line": "Aquí la única que no hizo cola fue la sed.", "line_id": "x", "peer": 1})
	var summary := SUMMARY_SCENE.instantiate() as SummaryScreen
	add_child_autofree(summary)
	summary.perfil = Perfil.load_from(perfil_path)
	summary.show_summary(made, "Otra vez", 1)
	await wait_process_frames(3)
	var bar: VScrollBar = (summary.find_children("*", "ScrollContainer", true, false)[0] as ScrollContainer).get_v_scroll_bar()
	assert_true(bar.visible)
	assert_gte(bar.size.x, 6.0, "wide enough to see")


# The WCAG contrast of two colours.
func _contrast(one: Color, other: Color) -> float:
	var light: float = maxf(_luminance(one), _luminance(other))
	var dark: float = minf(_luminance(one), _luminance(other))
	return (light + 0.05) / (dark + 0.05)


func _luminance(of: Color) -> float:
	var linear: Color = of.srgb_to_linear()
	return 0.2126 * linear.r + 0.7152 * linear.g + 0.0722 * linear.b
