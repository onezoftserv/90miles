extends GutTest
## lo-que-acaba-de-pasar, in a run of the real shell with exactly 1 player, offline (no hosting, no port, no second
## peer): the guard on the beach, a squall, a robbery and a friend who joined a moment ago are known to whoever
## speaks next, and what was said just now is not said again.

const TANIA: StringName = &"tania"
const CHINO: StringName = &"el_chino"
const SQUALL: StringName = &"squall"
const BOAT: StringName = &"patrol_boat"
const NIGHT_S: float = 430.0
const NOISE: StringName = &"noise"
const FAVOUR: StringName = &"turista_el_coco_done"
const HEAT: StringName = &"heat_50"
const SQUALLS: SquallPressureTuning = preload("res://resources/squall_pressure.tres")

var rig: PeopleRig
var shell: GameShell
var body: PlayerBody


func before_each() -> void:
	rig = PeopleRig.new(self, "test_lo_que_acaba_de_pasar_run_solo")
	rig.before()


func after_each() -> void:
	WeatherManager.sky.start_at(0.0)
	rig.after()


func _open() -> void:
	shell = rig.shell()
	body = shell.session.body(1)
	assert_eq(shell.session.peer_ids().size(), 1, "exactly one player")
	assert_true(shell.session.multiplayer.get_peers().is_empty(), "no second peer")


# A boat of this island, standing still, its squad as `squad`.
func _boat(squad: PatrolRoute.Squad = PatrolRoute.Squad.NONE) -> Creature:
	var boat := shell.session.spawn_creature(GameState.content.get_entry(&"creatures", BOAT) as CreatureData, Vector2(8.0, 8.0))
	boat.set_physics_process(false)
	boat.state_id = PatrolRoute.State.LAP
	boat.squad_state = squad
	(boat.get_node(^"PatrolLook") as PatrolLook).set_process(false)
	return boat


func _with(id: StringName) -> CompanionKeeper.Member:
	var keeper := NpcKeeper.of(shell.session)
	keeper.talk_of(id)
	keeper.companions._join(id, body.global_position + Vector2(16.0, 0.0))
	return keeper.companions.members[id]


func _talk(id: StringName) -> Array[StringName]:
	var keeper := NpcKeeper.of(shell.session)
	var mate := keeper.companions.body_of(id)
	body.held_slot = -1
	body.global_position = mate.global_position + Vector2(8.0, 0.0)
	keeper.last_heard = []
	mate.interactable.use(body)
	var heard: Array[StringName] = keeper.last_heard.duplicate()
	keeper.panel.close()
	return heard


func _squall() -> void:
	WeatherManager.sky.weather.rolls_enabled = false
	WeatherManager.sky.weather.start_weather(SQUALL)
	shell.session.climate.weather_id = SQUALL


func _over_head() -> String:
	var bubble := body.get_node_or_null(NodePath(CoopSession.BUBBLE_NAME)) as SpeechBubble
	return bubble.text if bubble != null else ""


# --- one's own body ----------------------------------------------------------------------------------------

func test_solo_the_heat_is_felt_as_the_player_stands() -> void:
	_open()
	var voices: MeterVoices = shell.hud.meter_voices
	var spoken := DeathLines.from_catalog(GameState.content, MeterVoices.CONTENT_ID)
	assert_false(String(voices._where_key(spoken, HEAT, 1, body)).ends_with(MeterVoices.CLOUDED_SUFFIX), "a clear sky")
	shell.session.sky.set_norte(NorteTuning.standard().cloud_from_level)
	assert_eq(voices._where_key(spoken, HEAT, 1, body), StringName(HEAT + MeterVoices.CLOUDED_SUFFIX), "no sun to complain of")
	body.meters.set_status(DataEnums.Status.BLEEDING, true)
	assert_eq(voices._where_key(spoken, HEAT, 1, body), StringName(HEAT + MeterVoices.BLEEDING_SUFFIX), "and nobody bleeding is sent to the sharks")
	for key: String in ["heat_50", "heat_25", "burnt"]:
		assert_gte(spoken.count(StringName(key + MeterVoices.CLOUDED_SUFFIX)), 3, key)
	for key: String in ["heat_50", "heat_25"]:
		for line: DialogueLineData in spoken.pool(StringName(key + MeterVoices.BLEEDING_SUFFIX)):
			assert_false(line.text_es.to_lower().begins_with("al agua") or line.text_es.begins_with("¡Al agua"), "%s: not into the water" % line.id)


