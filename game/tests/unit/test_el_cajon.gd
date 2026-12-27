extends GutTest
## el-cajon (escape-routes "El cajón", "El fogón de lata"; crossing "The cajón crosses with the
## raft"), with exactly 1 player, offline, through the real raft node:
## - both fittings are data, and nine fittings fit on one raft;
## - the cajón worked at the raft gives it a six-slot locker beside the work point;
## - the player puts the stack in hand in it and takes it back through the session;
## - the secret's hat and a keepsake stay on the player, and nobody out of reach reaches in;
## - food turns inside at the pace it turns carried, a sealed bundle whole;
## - through the shell, the locker's stacks cross to the coast cay and are in the beached raft's
##   locker; a broken raft loses them;
## - the fogón lights with a stick and tinder, the pot cooks on it, it burns out, and a launch
##   takes the pot to sea on its stove (fogon-a-bordo);
## - the locker panel stows and takes on a solo HUD.

const ISLAND_SCENE: PackedScene = preload("res://scenes/levels/sandbar_island.tscn")
const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const HUD_SCENE: PackedScene = preload("res://scenes/ui/run_hud.tscn")
const COAST_CAY: IslandLayoutData = preload("res://resources/islands/coast_cay.tres")
const CAJON: StringName = &"raft_cajon"
const FOGON: StringName = &"raft_fogon"
const FISH: StringName = &"fish_raw"
const COCO: StringName = &"coco"

var settings_path: String = UserTmp.path("test_el_cajon_settings.cfg")
var island: SandbarIsland
var session: CoopSession
var raft: Raft
var body: PlayerBody
var hud: RunHud = null


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
	if is_instance_valid(hud):
		hud.free()
	hud = null
	WeatherManager.stop()
	NetManager.leave()
	if FileAccess.file_exists(settings_path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(settings_path))


# The coast cay with a raft beached at `integrity`, the player at its work point.
func _island(integrity: float = 70.0) -> void:
	island = ISLAND_SCENE.instantiate() as SandbarIsland
	island.layout = COAST_CAY
	add_child_autofree(island)
	session = SESSION_SCENE.instantiate() as CoopSession
	session.terrain = island.terrain
	session.climate = island.climate
	session.spawn_points = island.spawn_points(true)
	add_child_autofree(session)
	island.with_creatures = false
	island.furnish(session)
	session.start()
	island.beach_raft(integrity)
	raft = session.get_node("Raft") as Raft
	body = session.body(1)
	body.player_input.enabled = false
	body.global_position = raft.work_point.global_position


func _fit(ids: Array) -> Array[StringName]:
	var fitted: Array[StringName] = []
	fitted.assign(ids)
	return fitted


func _recipe(id: StringName) -> RecipeData:
	return GameState.content.get_entry(&"recipes", id) as RecipeData


func _item(id: StringName) -> ItemData:
	return GameState.content.get_entry(&"items", id) as ItemData


# The player opens `recipe_id` at the raft, deposits what they carry and works it `seconds`.
func _work(recipe_id: StringName, seconds: float) -> bool:
	if not session.craft_for(CoopSession.HOST_ID, recipe_id, session.get_path_to(raft)):
		return false
	var job := raft.job
	job.deposit(body)
	if not body.crafter.start_work(job):
		return false
	body.crafter.advance(seconds)
	return true


# The raft fitted with the cajón, the player at its locker.
func _with_locker() -> RaftLocker:
	raft.refit(_fit([CAJON]))
	body.global_position = raft.locker.global_position
	return raft.locker


# Selects the inventory slot holding `id`.
func _hold(id: StringName) -> int:
	for index: int in body.inventory.slots.size():
		if body.inventory.slots[index].item_id == id:
			body.held_slot = index
			return index
	return -1


func _put(id: StringName) -> int:
	return session.cajon_put_for(CoopSession.HOST_ID, session.get_path_to(raft.locker), _hold(id))


