extends GutTest
## fogon-a-bordo (crossing "The fogón at sea"; escape-routes "El fogón de lata"), with exactly 1
## player, offline:
## - the numbers and words are data; only a raft fitted with the fogón carries a stove at sea;
## - through the shell: the player lights the stove, sets a stew, launches, eats a portion at sea
##   (the first cooks the stew) and lands with the stove still burning and the portions left lying
##   by it; a stew nobody ate lands raw in the pot on the burning stove and cooks on the beach;
## - the burn time keeps counting at sea and the stove goes out at the end;
## - the squall douses it, and a cold raw stew is no portion;
## - a leak within reach comes before the stove, the stove before a paddle or the lashing;
## - a broken raft takes it down; the stove travels in the play state.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const K := CrossingBeat.Kind
const FOGON: StringName = &"raft_fogon"
const FISH: StringName = &"fish_raw"

var settings_path: String = UserTmp.path("test_fogon_a_bordo_settings.cfg")
var tuning: RaftBaseTuning


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	tuning = RaftBaseTuning.standard()


func after_each() -> void:
	WeatherManager.stop()
	NetManager.leave()
	if FileAccess.file_exists(settings_path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(settings_path))


func _fit(ids: Array) -> Array[StringName]:
	var fitted: Array[StringName] = []
	fitted.assign(ids)
	return fitted


func _fresh_of(id: StringName) -> float:
	var item := GameState.content.get_entry(&"items", id) as ItemData
	return item.spoil_s if item != null and item.spoil_s > 0.0 else -1.0


# What a lit stove with a pot of two fish carries to sea.
func _two_fish(burn_s: float = 240.0) -> Dictionary:
	return {"lit": true, "burn_left_s": burn_s, "mounted": true, "ids": [FISH, FISH] as Array[StringName], "spoiled": false, "fresh": [_fresh_of(FISH), _fresh_of(FISH)] as Array[float]}


# A raft crossing fitted with the fogón (or `fitted`), its stove seeded with `state`, the lone rider
# standing at the stove with nothing in hand.
func _at_sea(state: Dictionary, beats: Array[RefCounted] = [], fitted: Array = [FOGON], length_s: float = 60.0) -> Crossing:
	var crossing := CrossingRig.make(self, &"raft", 1, 100.0, length_s, beats, _fit(fitted))
	crossing.stove.seed(crossing, state)
	var body := crossing.body_of(1)
	body.held_slot = ToolVerbs.NO_SLOT
	if crossing.stove.point != null:
		body.global_position = crossing.stove.point.global_position
	return crossing


func _picked(crossing: Crossing) -> Interactable:
	var body := crossing.body_of(1)
	var candidates: Array[Interactable] = []
	for node: Node in get_tree().get_nodes_in_group(Interactable.GROUP):
		if node is Interactable and crossing.is_ancestor_of(node):
			candidates.append(node as Interactable)
	return InteractionPicker.pick(body.global_position, candidates, body)


func test_the_numbers_and_words_are_data() -> void:
	assert_true(tuning.sea_eat_hold_s > 0.0)
	assert_true(tuning.sea_meal_morale > 0.0)
	assert_eq(tuning.sea_doused.size(), 2, "Spanish then English")
	assert_eq(tuning.sea_eaten.size(), 2)
	var crossing_tuning := CrossingTuning.standard()
	assert_true(tuning.sea_point_priority > 0, "above a paddle, the lashing and the stern line")
	assert_true(tuning.sea_point_priority <= crossing_tuning.plug_priority, "never above a leak")
	assert_ne(HudText.load_default().prompt_verbs.get(StovePoint.PROMPT_ID, PackedStringArray()).size(), 0, "its prompt has words")


func test_only_a_raft_with_the_fogon_carries_one() -> void:
	var bare := _at_sea(_two_fish(), [], [])
	assert_false(bare.stove.aboard, "no fitting, no stove")
	assert_null(bare.stove.point)
	var fitted := _at_sea(_two_fish())
	assert_true(fitted.stove.aboard)
	assert_not_null(fitted.stove.point, "its point is on the deck")
	assert_true(fitted.stove.lit, "lit on the beach, lit at sea")
	assert_eq(fitted.stove.ids, [FISH, FISH] as Array[StringName], "the stew came aboard")


