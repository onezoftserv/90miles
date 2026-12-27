extends GutTest
## lo-que-se-lee-entero (openspec/changes/lo-que-se-lee-entero): what the HUD says is read whole.
## - A long line's pages come out even: none is left with one word, and no word is lost.
## - A second loudhailer call stacked into the top windows takes the nearest clear height.
## - A companion's need shows whole beside its bars, in both languages.
## - With exactly 1 player offline, a refused rest says how long the siesta, or the night, is off.

## Words that say nothing without the one that comes after them.
const LEANING: PackedStringArray = ["the", "a", "an", "and", "or", "of", "to", "in", "on", "with", "for", "el", "la", "los", "las", "un", "una", "y", "o", "de", "del", "al", "en", "con", "pa'", "que"]
const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
const N := RestKeeper.Note

var tuning: CompanionBadgeTuning = load(CompanionBadgeTuning.STANDARD_PATH) as CompanionBadgeTuning


func after_each() -> void:
	Letra.size = Letra.Size.NORMAL
	NetManager.leave()


func _chain_lines() -> PackedStringArray:
	var lines := PackedStringArray()
	for file: String in DirAccess.get_files_at("res://resources/chains"):
		var chain: Resource = load("res://resources/chains".path_join(file)) if file.ends_with(".tres") else null
		if chain == null or not "routes" in chain:
			continue
		# quien-cae-suelta: an island's variants have routes, and hints, of their own.
		var places: Array[Resource] = [chain]
		if "variants" in chain:
			places.append_array(chain.get(&"variants"))
		for place: Resource in places:
			for row: Resource in place.get(&"routes"):
				if row != null and "hint_es" in row:
					lines.append_array([row.get(&"hint_es"), row.get(&"hint_en")])
	return lines


func test_no_page_is_left_with_a_line_s_last_word() -> void:
	var long_line: String = "Con los prismáticos y el día claro se ve el otro cayo entero: palmas, un muelle roto y alguien haciendo señas desde lo alto del tope."
	var lines := _chain_lines()
	assert_gt(lines.size(), 10, "the chains' hints were found")
	lines.append(long_line)
	var paged: int = 0
	for line: String in lines:
		var pages: PackedStringArray = RouteWords.pages_of(line)
		assert_eq(" ".join(pages), " ".join(line.split(" ", false)), "no word is lost")
		for page: String in pages:
			assert_lte(Letra.wrap(page, HudNotice.TEXT_PX).size(), HudNotice.ROWS_MAX, "it fits: %s" % page)
			if pages.size() > 1:
				paged += 1
				assert_gt(page.length(), 20, "a page worth reading: %s" % page)
	assert_gt(paged, 0, "some lines take two pages")
	assert_eq(RouteWords.pages_of("Corta."), PackedStringArray(["Corta."]))
	assert_eq(RouteWords.pages_of("").size(), 0)


# donde-se-respira: with large letters there are more pages than ends of sentences.
func test_a_page_ends_where_one_takes_a_breath() -> void:
	Letra.size = Letra.Size.LARGE
	var cuts: Dictionary[String, String] = {
		"In a channel of the mangrove lies a skiff turned on its side, and an old crocodile guards it: at dusk it goes off to hunt for a while. Bail the skiff, nail on six planks, caulk it with resin and give it an oar or a fuel drum; the parts are scattered around the cay.":
				"In a channel of the mangrove lies a skiff turned on its side, and an old crocodile guards it:",
		"The rowboat at the dock needs bailing and two oars shaped from hardwood (a shovel oar counts as one); the hardwood lies around the cay.":
				"The rowboat at the dock needs bailing and two oars shaped from hardwood (a shovel oar counts as one);",
		"El barco de pesca pasa de noche, temprano y de madrugada, por la playa de piedras. Prende candela en la orilla, o en el farallón: esa la ve seguro. Al mediodía vuelve a pasar: hazle señas.":
				"El barco de pesca pasa de noche, temprano y de madrugada, por la playa de piedras.",
	}
	for line: String in cuts:
		var pages: PackedStringArray = RouteWords.pages_of(line)
		assert_eq(pages[0], cuts[line])
		assert_eq(" ".join(pages), line, "no word is lost")
	# Of the island's hints, none stops at a word with such a place within a few glyphs of it.
	for large: bool in [false, true]:
		Letra.size = Letra.Size.LARGE if large else Letra.Size.NORMAL
		for line: String in _chain_lines():
			var pages: PackedStringArray = RouteWords.pages_of(line)
			for i: int in pages.size() - 1:
				assert_false(pages[i + 1].begins_with("("), "%s | %s" % [pages[i], pages[i + 1]])
				if ".!?;:,…)".contains(pages[i].right(1)):
					continue
				var last_words: String = pages[i].right(8)
				assert_false(last_words.contains(",") or last_words.contains(":") or last_words.contains(";"), "%s | %s" % [pages[i], pages[i + 1]])