func test_the_fittings_are_data() -> void:
	for id: StringName in [CAJON, FOGON]:
		var recipe := _recipe(id)
		assert_not_null(recipe, "%s loads" % id)
		if recipe == null:
			return
		assert_eq(recipe.output_kind, RecipeData.OutputKind.VESSEL_UPGRADE)
		assert_false(recipe.name_es.is_empty() or recipe.name_en.is_empty(), "%s has both names" % id)
		assert_eq(ContentValidator._check_vessel_recipe("recipes/%s" % id, recipe), PackedStringArray(), "%s checks" % id)
		assert_false(CraftList.offers(recipe), "%s is never on the bench's list" % id)
		assert_true(CraftList.offers_on_raft(recipe), "%s is on the raft's list" % id)
		for input: StringName in recipe.inputs:
			assert_not_null(_item(input), "%s's input %s is an item" % [id, input])
	assert_eq(ContentValidator.validate(GameState.content), PackedStringArray(), "the whole catalog checks")
	assert_eq(_recipe(CAJON).inputs, {&"driftwood": 3, &"rope": 1} as Dictionary[StringName, int])
	assert_eq(_recipe(FOGON).inputs, {&"caldero": 1, &"rope": 1} as Dictionary[StringName, int])
	assert_eq(VesselFittings.set_value(_fit([CAJON]), ModifierData.Stat.VESSEL_LOCKER_SLOTS), 6.0)
	assert_eq(VesselFittings.set_value(_fit([FOGON]), ModifierData.Stat.VESSEL_LOCKER_SLOTS), 0.0)
	assert_true(VesselFittings.has_flag(_fit([FOGON]), ModifierData.Stat.VESSEL_STOVE))
	assert_false(VesselFittings.has_flag(_fit([CAJON]), ModifierData.Stat.VESSEL_STOVE))
	assert_true(_recipe(CAJON).description_es.contains("se va con ella"), "the description says the locker goes down with the raft")


func test_every_fitting_fits_on_one_raft() -> void:
	var all: Array[StringName] = []
	for id: StringName in GameState.content.list_ids(&"recipes"):
		var recipe := _recipe(id)
		if recipe != null and recipe.output_kind == RecipeData.OutputKind.VESSEL_UPGRADE:
			all.append(id)
	assert_true(all.size() <= VesselFittings.MAX, "%d fittings, at most %d" % [all.size(), VesselFittings.MAX])
	assert_eq(VesselFittings.checked(all, Raft.MAX_FITTINGS).size(), all.size())


func test_solo_builds_the_cajon() -> void:
	_island()
	assert_null(raft.locker, "a bare raft has no locker")
	body.inventory.add(&"driftwood", 3)
	body.inventory.add(&"rope", 1)
	assert_true(_work(CAJON, 15.0))
	assert_eq(raft.fittings, _fit([CAJON]))
	assert_eq(raft.integrity, 70.0, "a locker mends nothing")
	assert_not_null(raft.locker, "the raft has its locker")
	if raft.locker == null:
		return
	assert_eq(raft.locker.slot_count(), 6)
	assert_eq(raft.locker.used(), 0)
	assert_eq(raft.locker.name, RaftLocker.NODE_NAME)
	assert_eq(raft.locker.position, raft.base_offset(1), "beside the work point")
	assert_almost_eq(raft.locker.position.distance_to(raft.work_point.position), float(IslandLayout.TILE), 0.01)
	assert_eq(body.inventory.count_id(&"driftwood"), 0)
	assert_null(raft.stove, "no stove without the fogón")


func test_solo_stows_and_takes_back() -> void:
	_island()
	var locker := _with_locker()
	body.inventory.add(COCO, 3)
	body.inventory.add(FISH, 2)
	assert_eq(_put(COCO), 3, "the three cocos go in")
	assert_eq(body.inventory.count_id(COCO), 0)
	assert_eq(_put(FISH), 2)
	assert_eq(locker.used(), 2)
	assert_eq(locker.contents.count_id(COCO), 3)
	assert_eq(locker.prompt_target(body, "es"), "el cajón 2/6")
	var at: int = -1
	for index: int in locker.slot_count():
		if locker.contents.slots[index].item_id == FISH:
			at = index
	assert_eq(session.cajon_take_for(CoopSession.HOST_ID, session.get_path_to(locker), at), 2, "the fish come back")
	assert_eq(body.inventory.count_id(FISH), 2)
	assert_eq(locker.used(), 1)
	assert_eq(session.cajon_take_for(CoopSession.HOST_ID, session.get_path_to(locker), at), 0, "an empty slot gives nothing")