func test_solo_nobody_calls_the_air_still_with_a_norte_blowing() -> void:
	var tuning: SquallPressureTuning = SQUALLS
	var windy: PackedInt32Array = tuning.holding(true)
	for at: int in windy:
		for word: String in ["quieto", "bochorno"]:
			assert_false(tuning.line(at, "es").contains(word), tuning.line(at, "es"))
	for at: int in tuning.holding(false):
		assert_false(tuning.line(at, "es").contains("norte"), tuning.line(at, "es"))
	assert_eq(windy.size() + tuning.still_air.size(), tuning.line_count())
	_open()
	shell.session.sky.set_norte(1)
	var forecast: SquallForecast = shell.hud.squall_forecast
	for _turn: int in 2 * tuning.line_count():
		var at: int = forecast.next_index()
		assert_true(windy.has(at), tuning.line(at, "es"))
		OtrosOjos.keep(shell.session, forecast._ids()[at])
		forecast.last_line = tuning.line(at, "es")


# --- the guard -----------------------------------------------------------------------------------------------

func test_solo_in_a_squall_the_guard_goes_to_port_and_not_back_to_the_sea() -> void:
	_open()
	_boat()
	assert_false(LaunchSight.in_port(shell.session))
	_squall()
	assert_true(LaunchSight.in_port(shell.session))
	# la-ultima-lectura: and the row says nothing of it: the player's own bubble has just told what the rain is good for.
	var fire := Humareda.new()
	fire.name = "Fire"
	fire.tuning = HumaredaTuning.standard()
	add_child_autofree(fire)
	fire.setup(shell.session, Vector2i.ONE, Humareda.NO_CELL, 1)
	fire.busy = true
	fire.set_busy(false)
	assert_eq(fire.said, [] as Array[StringName], "the squad left in a squall")
	WeatherManager.sky.weather.start_weather(&"calm")
	fire.busy = true
	fire.set_busy(false)
	assert_eq(fire.said, [Humareda.WATCHING_LINE] as Array[StringName], "and in a calm they watch the sea again")


func test_solo_tania_knows_that_the_boat_stays_in_port() -> void:
	_open()
	var boat := _boat()
	_with(TANIA)
	var keeper := NpcKeeper.of(shell.session)
	keeper.talk_of(TANIA).mark_met(body.get_instance_id())
	var badges := CompanionBadges.new()
	add_child_autofree(badges)
	badges.bind(shell.session)
	assert_ne(badges.forecast_line("es"), "Lancha en puerto")
	_squall()
	assert_eq(badges.forecast_line("es"), "Lancha en puerto")
	# lo-que-se-dice-y-lo-que-hay: the real one has gone over the horizon by then, and its rounds were left out.
	boat.state_id = PatrolRoute.State.AWAY
	assert_eq(badges.forecast_line("es"), "Lancha en puerto")
	boat.state_id = PatrolRoute.State.LAP
	boat.squad_state = PatrolRoute.Squad.ROWING_OUT
	assert_ne(badges.forecast_line("es"), "Lancha en puerto", "it waits at the beach for its people, rain or no rain")
	boat.squad_state = PatrolRoute.Squad.NONE
	for topic: StringName in [&"turbonada"]:
		keeper.talk_of(TANIA)._told["%s|%d" % [topic, body.get_instance_id()]] = true
	boat.state_id = PatrolRoute.State.AWAY
	assert_has(_talk(TANIA), &"tania_forecast_port_1")
	WeatherManager.sky.weather.start_weather(NewsKeeper.QUIET_WEATHER)
	shell.session.climate.weather_id = NewsKeeper.QUIET_WEATHER
	assert_does_not_have(_talk(TANIA), &"tania_forecast_port_1", "in a hurricane there is something else to say")
	WeatherManager.sky.weather.start_weather(&"calm")
	shell.session.climate.weather_id = &"calm"
	boat.state_id = PatrolRoute.State.ANCHORED
	assert_has(_talk(TANIA), &"tania_forecast_anchored_1", "nor of hiding from a crew that is having a swim")