func test_solo_eats_at_sea_and_the_first_portion_cooks() -> void:
	var crossing := _at_sea(_two_fish())
	var body := crossing.body_of(1)
	body.meters.set_value(DataEnums.Meter.HUNGER, 30.0)
	body.meters.set_value(DataEnums.Meter.MORALE, 50.0)
	var items_before: int = body.inventory.slots.filter(func(slot: InventorySlot) -> bool: return not slot.is_empty()).size()
	assert_eq(_picked(crossing), crossing.stove.point, "the stove takes the press")
	var dish: StringName = crossing.stove.table.dish_for(crossing.stove.ids, false, func(id: StringName) -> ItemData: return GameState.content.get_entry(&"items", id) as ItemData)
	var units: int = crossing.stove.table.units_for(crossing.stove.ids, false, func(id: StringName) -> ItemData: return GameState.content.get_entry(&"items", id) as ItemData)
	CrossingRig.hold(crossing, body, tuning.sea_eat_hold_s + 0.2)
	CrossingRig.release(crossing, body)
	assert_true(crossing.stove.ids.is_empty(), "the stew is cooked")
	assert_eq(crossing.stove.portions, units - 1, "one portion eaten, the rest wait in the pot")
	assert_eq(crossing.stove.dish if crossing.stove.portions > 0 else dish, dish, "the dish the beach's pot would give")
	assert_gt(body.meters.value(DataEnums.Meter.HUNGER), 50.0, "it fed them")
	assert_gt(body.meters.value(DataEnums.Meter.MORALE), 52.0, "hot food at sea lifts them")
	var items_after: int = body.inventory.slots.filter(func(slot: InventorySlot) -> bool: return not slot.is_empty()).size()
	assert_eq(items_after, items_before, "nothing went into the inventory")
	assert_ne(crossing.stove.line_for(crossing, 1, "es"), "", "the eater reads a line")


func test_the_burn_time_keeps_counting_at_sea() -> void:
	var crossing := _at_sea(_two_fish(3.0))
	CrossingRig.run(crossing, 2.0)
	assert_true(crossing.stove.lit)
	assert_almost_eq(crossing.stove.burn_left_s, 1.0, 0.11)
	CrossingRig.run(crossing, 1.5)
	assert_false(crossing.stove.lit, "it burns out at sea")
	assert_false(crossing.stove.has_portion(), "a raw stew on a cold stove is no portion")
	assert_eq(crossing.stove.ids.size(), 2, "the stew stays in the pot")


func test_the_squall_douses_it() -> void:
	var crossing := _at_sea(_two_fish(), [CrossingRig.beat(3.0, K.SQUALL)])
	crossing.tie(1)
	CrossingRig.run(crossing, 3.5)
	assert_false(crossing.stove.lit, "the squall put it out")
	assert_eq(crossing.stove.burn_left_s, 0.0)
	assert_eq(crossing.stove.ids.size(), 2, "the pot keeps its stew, cold")
	assert_ne(crossing.stove.line_for(crossing, 1, "es"), "", "every rider reads it")
	crossing.untie(1)
	crossing.body_of(1).global_position = crossing.stove.point.global_position
	assert_false(crossing.stove.point.usable_by(crossing.body_of(1)), "and nothing more cooks")


func test_a_leak_in_reach_comes_first_then_the_stove() -> void:
	var crossing := _at_sea(_two_fish())
	var body := crossing.body_of(1)
	assert_gt(crossing.stove.point.priority, 0, "above a paddle, the lashing, the stern line and the mast")
	# A leak right where the rider stands.
	var spot: Vector2 = (crossing.stove.point.global_position - crossing.deck_center()) / Crossing.TILE_PX
	crossing.leaks.list.append({"id": 99, "vessel": 0, "x": spot.x, "y": spot.y})
	crossing._sync_plug_points()
	crossing._refresh_points()
	assert_false(crossing.stove.point.usable_by(body), "the stove waits for the leak")
	var picked := _picked(crossing)
	assert_true(picked is RescuePoint and (picked as RescuePoint).kind == RescuePoint.Kind.PLUG, "the press plugs the leak")
	crossing.leaks.list.clear()
	crossing._sync_plug_points()
	assert_eq(_picked(crossing), crossing.stove.point, "then the stove")


func test_a_tied_rider_does_not_eat() -> void:
	var crossing := _at_sea(_two_fish())
	crossing.tie(1)
	assert_false(crossing.stove.can_eat(crossing, crossing.body_of(1)))


func test_a_broken_raft_takes_it_down() -> void:
	var crossing := _at_sea(_two_fish())
	crossing.integrity.hit(crossing.integrity.value)
	CrossingRig.run(crossing, 0.2)
	assert_false(crossing.stove.lit)
	assert_false(crossing.stove.mounted, "the pot went down")
	assert_true(crossing.stove.to_land(crossing).is_empty(), "nothing lands")
	assert_false(crossing.stove.point.enabled)


func test_the_stove_travels_in_the_play_state() -> void:
	var crossing := _at_sea(_two_fish())
	var other := _at_sea({})
	assert_false(other.stove.lit)
	other.apply_play(crossing.play_state())
	assert_true(other.stove.lit, "lit")
	assert_true(other.stove.mounted, "the pot on it")
	assert_eq(other.stove.ids, [FISH, FISH] as Array[StringName], "with its stew")
	other.apply_play({"stove": [true, true, "x", "not a bool", "", 0, 0.0, 0.0, 0]})
	assert_eq(other.stove.ids, [FISH, FISH] as Array[StringName], "a malformed row changes nothing")


# --- through the shell: light it, set a stew, launch, cross and land ------------------------------

func _shell() -> GameShell:
	var shell := SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	shell.session.body(1).player_input.enabled = false
	return shell