func test_the_secret_and_a_keepsake_stay_on_the_player() -> void:
	_island()
	var locker := _with_locker()
	# The shipped secret item (the hat), then a keepsake made here: no shipped item is one today.
	body.inventory.add(&"sombrero_cinta_roja", 1)
	assert_eq(_put(&"sombrero_cinta_roja"), 0, "the secret's hat stays on its owner")
	assert_eq(body.inventory.count_id(&"sombrero_cinta_roja"), 1)
	var keepsake := ItemData.new()
	keepsake.id = &"test_keepsake"
	keepsake.name_es = "Recuerdo"
	keepsake.tags = [DataEnums.ItemTag.KEEPSAKE]
	body.inventory.register(keepsake)
	locker.contents.register(keepsake)
	body.inventory.add(keepsake.id, 1)
	assert_eq(_put(keepsake.id), 0, "a keepsake too")
	assert_eq(locker.used(), 0)


func test_nobody_reaches_in_from_afar() -> void:
	_island()
	var locker := _with_locker()
	body.inventory.add(COCO, 1)
	body.global_position = locker.global_position + Vector2(PlayerBody.HOLD_REACH_PX + 8.0, 0.0)
	assert_eq(_put(COCO), 0)
	assert_eq(locker.used(), 0)


func test_food_turns_inside_as_it_turns_carried() -> void:
	_island()
	var locker := _with_locker()
	body.inventory.add(FISH, 2)
	assert_eq(_put(FISH), 2)
	body.inventory.add(FISH, 1)
	var stowed: InventorySlot = null
	for slot: InventorySlot in locker.contents.slots:
		if slot.item_id == FISH:
			stowed = slot
	var carried: InventorySlot = body.inventory.slots[_hold(FISH)]
	assert_almost_eq(stowed.spoil_left_s, carried.spoil_left_s, 0.01, "both fresh")
	locker.advance(30.0)
	body.inventory.spoil(30.0)
	assert_almost_eq(stowed.spoil_left_s, carried.spoil_left_s, 0.01, "30 s later, the same")
	assert_true(stowed.spoil_left_s < _item(FISH).spoil_s, "and it did turn")


func test_a_sealed_bundle_goes_in_whole() -> void:
	_island()
	var locker := _with_locker()
	var inside := InventorySlot.new()
	inside.item_id = FISH
	inside.count = 2
	inside.spoil_left_s = _item(FISH).spoil_s
	assert_true(body.inventory.add_bundle(Jaba.tuning().bundle_item_id, [inside] as Array[InventorySlot]))
	assert_eq(_put(Jaba.tuning().bundle_item_id), 1)
	assert_eq(locker.used(), 1)
	var held: InventorySlot = null
	for slot: InventorySlot in locker.contents.slots:
		if not slot.bundle.is_empty():
			held = slot
	assert_not_null(held, "the bundle is in the locker, tied up")
	if held == null:
		return
	locker.advance(10.0)
	assert_almost_eq(held.bundle[0].spoil_left_s, _item(FISH).spoil_s - 10.0 * Jaba.tuning().spoil_factor, 0.01, "the fish inside keep turning")


func test_the_panel_stows_and_takes_on_a_solo_hud() -> void:
	_island()
	var locker := _with_locker()
	hud = HUD_SCENE.instantiate() as RunHud
	add_child(hud)
	hud.bind(session, CoopSession.HOST_ID, true)
	body.inventory.add(COCO, 2)
	_hold(COCO)
	assert_true(hud.cajon_panel.show_for(locker))
	assert_true(hud.cajon_panel.is_open())
	assert_true(hud.list_open, "the panel holds the HUD's input")
	var rows: PackedStringArray = hud.cajon_panel.row_texts()
	assert_eq(rows[0], "El cajón 0/6")
	assert_eq(rows[1], "Guardar: 2 Coco")
	assert_true(rows.has("Si se pierde la balsa, se pierde el cajón."), "the warning is on show")
	assert_true(hud.cajon_panel.choose(0), "the stow goes to the host")
	assert_eq(locker.contents.count_id(COCO), 2)
	assert_eq(body.inventory.count_id(COCO), 0)
	hud.cajon_panel.step(0.1)
	assert_eq(hud.cajon_panel.row_texts()[2], "Sacar: 2 Coco")
	assert_true(hud.cajon_panel.choose(1), "the take goes to the host")
	assert_eq(body.inventory.count_id(COCO), 2)
	assert_eq(locker.used(), 0)
	assert_false(hud.cajon_panel.choose(1), "an empty slot sends nothing")
	body.global_position = locker.global_position + Vector2(PlayerBody.HOLD_REACH_PX + 8.0, 0.0)
	hud.cajon_panel.step(0.1)
	assert_false(hud.cajon_panel.is_open(), "walking off closes it")