func test_solo_the_squall_says_go_once_the_guards_have_gone() -> void:
	_open()
	var boat := _boat(PatrolRoute.Squad.ASHORE)
	var watch: WeatherWatch = shell.hud.weather_watch
	watch.set_process(false)
	_squall()
	AlbumRig.free_bubble_in(shell.session)
	var weather := WeatherManager.sky.weather.current
	watch.step()
	var first: String = watch.last_line
	assert_eq(watch.field_for(weather), &"guard_ashore_line")
	assert_eq(first, weather.guard_ashore_line[0])
	AlbumRig.free_bubble_in(shell.session)
	watch.step()
	assert_eq(watch.last_line, first, "said once while they look round")
	assert_eq(_over_head(), "")
	boat.squad_state = PatrolRoute.Squad.NONE
	watch.step()
	assert_ne(watch.last_line, first, "and now it is true that nobody watches")
	assert_eq(_over_head(), watch.last_line)


func test_solo_a_noise_is_called_out_once_a_minute() -> void:
	_open()
	var spawner := shell.session.get_node(NodePath(SandbarIsland.CREATURES_NAME)) as CreatureSpawner
	await wait_physics_frames(3)
	WeatherManager.sky.start_at(NIGHT_S)
	spawner.apply_phase(WeatherManager.phase())
	spawner.set_physics_process(false)
	# The sandbar's own boat, on its lap: its watch answers to the noise.
	var boat: Creature = spawner.creatures(BOAT)[0]
	boat.set_physics_process(false)
	(boat.brain as PatrolRoute).set_clock(boat.data.patrol.horizon_warning_s + 5.0)
	boat.advance(0.0)
	var look := boat.get_node(^"PatrolLook") as PatrolLook
	look.set_process(false)
	var other := _boat().get_node(^"PatrolLook") as PatrolLook
	look.step(0.0)
	other.step(0.0)
	var called: int = look.lines_shown
	(boat.brain as PatrolRoute).call(&"_raise", NOISE, body.global_position, null)
	look.step(0.0)
	assert_eq(look.lines_shown, called + 1, "the first one")
	look.step(20.0)
	boat.alert_serial += 1
	look.step(0.0)
	assert_eq(look.lines_shown, called + 1, "the light turns, and nobody shouts it again")
	(other.get_parent() as Creature).alert_cause = boat.alert_cause
	assert_true(other._is_known(shell.session, other.get_parent() as Creature, true), "nor does the other boat")
	look.step(PatrolLook.AGAIN_S)
	boat.alert_serial += 1
	look.step(0.0)
	assert_eq(look.lines_shown, called + 2, "a while later it is news again")
	(boat.brain as PatrolRoute).call(&"_raise", &"smoke", body.global_position, null)
	look.step(0.0)
	assert_eq(look.lines_shown, called + 3, "smoke is another matter")
	assert_true(look._is_known(shell.session, boat, true), "and is called once too (la-ultima-lectura)")
	look.step(20.0)
	boat.alert_cause = PatrolData.ALERT_CAUSES.find(NOISE)
	look._cause_ago_s[boat.alert_cause] = 1.0
	assert_true(look._is_known(shell.session, boat, true), "a noise once more, in the same alert")
	assert_false(look._is_known(shell.session, boat, false), "its end is said: it was called out")
	assert_true(look._is_known(shell.session, boat, true), "one more, on its own")
	assert_true(look._is_known(shell.session, boat, false), "and of that one nobody heard a thing")


func test_solo_nobody_calls_that_all_is_quiet_with_their_people_ashore() -> void:
	_open()
	var ashore := _boat(PatrolRoute.Squad.ASHORE)
	var look := _boat().get_node(^"PatrolLook") as PatrolLook
	var boat := look.get_parent() as Creature
	assert_true(look._is_known(shell.session, boat, false))
	boat.alert_cause = PatrolData.TAKEN
	assert_false(look._is_known(shell.session, boat, false), "with somebody aboard it says so")
	boat.alert_cause = 0
	ashore.squad_state = PatrolRoute.Squad.NONE
	assert_false(look._is_known(shell.session, boat, false))


# --- the companions --------------------------------------------------------------------------------------------

