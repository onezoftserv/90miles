extends GutTest
## lo-que-cuesta with exactly 1 player, offline, through the shell: what a press takes is said before it is
## made (inventory-hud "A press says what it takes"), what is refused says why, and nothing is spent on a
## meter with no room for it (crafting-inventory "An effect's limit", "Useful gains").

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const FRAME_S: float = 0.1
const M := DataEnums.Meter

var settings_path: String = UserTmp.path("test_lo_que_cuesta_settings.cfg")
var shell: GameShell
var hud: RunHud
var body: PlayerBody
var words: HudText = HudText.load_default()


func before_each() -> void:
	_forget()
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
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
	assert_eq(shell.session.peer_ids().size(), 1, "exactly one player")


func after_each() -> void:
	WeatherManager.sky.weather.rolls_enabled = true
	WeatherManager.stop()
	NetManager.leave()
	_forget()


func _forget() -> void:
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


# The raft's site on the first island with everything its stages take put in.
func _raft_site() -> BuildSite:
	for node: Node in get_tree().get_nodes_in_group(BuildSite.GROUP):
		var site := node as BuildSite
		if site != null and shell.session.is_ancestor_of(site) and site.recipe != null and site.recipe.is_staged():
			var all: Dictionary[StringName, int] = site.missing_items()
			site.put_in(all)
			body.global_position = site.global_position + Vector2(0.0, 14.0)
			return site
	return null


func _hold(held: bool) -> void:
	body.intent = MoveIntent.create(Vector2.ZERO, false, false, held)
	hud.prompt.tick(FRAME_S)


# --- the raft -------------------------------------------------------------------------------------

func test_solo_the_raft_says_what_the_stage_takes_before_the_press() -> void:
	var site := _raft_site()
	assert_not_null(site)
	assert_true(site.stage_missing_items().is_empty(), "the first stage is all in")
	var bar: Array[float] = [-1.0]
	var price: Vector2 = body.crafter.price_of(site.recipe, site.stage_end(0))
	assert_almost_eq(price.x, site.recipe.work_energy_per_s * body.crafter.recipe_time(site.recipe) * site.stage_end(0), 0.001, "at their own pace")
	var said: PackedStringArray = InteractPrompt.build_lines(site, body, words, "es", bar)
	assert_true(said.has("Esta etapa: Energía -%d, Sed -%d" % [roundi(price.x), roundi(price.y)]), "%s" % said)
	assert_true(InteractPrompt.build_lines(site, body, words, "en", bar).has("This stage: Energy -%d, Thirst -%d" % [roundi(price.x), roundi(price.y)]))
	# Half of it done, half of it left to pay.
	site.work(site.stage_end(0) * 0.5)
	said = InteractPrompt.build_lines(site, body, words, "es", bar)
	assert_true(said.has("Esta etapa: Energía -%d, Sed -%d" % [roundi(price.x * 0.5), roundi(price.y * 0.5)]), "%s" % said)


func test_solo_the_price_is_what_the_work_really_takes() -> void:
	var site := _raft_site()
	body.meters.energy = 100.0
	var price: Vector2 = body.crafter.price_of(site.recipe, site.stage_end(0))
	var thirst: float = body.meters.thirst
	body.intent = MoveIntent.create(Vector2.ZERO, false, false, true)
	assert_true(body.crafter.start_work(site))
	for i: int in 1000:
		if site.progress() >= site.stage_end(0) - 0.0001:
			break
		body.crafter.advance(0.1)
	assert_almost_eq(100.0 - body.meters.energy, price.x, 0.2, "the energy it said")
	assert_almost_eq(thirst - body.meters.thirst, price.y, 0.2, "and the thirst")


