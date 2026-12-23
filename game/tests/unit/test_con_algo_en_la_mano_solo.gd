extends GutTest
## con-algo-en-la-mano with exactly 1 player, offline, on the coast cay (inventory-hud "Choosing a recipe",
## "The land side says where she sails from"): at the bench a build nobody can begin is dimmed and refused, and
## leaves no empty site in front of it; beside a raft that is ready to go, the prompt of its work says where to
## stand to set off, and only while the goal is to set off.

const ISLAND_SCENE: PackedScene = preload("res://scenes/levels/sandbar_island.tscn")
const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
const HUD_SCENE: PackedScene = preload("res://scenes/ui/run_hud.tscn")
const COAST_CAY: IslandLayoutData = preload("res://resources/islands/coast_cay.tres")
const STEP_S: float = 0.1
const NIGHT_S: float = 450.0
const ABOARD: String = "Pa' zarpar, súbete a la balsa."

var session: CoopSession
var hud: RunHud
var body: PlayerBody
var raft: Raft


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	# Night, so nobody on the water sees a launch and the goal is to set off.
	WeatherManager.sky.start_at(NIGHT_S)
	Letra.size = Letra.Size.NORMAL


func after_each() -> void:
	WeatherManager.stop()
	NetManager.leave()


func _ashore(integrity: float) -> void:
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
	island.beach_raft(integrity)
	raft = session.get_node_or_null("Raft") as Raft
	body = session.body(1)
	body.player_input.enabled = false
	body.set_physics_process(false)
	hud = HUD_SCENE.instantiate() as RunHud
	add_child_autofree(hud)
	hud.bind(session, 1, true)


func _bench() -> Workbench:
	for node: Node in session.find_children("*", "Workbench", true, false):
		return node as Workbench
	return null


func _row(recipe_name: String) -> int:
	for index: int in hud.craft_list.recipe_count():
		if hud.craft_list._recipes[index].get_display_name("es") == recipe_name:
			return index
	return -1


func _sites(recipe_id: StringName) -> int:
	var found: int = 0
	for node: Node in get_tree().get_nodes_in_group(BuildSite.GROUP):
		var site := node as BuildSite
		if site != null and session.is_ancestor_of(site) and not site.is_queued_for_deletion() and site.recipe != null and site.recipe.id == recipe_id:
			found += 1
	return found


func _open_bench() -> void:
	body.global_position = _bench().global_position + Vector2(0.0, 16.0)
	hud.craft_list.open(_bench())


# --- the bench ---------------------------------------------------------------------------------------------

func test_solo_empty_hands_lay_no_site() -> void:
	_ashore(0.0)
	assert_eq(session.peer_ids().size(), 1, "exactly one player")
	assert_eq(body.inventory.weight(), 0.0, "with nothing in the bag")
	_open_bench()
	for what: String in ["Fogata", "Recogedor de lluvia"]:
		assert_true(hud.craft_list.row_dimmed(_row(what)), "%s: nothing for it in the bag" % what)
		assert_false(hud.craft_list.choose(_row(what)), what)
	assert_true(hud.craft_list.is_open(), "the list stays, with what it takes in sight")
	assert_eq(hud.notice.shown_text(), "Te faltan materiales.")
	assert_eq(_sites(&"fire") + _sites(&"rain_catcher"), 0, "nothing lies in front of the bench")


func test_solo_one_stick_begins_a_fire() -> void:
	_ashore(0.0)
	assert_eq(body.inventory.weight(), 0.0, "with nothing in the bag")
	body.inventory.add(&"driftwood", 1)
	_open_bench()
	assert_false(hud.craft_list.row_dimmed(_row("Fogata")), "one of its three sticks")
	assert_true(hud.craft_list.choose(_row("Fogata")))
	assert_eq(_sites(&"fire"), 1)


func test_solo_tinder_alone_begins_a_fire() -> void:
	_ashore(0.0)
	assert_eq(body.inventory.weight(), 0.0, "with nothing in the bag")
	body.inventory.add(&"dry_grass", 1)
	_open_bench()
	assert_false(hud.craft_list.row_dimmed(_row("Fogata")), "what is asked for by its kind counts")


func test_solo_a_fire_being_built_is_dimmed() -> void:
	_ashore(0.0)
	assert_eq(body.inventory.weight(), 0.0, "with nothing in the bag")
	body.inventory.add(&"driftwood", 2)
	_open_bench()
	assert_true(hud.craft_list.choose(_row("Fogata")))
	_open_bench()
	assert_true(hud.craft_list.row_dimmed(_row("Fogata")), "its site lies there")
	assert_false(hud.craft_list.choose(_row("Fogata")))
	assert_eq(hud.notice.shown_text(), "Eso ya está en obra.")
	assert_eq(_sites(&"fire"), 1)


# --- the raft ----------------------------------------------------------------------------------------------

func _prompt_at(spot: Vector2) -> PackedStringArray:
	body.global_position = spot
	hud.prompt.tick(STEP_S)
	return hud.prompt.lines()


func test_solo_the_land_side_says_where_to_set_off_from() -> void:
	_ashore(100.0)
	var beside: PackedStringArray = _prompt_at(raft.work_point.global_position)
	assert_same(hud.prompt.target, raft.work_point, "the land side offers her work")
	assert_true(beside.has(ABOARD), "%s" % beside)
	var on_her: PackedStringArray = _prompt_at(raft.global_position)
	assert_same(hud.prompt.target, raft.interactable, "and on her, the launch")
	assert_false(on_her.has(ABOARD), "%s" % on_her)


func test_solo_nothing_of_it_while_the_goal_is_another() -> void:
	_ashore(40.0)
	assert_false(_prompt_at(raft.work_point.global_position).has(ABOARD), "a loose raft: mend her")
	raft.integrity = 10.0
	assert_false(_prompt_at(raft.work_point.global_position).has(ABOARD), "one that won't sail")
	raft.integrity = 100.0
	assert_true(_prompt_at(raft.work_point.global_position).has(ABOARD))
