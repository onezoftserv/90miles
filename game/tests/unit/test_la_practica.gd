extends GutTest
## la-practica: skills that grow with use inside a run, as data and as host logic on one body, on a
## crossing, on a reef and through the shell, always with exactly 1 player, offline (no hosting, no
## port, no second peer). The host and client cases are in test_la_practica_net.gd.

const S := DataEnums.Skill
const M := DataEnums.Meter
const PLAYER_SCENE: PackedScene = preload("res://scenes/player/player.tscn")
const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const MENU_SCENE: PackedScene = preload("res://scenes/ui/pause_menu.tscn")
const BENCH: NodePath = ^"HutWorkbench"

var settings_path: String = UserTmp.path("test_la_practica_settings.cfg")
var tuning: PracticaTuning = PracticaTuning.standard()
var body: PlayerBody
var bench: Workbench
var practica: Practica


func before_each() -> void:
	_forget()
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	body = PLAYER_SCENE.instantiate() as PlayerBody
	body.auto_advance = false
	add_child_autofree(body)
	bench = Workbench.new()
	bench.position = Vector2(8, 0)
	add_child_autofree(bench)
	practica = Practica.of(body)


func after_each() -> void:
	HandWork.roll = Callable()
	Nasa.roll = Callable()
	get_tree().paused = false
	WeatherManager.stop()
	NetManager.leave()
	_forget()


func _forget() -> void:
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


func _recipe(id: StringName, seconds: float, skill: DataEnums.Skill = S.NONE) -> RecipeData:
	var recipe := RecipeData.new()
	recipe.id = id
	recipe.time_s = seconds
	recipe.skill = skill
	recipe.skill_speed_multiplier = 2.0
	body.crafter.register(recipe)
	return recipe


# One bench craft of `recipe`, start to finish, on the host's Crafter.
func _craft(worker: PlayerBody, at: Workbench, recipe: RecipeData) -> void:
	assert_true(worker.crafter.start(recipe, at), "the craft starts")
	worker.crafter.advance(recipe.time_s + 0.1)
	assert_false(worker.crafter.is_crafting(), "and finishes")


# --- data ----------------------------------------------------------------------------------------

func test_the_numbers_and_words_are_sound() -> void:
	assert_eq(tuning.problems(), PackedStringArray())
	assert_eq(tuning.skills, [S.FISHING, S.BUILDING, S.MEDICINE, S.NAVIGATION] as Array[DataEnums.Skill])
	assert_eq(tuning.own_cap, 5, "GAME_DESIGN 14: a background's own skill stops at 5")
	assert_eq(tuning.other_cap, 3, "and any other at 3")
	assert_eq(tuning.own_start_level, 1)
	assert_eq(tuning.level_xp.size(), 5)
	for skill: DataEnums.Skill in tuning.skills:
		assert_between(tuning.effect_per_level[skill], 0.06, 0.08, "a modest step a level")
		assert_true(GameState.content != null)
	assert_eq(tuning.skill_name(S.FISHING, "es"), "Pesca")
	assert_eq(tuning.skill_name(S.BUILDING, "es"), "Construcción")
	assert_eq(tuning.skill_name(S.MEDICINE, "es"), "Medicina")
	assert_eq(tuning.skill_name(S.NAVIGATION, "es"), "Navegación")
	assert_eq(tuning.skill_name(S.BUILDING, "en"), "Building")
	for id: StringName in tuning.trap_catches:
		assert_true(GameState.content.has_entry(&"items", id), String(id))
	# The longest notice fits the notice row (400 px, about 49 glyphs).
	for locale: String in ["es", "en"]:
		for skill: DataEnums.Skill in tuning.skills:
			for top: bool in [false, true]:
				var line: String = tuning.gained_line(skill, 5, top, locale)
				assert_false(line.is_empty())
				assert_lte(line.length(), 44, line)