# quien-cae-suelta: a stop near counts only when the rest still fits its pages, so a hint is written to have one that does.
func test_no_page_of_a_hint_ends_on_a_word_that_leans_on_the_next() -> void:
	var seen: int = 0
	for large: bool in [false, true]:
		Letra.size = Letra.Size.LARGE if large else Letra.Size.NORMAL
		for line: String in _chain_lines():
			var pages: PackedStringArray = RouteWords.pages_of(line)
			for i: int in pages.size() - 1:
				seen += 1
				var last: String = pages[i].get_slice(" ", pages[i].get_slice_count(" ") - 1).to_lower()
				assert_false(LEANING.has(last), "%s | %s" % [pages[i], pages[i + 1]])
	assert_gt(seen, 10)


func test_a_second_call_never_covers_the_note_on_show() -> void:
	var size := Vector2(200.0, 30.0)
	var clock := Rect2(200.0, 4.0, 240.0, 38.0)
	var note := Rect2(140.0, 46.0, 360.0, 24.0)
	var avoid: Array[Rect2] = [clock, note]
	# Both boats are off the top of the screen, as on the reef.
	var first: Rect2 = CallWindows.place(Vector2(300.0, -60.0), size, avoid, [])
	var second: Rect2 = CallWindows.place(Vector2(340.0, -40.0), size, avoid, [first])
	for rect: Rect2 in [first, second]:
		assert_false(rect.intersects(clock), "clear of the clock")
		assert_false(rect.intersects(note), "clear of the note")
	assert_false(first.intersects(second), "clear of each other")


func test_a_companion_s_need_shows_whole() -> void:
	var badges := CompanionBadges.new()
	badges.tuning = tuning
	add_child_autofree(badges)
	for locale_at: int in 2:
		for key: StringName in tuning.words:
			var need: String = tuning.words[key][locale_at]
			if need.contains("%s"):
				need = need % "0:59" if key == &"patrol_in" else need % ("sábila" if locale_at == 0 else "aloe")
			var badge := CompanionBadge.new()
			badge.tuning = tuning
			add_child_autofree(badge)
			var state := CompanionState.new()
			state.npc_id = &"papo"
			badge.show_state(state, "Papo", CompanionNeed.Kind.FLASK, need)
			assert_lte(badge.wanted_width(), CompanionBadges.MAX_WIDTH_PX, "it fits the column's most: %s" % need)
			badge.size = Vector2(badge.wanted_width(), tuning.badge_height_px)
			badge.place()
			assert_gte(badge.need_label.size.x, CompanionBadge._text_width(badge.need_label), "whole: %s" % need)


func test_a_solo_player_told_not_now_is_told_when() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	var session := SESSION_SCENE.instantiate() as CoopSession
	session.terrain = GridTerrain.new()
	session.climate = ClimateState.new()
	add_child_autofree(session)
	session.start()
	await wait_process_frames(2)
	session.body(1).player_input.enabled = false
	session.body(1).set_physics_process(false)
	var keeper := RestKeeper.new()
	keeper.name = RestKeeper.NODE_NAME
	keeper.wait_source = func() -> bool: return false
	keeper.storm_source = func() -> bool: return false
	session.add_child(keeper)
	keeper.set_physics_process(false)
	keeper.setup(session)
	session.climate.phase = DataEnums.DayPhase.DAY
	# Ten in the morning, when the clock already says "Mediodía".
	session.climate.time_of_day_s = DayClock.MIDDAY_START_S
	assert_eq(keeper.rest_for(1), N.NOT_TIME)
	assert_eq(keeper.note_text(N.NOT_TIME), "Todavía no: la siesta empieza en 2h.")
	session.climate.time_of_day_s = keeper.tuning.siesta_start_s - 11.0
	assert_eq(keeper.note_text(N.NOT_TIME), "Todavía no: la siesta empieza en 22m.")
	session.climate.time_of_day_s = 345.0
	assert_eq(keeper.rest_for(1), N.NOT_TIME)
	assert_eq(keeper.note_text(N.NOT_TIME), "Todavía no: se duerme de noche (en 3h).")
