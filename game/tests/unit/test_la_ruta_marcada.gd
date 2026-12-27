extends GutTest
## la-ruta-marcada (ui-shell "The route's forks"): the libreta page's route lists each fork this peer
## knows under its stop's miles, by short names in deal order; the island stood on and the next stop's
## heading in ink, the rest faded; the stops a lookout showed this player stay for the run (the
## libreta's `seen_to`); a stop that is not a fork shows its miles alone; the names fit the column in
## both languages. The pure rules on the shipped journey, every case with exactly 1 player, offline;
## through the shell in test_la_ruta_marcada_solo.gd, host and clients in test_la_ruta_marcada_net.gd.

const PAGE_SCENE: PackedScene = preload("res://scenes/shell/libreta_page.tscn")
const RUN_SEED: int = 3
const SHORT: Dictionary = {
	&"reef_traps": ["Arrecife", "Reef"],
	&"mangrove_maze": ["Manglar", "Mangroves"],
	&"lighthouse_caridad": ["Faro", "Lighthouse"],
	&"rock_colony": ["Piedra", "Rock"],
	&"storm_family": ["Tormenta", "Storm"],
	&"wreck_freighter": ["Naufragio", "Wreck"],
	&"final_sandbar": ["Banco", "Sandbar"],
}


func before_each() -> void:
	NetManager.start_solo()


func after_each() -> void:
	Journey.use(null)
	NetManager.leave()


func _page() -> LibretaPage:
	var page := PAGE_SCENE.instantiate() as LibretaPage
	add_child_autofree(page)
	return page


# A libreta of `seed_value` that reached island `upto`.
static func _book(upto: int, seed_value: int = RUN_SEED) -> Libreta:
	var book := Libreta.open(seed_value, 0)
	for index: int in range(2, upto + 1):
		book.write_arrival(index, index, {})
	return book


# The island stood on at each stop up to `upto` of `seed_value`'s run: each stop's first offer, or
# `took` where it names one.
static func _path(upto: int, took: Dictionary = {}, seed_value: int = RUN_SEED) -> Dictionary:
	var stops: Dictionary = {}
	for index: int in range(1, upto + 1):
		stops[index] = took.get(index, Journey.offers(index, seed_value)[0])
	return stops


# The names `page` lists at `stop`, and which are in ink.
static func _names(page: LibretaPage, stop: int) -> Array:
	var names: Array = []
	for entry: Dictionary in page.fork_names(stop):
		names.append([entry["name"], entry["inked"]])
	return names


static func _short(id: StringName, english: bool = false) -> String:
	return SHORT[id][1 if english else 0]


func test_the_fork_chains_carry_short_names_and_a_chain_without_one_shows_its_name() -> void:
	for id: StringName in SHORT:
		var chain := GameState.content.get_entry(&"chains", id) as ChainData
		assert_not_null(chain, String(id))
		if chain == null:
			continue
		assert_eq(chain.short_name("es"), SHORT[id][0], "%s in Spanish" % id)
		assert_eq(chain.short_name("en"), SHORT[id][1], "%s in English" % id)
	var bare := ChainData.new()
	bare.name_es = "El cayo de prueba"
	bare.name_en = "The test key"
	assert_eq(bare.short_name("es"), "El cayo de prueba", "no short name: the name")
	assert_eq(bare.short_name("en"), "The test key")
	bare.short_name_es = "Prueba"
	assert_eq(bare.short_name("en"), "Prueba", "no English short name: the Spanish one")


func test_the_next_fork_lists_its_islands_and_its_heading_is_in_ink() -> void:
	var page := _page()
	var four: Array[StringName] = Journey.offers(4, RUN_SEED)
	assert_eq(four.size(), 2, "island 4 deals two")
	page.show_state(_book(3), 3, -1.0, "es", _path(3))
	await wait_process_frames(2)
	assert_eq(_names(page, 4), [[_short(four[0]), true], [_short(four[1]), false]], "the first offer is the heading while nobody turns it")
	assert_eq(_names(page, 5), [], "a stop past the next is not known yet")
	assert_eq(_names(page, 6), [], "nor the last")
	var three: Array[StringName] = Journey.offers(3, RUN_SEED)
	assert_eq(_names(page, 3), [[_short(three[0]), true], [_short(three[1]), false]], "the island it stands on, in ink")
	assert_eq(_names(page, 1), [], "the sandbar is no fork")
	assert_eq(_names(page, 2), [], "nor the coast cay")
	# A turned heading moves the ink.
	page.show_state(_book(3), 3, -1.0, "es", _path(3), four[1])
	assert_eq(_names(page, 4), [[_short(four[0]), false], [_short(four[1]), true]], "the turned heading")
	assert_eq(page.fork_names(4).map(func(entry: Dictionary) -> String: return entry["mark"]), ["·", "✓"], "a tick on it: how dark each is does not say it alone (sin-fiarse-del-color)")
	# One name a line under the stop's miles, top to bottom in deal order.
	var marks: Array[Dictionary] = page.stop_marks()
	var ys: Array[float] = []
	for label: Label in page.fork_labels_at(4):
		ys.append(label.position.y)
	assert_eq(ys.size(), 2)
	if ys.size() == 2:
		assert_almost_eq(ys[0], float(marks[3]["y"]) + page.line_px / 2.0, 1.0, "the first name one line under island 4's miles")
		assert_almost_eq(ys[1] - ys[0], page.line_px, 0.5, "the second under it")


