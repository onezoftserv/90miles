extends GutTest
## la-tropa-entera (ui-shell "Spoken meter lines", "The clocks of the shore on show", "A friend is back, as the reader
## is", "A companion's death is read whole"; weather-daynight "Who speaks of the weather"; survival-meters "La cruz"),
## friends in one session and exactly 1 player, offline: what one of a party reads fits them, and two of them do not say
## the same. The raid's order is in test_en_la_mala, the news in test_se_corrio_la_bola, the bottle in
## test_botella_al_mar, a visit to a cross in test_la_cruz.

const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
const NOTICE_SCENE: PackedScene = preload("res://scenes/ui/hud_notice.tscn")
const COAST_CAY: IslandLayoutData = preload("res://resources/islands/coast_cay.tres")
const VOICES: StringName = MeterVoices.CONTENT_ID
const ME: int = CoopSession.HOST_ID
const PAPO: int = 7
const YUNI: int = 9
const FRIENDS: Array[int] = [PAPO, YUNI, 11]

var text: HudText = HudText.load_default()


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
	WeatherManager.stop()
	NetManager.leave()


func _session(friends: int = 0) -> CoopSession:
	var session := SESSION_SCENE.instantiate() as CoopSession
	add_child_autofree(session)
	session.start()
	for peer: int in FRIENDS.slice(0, friends):
		session._add_player(peer)
		session.roster[peer] = "Papo" if peer == PAPO else "Yuni"
	for peer: int in session.peer_ids():
		session.body(peer).player_input.enabled = false
	return session


func _kill(session: CoopSession, peer: int) -> void:
	var meters := session.body(peer).meters
	meters.set_block_signals(true)
	meters.dead = true
	meters.set_block_signals(false)


# --- what each says over their head --------------------------------------------------------------------------

# Four who speak of the same thing over and over, in any order and as often as they like.
func test_nobody_says_what_a_friend_has_just_said() -> void:
	var lines := DeathLines.from_catalog(GameState.content, VOICES)
	var dice := RandomNumberGenerator.new()
	dice.seed = 7
	for key: StringName in [&"heat_25_nublao", &"thirst_25", &"health_25", &"burnt", &"morale_25_lloviendo"]:
		var size: int = lines.count(key)
		assert_gte(size, 3, String(key))
		for party: int in [2, 3, 4]:
			var state: Dictionary = {}
			var last: Dictionary[int, int] = {}
			for time: int in 40:
				var slot: int = dice.randi_range(0, party - 1)
				var at: int = (VoiceTurns.turn(state, slot, VOICES, VOICES, key, GameState.content) + VoiceTurns.apart(slot, size)) % size
				if last.has(slot):
					assert_ne(at, last[slot], "%s, %d of them: not their own last words" % [key, party])
				last.erase(slot)
				if size > party:
					assert_false(last.values().has(at), "%s, %d of them: nor a friend's" % [key, party])
				last[slot] = at


func test_solo_the_lines_come_in_the_order_they_came() -> void:
	var state: Dictionary = {}
	var size: int = DeathLines.from_catalog(GameState.content, VOICES).count(&"thirst_25")
	for time: int in size + 2:
		assert_eq(VoiceTurns.turn(state, 0, VOICES, VOICES, &"thirst_25", GameState.content), time)


# Whoever joins starts at a place, and has said nothing yet: no friend steps over that.
func test_a_newcomer_s_place_is_nobody_s_last_line() -> void:
	var catalog := GameState.content
	for size_of: StringName in [&"burnt_no_shade", &"thirst_25", &"energy_50_at_sea"]:
		var state: Dictionary = {}
		for time: int in 2:
			VoiceTurns.turn(state, 0, VOICES, VOICES, size_of, catalog)
		VoiceTurns.join(state, 1, VOICES, [MeterVoices.STILL_HINT_KEY], catalog)
		assert_eq(VoiceTurns.turn(state, 0, VOICES, VOICES, size_of, catalog), 2, "%s: the third, in its order" % size_of)
		var size: int = DeathLines.from_catalog(catalog, VOICES).count(size_of)
		var said: int = (VoiceTurns.turn(state, 1, VOICES, VOICES, size_of, catalog) + VoiceTurns.apart(1, size)) % size
		assert_ne(said, 2, "and the newcomer does not say it after them")
		assert_lt(VoiceTurns.times(state, 1, VOICES, VOICES, size_of, catalog), VoiceTurns.PLACED)


# What is said a given number of times a run is counted, and a friend's words take no turn from it.
func test_a_set_said_so_many_times_a_run_is_counted_one_by_one() -> void:
	var state: Dictionary = {}
	for time: int in 3:
		for slot: int in 4:
			assert_eq(VoiceTurns.turn(state, slot, VOICES, VOICES, MeterVoices.STILL_HINT_KEY, GameState.content, true), time)
			assert_eq(VoiceTurns.times(state, slot, VOICES, VOICES, MeterVoices.STILL_HINT_KEY, GameState.content), time + 1)


