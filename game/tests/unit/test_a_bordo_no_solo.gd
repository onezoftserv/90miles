extends GutTest
## a-bordo-no with exactly 1 player, offline: at sea the game names what the meters do before it is too late.
## A rider running out of strength in the water is told while there is time to climb, and that they are drowning
## while they are (crossing "Drowning is named in time"); every fall is said; the rest key says that nobody
## sleeps at sea only there (ui-shell "Rest at sea says why not"); no cure is offered that the sea refuses
## (inventory-hud "A cure in the bag"); and the launch says to eat first to whoever would need it.

const M := DataEnums.Meter

var text: CrossingText = CrossingText.standard()
var words: HudText = HudText.load_default()


func before_each() -> void:
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
	WeatherManager.stop()


func _afloat(length_s: float = 120.0) -> Crossing:
	var crossing := CrossingRig.make(self, &"raft", 1, 100.0, length_s)
	assert_eq(crossing.peers().size(), 1, "exactly one player")
	var body := crossing.body_of(1)
	for slot: InventorySlot in body.inventory.slots:
		slot.clear()
	CrossingRig.run(crossing, 1.0)
	return crossing


# Everybody aboard counted as gone from the island by a route, as in a run.
func _gone(crossing: Crossing) -> void:
	var routes := IslandRoutes.new()
	routes.name = "Routes"
	for peer: int in crossing.peers():
		routes.departed[peer] = &"raft"
	crossing.session().add_child(routes)


func _hud(crossing: Crossing) -> CrossingHud:
	var hud := crossing.get_node("Hud") as CrossingHud
	hud._refresh()
	return hud


# --- drowning --------------------------------------------------------------------------------------

func test_solo_running_out_of_strength_is_called_while_there_is_time() -> void:
	var crossing := _afloat()
	var body := crossing.body_of(1)
	assert_eq(crossing.strength_left_s(1), INF, "aboard nobody drowns")
	crossing.throw_in(1)
	body.meters.energy = 100.0
	assert_almost_eq(crossing.strength_left_s(1), 100.0 / crossing.tuning.pace_drain_per_s, 0.001)
	assert_eq(_hud(crossing).danger_line("es"), "", "a rested swimmer has time")
	# From the call to the last drop of strength it holds, with the climb still possible.
	body.meters.energy = crossing.tuning.pace_drain_per_s * (text.drown_lead_s - 0.5)
	var hud := _hud(crossing)
	assert_eq(hud.danger_line("es"), "¡Súbete ya, que sin fuerza te ahogas!")
	assert_eq(hud.danger_line("en"), "Climb up now: with no strength you drown!")
	assert_true(hud.danger_called(), "a danger: the row is its own and nobody talks over it")
	assert_gt(crossing.strength_left_s(1), crossing.tuning.climb_hold_s * 2.0, "time enough to climb")


func test_solo_whoever_drowns_reads_that_and_nothing_else() -> void:
	var crossing := _afloat()
	var body := crossing.body_of(1)
	crossing.throw_in(1)
	body.meters.energy = 0.0
	var health: float = body.meters.health
	CrossingRig.run(crossing, 1.0)
	assert_lt(body.meters.health, health, "they are drowning")
	var hud := _hud(crossing)
	assert_eq(hud.current_line("es"), "¡Te ahogas! ¡Súbete!")
	crossing.integrity.hit(crossing.integrity.value)
	hud = _hud(crossing)
	assert_eq(hud.current_line("es"), "¡Te ahogas! ¡Agárrate de lo que sea!", "with no deck left, no climb is asked for; nor does the break's own line hide it")
	assert_eq(hud.current_line("en"), "You're drowning! Grab hold of anything!")
	# With the wood in the bag it is the wood that saves them.
	body.inventory.add(crossing.tuning.refloat_item, crossing.tuning.refloat_count)
	assert_true(crossing.can_refloat_by(1))
	assert_eq(_hud(crossing).current_line("es"), "¡Se desbarató la balsa! Vuelve con %d maderas y flota, una vez na' más." % crossing.tuning.refloat_count)


func test_solo_the_warning_to_climb_goes_before_a_fin() -> void:
	var crossing := _afloat()
	var body := crossing.body_of(1)
	var shark := CrossingBeat.new()
	shark.kind = CrossingBeat.Kind.SHARK_PASS
	shark.time_s = crossing.elapsed_s + 5.0
	crossing.plan.events.append(shark)
	crossing.throw_in(1)
	body.meters.energy = 100.0
	assert_ne(_hud(crossing).danger_line("es"), "", "a fin is called")
	body.meters.energy = crossing.tuning.pace_drain_per_s * (text.drown_lead_s - 0.5)
	assert_eq(_hud(crossing).current_line("es"), "¡Súbete ya, que sin fuerza te ahogas!", "climbing answers the fin too")


