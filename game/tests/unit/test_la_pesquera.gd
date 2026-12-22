extends GutTest
## la-pesquera (crafting-inventory "The spear in hand", "The line in hand", "The lure and Pesca
## shorten the wait"), with exactly 1 player, offline, on a reef with no bench: a lone player strikes
## fish with the spear in the wading water and casts the line where deep water is near, by timed
## holds; the dice decide the catch, the tools wear as the tuning says, the lure halves the line's
## wait and a catch is Pesca practice.

const T := DataEnums.Terrain
const SPEAR: StringName = &"spear"
const LINE: StringName = &"fishing_line"
const LURE: StringName = &"lure"

var settings_path: String = UserTmp.path("test_la_pesquera_settings.cfg")
var tuning: FoodTuning = FoodTuning.standard()
var reef: FoodReef


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	reef = FoodReef.new()


func after_each() -> void:
	HandWork.roll = Callable()
	WeatherManager.stop()
	NetManager.leave()
	if FileAccess.file_exists(settings_path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(settings_path))
	# The profile beside it carries levels and keepsakes from run to run.
	if FileAccess.file_exists(Perfil.path_beside(settings_path)):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(Perfil.path_beside(settings_path)))


func _item(id: StringName) -> ItemData:
	return GameState.content.get_entry(&"items", id) as ItemData


# Whether deep water lies within the line's reach of `cell` on the reef.
func _near_deep(cell: Vector2i) -> bool:
	var reach: int = tuning.line_reach_tiles
	for dy: int in range(-reach, reach + 1):
		for dx: int in range(-reach, reach + 1):
			if reef.built().terrain.terrain_at(cell + Vector2i(dx, dy)) == T.DEEP:
				return true
	return false


# The nearest cell the player can walk to from the landing for which `wanted` holds, or (-1, -1).
func _walkable_cell(wanted: Callable) -> Vector2i:
	var walk: Dictionary[Vector2i, int] = reef.built().walk_distances_from(reef.built().landing_cells()[0])
	var best := Vector2i(-1, -1)
	for cell: Vector2i in walk:
		if wanted.call(cell) and (best.x < 0 or walk[cell] < walk[best]):
			best = cell
	return best


# The Pesca factor of the reef's player (the install's default Pescador starts at Pesca 1).
func _pesca(body: PlayerBody) -> float:
	return Practica.fishing_factor(body)


func test_the_numbers_are_data() -> void:
	assert_true(_item(SPEAR).capabilities.has(DataEnums.Capability.SPEAR_FISH), "the spear spear-fishes")
	assert_true(_item(LINE).capabilities.has(DataEnums.Capability.LINE_FISH), "the line line-fishes")
	assert_eq(tuning.spear_terrain, tuning.cast_terrain, "the spear strikes from the net's wading water")
	assert_almost_eq(tuning.spear_hold_s, 3.0, 0.001)
	assert_almost_eq(tuning.spear_energy, 2.0, 0.001)
	assert_almost_eq(tuning.spear_chance, 0.35, 0.001)
	assert_eq(tuning.line_reach_tiles, 2)
	assert_almost_eq(tuning.line_hold_s, 8.0, 0.001)
	assert_almost_eq(tuning.line_chance, 0.5, 0.001)
	var lure_rate: float = 1.0
	for modifier: ModifierData in _item(LURE).modifiers:
		if modifier.stat == ModifierData.Stat.LINE_FISH_RATE:
			lure_rate = modifier.value
	assert_almost_eq(lure_rate, 2.0, 0.001, "the lure: the fish bite twice as often")