# --- whoever died and looks on -------------------------------------------------------------------------------

func test_the_clocks_of_a_shore_belong_to_whoever_is_watched() -> void:
	var session := _session(1)
	var me := session.body(ME)
	var papo := session.body(PAPO)
	assert_false(session.view_off_island(ME))
	me.left_island = true
	assert_true(session.view_off_island(ME), "their own player is at sea")
	me.left_island = false
	papo.left_island = true
	session.watched = papo
	assert_false(session.view_off_island(ME), "alive, a friend at sea changes nothing")
	_kill(session, ME)
	assert_true(session.view_off_island(ME), "dead, they see the friend's sea and none of the island's clocks")
	papo.left_island = false
	assert_false(session.view_off_island(ME))


func test_whoever_died_says_no_word_of_the_weather_on_a_beach() -> void:
	var island := (preload("res://scenes/levels/sandbar_island.tscn") as PackedScene).instantiate() as SandbarIsland
	island.layout = COAST_CAY
	add_child_autofree(island)
	var session := SESSION_SCENE.instantiate() as CoopSession
	session.terrain = island.terrain
	session.climate = island.climate
	session.spawn_points = island.spawn_points(true)
	add_child_autofree(session)
	island.with_creatures = false
	island.furnish(session)
	session.start()
	var me := session.body(ME)
	me.player_input.enabled = false
	var watch := WeatherWatch.new()
	add_child_autofree(watch)
	watch.set_process(false)
	watch.bind(session, ME, null)
	var squall := GameState.content.get_entry(&"weather", &"squall") as WeatherData
	var boat := Creature.make(GameState.content.get_entry(&"creatures", &"patrol_boat") as CreatureData)
	boat.set_physics_process(false)
	session.entities.add_child(boat)
	assert_eq(watch.field_for(squall), &"guard_away_line", "with a boat about, that it stays in port")
	me.captive = true
	assert_eq(watch.field_for(squall), &"ashore_line", "a captive neither leaves nor hides")
	assert_eq(watch.field_for(GameState.content.get_entry(&"weather", &"caloron") as WeatherData), &"start_line", "the heat is theirs too")
	assert_true(watch.line_for(GameState.content.get_entry(&"weather", &"neblina") as WeatherData).is_empty(), "nobody is hidden by a fog there")
	me.captive = false
	_kill(session, ME)
	WeatherManager.sky.weather.start_weather(&"squall")
	watch.step()
	assert_eq(watch.last_line, "")


# --- crosses ---------------------------------------------------------------------------------------------------

func test_no_epitaph_comes_twice_in_a_run() -> void:
	var session := _session(3)
	var built := IslandLayout.build(COAST_CAY)
	var keeper := AnimoPlaces.furnish(session, built, COAST_CAY, 2)
	var asked: Dictionary[String, int] = {}
	session.next_way = func(stem: String, count: int) -> int:
		asked[stem] = asked.get(stem, -1) + 1
		return asked[stem] % count
	var free: Array[Vector2i] = keeper._free_cells(COAST_CAY, 4)
	var seen: Array[String] = []
	for i: int in FRIENDS.size():
		var fallen := session.body(FRIENDS[i])
		fallen.terrain = built.terrain
		fallen.global_position = IslandLayout.cell_center(free[i * 5])
		fallen.meters._die(DeathCause.THIRST)
		seen.append(keeper.crosses[i].line("es"))
	assert_eq(keeper.crosses.size(), 3)
	for epitaph: String in seen:
		assert_eq(seen.count(epitaph), 1, epitaph)
	# The next island of the run: another one still.
	var next := AnimoPlaces.furnish(session, built, COAST_CAY, 3)
	assert_false(seen.has(next.epitaph_for(0).text_es))
	for line: DialogueLineData in keeper.lines.pool(AnimoPlaces.CRUZ_VISIT):
		assert_string_contains(line.text_es, "cruz")
		assert_string_contains(line.text_en, "cross")


# --- who came back, who died -------------------------------------------------------------------------------------

func test_that_a_friend_is_back_is_said_for_how_the_reader_is_by_then() -> void:
	var hud := (preload("res://scenes/ui/run_hud.tscn") as PackedScene).instantiate() as RunHud
	var session := _session(1)
	add_child_autofree(hud)
	hud.bind(session, ME, false)
	hud.set_process(false)
	hud.notice.clear()
	session.body(ME).meters.downed = true
	hud._on_friends_back([PAPO] as Array[int])
	session.body(ME).meters.downed = false
	hud._say_returns(0.1)
	assert_eq(hud.notice.shown_text(), text.line(&"returned_friend", "es") % "Papo", "somebody got them up meanwhile")
	hud.notice.clear()
	hud._return_lines.clear()
	hud._on_friends_back([PAPO] as Array[int])
	_kill(session, ME)
	hud._return_again = false
	hud._say_returns(0.1)
	var watched: String = text.line(&"returned_friend_watched", "es") % "Papo"
	assert_eq(hud.notice.shown_text(), watched, "and nobody dead is asked for a hand")
	for locale: String in ["es", "en"]:
		assert_lte(HudNotice.rows_of(text.line(&"returned_friend_watched", locale) % "Papirriqui").size(), HudNotice.ROWS_MAX)