func test_solo_with_less_strength_than_the_job_asks_the_price_is_true_too() -> void:
	var site := _raft_site()
	body.meters.energy = 10.0
	body.meters.thirst = 100.0
	var full: float = site.recipe.work_energy_per_s * body.crafter.recipe_time(site.recipe) * site.stage_end(0)
	var price: Vector2 = body.crafter.price_of(site.recipe, site.stage_end(0))
	assert_gt(full, 10.0)
	assert_almost_eq(price.x, 10.0, 0.001, "what they have, not what the job would ask")
	assert_gt(price.y, 10.0, "and the slow rest of it, in thirst")
	body.intent = MoveIntent.create(Vector2.ZERO, false, false, true)
	assert_true(body.crafter.start_work(site))
	var held_s: float = 0.0
	while site.progress() < site.stage_end(0) - 0.0001 and held_s < 400.0:
		body.crafter.advance(0.1)
		held_s += 0.1
	assert_almost_eq(10.0 - body.meters.energy, price.x, 0.2)
	assert_almost_eq(100.0 - body.meters.thirst, price.y, 0.5)
	# And the seconds a list says.
	var twist := GameState.content.get_entry(&"recipes", &"rope_twist") as RecipeData
	body.meters.energy = 5.0
	assert_eq(CraftList.takes_line(twist, body.crafter, words, "es"), "Toma 50 s · Energía -5")


func test_solo_with_no_strength_a_press_names_no_price() -> void:
	for node: Node in get_tree().get_nodes_in_group(Interactable.GROUP):
		var palm := node.get_parent() as Palm
		if palm == null or palm.coconuts <= 0:
			continue
		assert_gt(palm.interactable.energy_for(body), 0.0)
		assert_string_contains(" ".join(hud.prompt._lines_for(palm.interactable)), "Energía -")
		body.meters.energy = 0.0
		assert_false(" ".join(hud.prompt._lines_for(palm.interactable)).contains("Energía"), "a body with none pays none")
		return
	fail_test("a palm to climb")


func test_solo_one_press_holds_and_how_to_let_go_stays() -> void:
	_raft_site()
	var was: bool = PlayerInput.one_press
	PlayerInput.one_press = true
	body.meters.energy = 0.0
	_hold(true)
	body.player_input._interact.on = true
	_hold(true)
	assert_true(body.hud_keeps_press and body.player_input.keeps_press(), "the button is up and the work goes on")
	var working: PackedStringArray = hud.prompt.lines()
	PlayerInput.one_press = was
	assert_eq(working[0], "[E] Soltar", "%s" % working)
	assert_eq(working[1], "Sin fuerzas: come o descansa.", "%s" % working)


func test_solo_worn_out_the_reason_stays_while_they_work() -> void:
	var site := _raft_site()
	hud.prompt.tick(FRAME_S)
	assert_eq(hud.prompt.target, site.interactable if &"interactable" in site else hud.prompt.target)
	body.meters.energy = 0.0
	_hold(false)
	var idle: PackedStringArray = hud.prompt.lines()
	assert_true(idle.has("Sin fuerzas: come o descansa."), "%s" % idle)
	for line: String in idle:
		assert_false(line.begins_with("Esta etapa: Energía"), "no energy to pay with: %s" % line)
	var thirst: float = body.crafter.price_of(site.recipe, site.stage_end(0)).y
	assert_true(idle.has("Esta etapa: Sed -%d" % roundi(thirst)), "but the slow work takes its Sed: %s" % idle)
	_hold(true)
	_hold(true)
	var working: PackedStringArray = hud.prompt.lines()
	assert_true(working.has("Sin fuerzas: come o descansa."), "why it goes so slowly, all the while: %s" % working)
	body.meters.energy = 60.0
	_hold(true)
	assert_false(hud.prompt.lines().has("Sin fuerzas: come o descansa."))


# --- what a press takes ---------------------------------------------------------------------------