func test_one_player_spears_a_fish_in_the_shallows() -> void:
	await reef.land(self, settings_path)
	var body := reef.body
	var work: HandWork = body.crafter.hand_work
	var slot: int = reef.in_hand(SPEAR)
	reef.stand_on(reef.built().landing_cells()[0])
	assert_eq(work.verb_for(body), HandWork.Verb.NONE, "on dry sand the spear strikes nothing")
	var shallows: Vector2i = reef.cell_of([T.SHALLOWS])
	assert_gte(shallows.x, 0)
	reef.stand_on(shallows)
	assert_eq(work.verb_for(body), HandWork.Verb.SPEAR)
	assert_eq(reef.pick(), work, "nothing else there: the strike is what a press reaches")
	assert_eq(work.prompt_id_for(body), &"spear_fish")
	var hold_s: float = tuning.spear_hold_s / _pesca(body)
	assert_almost_eq(work.hold_time_for(body), hold_s, 0.001, "the Pesca level shortens it, as it does the cast")
	HandWork.roll = func() -> float: return 0.0
	var energy: float = body.meters.energy
	var xp: int = Practica.of(body).xp(DataEnums.Skill.FISHING)
	reef.hold(hold_s - 0.3)
	assert_eq(body.inventory.count_id(tuning.cast_item_id), 0, "a strike cut short brings nothing")
	assert_eq(body.inventory.slots[slot].uses_left, _item(SPEAR).durability, "and costs nothing")
	reef.let_go()
	reef.hold(hold_s + 0.2)
	reef.let_go()
	assert_eq(body.inventory.count_id(tuning.cast_item_id), 1, "one fish")
	assert_eq(body.inventory.slots[slot].uses_left, _item(SPEAR).durability - 1, "one use a strike")
	assert_almost_eq(body.meters.energy, energy - tuning.spear_energy, 0.5, "and its energy")
	assert_gt(Practica.of(body).xp(DataEnums.Skill.FISHING), xp, "a catch is Pesca practice")
	# A miss: no fish, and the point dulls all the same.
	HandWork.roll = func() -> float: return 0.99
	reef.hold(hold_s + 0.2)
	reef.let_go()
	assert_eq(body.inventory.count_id(tuning.cast_item_id), 1, "the dice brought nothing")
	assert_eq(body.inventory.slots[slot].uses_left, _item(SPEAR).durability - 2, "a missed strike still costs a use")
	# With nothing in hand the water offers nothing.
	body.held_slot = -1
	assert_eq(work.verb_for(body), HandWork.Verb.NONE)


func test_one_player_fishes_from_the_shore_with_the_line() -> void:
	await reef.land(self, settings_path)
	var body := reef.body
	var work: HandWork = body.crafter.hand_work
	var slot: int = reef.in_hand(LINE)
	var inland: Vector2i = _walkable_cell(func(cell: Vector2i) -> bool:
		return reef.built().terrain.terrain_at(cell) != T.SHALLOWS and not _near_deep(cell))
	assert_gte(inland.x, 0, "the reef has dry ground away from deep water")
	reef.stand_on(inland)
	assert_eq(work.verb_for(body), HandWork.Verb.NONE, "far from deep water the line does nothing")
	var edge: Vector2i = _walkable_cell(_near_deep)
	assert_gte(edge.x, 0, "the reef has a cell at deep water's edge")
	reef.stand_on(edge)
	assert_true(work.near_deep_water(body))
	assert_eq(work.verb_for(body), HandWork.Verb.LINE)
	assert_eq(work.prompt_id_for(body), &"line_fish")
	var hold_s: float = tuning.line_hold_s / _pesca(body)
	assert_almost_eq(work.hold_time_for(body), hold_s, 0.001)
	# No bite: the wait costs nothing.
	HandWork.roll = func() -> float: return 0.99
	var energy: float = body.meters.energy
	reef.hold(hold_s + 0.2)
	reef.let_go()
	assert_eq(body.inventory.count_id(tuning.cast_item_id), 0, "nothing bit")
	assert_eq(body.inventory.slots[slot].uses_left, _item(LINE).durability, "and the line keeps its uses")
	assert_gt(body.meters.energy, energy - 1.0, "waiting costs no energy of its own")
	# A bite: one fish, one use.
	HandWork.roll = func() -> float: return 0.0
	var xp: int = Practica.of(body).xp(DataEnums.Skill.FISHING)
	reef.hold(hold_s + 0.2)
	reef.let_go()
	assert_eq(body.inventory.count_id(tuning.cast_item_id), 1, "one fish")
	assert_eq(body.inventory.slots[slot].uses_left, _item(LINE).durability - 1, "one use for the fish")
	assert_gt(Practica.of(body).xp(DataEnums.Skill.FISHING), xp, "a catch is Pesca practice")