class LastCay:
	extends Node

	func journey_index() -> int:
		return Journey.island_count()


# On the last cay there is no water for anybody to fetch: who comes back can row.
func test_whoever_is_down_on_the_last_cay_reads_of_arms_to_row() -> void:
	var hud := (preload("res://scenes/ui/run_hud.tscn") as PackedScene).instantiate() as RunHud
	var session := _session(1)
	add_child_autofree(hud)
	hud.bind(session, ME, false)
	hud.set_process(false)
	session.body(ME).meters.downed = true
	assert_eq(hud._back_line("Papo"), text.line(&"returned_friend_down", "es") % "Papo", "any other cay: legs, for water")
	session.add_child(LastCay.new())
	var last: String = hud._back_line("Papo")
	assert_eq(last, text.line(&"returned_friend_down_last", "es") % "Papo")
	assert_false(last.contains("agua"), last)
	session.body(ME).meters.downed = false
	assert_eq(hud._back_line("Papo"), text.line(&"returned_friend", "es") % "Papo")
	for locale: String in ["es", "en"]:
		assert_lte(HudNotice.rows_of(text.line(&"returned_friend_down_last", locale) % "Papirriqui").size(), HudNotice.ROWS_MAX)


# The queue of who came back puts back what it covers; a death comes back by itself, so it is not said three times.
func test_a_death_that_a_return_covered_is_said_twice_and_no_more() -> void:
	var hud := (preload("res://scenes/ui/run_hud.tscn") as PackedScene).instantiate() as RunHud
	var session := _session(1)
	add_child_autofree(hud)
	hud.bind(session, ME, false)
	hud.set_process(false)
	hud.mate_watch.set_process(false)
	hud.notice.set_process(false)
	hud.notice.clear()
	hud.mate_watch.waiting.append(&"el_chino")
	hud.mate_watch.step(0.1)
	var told: String = hud.notice.shown_text()
	assert_string_contains(told, "El Chino")
	hud._on_friends_back([PAPO] as Array[int])
	var times: int = 1
	var was: String = told
	for tick: int in 400:
		hud._say_returns(0.1)
		hud.mate_watch.step(0.1)
		hud.notice._process(0.1)
		if hud.notice.shown_text() == told and was != told:
			times += 1
		was = hud.notice.shown_text()
	assert_eq(times, 2)
	assert_true(hud._return_lines.is_empty())


func test_whoever_died_meanwhile_reads_it_in_words_for_the_dead() -> void:
	var session := _session(1)
	var notice := NOTICE_SCENE.instantiate() as HudNotice
	add_child_autofree(notice)
	notice.set_process(false)
	var watch := MateWatch.new()
	add_child_autofree(watch)
	watch.set_process(false)
	watch.bind(session, ME, notice)
	watch.waiting.append(&"papo")
	watch.step(0.1)
	notice.clear()
	watch.step(0.1)
	assert_eq(watch.told.size(), 1)
	notice.clear()
	watch._again = false
	watch._unread_s = 1.0
	_kill(session, ME)
	watch.step(0.1)
	assert_true(String(watch.told.back()).begins_with("se_nos_fue_arriba"), String(watch.told.back()))
	assert_string_contains(notice.shown_text(), "Papo")


func test_solo_a_death_covered_before_it_was_read_is_told_once_more() -> void:
	var session := _session()
	var notice := NOTICE_SCENE.instantiate() as HudNotice
	add_child_autofree(notice)
	notice.set_process(false)
	var watch := MateWatch.new()
	add_child_autofree(watch)
	watch.set_process(false)
	watch.bind(session, ME, notice)
	watch.waiting.append(&"papo")
	watch.step(0.1)
	var told: String = notice.shown_text()
	assert_string_contains(told, "Papo")
	notice.clear()
	notice.show_line("¡Ahí vienen los cangrejos!", 3.0, HudNotice.Priority.ALERT)
	watch.step(0.1)
	watch.step(0.1)
	assert_eq(notice.shown_text(), "¡Ahí vienen los cangrejos!")
	notice.clear()
	for tick: int in 2:
		watch.step(0.1)
	assert_eq(notice.shown_text(), told, "the same words")
	assert_eq(watch.told.size(), 1, "one way of saying it was used")
	watch.step(20.0)
	notice.clear()
	for tick: int in 3:
		watch.step(0.1)
	assert_eq(notice.shown_text(), "", "read: no more")
	# Twice at most, whatever covers it.
	watch.waiting.append(&"papo")
	for time: int in 2:
		watch.step(0.1)
		watch.step(0.1)
		assert_string_contains(notice.shown_text(), "Papo")
		notice.clear()
	for tick: int in 3:
		watch.step(0.1)
	assert_eq(notice.shown_text(), "")
	assert_true(watch.waiting.is_empty())