func test_levels_follow_the_xp_table() -> void:
	assert_eq(tuning.level_for(0, 5), 0)
	assert_eq(tuning.level_for(tuning.level_xp[0] - 1, 5), 0)
	assert_eq(tuning.level_for(tuning.level_xp[0], 5), 1)
	assert_eq(tuning.level_for(tuning.level_xp[4], 5), 5)
	assert_eq(tuning.level_for(tuning.level_xp[4] * 10, 5), 5)
	assert_eq(tuning.level_for(tuning.level_xp[4], 3), 3, "the cap holds whatever the XP")
	assert_eq(tuning.xp_for(0), 0)
	assert_eq(tuning.xp_for(2), tuning.level_xp[1])
	assert_eq(tuning.xp_of(&"no_such_event"), 0)
	assert_eq(tuning.xp_of(PracticaTuning.CROSSING, 125.0), tuning.event_xp[PracticaTuning.CROSSING] + 2 * tuning.crossing_xp_per_min, "a longer crossing teaches more")
	assert_almost_eq(tuning.factor(S.BUILDING, 3), 1.0 + 3.0 * tuning.effect_per_level[S.BUILDING], 0.0001)


# --- the component -------------------------------------------------------------------------------

func test_every_player_has_the_node_and_starts_with_nothing() -> void:
	assert_not_null(practica, "made with the oficio on every body")
	for skill: DataEnums.Skill in tuning.skills:
		assert_eq(practica.level(skill), 0)
		assert_eq(practica.cap(skill), tuning.other_cap)
	assert_eq(practica.factor(S.BUILDING), 1.0)
	assert_eq(practica.row_text("es"), "Pes 0 · Con 0 · Med 0 · Nav 0")


func test_a_backgrounds_own_skill_starts_at_one_and_stops_at_five_the_others_at_three() -> void:
	assert_true(Oficio.of(body).set_background(&"mecanico"))
	assert_eq(practica.level(S.BUILDING), 1, "the Mecánico starts with Construcción 1")
	assert_eq(practica.level(S.FISHING), 0)
	assert_true(practica.is_own(S.BUILDING))
	watch_signals(practica)
	var gained: int = 0
	for i: int in 200:
		gained += practica.practise(S.BUILDING, PracticaTuning.VESSEL_BUILT)
		practica.practise(S.FISHING, PracticaTuning.LINE_CATCH)
	assert_eq(gained, 4)
	assert_eq(practica.level(S.BUILDING), 5)
	assert_eq(practica.xp(S.BUILDING), tuning.xp_for(5), "XP stops at the cap's")
	assert_eq(practica.level(S.FISHING), 3, "another skill stops at 3")
	assert_eq(practica.xp(S.FISHING), tuning.xp_for(3))
	assert_signal_emit_count(practica, "leveled", 4 + 3)
	assert_eq(practica.practise(S.BUILDING, PracticaTuning.VESSEL_BUILT), 0, "nothing past the cap")
	assert_eq(practica.practise(S.MORALE, PracticaTuning.CRAFT), 0, "a skill this change does not grow")
	assert_eq(practica.practise(S.MEDICINE, &"no_such_event"), 0)
	assert_eq(practica.gained_line(S.BUILDING, 5, "es"), "Ya eres un bárbaro: Construcción 5")
	assert_eq(practica.gained_line(S.BUILDING, 2, "es"), "Le vas cogiendo la vuelta: Construcción 2")
	assert_eq(practica.gained_line(S.FISHING, 3, "en"), "You're a bárbaro now: Fishing 3")
	# lo-que-ya-sabes: and what it gives, from the same numbers the work uses.
	assert_eq(practica.news_line(S.FISHING, 3, "en"), "You're a bárbaro now: Fishing 3. You fish 24% faster.")
	assert_eq(practica.news_line(S.MEDICINE, 1, "es"), "Le vas cogiendo la vuelta: Medicina 1. Tus remedios curan un 8% más.")
	assert_eq(tuning.gives_line(S.NAVIGATION, 1, "es"), "Caerte al agua te cansa menos.")
	assert_eq(tuning.gives_line(S.NAVIGATION, DriftTuning.standard().navigator_skill_level, "es"), "La Corriente del Golfo ya no te saca del rumbo.")