func test_a_passed_fork_inks_the_island_taken() -> void:
	var page := _page()
	var four: Array[StringName] = Journey.offers(4, RUN_SEED)
	page.show_state(_book(5), 5, -1.0, "es", _path(5, {4: four[1]}))
	assert_eq(_names(page, 4), [[_short(four[0]), false], [_short(four[1]), true]], "the road not taken stays, faded")
	# Off the journey (a fixture, a dev scene) an island that is not one of the stop's offers inks none.
	page.show_state(_book(5), 5, -1.0, "es", _path(5, {4: &"secret_cay"}))
	assert_eq(_names(page, 4), [[_short(four[0]), false], [_short(four[1]), false]])


func test_what_a_lookout_showed_is_marked_faded_and_kept() -> void:
	var page := _page()
	var book := _book(4)
	page.show_state(book, 4, -1.0, "es", _path(4))
	var five: Array[StringName] = Journey.offers(5, RUN_SEED)
	assert_eq(_names(page, 5), [[_short(five[0]), true], [_short(five[1]), false]], "island 5 is the next stop")
	# From island 2 only the next stop is known, until a lookout shows the rest.
	page.show_state(book, 2, -1.0, "es", _path(2))
	assert_eq(_names(page, 4), [], "island 4 not known from island 2")
	book.see_ahead(Journey.island_count())
	page.show_state(book, 2, -1.0, "es", _path(2))
	var four: Array[StringName] = Journey.offers(4, RUN_SEED)
	assert_eq(_names(page, 4), [[_short(four[0]), false], [_short(four[1]), false]], "shown from the top: faded, no heading that far")
	assert_eq(_names(page, 5), [[_short(five[0]), false], [_short(five[1]), false]])
	assert_eq(_names(page, 6), [], "the final bar is no fork")
	book.see_ahead(3)
	assert_eq(book.seen_to, Journey.island_count(), "what was seen is kept: it only rises")


func test_how_far_a_lookout_shows() -> void:
	var count: int = Journey.island_count()
	assert_eq(LibretaKeeper.seen_from(PoiData.Vantage.ALL_CHAIN_ISLANDS, 4), count, "the lighthouse shows every stop left")
	assert_eq(LibretaKeeper.seen_from(PoiData.Vantage.NEXT_ISLAND, 2), 3, "a lesser top, the next stop")
	assert_eq(LibretaKeeper.seen_from(PoiData.Vantage.NONE, 2), 2, "no vantage, nothing")
	assert_eq(LibretaKeeper.seen_from(PoiData.Vantage.NEXT_ISLAND, count), count, "nothing past the last island")
	assert_eq(LibretaKeeper.seen_from(PoiData.Vantage.ALL_CHAIN_ISLANDS, count), count)


func test_a_journey_that_is_a_line_marks_no_fork() -> void:
	var line := (load(Journey.PATH) as JourneyData).duplicate() as JourneyData
	line.stops = [] as Array[JourneyStopData]
	Journey.use(line)
	var page := _page()
	var book := _book(3)
	book.see_ahead(Journey.island_count())
	page.show_state(book, 3, -1.0, "es", _path(3))
	assert_true(page.fork_marks().is_empty(), "no fork")
	assert_true(page.fork_labels().is_empty(), "and no names")
	assert_eq(page.stop_marks().size(), Journey.island_count(), "the miles as before")


func test_english() -> void:
	var page := _page()
	var four: Array[StringName] = Journey.offers(4, RUN_SEED)
	page.show_state(_book(3), 3, -1.0, "en", _path(3))
	assert_eq(_names(page, 4), [[_short(four[0], true), true], [_short(four[1], true), false]])


func test_every_fork_fits_the_route_in_both_languages() -> void:
	var page := _page()
	for seed_value: int in range(1, 41):
		for locale: String in ["es", "en"]:
			var book := _book(2, seed_value)
			book.see_ahead(Journey.island_count())
			page.show_state(book, 2, -1.0, locale, _path(2, {}, seed_value))
			await wait_process_frames(1)
			var marks: Array[Dictionary] = page.stop_marks()
			assert_eq(page.fork_marks().size(), 3, "seed %d: forks at islands 3, 4 and 5" % seed_value)
			for fork: Dictionary in page.fork_marks():
				var stop: int = fork["index"]
				# The names stay clear of the stop below them (Cuba is at the bottom).
				var below: float = float(marks[stop - 2]["y"]) - page.line_px / 2.0
				var bottom: float = float(fork["y"]) + page.line_px / 2.0 + page.line_px * (fork["options"] as Array).size()
				assert_lte(bottom, below, "seed %d %s: island %d's names clear of the stop below" % [seed_value, locale, stop])
			for label: Label in page.fork_labels():
				assert_true(page.track_rect().encloses(label.get_global_rect()), "seed %d %s: '%s' inside the route: %s in %s" % [seed_value, locale, label.text, label.get_global_rect(), page.track_rect()])
				assert_lte(label.get_minimum_size().x, label.size.x, "'%s' fits its label" % label.text)
