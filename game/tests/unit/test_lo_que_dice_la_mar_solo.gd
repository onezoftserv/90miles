extends GutTest
## lo-que-dice-la-mar with exactly one player, offline, on a real island and the crossing that leaves
## it: the pot spent on the raft's fogón is the pot that stands on it, so the cook needs no other; the
## stove is lit under it with a stick in hand and gives it back to an empty hand; what was put in
## ashore cooks at sea, where nothing more goes in, as its note says.

const ISLAND_SCENE: PackedScene = preload("res://scenes/levels/sandbar_island.tscn")
const COAST_CAY: IslandLayoutData = preload("res://resources/islands/coast_cay.tres")
const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
const FOGON: StringName = &"raft_fogon"
const POT: StringName = &"caldero"
const FISH: StringName = &"fish_raw"

var session: CoopSession
var raft: Raft
var body: PlayerBody


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	var island := ISLAND_SCENE.instantiate() as SandbarIsland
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
	island.beach_raft(70.0)
	raft = session.get_node("Raft") as Raft
	body = session.body(1)
	body.player_input.enabled = false
	body.global_position = raft.work_point.global_position
	for slot: InventorySlot in body.inventory.slots:
		slot.clear()


func after_each() -> void:
	WeatherManager.stop()
	NetManager.leave()


func _hold(id: StringName) -> void:
	body.held_slot = -1
	for index: int in body.inventory.slots.size():
		if id != &"" and body.inventory.slots[index].item_id == id:
			body.held_slot = index


## The one pot they own goes into the fogón, worked to its end.
func _fit_the_stove() -> RaftStove:
	body.inventory.add(POT, 1)
	body.inventory.add(&"rope", 1)
	assert_true(session.craft_for(CoopSession.HOST_ID, FOGON, session.get_path_to(raft)))
	var job := raft.job
	job.deposit(body)
	assert_true(body.crafter.start_work(job))
	body.crafter.advance(30.0)
	assert_has(raft.fittings, FOGON)
	assert_eq(body.inventory.count_id(POT), 0, "the pot was spent on it")
	body.global_position = raft.stove.global_position
	return raft.stove


func test_the_pot_the_stove_is_made_with_is_the_one_you_cook_in() -> void:
	var stove := _fit_the_stove()
	assert_true(stove.pot.mounted, "it stands on the stove")
	body.inventory.add(&"driftwood", 1)
	body.inventory.add(&"dry_grass", 1)
	body.inventory.add(FISH, 2)
	_hold(&"driftwood")
	assert_eq(stove.pot.point_prompt(body), &"", "with a stick in hand the pot leaves it to the stove")
	assert_eq(stove.point_prompt(body), RaftStove.PROMPT_LIGHT)
	stove.interactable.interacted.emit(body)
	assert_true(stove.lit)
	for _unit: int in 2:
		_hold(FISH)
		stove.pot.interactable.interacted.emit(body)
	_hold(&"")
	assert_eq(stove.pot.point_prompt(body), Caldero.PROMPT_COOK)
	var dish: StringName = stove.pot.dish_id()
	stove.pot.interactable.interacted.emit(body)
	assert_gt(body.inventory.count_id(dish), 0, "one pot, and it cooks")


func test_an_empty_hand_takes_the_pot_off_the_cold_stove() -> void:
	var stove := _fit_the_stove()
	body.inventory.add(&"driftwood", 1)
	body.inventory.add(&"dry_grass", 1)
	_hold(&"")
	assert_eq(stove.pot.point_prompt(body), Caldero.PROMPT_TAKE)
	stove.pot.interactable.interacted.emit(body)
	assert_eq(body.inventory.count_id(POT), 1)
	assert_false(stove.pot.mounted)
	# With nothing to light it with, any hand takes it back.
	_hold(POT)
	stove.light_by(body)
	assert_true(stove.pot.mount(body))
	stove.advance(RaftBaseTuning.standard().stove_burn_s)
	body.inventory.add(FISH, 1)
	_hold(FISH)
	assert_eq(stove.pot.point_prompt(body), Caldero.PROMPT_TAKE)


func test_at_sea_the_stew_goes_on_and_nothing_more_goes_in() -> void:
	var stove := _fit_the_stove()
	body.inventory.add(&"driftwood", 1)
	body.inventory.add(&"dry_grass", 1)
	body.inventory.add(FISH, 3)
	stove.light_by(body)
	for _unit: int in 2:
		_hold(FISH)
		assert_true(stove.pot.add_from(body))
	var aboard: Dictionary = raft.stove_to_sea()
	assert_eq(aboard.get("mounted"), true)
	var crossing := Crossing.launch(session, GameState.content.get_entry(&"routes", &"raft") as RouteData, [1] as Array[int], 100.0, DataEnums.DistanceBand.COAST, RandomNumberGenerator.new(), raft.fittings, aboard)
	assert_eq(crossing.stove.ids.size(), 2, "what went in ashore crosses on the stove")
	_hold(FISH)
	var point := crossing.stove.point
	body.global_position = point.global_position
	body.meters.hunger = 20.0
	point.interacted.emit(body)
	assert_gt(body.meters.hunger, 20.0, "it is eaten out there")
	assert_eq(body.inventory.count_id(FISH), 1, "and the third fish stays in hand: nothing more goes in")