func test_solo_a_palm_a_dig_and_a_fire_say_their_energy() -> void:
	var climbed: int = 0
	for node: Node in get_tree().get_nodes_in_group(Interactable.GROUP):
		var palm := node.get_parent() as Palm
		if palm == null or palm.coconuts <= 0:
			continue
		climbed += 1
		var cost: float = 0.0
		for effect: EffectData in palm.climb_effects:
			cost -= effect.amount if effect.meter == M.ENERGY else 0.0
		assert_gt(cost, 0.0)
		assert_eq(palm.interactable.energy_for(body), cost)
		body.inventory.add(&"machete", 1)
		body.held_slot = body.inventory.slots.find_custom(func(slot: InventorySlot) -> bool: return slot.item_id == &"machete")
		assert_eq(palm.interactable.energy_for(body), 0.0, "knocked down from the ground it costs nothing")
		break
	assert_eq(climbed, 1, "a palm to climb")
	var parts := PackedStringArray(["[E] Subirte a", "Mata de coco"])
	assert_eq(InteractPrompt.with_time(parts, 3.0, words, "es", 5.0)[1], "Mata de coco (Energía -5)", "a short one says its price alone")
	assert_eq(InteractPrompt.with_time(parts, 12.0, words, "en", 10.0)[1], "Mata de coco (12 s, Energy -10)")
	assert_eq(InteractPrompt.with_time(parts, 18.0, words, "es", 10.0, true)[1], "Mata de coco (18 s, manos mojás, Energía -10)", "and why it is that long")
	assert_eq(InteractPrompt.with_time(parts, 3.0, words, "es", 4.0)[1], "Mata de coco", "a cast's 4 floats up instead")


# On the sand near the start with nothing else in reach, so that `thing`, laid there, is what the prompt names.
func _only(thing: Interactable) -> void:
	for node: Node in get_tree().get_nodes_in_group(Interactable.GROUP):
		var other := node as Interactable
		if other != null and other != thing and not other is GroundCraft and other.distance_from(body.global_position) < 64.0:
			other.enabled = false
	if thing != null:
		shell.session.add_child(thing)
		thing.global_position = body.global_position


func test_solo_the_prompt_over_a_mound_and_the_lagoon() -> void:
	var mound := BuriedCache.new()
	_only(mound)
	hud.prompt.tick(FRAME_S)
	assert_eq(hud.prompt.target, mound)
	assert_string_contains(" ".join(hud.prompt.lines()), "Energía -5")
	body.meters.energy = 3.0
	hud.prompt.tick(FRAME_S)
	assert_false(" ".join(hud.prompt.lines()).contains("Energía -5"), "nobody pays what they do not have")
	mound.free()
	body.meters.energy = 100.0
	var shore := DrinkSpot.new()
	shore.effects = (load("res://resources/islands/coast_cay.tres") as IslandLayoutData).drink_effects
	_only(shore)
	body.meters.thirst = 40.0
	hud.prompt.tick(FRAME_S)
	assert_eq(hud.prompt.target, shore)
	assert_true(hud.prompt.lines().has("Sed +10 · Sed -5 a los 30 s"), "%s" % hud.prompt.lines())


func test_solo_the_prompt_over_a_fire_to_light() -> void:
	_only(null)
	var fire := GameState.content.get_entry(&"recipes", &"small_fire") as RecipeData
	for id: StringName in fire.inputs:
		body.inventory.add(id, fire.inputs[id])
	body.inventory.add(&"dry_grass", 1)
	assert_true(body.crafter.can_craft(fire))
	hud.prompt.tick(FRAME_S)
	assert_true(hud.prompt.target is GroundCraft, "%s" % hud.prompt.lines())
	var said: String = " ".join(hud.prompt.lines())
	assert_string_contains(said, "Energía -10")
	assert_false(said.contains("manos mojás"))
	body.meters.set_status(DataEnums.Status.SOAKED, true)
	body.meters.energy = 6.0
	hud.prompt.tick(FRAME_S)
	said = " ".join(hud.prompt.lines())
	assert_string_contains(said, "s, manos mojás, Energía -6", "what it takes of the 6 they have")