func test_solo_a_friend_keeps_quiet_while_the_guard_is_ashore() -> void:
	_open()
	var member := _with(CHINO)
	var keeper := NpcKeeper.of(shell.session)
	keeper.talk_of(CHINO).mark_met(body.get_instance_id())
	shell.session.run_record.set_flag(SmugglersKeeper.ROBBED_FLAG)
	var boat := _boat(PatrolRoute.Squad.ASHORE)
	assert_true(keeper.news.guard_ashore())
	keeper.last_call = &""
	keeper.companions.last_call = &""
	keeper.news._wait_s = 0.0
	keeper.news._physics_process(0.1)
	assert_eq(_talk(CHINO), [&"el_chino_guardia_en_tierra_1"] as Array[StringName], "asked, he says to be quiet")
	assert_eq(_talk(CHINO)[0], &"el_chino_noticias_asalto", "once a landing: then what he has to tell, in a low voice")
	member.state.hunger = keeper.companions._hunger_line() + 0.001
	keeper.companions._physics_process(5.0)
	assert_eq(keeper.companions.last_call, &"", "not a word out loud, not about the robbery nor about lunch")
	assert_true(member.hunger_waits)
	boat.squad_state = PatrolRoute.Squad.ROWING_OUT
	keeper.companions._physics_process(0.1)
	assert_eq(keeper.companions.last_call, &"", "nor while they row away")
	boat.squad_state = PatrolRoute.Squad.NONE
	keeper.companions._physics_process(0.1)
	assert_true(String(keeper.companions.last_call).begins_with("el_chino_hungry_"), "then his stomach")
	assert_false(member.hushed)


func test_solo_who_has_just_joined_does_not_talk_over_their_own_hello() -> void:
	_open()
	shell.session.run_record.set_flag(FAVOUR)
	var keeper := NpcKeeper.of(shell.session)
	var talk := keeper.talk_of(CHINO)
	keeper.news._wait_s = 0.0
	_with(CHINO)
	assert_almost_eq(keeper.news._wait_s, NewsKeeper.TALKED_S, 0.01, "time to read who they are")
	keeper.companions.last_call = &""
	keeper.news._wait_s = 0.0
	assert_false(keeper.news.speak_up(), "nothing about what the party did before they met")
	assert_eq(keeper.companions.last_call, &"")
	assert_eq(talk.fresh_news(body.get_instance_id(), body).slot, &"favor", "but they have heard about it, if anybody asks")
	shell.session.run_record.set_flag(SmugglersKeeper.ROBBED_FLAG)
	assert_true(keeper.news.speak_up(), "what they lived through they call out")
	assert_eq(keeper.companions.last_call, &"el_chino_noticias_asalto")
	assert_has(RunSnapshot.KEPT[&"Npcs/Noticias"], &"known_before", "and a run kept for later knows it")


func test_solo_what_somebody_needs_comes_before_the_whisper() -> void:
	_open()
	var member := _with(CHINO)
	var keeper := NpcKeeper.of(shell.session)
	keeper.talk_of(CHINO).mark_met(body.get_instance_id())
	_boat(PatrolRoute.Squad.ASHORE)
	member.state.hunger = 1.0
	assert_true(String(_talk(CHINO)[0]).begins_with("el_chino_hungry_"), "it is what the player came for")
	assert_eq(_talk(CHINO), [&"el_chino_guardia_en_tierra_1"] as Array[StringName], "and then to be quiet")
	assert_false(member.hunger_waits, "told, so he does not shout it as they leave")


func test_solo_alfredo_takes_his_pill_in_silence_with_the_guard_on_the_beach() -> void:
	_open()
	var member := _with(&"alfredo")
	var companions := NpcKeeper.of(shell.session).companions
	var boat := _boat(PatrolRoute.Squad.ASHORE)
	member.state.doses = 2
	member.quiet_s = CompanionKeeper.DOSE_AFTER_S
	companions.last_call = &""
	companions._take_dose(member)
	assert_eq([member.state.doses, companions.last_call], [1, &""], "taken, and not a word")
	boat.squad_state = PatrolRoute.Squad.NONE
	companions._physics_process(0.1)
	assert_true(String(companions.last_call).begins_with("alfredo_pill_"), "good morning, once they are gone")