func test_what_a_level_gives_fits_the_notice_at_both_letter_sizes() -> void:
	for large: bool in [false, true]:
		Letra.size = Letra.Size.LARGE if large else Letra.Size.NORMAL
		for locale: String in ["es", "en"]:
			for skill: DataEnums.Skill in tuning.skills:
				for reached: int in range(1, 6):
					for top: bool in [false, true]:
						var line: String = "%s. %s" % [tuning.gained_line(skill, reached, top, locale), tuning.gives_line(skill, reached, locale)]
						assert_lte(Letra.wrap(line, HudNotice.GLYPHS * HudStyle.GLYPH_PX).size(), HudNotice.ROWS_MAX, line)
	Letra.size = Letra.Size.NORMAL


func test_a_peers_copy_takes_only_what_is_well_formed() -> void:
	var other := PLAYER_SCENE.instantiate() as PlayerBody
	other.auto_advance = false
	add_child_autofree(other)
	var copy: Practica = Practica.of(other)
	Oficio.of(body).set_background(&"pescador")
	practica.practise(S.BUILDING, PracticaTuning.VESSEL_BUILT)
	watch_signals(copy)
	copy.take_state(practica.to_net(), true)
	assert_eq(copy.level(S.FISHING), 1)
	assert_true(copy.is_own(S.FISHING), "the own cap travels with the XP")
	assert_eq(copy.level(S.BUILDING), 1)
	assert_signal_not_emitted(copy, "leveled", "a quiet state is no news")
	var before: PackedInt32Array = copy.to_net()
	copy.take_state(PackedInt32Array([1, 2, 3]), false)
	assert_eq(copy.to_net(), before, "a row of the wrong size is dropped")
	var forged: PackedInt32Array = before.duplicate()
	forged[S.BUILDING] = 1000000
	copy.take_state(forged, false)
	assert_eq(copy.to_net(), before, "XP no table holds is dropped")
	forged = before.duplicate()
	forged[S.COMBAT] = 5
	copy.take_state(forged, false)
	assert_eq(copy.to_net(), before, "a skill that does not grow carries nothing")
	var more: PackedInt32Array = before.duplicate()
	more[S.BUILDING] = tuning.xp_for(2)
	copy.take_state(more, false)
	assert_signal_emitted_with_parameters(copy, "leveled", [S.BUILDING, 2])


# --- Construcción --------------------------------------------------------------------------------

func test_a_finished_bench_craft_is_practice_and_levels_shorten_the_work() -> void:
	var recipe := _recipe(&"test_practica_bench", 10.0)
	assert_almost_eq(body.crafter.recipe_time(recipe), 10.0, 0.0001)
	assert_true(body.crafter.start(recipe, bench))
	body.crafter.advance(5.0)
	assert_eq(practica.xp(S.BUILDING), 0, "half a craft teaches nothing")
	body.crafter.cancel()
	_craft(body, bench, recipe)
	assert_eq(practica.xp(S.BUILDING), tuning.event_xp[PracticaTuning.CRAFT])
	for i: int in 20:
		if practica.level(S.BUILDING) < 1:
			_craft(body, bench, recipe)
	assert_almost_eq(body.crafter.recipe_time(recipe), 10.0 / (1.0 + tuning.effect_per_level[S.BUILDING]), 0.0001, "level 1 works faster")


