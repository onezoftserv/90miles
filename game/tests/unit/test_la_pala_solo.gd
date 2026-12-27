extends GutTest
## la-pala (crafting-inventory "The shovel-oar's pit"), with exactly 1 player, offline (no hosting,
## no port, no second peer), on the sandbar with its HUD: a lone player with the shovel-oar in hand
## reads "Cavar Hueco" and digs a pit with the ground craft's hold; at midday the sun's heat rises
## beside it and falls in it, a siesta is refused beside it and allowed in it, and on land the player
## in it is out of sight standing up; coconuts buried in it come back with a press. The body is
## stepped by hand in 0.1 s steps, so the hold is exact; the prompt is ticked by hand.

const ISLAND_SCENE: PackedScene = preload("res://scenes/levels/sandbar_island.tscn")
const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
const HUD_SCENE: PackedScene = preload("res://scenes/ui/run_hud.tscn")
const STEP_S: float = 0.1
## Open sand with nothing in a hand's reach.
const OPEN_SAND: Vector2i = Vector2i(54, 18)
const SHOVEL: StringName = &"shovel_oar"
const COCO: StringName = &"coco"
## Inside the siesta hours (rest_tuning.tres: 180 to 270 s of the day).
const SIESTA_TIME_S: float = 200.0

var island: SandbarIsland
var session: CoopSession
var hud: RunHud
var body: PlayerBody


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
	WeatherManager.stop()
	NetManager.leave()


# A solo run on the sandbar with its HUD and no creatures; the body stands on open sand, stepped by
# hand, carrying only the shovel-oar, in hand.
func _with_the_shovel() -> void:
	island = ISLAND_SCENE.instantiate() as SandbarIsland
	add_child_autofree(island)
	session = SESSION_SCENE.instantiate() as CoopSession
	session.terrain = island.terrain
	session.climate = island.climate
	session.spawn_points = island.spawn_points(true)
	add_child_autofree(session)
	island.with_creatures = false
	island.furnish(session)
	session.start()
	body = session.body(1)
	body.player_input.enabled = false
	body.set_physics_process(false)
	for slot: InventorySlot in body.inventory.slots:
		slot.clear()
	hud = HUD_SCENE.instantiate() as RunHud
	add_child_autofree(hud)
	hud.bind(session, 1, true)
	body.inventory.add(SHOVEL, 1)
	_in_hand(SHOVEL)
	_stand(OPEN_SAND)


func _stand(cell: Vector2i) -> void:
	body.global_position = session.to_global(IslandLayout.cell_center(cell))
	_let_go()


func _in_hand(id: StringName) -> int:
	body.held_slot = -1
	for index: int in body.inventory.slots.size():
		if body.inventory.slots[index].item_id == id:
			body.held_slot = index
	return body.held_slot


func _prompt() -> String:
	hud.prompt.tick(STEP_S)
	return " ".join(hud.prompt.lines())


# One step with interact up: the ground craft point comes to the body.
func _let_go() -> void:
	body.intent = MoveIntent.create()
	body.advance(STEP_S)
	body.crafter.ground_point._physics_process(STEP_S)


# Interact held for `seconds`, the body standing still, then let go.
func _hold(seconds: float) -> void:
	for i: int in roundi(seconds / STEP_S):
		body.intent = MoveIntent.create(Vector2.ZERO, false, false, true)
		body.advance(STEP_S)
		body.crafter.ground_point._physics_process(STEP_S)
	_let_go()


func _pit() -> Hueco:
	for node: Node in session.entities.get_children():
		if node is Hueco and not node.is_queued_for_deletion():
			return node as Hueco
	return null


func _midday() -> void:
	var sky: ClimateState = body.climate
	sky.phase = DataEnums.DayPhase.DAY
	sky.midday = true
	sky.heat_factor = 1.0
	sky.time_of_day_s = SIESTA_TIME_S


func _heat_after(seconds: float) -> float:
	for i: int in roundi(seconds / STEP_S):
		body._tick_meters(STEP_S)
	return body.meters.heat


func _rest() -> RestKeeper:
	return session.get_node(NodePath(RestKeeper.NODE_NAME)) as RestKeeper


func test_a_lone_player_digs_a_pit_and_sits_out_the_midday_sun_in_it() -> void:
	_with_the_shovel()
	assert_false(body.terrain.is_shaded(OPEN_SAND), "open sand has no shade")
	var shovel: ItemData = GameState.content.get_entry(&"items", SHOVEL) as ItemData
	var recipe := GameState.content.get_entry(&"recipes", &"hueco") as RecipeData
	assert_eq(_prompt(), "[E] Cavar %s (%d s, Energía -5)" % [recipe.name_es, int(recipe.time_s)], "the prompt offers to dig a pit, la-primera-pagina: and says how long, lo-que-cuesta: and what it takes")
	_hold(recipe.time_s - 0.5)
	assert_null(_pit(), "half a second short of the hold, no pit")
	_hold(recipe.time_s)
	var pit := _pit()
	assert_not_null(pit, "a pit where they stood")
	if pit == null:
		return
	assert_eq(pit.cell(), OPEN_SAND)
	var slot: InventorySlot = body.inventory.slots[_in_hand(SHOVEL)]
	assert_eq(slot.uses_left, shovel.durability - 1, "one use of the shovel")
	_midday()
	_stand(OPEN_SAND + Vector2i.RIGHT)
	assert_eq(body.stealth_state, MovementStep.Stealth.VISIBLE, "standing beside the pit, in plain sight")
	body.meters.set_value(DataEnums.Meter.HEAT, 50.0)
	assert_almost_eq(_heat_after(10.0), 57.5, 0.01, "beside the pit the sun heats them")
	assert_eq(_rest().refusal_for(body), RestKeeper.Note.NO_SHADE, "no siesta in the sun")
	_stand(OPEN_SAND)
	assert_eq(body.stealth_state, MovementStep.Stealth.HIDDEN, "standing in the pit, out of sight")
	assert_almost_eq(_heat_after(10.0), 50.0, 0.01, "in the pit the heat falls")
	assert_eq(_rest().refusal_for(body), RestKeeper.Note.NONE, "a siesta may be taken in the pit")


func test_a_lone_player_buries_coconuts_and_digs_them_out() -> void:
	_with_the_shovel()
	var recipe := GameState.content.get_entry(&"recipes", &"hueco") as RecipeData
	_hold(recipe.time_s)
	var pit := _pit()
	assert_not_null(pit)
	if pit == null:
		return
	body.inventory.add(COCO, 2)
	_in_hand(COCO)
	var coco: ItemData = GameState.content.get_entry(&"items", COCO) as ItemData
	assert_eq(_prompt(), "[E] Enterrar: %s" % coco.name_es)
	_hold(STEP_S)
	assert_eq(body.inventory.count_id(COCO), 0, "both buried with one press")
	assert_eq(pit.buried_ids(), [COCO] as Array[StringName])
	body.held_slot = -1
	assert_eq(_prompt(), "[E] Sacar del hueco: %s" % coco.name_es)
	_hold(STEP_S)
	assert_eq(body.inventory.count_id(COCO), 2, "dug out with one press")
	assert_eq(pit.buried, "")