func test_solo_whoever_is_down_is_told_nothing_they_cannot_do() -> void:
	var crossing := _afloat()
	var body := crossing.body_of(1)
	crossing.throw_in(1)
	body.meters.energy = 0.0
	body.meters.downed = true
	assert_eq(crossing.strength_left_s(1), INF)
	assert_eq(_hud(crossing).danger_line("es"), "")


func test_solo_a_life_vest_drowns_nobody() -> void:
	var crossing := _afloat()
	var body := crossing.body_of(1)
	crossing.throw_in(1)
	body.meters.energy = 0.0
	assert_eq(crossing.strength_left_s(1), 0.0)
	var vest: StringName = &""
	for id: StringName in GameState.content.list_ids(&"items"):
		var item := GameState.content.get_entry(&"items", id) as ItemData
		if item.capabilities.has(DataEnums.Capability.FLOAT_AT_ZERO_ENERGY):
			vest = id
	assert_ne(vest, &"")
	body.inventory.add(vest, 1)
	body.inventory.slots[body.inventory.slots.find_custom(func(slot: InventorySlot) -> bool: return slot.item_id == vest)].worn = true
	assert_eq(crossing.strength_left_s(1), INF)
	assert_eq(_hud(crossing).danger_line("es"), "")


# --- the fall --------------------------------------------------------------------------------------

func test_solo_a_fall_with_empty_hands_is_said_too() -> void:
	var crossing := _afloat()
	var hud := _hud(crossing)
	crossing.throw_in(1)
	hud = _hud(crossing)
	assert_eq(hud.current_line("es"), "¡Al agua! Súbete, que nadando se te va la fuerza.")
	assert_eq(hud.current_line("en"), "Overboard! Climb up: swimming eats your strength.")
	CrossingRig.run(crossing, text.line_s + 0.2)
	hud._refresh()
	assert_ne(hud.current_line("es"), "¡Al agua! Súbete, que nadando se te va la fuerza.", "for its time, not for good")


func test_solo_a_fall_with_something_in_hand_says_both() -> void:
	var crossing := _afloat()
	var body := crossing.body_of(1)
	body.inventory.add(&"pliers", 1)
	body.held_slot = 0
	var hud := _hud(crossing)
	crossing.throw_in(1)
	hud = _hud(crossing)
	assert_eq(hud.current_line("es"), "¡Al agua! Súbete. Lo tuyo flota (Alicate).")
	for i: int in ceili(crossing.overboard.tuning.line_s / 0.1) + 1:
		CrossingRig.run(crossing, 0.1)
		body.meters.energy = 100.0
		hud._refresh()
	assert_eq(hud.current_line("es"), "¡Al agua! Súbete, que nadando se te va la fuerza.", "and then what it costs to stay in")
	for i: int in ceili(text.line_s / 0.1) + 1:
		CrossingRig.run(crossing, 0.1)
		body.meters.energy = 100.0
		hud._refresh()
	assert_ne(hud.current_line("es"), "¡Al agua! Súbete, que nadando se te va la fuerza.")


# --- what is refused aboard ------------------------------------------------------------------------

func test_solo_no_cure_is_offered_that_the_sea_refuses() -> void:
	var crossing := _afloat()
	var body := crossing.body_of(1)
	body.inventory.add(&"aloe", 1)
	body.meters.set_status(DataEnums.Status.BLEEDING, true)
	assert_true(body._departed(), "at sea")
	assert_eq(MeterVoices.cure_key(body, DataEnums.Status.BLEEDING), &"", "nobody says that this is what it is for")
	var ashore := preload("res://scenes/player/player.tscn").instantiate() as PlayerBody
	ashore.auto_advance = false
	add_child_autofree(ashore)
	ashore.inventory.add(&"aloe", 1)
	assert_eq(MeterVoices.cure_key(ashore, DataEnums.Status.BLEEDING), &"cure_aloe", "ashore it is")