func test_a_mecanico_is_at_2_14_times_at_level_1_and_2_70_at_level_5() -> void:
	var raft := _recipe(&"test_practica_raft", 100.0, S.BUILDING)
	assert_almost_eq(body.crafter.recipe_time(raft), 100.0, 0.0001, "no background, no level: the recipe's time")
	Oficio.of(body).set_background(&"mecanico")
	# oficio-cierto: his kit's pliers build ×1.5 while carried (equipment); this measures the
	# background and the practice alone, so the kit is set aside.
	PeopleRig.empty_hands(body)
	assert_almost_eq(body.crafter.recipe_time(raft), 100.0 / 2.14, 0.0001, "the background's 2x times level 1's 1.07")
	for i: int in 200:
		practica.practise(S.BUILDING, PracticaTuning.VESSEL_BUILT)
	assert_almost_eq(body.crafter.recipe_time(raft), 100.0 / 2.70, 0.0001, "2x times level 5's 1.35")


func test_a_vessel_and_a_mend_are_worth_more_than_a_craft() -> void:
	var vessel := RecipeData.new()
	vessel.id = &"test_practica_vessel"
	vessel.output_kind = RecipeData.OutputKind.VESSEL
	var mend := RecipeData.new()
	mend.id = &"test_practica_mend"
	mend.output_kind = RecipeData.OutputKind.VESSEL_REPAIR
	body.crafter.crafted.emit(vessel)
	assert_eq(practica.xp(S.BUILDING), tuning.event_xp[PracticaTuning.VESSEL_BUILT])
	body.crafter.crafted.emit(mend)
	assert_eq(practica.xp(S.BUILDING), tuning.event_xp[PracticaTuning.VESSEL_BUILT] + tuning.event_xp[PracticaTuning.MEND])
	assert_gt(tuning.event_xp[PracticaTuning.VESSEL_BUILT], tuning.event_xp[PracticaTuning.MEND])
	assert_gt(tuning.event_xp[PracticaTuning.MEND], tuning.event_xp[PracticaTuning.CRAFT])


# --- Medicina ------------------------------------------------------------------------------------

func test_a_medicine_used_is_practice_and_a_medico_gets_more_health_from_it() -> void:
	var aloe := GameState.content.get_entry(&"items", &"aloe") as ItemData
	var heal: float = 0.0
	var healing: EffectData = null
	for effect: EffectData in aloe.uses[0].effects:
		if effect.kind == EffectData.Kind.METER_ADD and effect.meter == M.HEALTH:
			heal += effect.amount
			healing = effect
	assert_gt(heal, 0.0)
	body.inventory.add(&"aloe", 2)
	body.inventory.add(&"sea_grapes", 1)
	body.meters.health = 50.0
	assert_true(ItemUser.use(body, 0, 0))
	assert_almost_eq(body.meters.health, 50.0 + heal, 0.0001, "no level: the item's own health")
	assert_eq(practica.xp(S.MEDICINE), tuning.event_xp[PracticaTuning.HEAL])
	assert_eq(healing.amount, heal, "the item's file is not touched")
	practica.practise(S.MEDICINE, PracticaTuning.REVIVE)
	var level: int = practica.level(S.MEDICINE)
	assert_gt(level, 0)
	body.meters.health = 50.0
	assert_true(ItemUser.use(body, 0, 0))
	assert_almost_eq(body.meters.health, 50.0 + heal * (1.0 + level * tuning.effect_per_level[S.MEDICINE]), 0.0001, "each level adds its share")
	# Something that is no medicine teaches nothing.
	var before: int = practica.xp(S.MEDICINE)
	var water: int = body.inventory.slots.find_custom(func(slot: InventorySlot) -> bool: return slot.item_id == &"sea_grapes")
	body.meters.hunger = 10.0
	body.meters.thirst = 10.0
	assert_true(ItemUser.use(body, water, 0), "the grapes are eaten")
	assert_eq(practica.xp(S.MEDICINE), before)


# --- Pesca and Navegación on a crossing -----------------------------------------------------------