func test_solo_whoever_was_aboard_was_taken_too() -> void:
	_open()
	var companions := NpcKeeper.of(shell.session).companions
	var flag := StringName(CompanionKeeper.CAUGHT_FLAG % TANIA)
	var member := _with(TANIA)
	member.where = CompanionKeeper.Where.ABOARD
	member.riders = [7] as Array[int]
	companions._carry_all(true)
	assert_false(shell.session.run_record.has_flag(flag), "at sea with somebody else")
	member.riders = [1] as Array[int]
	companions._carry_all(true)
	assert_true(shell.session.run_record.has_flag(flag), "the cutter took everybody on the raft")
	assert_eq(member.where, CompanionKeeper.Where.ABOARD)


func test_solo_hearsay_is_over_once_the_thing_is_over() -> void:
	_open()
	var keeper := NpcKeeper.of(shell.session)
	var record := shell.session.run_record
	record.set_flag(NewsKeeper.BROKE_FLAG)
	_with(CHINO)
	assert_true(keeper.news._not_for(CHINO).has(&"rota"), "he was not there when the raft broke up")
	shell.travel.came_in_pieces = false
	keeper.news.island_ready()
	assert_false(keeper.news._not_for(CHINO).has(&"rota"), "the next one he is on")
	# A loss nobody has looked at yet: the news are told a while apart.
	keeper.news._wait_s = NewsKeeper.GAP_S
	var lost := _with(&"papo")
	lost.fate = EndingRoleData.NpcEndState.DIED
	_with(TANIA)
	assert_true(keeper.news._not_for(TANIA).has(&"companero_murio"), "she never met him")


func test_solo_tania_joined_with_the_guard_ashore_stays() -> void:
	_open()
	var boat := _boat(PatrolRoute.Squad.ASHORE)
	var member := _with(TANIA)
	assert_true(member.calmed)
	NpcKeeper.of(shell.session).companions._physics_process(0.1)
	assert_false(member.state.fled, "she knew they were there when she said yes")
	boat.squad_state = PatrolRoute.Squad.NONE
	NpcKeeper.of(shell.session).companions._physics_process(0.1)
	boat.squad_state = PatrolRoute.Squad.ROWING_IN
	assert_false(member.calmed, "the next landing is another matter")


func test_solo_the_quarrel_is_heard_from_its_first_half() -> void:
	_open()
	await rig.go_to(shell, 3)
	var balseros := NpcKeeper.of(shell.session).balseros
	var id: StringName = &"los_del_motor"
	var data := BalserosData.of(id)
	var npc := (load("res://scenes/npc/npc.tscn") as PackedScene).instantiate() as NpcBody
	npc.data = GameState.content.get_entry(&"npcs", id) as NpcData
	shell.session.add_child(npc)
	npc.global_position = body.global_position + Vector2(16.0, 0.0)
	var camp := BalserosKeeper.Camp.new()
	camp.argued = 1
	balseros._step_argument(id, data, camp, npc, data.argue_every_s + 1.0)
	assert_eq(camp.argued, 2, "the answer, right after the first half")
	camp.argued = 1
	balseros._step_argument(id, data, camp, npc, 2.0 * data.argue_every_s + 1.0)
	assert_eq(camp.argued, 1, "back a while later: from the first half")


func test_solo_the_sea_sends_a_page_back_with_its_marks_in_order() -> void:
	var lines := DeathLines.from_catalog(GameState.content, Libreta.CONTENT_ID)
	var es: String = Libreta.left_note(lines, "es", "Dijo «ya casi» y era verdad.", "They said \"almost there\" and it was true.")
	assert_string_contains(es, "«Dijo “ya casi” y era verdad.»")
	var en: String = Libreta.left_note(lines, "en", "Dijo «ya casi» y era verdad.", "They said \"almost there\" and it was true.")
	assert_string_contains(en, "\"They said 'almost there' and it was true.\"")


func test_solo_a_raft_that_came_apart_on_the_beach_is_news_too() -> void:
	_open()
	var news := NpcKeeper.of(shell.session).news
	news.island_ready()
	assert_false(shell.session.run_record.has_flag(NewsKeeper.BROKE_FLAG))
	shell.travel.came_in_pieces = true
	news.island_ready()
	assert_true(shell.session.run_record.has_flag(NewsKeeper.BROKE_FLAG))


## A friend who left the game comes back in another body: a crew that told them its deal does not tell it from the top.
func test_solo_a_crew_knows_whoever_comes_back_in_another_body() -> void:
	_open()
	var crews := NpcKeeper.of(shell.session).smugglers
	var old: int = body.get_instance_id()
	var back: int = PlayerBody.new().get_instance_id()
	crews._told["lancheros|%d" % old] = true
	RunSnapshot.meet_again(shell.travel, old, back)
	assert_eq(crews._told.keys(), ["lancheros|%d" % back])
	instance_from_id(back).free()