func test_solo_the_list_says_the_price_of_the_work() -> void:
	var twist := GameState.content.get_entry(&"recipes", &"rope_twist") as RecipeData
	assert_eq(CraftList.takes_line(twist, body.crafter, words, "es"), "Toma 20 s · Energía -10")
	body.meters.energy = 0.0
	assert_eq(CraftList.takes_line(twist, body.crafter, words, "es"), "Toma %d s" % ceili(body.crafter.seconds_now(twist)), "with none left there is none to pay")
	var fire := GameState.content.get_entry(&"recipes", &"small_fire") as RecipeData
	body.meters.set_status(DataEnums.Status.SOAKED, true)
	assert_string_contains(CraftList.takes_line(fire, body.crafter, words, "es"), "s, manos mojás")


func test_solo_brackish_water_says_that_it_takes_half_back() -> void:
	var spot := DrinkSpot.new()
	add_child_autofree(spot)
	var cay := load("res://resources/islands/coast_cay.tres") as IslandLayoutData
	spot.effects = cay.drink_effects
	body.meters.thirst = 40.0
	assert_eq(spot.effect_text(body, words, "es"), "Sed +10 · Sed -5 a los 30 s")
	assert_eq(spot.effect_text(body, words, "en"), "Thirst +10 · Thirst -5 after 30 s")
	body.meters.thirst = 97.0
	assert_string_starts_with(spot.effect_text(body, words, "es"), "Sed +10 (cabían 3)")


func test_solo_raw_food_says_how_bad_it_is_and_its_card_how_often() -> void:
	body.background_id = &"maestro"
	# Hungry and tired: with nothing to gain, "(cabían 0)" twice takes the room, and the row leaves out how bad.
	body.meters.hunger = 40.0
	body.meters.energy = 40.0
	var crab := GameState.content.get_entry(&"items", &"crab_raw") as ItemData
	assert_string_contains(EffectLine.text(crab.uses[0], body, null, words, "es"), "A veces veneno (Salud -20 en 30 s)")
	assert_string_contains(" · ".join(EffectLine.parts(crab.uses[0], body, null, words, "es", true)), "A veces veneno (30 %: Salud -20 en 30 s)")
	assert_string_contains(" · ".join(EffectLine.parts(crab.uses[0], body, null, words, "en", true)), "Sometimes poison (30%: Health -20 over 30 s)")


func test_solo_the_promise_says_its_real_price() -> void:
	var tuning := load("res://resources/promesa_tuning.tres") as PromesaTuning
	for locale: String in ["es", "en"]:
		assert_string_contains(words.prompt_label(PromisePoint.PROMPT, locale), "-%d" % roundi(tuning.health_cost), locale)


# --- what is refused says why ---------------------------------------------------------------------

func test_solo_too_tired_to_dive_is_said_once_a_press() -> void:
	var sea := Vector2i(-1, -1)
	for y: int in 200:
		for x: int in 200:
			if sea.x < 0 and body.terrain.terrain_at(Vector2i(x, y)) == DataEnums.Terrain.DEEP:
				sea = Vector2i(x, y)
	assert_gte(sea.x, 0, "deep water somewhere")
	body.position = IslandLayout.cell_center(sea)
	var line: String = words.line(&"no_dive", "es")
	assert_string_contains(line, "%d" % roundi(MovementModel.DIVE_ENERGY_COST))
	body.meters.energy = 50.0
	body.intent = MoveIntent.create(Vector2.ZERO, false, true)
	hud._say_no_dive()
	assert_false(hud.notice.has_line(line), "with the strength for it nothing is said")
	body.intent = MoveIntent.new()
	hud._say_no_dive()
	body.meters.energy = MovementModel.DIVE_ENERGY_COST
	var step: MovementStep = MovementModel.new().step(DataEnums.Terrain.DEEP, Vector2.ZERO, body.meters.energy, MoveIntent.create(Vector2.ZERO, false, true), 0.1)
	assert_ne(step.movement, MovementStep.Move.DIVE, "the rule refuses it")
	body.intent = MoveIntent.create(Vector2.ZERO, false, true)
	hud._say_no_dive()
	assert_true(hud.notice.has_line(line), "and the notice says why")
	hud.notice.clear()
	assert_false(hud.notice.has_line(line))
	hud._say_no_dive()
	assert_false(hud.notice.has_line(line), "once a press, however long it is held")
	# Whoever ran dry does not go under until they have their breath, with more than a dive costs too.
	var rests: String = words.line(&"dive_tired", "es")
	for energy: float in [MovementModel.DIVE_ENERGY_COST - 5.0, MovementModel.DIVE_ENERGY_COST + 5.0]:
		body.intent = MoveIntent.new()
		hud._say_no_dive()
		body.winded = true
		body.meters.energy = energy
		body.intent = MoveIntent.create(Vector2.ZERO, false, true)
		hud._say_no_dive()
		assert_true(hud.notice.has_line(rests), "float first, says the notice at %s" % energy)
		assert_false(hud.notice.has_line(line), "and names no number that would not be enough")
		hud.notice.clear()
	body.winded = false
	body.position = Vector2(-4000.0, -4000.0)