func test_solo_a_crossing_finished_alive_is_practice_and_a_fall_costs_less_with_levels() -> void:
	var crossing := CrossingRig.make(self, &"raft", 1, 100.0, 65.0)
	var rider := crossing.body_of(1)
	var own: Practica = Practica.of(rider)
	rider.meters.energy = 100.0
	crossing.throw_in(1)
	assert_almost_eq(rider.meters.energy, 100.0 - crossing.tuning.fall_in_energy, 0.0001, "no level: the whole fall")
	crossing.bring_aboard(1)
	CrossingRig.run(crossing, 66.0)
	assert_true(crossing.finished)
	assert_eq(own.xp(S.NAVIGATION), tuning.event_xp[PracticaTuning.CROSSING] + tuning.crossing_xp_per_min, "the crossing and its one whole minute")
	assert_eq(own.level(S.NAVIGATION), 1)
	# The next crossing: the fall costs less.
	var next := CrossingRig.launch_on(crossing.session(), &"raft", [1] as Array[int], 100.0, 30.0)
	rider.meters.energy = 100.0
	next.throw_in(1)
	assert_almost_eq(rider.meters.energy, 100.0 - next.tuning.fall_in_energy / (1.0 + tuning.effect_per_level[S.NAVIGATION]), 0.0001)


func test_solo_a_rider_who_dies_on_the_way_learns_nothing() -> void:
	var crossing := CrossingRig.make(self, &"raft", 1, 100.0, 20.0)
	var rider := crossing.body_of(1)
	rider.meters.solo = true
	rider.meters.dead = true
	CrossingRig.run(crossing, 21.0)
	assert_true(crossing.finished)
	assert_eq(Practica.of(rider).xp(S.NAVIGATION), 0)


func test_solo_a_fish_landed_on_the_stern_line_is_practice() -> void:
	var troll: TrollTuning = TrollTuning.standard()
	var crossing := CrossingRig.make(self, &"raft", 1, 100.0, 90.0)
	var rider := crossing.body_of(1)
	for slot: InventorySlot in rider.inventory.slots:
		slot.clear()
	rider.inventory.add(&"fishing_line", 1)
	rider.held_slot = ToolVerbs.NO_SLOT
	rider.global_position = crossing.troll.point.global_position
	crossing.troll.bites = [10.0] as Array[float]
	CrossingRig.hold(crossing, rider, troll.cast_hold_s + 0.1)
	CrossingRig.release(crossing, rider)
	CrossingRig.run(crossing, 10.1 - crossing.elapsed_s)
	CrossingRig.hold(crossing, rider, 0.1)
	var spent: float = 0.0
	while crossing.troll.state == CrossingTroll.State.FIGHT and spent < 30.0:
		rider.intent = MoveIntent.new() if crossing.troll.running else MoveIntent.create(Vector2.ZERO, false, false, true)
		CrossingRig.run(crossing, CrossingRig.STEP_S)
		spent += CrossingRig.STEP_S
	rider.intent = MoveIntent.new()
	assert_eq(crossing.troll.outcome, CrossingTroll.Outcome.LANDED)
	assert_eq(Practica.of(rider).xp(S.FISHING), tuning.event_xp[PracticaTuning.LINE_CATCH])


# --- Pesca on a reef ------------------------------------------------------------------------------

func test_solo_a_cast_that_brings_fish_up_is_practice_and_levels_shorten_the_hold() -> void:
	var food: FoodTuning = FoodTuning.standard()
	var reef := FoodReef.new()
	await reef.land(self, settings_path)
	var fisher := reef.body
	var own: Practica = Practica.of(fisher)
	var work: HandWork = fisher.crafter.hand_work
	reef.in_hand(&"net")
	reef.stand_on(reef.cell_of(food.cast_terrain))
	assert_eq(work.verb_for(fisher), HandWork.Verb.CAST)
	var level: int = own.level(S.FISHING)
	var had: int = own.xp(S.FISHING)
	assert_almost_eq(work.hold_time_for(fisher), food.cast_hold_s / (1.0 + level * tuning.effect_per_level[S.FISHING]), 0.0001)
	HandWork.roll = func() -> float: return 0.0
	assert_eq(work.work(fisher), HandWork.Verb.CAST)
	if food.cast_weights[0] > 0:
		assert_eq(own.xp(S.FISHING), had, "an empty net teaches nothing")
	HandWork.roll = func() -> float: return 0.999
	fisher.meters.energy = 100.0
	assert_eq(work.work(fisher), HandWork.Verb.CAST)
	assert_gt(fisher.inventory.count_id(food.cast_item_id), 0)
	assert_eq(own.xp(S.FISHING), had + tuning.event_xp[PracticaTuning.CAST_CATCH])
	for i: int in 20:
		own.practise(S.FISHING, PracticaTuning.CAST_CATCH)
		if own.level(S.FISHING) > level:
			break
	assert_almost_eq(work.hold_time_for(fisher), food.cast_hold_s / (1.0 + (level + 1) * tuning.effect_per_level[S.FISHING]), 0.0001, "the next level casts faster")