# --- the fogón -----------------------------------------------------------------------------------

func test_solo_cooks_on_the_fogon() -> void:
	_island()
	body.inventory.add(&"caldero", 1)
	body.inventory.add(&"rope", 1)
	assert_true(_work(FOGON, 10.0))
	var stove := raft.stove
	assert_not_null(stove, "the raft has its stove")
	if stove == null:
		return
	assert_eq(stove.position, raft.base_offset(-1), "on the other side of the work point")
	body.global_position = stove.global_position
	assert_false(stove.can_light(body), "no stick, no tinder")
	body.inventory.add(&"driftwood", 1)
	body.inventory.add(&"dry_grass", 1)
	assert_eq(stove.interactable.prompt_id_for(body), RaftStove.PROMPT_LIGHT)
	var smoke_before: int = session.events.smoke_count
	assert_true(stove.light_by(body))
	assert_true(stove.lit)
	assert_eq(session.events.smoke_count, smoke_before + 1, "it smokes as a fire does")
	assert_eq(body.inventory.count_id(&"driftwood"), 0)
	assert_eq(body.inventory.count_id(&"dry_grass"), 0)
	assert_false(stove.is_in_group(PlayerBody.FIRE_GROUP), "a tin can is no campfire")
	# lo-que-dice-la-mar: the pot it was made with stands on it (it asked for a second one before).
	assert_true(stove.pot.mounted, "the pot is on the lit stove")
	body.inventory.add(FISH, 2)
	_hold(FISH)
	assert_true(stove.pot.add_from(body))
	_hold(FISH)
	assert_true(stove.pot.add_from(body))
	body.held_slot = -1
	assert_eq(stove.pot.point_prompt(body), Caldero.PROMPT_COOK)
	var dish: StringName = stove.pot.dish_id()
	assert_true(stove.pot.cook(body))
	assert_true(body.inventory.count_id(dish) > 0, "the dish is the cook's")
	stove.advance(stove.burn_left_s - 0.05)
	assert_true(stove.lit)
	stove.advance(0.1)
	assert_false(stove.lit, "it burns out")
	# se-apago-pa-to-el-mundo: not half a second later, at the next check.
	assert_false(stove._sent[0], "and whoever is there is told in the same moment")
	assert_false(stove.pot.fire_lit())
	assert_eq(stove.pot.point_prompt(body), Caldero.PROMPT_TAKE, "the cold pot comes back")


# fogon-a-bordo: the pot no longer spills at launch; the stove and its pot go to sea with the raft.
func test_a_launch_takes_the_pot_to_sea() -> void:
	_island()
	raft.refit(_fit([FOGON]))
	var stove := raft.stove
	body.global_position = stove.global_position
	body.inventory.add(&"driftwood", 1)
	body.inventory.add(&"dry_grass", 1)
	assert_true(stove.light_by(body))
	body.inventory.add(&"caldero", 1)
	_hold(&"caldero")
	assert_true(stove.pot.mount(body))
	body.global_position = raft.global_position
	assert_true(session.start_route_for(CoopSession.HOST_ID, &"raft"))
	var pots: int = 0
	for node: Node in session.pickups.get_children():
		var lying := node as WorldItem
		if lying != null and lying.item_id == &"caldero":
			pots += 1
	assert_eq(pots, 0, "nothing spills by the raft site")
	var routes := session.get_node("Routes") as IslandRoutes
	var aboard: Dictionary = routes.departure_stove.get(&"raft", {})
	assert_eq(aboard.get("mounted"), true, "the pot goes to sea on its stove")
	assert_eq(aboard.get("lit"), true, "and the stove burning")


# --- through the shell: the cajón crosses with the raft -------------------------------------------

func _shell() -> GameShell:
	var shell := SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	shell.session.body(1).player_input.enabled = false
	return shell


func _build_sandbar_raft(shell: GameShell) -> Raft:
	var site := shell.session.get_node("RaftSite") as BuildSite
	for id: StringName in site.recipe.inputs:
		site.deposited[id] = site.recipe.inputs[id]
	site.work(1.0)
	return shell.session.get_node_or_null("Raft") as Raft