func test_solo_the_strip_marks_no_cure_at_sea() -> void:
	var crossing := _afloat()
	_gone(crossing)
	var body := crossing.body_of(1)
	body.inventory.add(&"aloe", 1)
	body.meters.set_status(DataEnums.Status.BLEEDING, true)
	var hud := (load("res://scenes/ui/run_hud.tscn") as PackedScene).instantiate() as RunHud
	add_child_autofree(hud)
	hud.bind(crossing.session(), 1, true)
	assert_true(hud.strip.at_sea())
	assert_false(hud.strip.cures_now(0), "the sea refuses it, so nothing says that this is what it is for")
	(crossing.session().get_node(^"Routes") as IslandRoutes).departed.clear()
	assert_true(hud.strip.cures_now(0), "ashore it does")


func test_solo_the_rest_key_tells_the_truth_aboard() -> void:
	var crossing := _afloat()
	_gone(crossing)
	var keeper := RestKeeper.new()
	keeper.name = RestKeeper.NODE_NAME
	keeper.rate_sink = func(_rate: float) -> void: pass
	crossing.session().add_child(keeper)
	keeper.set_physics_process(false)
	keeper.set_process(false)
	keeper.setup(crossing.session())
	assert_eq(keeper.rest_for(1), RestKeeper.Note.AT_SEA, "never an hour that would not help")
	crossing.finished = true
	crossing.body_of(1).left_island = true
	assert_eq(keeper.rest_for(1), RestKeeper.Note.NOT_TIME, "ashore and waiting for the others, nobody is at sea")
	assert_eq(keeper.note_text(RestKeeper.Note.NOT_TIME), "", "and no hour would help either")
	watch_signals(keeper)
	keeper.show_note(RestKeeper.Note.NOT_TIME)
	assert_signal_not_emitted(keeper, "noted", "with no words there is no sound of a refusal")
	keeper.show_note(RestKeeper.Note.NO_SHADE)
	assert_signal_emitted_with_parameters(keeper, "noted", [RestKeeper.Note.NO_SHADE])


func test_solo_animo_gives_no_advice_that_the_sea_refuses() -> void:
	var crossing := _afloat()
	_gone(crossing)
	var body := crossing.body_of(1)
	var hud := (load("res://scenes/ui/run_hud.tscn") as PackedScene).instantiate() as RunHud
	add_child_autofree(hud)
	hud.bind(crossing.session(), 1, true)
	body.meters.morale = 40.0
	body.meters._update_states()
	var tier: AnimoTier = body.meters.animo_tier_data()
	hud._on_animo_mark(tier.display_name("es"))
	assert_eq(hud.notice.shown_text(), "Ánimo: %s" % tier.display_name("es"), "no fire is lit aboard")
	(crossing.session().get_node(^"Routes") as IslandRoutes).departed.clear()
	hud._on_animo_mark(tier.display_name("es"))
	assert_string_contains(hud.notice.shown_text(), tier.means("es"))


func test_solo_at_sea_they_say_what_is_so_there() -> void:
	for route_id: StringName in [&"raft", &"binoculars_swim"]:
		var crossing := CrossingRig.make(self, route_id, 1, 100.0, 120.0)
		_gone(crossing)
		var body := crossing.body_of(1)
		var voices := MeterVoices.new()
		add_child_autofree(voices)
		voices.set_process(false)
		voices.bind(crossing.session())
		assert_eq(voices._where_key(voices.lines, &"burnt", 1, body), &"burnt_at_sea", "no roof nor aloe out there")
		for key: StringName in [&"energy_50", &"health_25", &"morale_25", &"bleeding", &"poisoned", &"swim_first"]:
			assert_eq(voices._where_key(voices.lines, key, 1, body), StringName(key + "_at_sea"), route_id)
		# In the water it is getting out that comes first, and no cure is named there either.
		body.movement_state = MovementStep.Move.SWIM
		assert_eq(voices._where_key(voices.lines, &"energy_50", 1, body), &"energy_50_in_water")
		assert_eq(voices._where_key(voices.lines, &"bleeding", 1, body), &"bleeding_in_water_at_sea")
		(crossing.session().get_node(^"Routes") as IslandRoutes).departed.clear()
		assert_eq(voices._where_key(voices.lines, &"bleeding", 1, body), &"bleeding_in_water", "off a beach the aloe helps")
		crossing.session().free()