func test_solo_la_nasas_catch_is_practice_and_a_fishers_bait_has_better_odds() -> void:
	var food: FoodTuning = FoodTuning.standard()
	var reef := FoodReef.new()
	await reef.land(self, settings_path)
	var fisher := reef.body
	var own: Practica = Practica.of(fisher)
	var recipe := GameState.content.get_entry(&"recipes", &"nasa") as RecipeData
	fisher.inventory.add(&"driftwood", 2)
	reef.in_hand(&"rope")
	reef.stand_on(reef.built().landing_cells()[0])
	reef.hold(recipe.time_s)
	reef.let_go()
	var traps: Array[Node2D] = reef.structures(&"nasa")
	assert_eq(traps.size(), 1)
	if traps.is_empty():
		return
	assert_eq(own.xp(S.BUILDING), tuning.event_xp[PracticaTuning.CRAFT], "the trap set on the ground is a craft")
	var trap := traps[0] as Nasa
	trap.set_physics_process(false)
	trap.climate = ClimateState.new()
	var row: NasaRow = food.nasa_row(&"fish_raw")
	assert_lt(row.chance, 1.0, "the row leaves room for luck")
	# A roll just over the odds this hand has: nothing now, a catch one level later.
	var level: int = own.level(S.FISHING)
	var share: float = tuning.effect_per_level[S.FISHING]
	var just_over: float = row.chance * (1.0 + level * share) + 0.01
	assert_lt(just_over, minf(row.chance * (1.0 + (level + 1) * share), 1.0))
	Nasa.roll = func() -> float: return just_over
	reef.in_hand(&"fish_raw", 2)
	trap.interactable.interacted.emit(fisher)
	assert_eq(trap.state, Nasa.State.BAITED)
	trap.climate.phase = DataEnums.DayPhase.NIGHT
	trap.advance(food.nasa_min_night_s)
	trap.climate.phase = DataEnums.DayPhase.DAWN
	trap.advance(0.1)
	assert_eq(trap.state, Nasa.State.EMPTY, "at this level the dice miss")
	for i: int in 20:
		own.practise(S.FISHING, PracticaTuning.CAST_CATCH)
		if own.level(S.FISHING) > level:
			break
	var had: int = own.xp(S.FISHING)
	trap.climate.phase = DataEnums.DayPhase.DAY
	trap.advance(1.0)
	await wait_process_frames(2)
	trap.interactable.interacted.emit(fisher)
	assert_eq(trap.state, Nasa.State.BAITED)
	trap.climate.phase = DataEnums.DayPhase.NIGHT
	trap.advance(food.nasa_min_night_s)
	trap.climate.phase = DataEnums.DayPhase.DAWN
	trap.advance(0.1)
	assert_eq(trap.state, Nasa.State.FULL, "one level more: the same dice bring a catch")
	assert_eq(own.xp(S.FISHING), had, "the catch lying in the trap teaches nothing yet")
	trap.interactable.interacted.emit(fisher)
	assert_gt(fisher.inventory.count_id(trap.catch_id if not trap.catch_id.is_empty() else row.catch_id), 0)
	assert_eq(own.xp(S.FISHING), had + tuning.event_xp[PracticaTuning.NASA_CATCH])