func _cross(shell: GameShell, at_end: float, broken: bool = false) -> void:
	var crossing := shell.crossings[0] as Crossing
	crossing.plan = CrossingPlan.create(20.0, [] as Array[RefCounted])
	crossing.tie(1)
	if broken:
		crossing.integrity.hit(crossing.integrity.value)
	else:
		crossing.integrity.value = at_end
	CrossingRig.run(crossing, 20.0)


# The sandbar's raft built with the cajón, `count` cocos and a fish in its locker, launched.
func _launch_stocked(shell: GameShell) -> IslandTravel:
	var built := _build_sandbar_raft(shell)
	assert_not_null(built, "the sandbar's raft is built")
	if built == null:
		return null
	built.refit(_fit([CAJON]))
	var stack := InventorySlot.new()
	stack.item_id = COCO
	stack.count = 3
	var fish := InventorySlot.new()
	fish.item_id = FISH
	fish.count = 1
	fish.spoil_left_s = _item(FISH).spoil_s
	assert_eq(built.restock([stack, fish] as Array[InventorySlot]), 2)
	shell.session.body(1).global_position = built.global_position
	assert_true(shell.session.start_route_for(1, &"raft"))
	var travel := IslandTravel.of(shell.session)
	assert_eq(travel.cargo_of(&"raft").size(), 2, "the locker's two stacks are at sea with the raft")
	return travel


func test_solo_carries_the_cajon_to_the_coast_cay() -> void:
	var shell := _shell()
	var travel := _launch_stocked(shell)
	if travel == null:
		return
	# Food at sea turns as it turns carried.
	var fish: InventorySlot = travel.cargo_of(&"raft")[1]
	travel._physics_process(5.0)
	assert_almost_eq(fish.spoil_left_s, _item(FISH).spoil_s - 5.0, 0.01, "the fish turns at sea")
	_cross(shell, 70.0)
	await wait_process_frames(2)
	assert_eq(shell.island.layout.id, &"coast_cay")
	var beached := shell.session.get_node_or_null("Raft") as Raft
	assert_not_null(beached, "a raft stands at the coast cay's raft site")
	if beached == null:
		return
	assert_eq(beached.fittings, _fit([CAJON]))
	assert_not_null(beached.locker, "with its locker")
	if beached.locker == null:
		return
	assert_eq(beached.locker.contents.count_id(COCO), 3, "the cocos crossed")
	assert_eq(beached.locker.contents.count_id(FISH), 1, "and the fish")
	assert_true(travel.cargo_of(&"raft").is_empty(), "nothing waits at sea")


func test_a_broken_raft_loses_the_cajon() -> void:
	var shell := _shell()
	var travel := _launch_stocked(shell)
	if travel == null:
		return
	_cross(shell, 0.0, true)
	await wait_process_frames(2)
	assert_eq(shell.island.layout.id, &"coast_cay")
	assert_null(shell.session.get_node_or_null("Raft"), "nothing beached")
	assert_true(travel.cargo_of(&"raft").is_empty(), "the cajón went down with the raft")


# --- lo-tuyo: a heavy find beside the raft, through the island's own launch ----------------------

func test_solo_a_battery_by_the_raft_sails_when_the_island_launches_it() -> void:
	_island()
	var keeper := HeavyLoads.of(session)
	assert_not_null(keeper)
	var battery := keeper.lay(&"wreck_battery", raft.position + Vector2(20.0, 0.0))
	var far := keeper.lay(&"wreck_drum", raft.position + Vector2(200.0, 0.0))
	var routes := session.get_node(^"Routes") as IslandRoutes
	# A swim leaves the raft, and what lies by it, on the beach.
	routes.route_started.emit(&"binoculars_swim", [1] as Array[int])
	assert_false(battery.consumed, "nothing sails with a swimmer")
	assert_false(session.has_meta(HeavyLoads.CARGO_META))
	routes.route_started.emit(&"raft", [1] as Array[int])
	assert_true(battery.consumed, "aboard, before the island takes the raft away")
	assert_false(far.consumed)
	assert_eq((session.get_meta(HeavyLoads.CARGO_META) as Dictionary)["items"], [&"wreck_battery"] as Array[StringName])