func _hold(body: PlayerBody, id: StringName) -> void:
	for index: int in body.inventory.slots.size():
		if body.inventory.slots[index].item_id == id:
			body.held_slot = index
			return


# The sandbar's raft built and fitted with the fogón; the player lights it, sets the pot and puts
# two fish in, then launches. Returns the crossing.
func _launch_with_stew(shell: GameShell) -> Crossing:
	var site := shell.session.get_node("RaftSite") as BuildSite
	for id: StringName in site.recipe.inputs:
		site.deposited[id] = site.recipe.inputs[id]
	site.work(1.0)
	var raft := shell.session.get_node_or_null("Raft") as Raft
	assert_not_null(raft, "the sandbar's raft is built")
	if raft == null:
		return null
	raft.refit(_fit([FOGON]))
	var body := shell.session.body(1)
	var stove := raft.stove
	body.global_position = stove.global_position
	body.inventory.add(&"driftwood", 1)
	body.inventory.add(&"dry_grass", 1)
	assert_true(stove.light_by(body), "lit on the beach")
	body.inventory.add(&"caldero", 1)
	_hold(body, &"caldero")
	assert_true(stove.pot.mount(body))
	body.inventory.add(FISH, 2)
	_hold(body, FISH)
	assert_true(stove.pot.add_from(body))
	_hold(body, FISH)
	assert_true(stove.pot.add_from(body))
	body.held_slot = ToolVerbs.NO_SLOT
	stove.advance(10.0)
	body.global_position = raft.global_position
	assert_true(shell.session.start_route_for(1, &"raft"), "the raft leaves")
	assert_eq(shell.crossings.size(), 1)
	if shell.crossings.is_empty():
		return null
	var crossing := shell.crossings[0] as Crossing
	crossing.plan = CrossingPlan.create(20.0, [] as Array[RefCounted])
	return crossing


func _pickups_of(shell: GameShell, id: StringName) -> int:
	var count: int = 0
	for node: Node in shell.session.pickups.get_children():
		var lying := node as WorldItem
		if lying != null and lying.item_id == id:
			count += lying.count
	return count


func test_solo_cooks_at_sea_and_lands_with_the_rest() -> void:
	var shell := _shell()
	var crossing := _launch_with_stew(shell)
	if crossing == null:
		return
	assert_eq(_pickups_of(shell, &"caldero"), 0, "the pot did not spill on the beach")
	assert_true(crossing.stove.lit, "the stove burns at sea")
	assert_almost_eq(crossing.stove.burn_left_s, tuning.stove_burn_s - 10.0, 0.01, "with the burn it had left")
	assert_eq(crossing.stove.ids.size(), 2, "the stew came aboard")
	var body := crossing.body_of(1)
	body.global_position = crossing.stove.point.global_position
	body.meters.set_value(DataEnums.Meter.HUNGER, 30.0)
	CrossingRig.hold(crossing, body, tuning.sea_eat_hold_s + 0.2)
	CrossingRig.release(crossing, body)
	assert_gt(body.meters.value(DataEnums.Meter.HUNGER), 50.0, "a portion eaten at sea")
	var left: int = crossing.stove.portions
	var dish: StringName = crossing.stove.dish
	crossing.tie(1)
	CrossingRig.run(crossing, 20.0)
	await wait_process_frames(2)
	assert_eq(shell.island.layout.id, &"coast_cay")
	var beached := shell.session.get_node_or_null("Raft") as Raft
	assert_not_null(beached, "the raft is beached")
	if beached == null or beached.stove == null:
		fail_test("no stove on the beached raft")
		return
	assert_true(beached.stove.lit, "still burning on the next beach")
	assert_lt(beached.stove.burn_left_s, tuning.stove_burn_s - 30.0, "the crossing burned its share")
	assert_true(beached.stove.pot.mounted, "the pot is on it")
	assert_eq(left, 1, "two fish make two portions; one is left")
	assert_eq(_pickups_of(shell, dish), left, "the portion left lies by the stove")


func test_solo_a_stew_nobody_ate_lands_raw_and_cooks_on_the_beach() -> void:
	var shell := _shell()
	var crossing := _launch_with_stew(shell)
	if crossing == null:
		return
	crossing.tie(1)
	CrossingRig.run(crossing, 20.0)
	await wait_process_frames(2)
	var beached := shell.session.get_node_or_null("Raft") as Raft
	if beached == null or beached.stove == null:
		fail_test("no stove on the beached raft")
		return
	var stove := beached.stove
	assert_eq(stove.pot.ids(), [FISH, FISH] as Array[StringName], "the stew is still in the pot")
	assert_true(stove.lit)
	var body := shell.session.body(1)
	body.global_position = stove.global_position
	body.held_slot = ToolVerbs.NO_SLOT
	assert_eq(stove.pot.point_prompt(body), Caldero.PROMPT_COOK, "and cooks on the beach")
	var dish: StringName = stove.pot.dish_id()
	assert_true(stove.pot.cook(body))
	assert_gt(body.inventory.count_id(dish), 0)