func test_a_lobster_out_of_its_trap_is_practice_and_one_picked_off_the_sand_is_not() -> void:
	var lying := CoopSession.WORLD_ITEM_SCENE.instantiate() as WorldItem
	lying.item_id = &"lobster"
	add_child_autofree(lying)
	lying.interactable.interacted.emit(body)
	assert_eq(body.inventory.count_id(&"lobster"), 1)
	assert_eq(practica.xp(S.FISHING), 0, "a press off the sand is no fishing")
	var trapped := CoopSession.WORLD_ITEM_SCENE.instantiate() as WorldItem
	trapped.item_id = &"lobster"
	trapped.harvest_hold_s = 5.0
	add_child_autofree(trapped)
	trapped.interactable.interacted.emit(body)
	assert_eq(body.inventory.count_id(&"lobster"), 2)
	assert_eq(practica.xp(S.FISHING), tuning.event_xp[PracticaTuning.TRAP_CATCH])


# --- exactly 1 player, offline, through the shell -------------------------------------------------

func test_solo_bench_crafts_earn_a_level_the_notice_says_so_and_the_menu_lists_it() -> void:
	var saved := GameSettings.new(settings_path)
	saved.name_asked = true
	saved.background_id = &"pescador"
	saved.save()
	var shell := SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	shell.seed_source = func() -> int: return 7
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	assert_true(shell.session.multiplayer.multiplayer_peer is OfflineMultiplayerPeer, "offline: no port, no second peer")
	assert_eq(shell.session.peer_ids().size(), 1)
	var player: PlayerBody = shell.session.body(1)
	player.player_input.enabled = false
	shell.island.with_creatures = false
	var own: Practica = Practica.of(player)
	assert_eq(own.level(S.FISHING), 1, "the Pescador lands with Pesca 1")
	assert_eq(own.level(S.BUILDING), 0)
	var station := shell.session.get_node(BENCH) as Workbench
	player.global_position = station.global_position + Vector2(0.0, 10.0)
	var recipe := RecipeData.new()
	recipe.id = &"test_practica_solo"
	recipe.time_s = 4.0
	player.crafter.register(recipe)
	var slow: float = player.crafter.recipe_time(recipe)
	var crafts: int = 0
	while own.level(S.BUILDING) < 1 and crafts < 20:
		_craft(player, station, recipe)
		crafts += 1
	assert_eq(crafts, ceili(float(tuning.xp_for(1)) / tuning.event_xp[PracticaTuning.CRAFT]), "as many crafts as the table asks")
	assert_eq(own.level(S.BUILDING), 1)
	assert_almost_eq(player.crafter.recipe_time(recipe), slow / (1.0 + tuning.effect_per_level[S.BUILDING]), 0.0001, "and the next craft is shorter")
	assert_eq(shell.hud.notice.shown_text(), "Le vas cogiendo la vuelta: Construcción 1. Trabajas un 7% más rápido.", "the notice row says so")
	assert_true(shell.hud.pause_menu.open())
	assert_true(shell.hud.pause_menu.practica_row.visible)
	assert_eq(shell.hud.pause_menu.practica_row.text, "Pes 1 · Con 1 · Med 0 · Nav 0")
	shell.hud.pause_menu.resume()


func test_the_menus_row_fits_its_window_in_both_languages() -> void:
	var menu := MENU_SCENE.instantiate() as PauseMenu
	add_child_autofree(menu)
	var font: Font = menu.practica_row.get_theme_font(&"font")
	var size: int = menu.practica_row.get_theme_font_size(&"font_size")
	for i: int in 200:
		for skill: DataEnums.Skill in tuning.skills:
			practica.practise(skill, PracticaTuning.REVIVE)
	for locale: String in ["es", "en"]:
		var text: String = practica.row_text(locale)
		assert_lte(font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x, 240.0, text)