func test_the_lure_halves_the_lines_wait() -> void:
	await reef.land(self, settings_path)
	var body := reef.body
	var work: HandWork = body.crafter.hand_work
	reef.in_hand(LINE)
	reef.stand_on(_walkable_cell(_near_deep))
	var bare: float = work.hold_time_for(body)
	body.inventory.add(LURE, 1)
	assert_almost_eq(work.hold_time_for(body), bare / 2.0, 0.001, "the lure in the bag: half the wait")
	HandWork.roll = func() -> float: return 0.0
	reef.hold(bare / 2.0 + 0.2)
	reef.let_go()
	assert_eq(body.inventory.count_id(tuning.cast_item_id), 1, "a fish in half the time")


func test_a_try_that_brings_nothing_says_so() -> void:
	await reef.land(self, settings_path)
	var body := reef.body
	var work: HandWork = body.crafter.hand_work
	watch_signals(body)
	HandWork.roll = func() -> float: return 0.99
	reef.in_hand(SPEAR)
	reef.stand_on(reef.cell_of([T.SHALLOWS]))
	assert_eq(work.work(body), HandWork.Verb.SPEAR)
	assert_signal_emitted_with_parameters(body, "fished", [HandWork.MISSED])
	reef.in_hand(LINE)
	reef.stand_on(_walkable_cell(_near_deep))
	assert_eq(work.work(body), HandWork.Verb.LINE)
	assert_signal_emitted_with_parameters(body, "fished", [HandWork.NO_BITE])
	for key: StringName in HandWork.CATCH_LINES:
		for locale: String in ["es", "en"]:
			assert_false(HudText.load_default().line(key, locale).is_empty(), "%s in %s" % [key, locale])


# Re-pinned (lo-que-pico): it was lost, and nothing said so.
func test_a_fish_that_does_not_fit_lies_at_the_feet() -> void:
	await reef.land(self, settings_path)
	var body := reef.body
	var work: HandWork = body.crafter.hand_work
	var slot: int = reef.in_hand(SPEAR)
	# Every other slot full of something that is not fish.
	for i: int in body.inventory.slots.size():
		if i != slot and body.inventory.slots[i].is_empty():
			body.inventory.slots[i].item_id = &"driftwood"
			body.inventory.slots[i].count = body.inventory.item_for(&"driftwood").stack_size
	body.inventory.changed.emit()
	reef.stand_on(reef.cell_of([T.SHALLOWS]))
	HandWork.roll = func() -> float: return 0.0
	assert_eq(work.work(body), HandWork.Verb.SPEAR)
	assert_eq(body.inventory.count_id(tuning.cast_item_id), 0, "no room in the bag")
	assert_eq(get_tree().root.find_children("*", "WorldItem", true, false).filter(func(node: Node) -> bool: return (node as WorldItem).item_id == tuning.cast_item_id and (node as Node2D).global_position.distance_to(body.global_position) < 24.0).size(), 1, "it lies at their feet")
	assert_eq(body.inventory.slots[slot].uses_left, _item(SPEAR).durability - 1, "and the strike was spent")


func test_the_attack_button_still_swings_the_spear() -> void:
	await reef.land(self, settings_path)
	reef.in_hand(SPEAR)
	reef.stand_on(reef.cell_of([T.SHALLOWS]))
	var data := GameState.content.get_entry(&"creatures", &"land_crab") as CreatureData
	var crab := reef.session.spawn_creature(data, reef.session.to_local(reef.body.global_position) + Vector2(14, 0))
	crab.set_physics_process(false)
	assert_eq(reef.session.attack_for(1), Pelea.Outcome.KILLED, "the spear is still a weapon")
