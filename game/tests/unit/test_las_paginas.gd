extends GutTest
## ui-shell "Pages like paper" (openspec change las-paginas): the libreta as a notebook, the map as a chart, the
## credits, and scroll bars that can be seen. Every case has exactly 1 player, offline.

const LIBRETA: PackedScene = preload("res://scenes/shell/libreta_page.tscn")
const MAP: PackedScene = preload("res://scenes/shell/map_page.tscn")
const CREDITS: PackedScene = preload("res://scenes/shell/credits_screen.tscn")

var tuning: MapTuning = MapTuning.standard()


func after_each() -> void:
	Letra.size = Letra.Size.NORMAL
	Habla.set_locale("es")


func _libreta(upto: int = 3, sea_progress: float = -1.0) -> LibretaPage:
	var page := LIBRETA.instantiate() as LibretaPage
	add_child_autofree(page)
	var book := Libreta.open(3, 0)
	for index: int in range(2, upto + 1):
		book.write_arrival(index, index, {})
	page.way_out = PackedStringArray(["La balsa: 0/6 Madera de la costa, 0/2 Cámara, 0/3 Soga."])
	page.show_state(book, upto, sea_progress)
	return page


func _head_of(page: LibretaPage, shown: String) -> Label:
	for label: Label in page.scroll.find_children("*", "Label", true, false):
		if label.text == shown:
			return label
	return null


func test_the_writing_keeps_to_the_left_page_and_the_route_to_the_right_one() -> void:
	var page := _libreta()
	await wait_process_frames(2)
	var wire: float = 320.0
	assert_lte(page.scroll.get_global_rect().end.x, wire - 10.0, "clear of the wire")
	assert_gte(page.track_rect().position.x, wire + 10.0)
	assert_true((page.get_node(^"Book") as Control).get_global_rect().encloses(page.page_rect()), "inside its cover")


func test_headings_stand_out_from_what_they_head() -> void:
	var page := _libreta()
	await wait_process_frames(2)
	var section := _head_of(page, page.text.line(&"way_out_title", "es"))
	var day := _head_of(page, "Día 3 · Milla 20")
	assert_not_null(section)
	assert_not_null(day)
	for head: Label in [section, day]:
		assert_eq(head.theme_type_variation, LibretaPage.HEAD_VARIATION)
		assert_ne(head.get_theme_color(&"font_color"), LibretaPage.INK, "in another ink")
	assert_gt(section.size.y, day.size.y, "a section's has room for its line")


## The cue, and the bar beside the writing, are there while more of it lies below and gone at its end.
func test_more_below_is_said() -> void:
	var page := _libreta(6)
	page.make_here = PackedStringArray(["· Fogatica: 0/2 Madera de la costa, 0/1 Yesca."])
	var asked := PackedStringArray()
	for i: int in 24:
		asked.append("Tomás quiere un café, y van %d." % i)
	page.asked = asked
	page.show_state(Libreta.open(3, 0), 5, -1.0)
	await wait_process_frames(3)
	assert_true(page.more.visible)
	assert_eq(page.more.text, "▼ Más abajo")
	var bar: VScrollBar = page.scroll.get_v_scroll_bar()
	assert_true(bar.visible)
	assert_gte(bar.size.x, 6.0, "a bar that can be seen")
	page.scroll.scroll_vertical = 100000
	await wait_process_frames(2)
	assert_false(page.more.visible)
	page.asked = PackedStringArray()
	page.make_here = PackedStringArray()
	page.show_state(Libreta.open(3, 0), 1, -1.0)
	await wait_process_frames(3)
	assert_false(page.more.visible, "a page that fits has no cue")


func test_the_raft_is_where_the_party_is() -> void:
	var ashore := _libreta(3)
	await wait_process_frames(2)
	assert_eq(ashore.party_rect().size, ashore.raft.get_size())
	var at_stop: float = ashore.party_rect().get_center().y
	assert_almost_eq(at_stop, ashore.mile_y(20.0) + 0.5, 0.01)
	var at_sea := _libreta(3, 0.4)
	await wait_process_frames(2)
	assert_lt(at_sea.party_rect().get_center().y, at_stop, "further up, toward land")
	for picture: Texture2D in [ashore.isle, ashore.raft, ashore.cuba, ashore.land]:
		assert_not_null(picture)


func test_large_text_reaches_the_writing_and_stays_on_its_page() -> void:
	Letra.size = Letra.Size.LARGE
	var page := _libreta()
	await wait_process_frames(2)
	for label: Label in page.scroll.find_children("*", "Label", true, false):
		assert_eq(label.get_theme_font(&"font"), Letra.font(), label.text)
		assert_lte(label.get_global_rect().end.x, page.scroll.get_global_rect().end.x + 0.5, label.text)


func test_every_landmark_has_a_picture_of_its_own() -> void:
	var seen: Array[PackedByteArray] = []
	for kind: StringName in MapPage.LEGEND:
		var art: Texture2D = tuning.mark_art.get(kind)
		assert_not_null(art, "%s has a picture" % kind)
		if art == null:
			continue
		var pixels: PackedByteArray = art.get_image().get_data()
		assert_false(seen.has(pixels), "%s looks like another" % kind)
		seen.append(pixels)


func test_a_house_of_many_cells_is_marked_once() -> void:
	var house: Array[Vector2i] = [Vector2i(4, 4), Vector2i(5, 4), Vector2i(4, 5), Vector2i(5, 5), Vector2i(20, 9)]
	var places: Array[Vector2] = MapPage.places_of(house)
	assert_eq(places.size(), 2)
	assert_true(places.has(Vector2(4.5, 4.5)) and places.has(Vector2(20.0, 9.0)))
	assert_eq(MapPage.places_of([] as Array[Vector2i]).size(), 0)


## The widest and the tallest island keep inside the chart's frame.
func test_the_island_keeps_inside_the_frame() -> void:
	for id: String in ["sandbar", "coast_cay"]:
		var data := load("res://resources/islands/%s.tres" % id) as IslandLayoutData
		var page := MAP.instantiate() as MapPage
		add_child_autofree(page)
		var keeper := MapKeeper.new()
		add_child_autofree(keeper)
		keeper.use(IslandLayout.build(data), data)
		keeper.chart()
		page.keeper = keeper
		page.follow()
		await wait_process_frames(2)
		var px: int = page.cell_px()
		var drawn := Rect2(page.chart_origin(px), Vector2(keeper.layout.size) * px)
		var chart := page.get_node(^"%Chart") as Control
		assert_true(Rect2(Vector2.ZERO, chart.size).grow(-MapPage.FRAME_PX).encloses(drawn), "%s: %s in %s" % [id, drawn, chart.size])


func test_the_credits_read_in_groups() -> void:
	for locale: String in ["es", "en"]:
		Habla.set_locale(locale)
		var screen := CREDITS.instantiate() as CreditsScreen
		add_child_autofree(screen)
		screen.show_credits(load("res://assets/art/credits.tres") as ArtCredits)
		await wait_process_frames(3)
		for heading: Label in screen._headings:
			assert_eq(heading.theme_type_variation, &"CreditsHead")
		assert_eq(screen.more.visible, screen.list_height() > screen.scroll.size.y, "%s: it says so when more lies below" % locale)