# --- what the player says --------------------------------------------------------------------------------------

func test_solo_a_place_told_in_this_run_is_not_told_when_the_guard_brings_them_back() -> void:
	_open()
	await rig.go_to(shell, 3)
	var watch: VariantWatch = shell.hud.variant_watch
	watch.set_process(false)
	watch._told_at.clear()
	watch._layout_id = 0
	AlbumRig.free_bubble_in(shell.session)
	watch.step(0.0)
	watch.step(VariantWatch.DELAY_S + 0.1)
	var told: int = watch.told.size()
	assert_gt(told, 0, "a reef has its line")
	watch._layout_id = 0
	AlbumRig.free_bubble_in(shell.session)
	watch.step(0.0)
	watch.step(VariantWatch.DELAY_S + 0.1)
	assert_eq(watch.told.size(), told, "back on the same reef, nothing new to say")


func test_solo_the_smoke_is_no_news_after_they_called_out() -> void:
	_open()
	await rig.go_to(shell, 3)
	var smoke: SmokeSigns = shell.hud.smoke
	smoke._known.clear()
	var people: Array[Node] = get_tree().get_nodes_in_group(NpcBody.GROUP).filter(func(node: Node) -> bool: return (node as NpcBody).data.shows_smoke)
	if people.is_empty():
		var npc := NpcBody.new()
		npc.data = GameState.content.get_entry(&"npcs", &"papo") as NpcData
		autofree(npc)
		people = [npc]
	shell.session.call_shown.emit(people[0] as Node2D, "¡Ven pa'cá!")
	assert_true(smoke._known.has(smoke._here))


func test_solo_the_storms_order_is_read_whole() -> void:
	_open()
	var album := AlbumKeeper.of(shell.session)
	album.set_process(false)
	for creature: Creature in (shell.session.get_node(NodePath(SandbarIsland.CREATURES_NAME)) as CreatureSpawner).creatures():
		creature.queue_free()
	await wait_process_frames(1)
	AlbumRig.hush(album)
	album.perfil.album_seen = PackedStringArray()
	album.said.clear()
	shell.session.show_bubble(body, "Viene un ciclón: amarra la balsa y busca techo.").set_meta(SpeechBubble.ORDER, true)
	var crab: String = _put(&"land_crab")
	album.step(1.0)
	album.step(1.0)
	assert_eq(album.said, [] as Array[String], "not even a crab covers it")
	AlbumRig.free_bubble_in(shell.session)
	album.step(1.0)
	assert_eq(album.said, [crab] as Array[String], "and then the crab")


func test_solo_a_line_read_for_half_its_time_is_not_said_again() -> void:
	var guard := GameState.content.get_entry(&"creatures", &"shore_soldier") as CreatureData
	assert_true(AlbumKeeper.can_hurt(guard), "a guard ashore is told on sight or not at all")
	_open()
	var album := AlbumKeeper.of(shell.session)
	album.set_process(false)
	for creature: Creature in (shell.session.get_node(NodePath(SandbarIsland.CREATURES_NAME)) as CreatureSpawner).creatures():
		creature.queue_free()
	await wait_process_frames(1)
	AlbumRig.hush(album)
	album.perfil.album_seen = PackedStringArray()
	album.said.clear()
	var calm: String = _put(&"hutia")
	album.step(1.0)
	album.step(AlbumKeeper.show_s_for(calm) * 0.5)
	var warning: String = _put(&"land_crab")
	album.step(0.5)
	assert_eq(_over_head(), warning)
	album.step(AlbumKeeper.show_s_for(warning) + 0.5)
	album.step(0.5)
	assert_ne(_over_head(), calm, "it was read")
	album._again = calm
	body.captive = true
	album.step(1.0)
	assert_eq(album._again, "", "and whoever is taken does not go on with it")


func _put(id: StringName) -> String:
	var data := GameState.content.get_entry(&"creatures", id) as CreatureData
	var made := shell.session.spawn_creature(data, shell.session.to_local(body.global_position) + Vector2(32.0, 0.0))
	made.set_physics_process(false)
	return data.sight_line_es