func test_solo_a_nest_says_what_kicking_it_takes_and_when_they_cannot() -> void:
	var rig := CreatureRig.make(self)
	rig.world.phase = DataEnums.DayPhase.DAY
	var nest: Creature = rig.creature(&"crab_nest", Vector2i(3, 10))
	var lone: PlayerBody = rig.player(Vector2i(4, 10))
	var cost: float = rig.world.threat.kick_energy
	lone.meters.energy = cost
	assert_eq(nest.interactable.energy_for(lone), cost)
	assert_gt(nest.interactable.hold_time_for(lone), 0.0)
	assert_eq(InteractPrompt.waiting_lines(nest.interactable, lone, words, "es"), PackedStringArray())
	lone.meters.energy = cost - 1.0
	assert_eq(InteractPrompt.waiting_lines(nest.interactable, lone, words, "es"), PackedStringArray(["Sin fuerzas: come o descansa."]))
	assert_eq(nest.interactable.hold_time_for(lone), 0.0, "no ring to fill for nothing")
	assert_false(nest.shoo(lone), "the host refuses it")
	assert_eq(lone.meters.energy, cost - 1.0, "and takes nothing")


# --- nothing spent for nothing --------------------------------------------------------------------

func test_solo_a_gain_that_comes_once_waits_for_room() -> void:
	var cheer := EffectData.new()
	cheer.meter = M.MORALE
	cheer.amount = 5.0
	cheer.limit = EffectData.Limit.ONCE_PER_DAY
	body.meters.set_value(M.MORALE, 100.0)
	EffectApplier.apply(cheer, body, null)
	assert_true(EffectApplier.still_to_be_had(cheer, body, null), "full: today's is still to be had")
	body.meters.set_value(M.MORALE, 60.0)
	EffectApplier.apply(cheer, body, null)
	assert_eq(body.meters.morale, 65.0)
	assert_false(EffectApplier.still_to_be_had(cheer, body, null), "and now it is spent")
	EffectApplier.apply(cheer, body, null)
	assert_eq(body.meters.morale, 65.0, "once a day, no more than before")


func test_solo_after_a_promise_a_remedy_that_gives_nothing_is_refused() -> void:
	var tuning := load("res://resources/promesa_tuning.tres") as PromesaTuning
	assert_true(body.meters.make_promise(tuning.health_cost, tuning.rise_health, tuning.floor_max))
	assert_eq(body.meters.room_for(M.HEALTH), 0.0, "80 of 80")
	var heal := EffectData.new()
	heal.meter = M.HEALTH
	heal.amount = 5.0
	var use := ItemUseData.new()
	use.effects = [heal]
	assert_true(UseOutcome.changes_nothing(use, body, null), "nothing to heal: not spent")
	assert_eq(UseOutcome.useful_gains(use, body, null)[0].x, 0.0, "and it says so")
	body.meters.health = 70.0
	assert_false(UseOutcome.changes_nothing(use, body, null))
	assert_eq(UseOutcome.useful_gains(use, body, null)[0].x, 5.0)
