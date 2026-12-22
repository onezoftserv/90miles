class_name FoodReef
extends RefCounted
## The food tests' stage (salpreso, la-nasa, enredado): a solo run, offline, standing on island 3 of
## the reef for run seed 1 (no workbench), with the body, its points and the creatures stepped by
## hand in 0.1 s steps.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const REEF: StringName = &"reef_traps"
const ARRIVAL: Dictionary = {"health": 100.0, "energy": 100.0}
const STEP_S: float = 0.1
## How far (tiles) round the landing no find of the arrival lies.
const LANDING_CLEAR_TILES: int = 3

var shell: GameShell
var session: CoopSession
var body: PlayerBody


## `test` must have called NetManager.start_solo() and stopped the weather. With `arrivals` what washed up by
## the landing (the reef's nailon) stays there; without it a press at the landing works the ground.
func land(test: GutTest, settings_path: String, arrivals: bool = false) -> void:
	# parajes-del-arrecife: the reef as a run builds it, dressed with its parajes.
	var island: GeneratedIsland = ReefSamples.dressed(1)
	shell = SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	test.add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	session = shell.session
	session.world_state["run_seed"] = 1
	session.travel_to(String(REEF), 3, island.island_hash, {1: ARRIVAL}, 0.0)
	await test.wait_process_frames(2)
	body = session.body(1)
	body.player_input.enabled = false
	body.set_physics_process(false)
	(session.get_node(NodePath(SandbarIsland.CREATURES_NAME)) as CreatureSpawner).set_physics_process(false)
	for index: int in body.inventory.slots.size():
		body.inventory.slots[index].clear()
	if not arrivals:
		lift_arrivals(session, built())


## What washes up on arrival lies on free ground and moves whenever the island changes: whatever of it lies
## within reach of `island`'s landing is lifted off `run_session`'s ground, so a press there works the ground
## and not a find.
static func lift_arrivals(run_session: CoopSession, island: IslandLayout) -> void:
	var drawn: Dictionary[Vector2i, bool] = {}
	for entry: Dictionary in island.pickups:
		drawn[entry["cell"]] = true
	for node: Node in run_session.pickups.get_children():
		var find := node as WorldItem
		if find == null:
			continue
		var cell := Vector2i((find.position / float(IslandLayout.TILE)).floor())
		if not drawn.has(cell) and island.landing_cells().any(func(landing: Vector2i) -> bool: return landing.distance_squared_to(cell) <= LANDING_CLEAR_TILES * LANDING_CLEAR_TILES):
			find.get_parent().remove_child(find)
			find.free()


func built() -> IslandLayout:
	return shell.travel.island.built


## Puts `count` of `id` in the body's inventory and that slot in its hand. Returns the slot.
func in_hand(id: StringName, count: int = 1) -> int:
	body.inventory.add(id, count)
	for index: int in body.inventory.slots.size():
		if body.inventory.slots[index].item_id == id:
			body.held_slot = index
			return index
	return -1


func stand_on(cell: Vector2i) -> void:
	body.global_position = session.to_global(IslandLayout.cell_center(cell))
	let_go()


## The first cell of `terrains` the body can walk to, or (-1, -1).
func cell_of(terrains: Array[DataEnums.Terrain]) -> Vector2i:
	var walk: Dictionary[Vector2i, int] = built().walk_distances_from(built().landing_cells()[0])
	var best := Vector2i(-1, -1)
	for cell: Vector2i in walk:
		if terrains.has(built().terrain.terrain_at(cell)) and (best.x < 0 or walk[cell] < walk[best]):
			best = cell
	return best


func let_go() -> void:
	body.intent = MoveIntent.create()
	_step()


func hold(seconds: float) -> void:
	for i: int in roundi(seconds / STEP_S):
		body.intent = MoveIntent.create(Vector2.ZERO, false, false, true)
		_step()


func pick() -> Interactable:
	var nearby: Array[Interactable] = []
	for node: Node in body.get_tree().get_nodes_in_group(Interactable.GROUP):
		nearby.append(node as Interactable)
	return InteractionPicker.pick(body.global_position, nearby, body)


func structures(recipe_id: StringName) -> Array[Node2D]:
	var found: Array[Node2D] = []
	for node: Node in session.entities.get_children():
		if node is Node2D and not node.is_queued_for_deletion() and node.get_meta(SitePlacer.RECIPE_META, &"") == recipe_id:
			found.append(node as Node2D)
	return found


func pickups(item_id: StringName) -> Array[WorldItem]:
	var found: Array[WorldItem] = []
	for node: Node in session.pickups.get_children():
		var item := node as WorldItem
		if item != null and item.item_id == item_id and not item.is_queued_for_deletion() and item.count > 0:
			found.append(item)
	return found


func _step() -> void:
	body.advance(STEP_S)
	body.crafter.ground_point._physics_process(STEP_S)
	body.crafter.hand_work._physics_process(STEP_S)