func test_solo_what_the_sea_costs_is_spoken_of_once_a_crossing() -> void:
	var crossing := _afloat()
	_gone(crossing)
	var body := crossing.body_of(1)
	var voices := MeterVoices.new()
	add_child_autofree(voices)
	voices.set_process(false)
	voices.bind(crossing.session())
	var said: Array[StringName] = []
	voices.line_spoken.connect(func(_peer: int, key: StringName, _line: StringName) -> void: said.append(key))
	for fall: int in 2:
		crossing.throw_in(1)
		for i: int in 30:
			CrossingRig.run(crossing, 0.1)
			body.meters.energy = 100.0
			voices.tick(0.1)
			var bubble := body.get_node_or_null(NodePath(CoopSession.BUBBLE_NAME))
			if bubble != null:
				bubble.free()
		CrossingRig.put_beside_deck(crossing, body, 4.0)
		CrossingRig.hold(crossing, body, crossing.tuning.climb_hold_s + 0.2)
		CrossingRig.release(crossing, body)
		assert_eq(crossing.rider_state(1), Crossing.Rider.ABOARD)
	assert_eq(said.count(&"swim_first_at_sea"), 1, "%s" % [said])


func test_solo_the_launch_says_to_eat_before_it() -> void:
	var crossing := _afloat()
	var body := crossing.body_of(1)
	var line := PackedStringArray(["Come y toma antes de zarpar."])
	body.meters.thirst = body.meters.tuning.mend_thirst_at - 1.0
	body.meters.hunger = 100.0
	assert_eq(InteractPrompt.hungry_lines(body, words, "es"), PackedStringArray(), "nothing to drink: nothing to say")
	body.inventory.add(&"crab_cooked", 1)
	assert_eq(InteractPrompt.hungry_lines(body, words, "es"), PackedStringArray(), "food is no water")
	body.inventory.add(&"coco", 1)
	assert_eq(InteractPrompt.hungry_lines(body, words, "es"), line)
	body.meters.thirst = 100.0
	assert_eq(InteractPrompt.hungry_lines(body, words, "es"), PackedStringArray(), "with both full it is no news")
	body.meters.hunger = body.meters.tuning.mend_hunger_at - 1.0
	assert_eq(InteractPrompt.hungry_lines(body, words, "es"), line)
	for locale: String in ["es", "en"]:
		assert_lte(InteractPrompt.hungry_lines(body, words, locale)[0].length(), 30, "the prompt's line")
	body.meters.energy = 100.0
	assert_eq(InteractPrompt.tired_lines(body, words, "es"), line, "among the launch's own lines")


func test_solo_the_launch_sends_nobody_to_what_does_them_no_good() -> void:
	var crossing := _afloat()
	var body := crossing.body_of(1)
	# What takes back more than it gives, a can with nothing to open it, and rotten food.
	for row: Array in [[&"seawater_cup", M.THIRST], [&"rum", M.THIRST], [&"canned_food", M.HUNGER], [&"fish_raw", M.HUNGER]]:
		for slot: InventorySlot in body.inventory.slots:
			slot.clear()
		body.meters.thirst = 100.0
		body.meters.hunger = 100.0
		body.meters.set_value(row[1], 20.0)
		body.inventory.add(row[0], 1)
		if row[0] == &"fish_raw":
			assert_eq(InteractPrompt.hungry_lines(body, words, "es").size(), 1, "fresh, it feeds")
			body.inventory.slots[0].spoil_left_s = 0.0
			assert_eq(Spoilage.state(body.inventory.item_for(row[0]), body.inventory.slots[0]), Spoilage.State.PODRIDO)
		assert_eq(InteractPrompt.hungry_lines(body, words, "es"), PackedStringArray(), String(row[0]))
	body.inventory.add(&"knife", 1)
	body.inventory.add(&"canned_food", 1)
	assert_eq(InteractPrompt.hungry_lines(body, words, "es").size(), 1, "with something to open it, the can does")


func test_solo_a_broken_raft_does_not_hide_that_they_drown() -> void:
	var crossing := _afloat()
	var body := crossing.body_of(1)
	body.meters.energy = 100.0
	crossing.integrity.hit(crossing.integrity.value)
	CrossingRig.run(crossing, 0.1)
	body.meters.energy = 5.0
	assert_eq(_hud(crossing).current_line("es"), "¡Se desbarató la balsa! Te falta madera pa' reflotarla (2). ¡A nadar!", "the break has its time")
	CrossingRig.run(crossing, text.line_s)
	body.meters.energy = 5.0
	assert_eq(_hud(crossing).current_line("es"), HudText.pick(text.weak_adrift, "es"))
	body.meters.energy = 0.0
	assert_eq(_hud(crossing).current_line("es"), "¡Te ahogas! ¡Agárrate de lo que sea!")
