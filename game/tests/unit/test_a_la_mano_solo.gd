extends GutTest
## a-la-mano (player-movement "The interact reach"), with exactly 1 player, offline (no hosting, no
## port, no second peer), on the sandbar with its HUD: a palm answers from every one of the eight
## cells around it, the hold gives its coconut from a corner, and from two cells away there is no
## prompt and the press does nothing. The body is stepped by hand.

const ISLAND_SCENE: PackedScene = preload("res://scenes/levels/sandbar_island.tscn")
const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
const HUD_SCENE: PackedScene = preload("res://scenes/ui/run_hud.tscn")
const TILE: float = 16.0
const STEP_S: float = 0.1

var session: CoopSession
var hud: RunHud
var body: PlayerBody
var palm: Palm


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	var island := ISLAND_SCENE.instantiate() as SandbarIsland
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
	hud = HUD_SCENE.instantiate() as RunHud
	add_child_autofree(hud)
	hud.bind(session, 1, true)
	palm = _lone_palm()


func after_each() -> void:
	get_tree().paused = false
	WeatherManager.stop()
	NetManager.leave()


# A palm with nothing else to use within four tiles.
func _lone_palm() -> Palm:
	for node: Node in get_tree().get_nodes_in_group(Interactable.GROUP):
		var found := node.get_parent() as Palm
		if found == null:
			continue
		var alone: bool = true
		for other: Node in get_tree().get_nodes_in_group(Interactable.GROUP):
			var thing := other as Interactable
			if thing != node and not body.is_ancestor_of(thing) and thing.global_position.distance_to(found.interactable.global_position) < 4.0 * TILE:
				alone = false
		if alone:
			return found
	return null


func _stand(offset: Vector2) -> void:
	body.global_position = palm.interactable.global_position + offset
	body.intent = MoveIntent.create()
	body.advance(STEP_S)
	body.global_position = palm.interactable.global_position + offset
	hud.prompt.tick(STEP_S)


func _hold(seconds: float) -> void:
	for i: int in ceili(seconds / STEP_S) + 1:
		body.intent = MoveIntent.create(Vector2.ZERO, false, false, true)
		body.advance(STEP_S)


func test_solo_a_palm_answers_from_all_eight_cells_around_it() -> void:
	assert_not_null(palm)
	for x: int in [-1, 0, 1]:
		for y: int in [-1, 0, 1]:
			_stand(Vector2(x, y) * TILE)
			assert_same(hud.prompt.target, palm.interactable, "from %d,%d" % [x, y])


func test_solo_the_corner_cell_gives_the_coconut() -> void:
	assert_not_null(palm)
	_stand(Vector2(TILE, TILE))
	_hold(palm.interactable.hold_time_for(body))
	assert_eq(body.inventory.count_id(&"coco"), 1)


func test_solo_two_cells_away_nothing_answers() -> void:
	assert_not_null(palm)
	_stand(Vector2(2.0 * TILE, 0.0))
	assert_null(hud.prompt.target, "no prompt")
	_hold(palm.interactable.hold_time_for(body))
	assert_eq(body.inventory.count_id(&"coco"), 0, "and the press does nothing")
