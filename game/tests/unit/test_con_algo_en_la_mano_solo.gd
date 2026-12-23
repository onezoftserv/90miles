extends GutTest
## con-algo-en-la-mano with exactly 1 player, offline, on the coast cay (inventory-hud "Choosing a recipe",
## "The raft's work says where she sails from"): at the bench a build nobody can begin is dimmed and refused, and
## leaves no empty site in front of it; on and beside a raft that is ready to go, the prompt of its work says which
## way the launch is, and only while the goal is to set off.

const ISLAND_SCENE: PackedScene = preload("res://scenes/levels/sandbar_island.tscn")
const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
const HUD_SCENE: PackedScene = preload("res://scenes/ui/run_hud.tscn")
const COAST_CAY: IslandLayoutData = preload("res://resources/islands/coast_cay.tres")
const STEP_S: float = 0.1
const NIGHT_S: float = 450.0
const ABOARD: String = "Pa' zarpar, párate más al %s."
const WAYS: Dictionary[String, Vector2i] = {
	"norte": Vector2i(0, -1), "sur": Vector2i(0, 1), "este": Vector2i(1, 0), "oeste": Vector2i(-1, 0),
	"noreste": Vector2i(1, -1), "noroeste": Vector2i(-1, -1), "sureste": Vector2i(1, 1), "suroeste": Vector2i(-1, 1),
}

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


# The way the prompt sends whoever would set off from where they stand, as a step; ZERO when it does not say.
func _way_said() -> Vector2i:
	for line: String in hud.prompt.lines():
		for heading: String in WAYS:
			if line == ABOARD % heading:
				return WAYS[heading]
	return Vector2i.ZERO


# Every cell of the raft as she lies drawn, and those a hand's reach off her.
func _on_her_and_beside() -> Array[Vector2i]:
	var deck: Array[Vector2i] = RaftBed.under(session.terrain, CreatureNav.cell_of(raft.global_position))
	assert_eq(deck.size() % 6, 0, "six tiles long")
	var cells: Array[Vector2i] = []
	for cell: Vector2i in deck:
		for step: Vector2i in [Vector2i.ZERO, Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]:
			if not cells.has(cell + step):
				cells.append(cell + step)
	return cells


# Follows what the prompt says from `cell`, a cell at a time, until the button is the launch's.
func _walk_to_the_launch(cell: Vector2i) -> void:
	var at: Vector2i = cell
	for step: int in 9:
		_prompt_at(IslandLayout.cell_center(at))
		if hud.prompt.target == raft.interactable:
			return
		assert_same(hud.prompt.target, raft.work_point, "from %s, at %s" % [cell, at])
		var way: Vector2i = _way_said()
		assert_ne(way, Vector2i.ZERO, "from %s, at %s it says where: %s" % [cell, at, hud.prompt.lines()])
		if way == Vector2i.ZERO:
			return
		at += way
	fail_test("from %s it never got to where she sails from" % cell)


func test_solo_from_anywhere_on_her_it_leads_to_the_launch() -> void:
	_ashore(100.0)
	assert_eq(session.peer_ids().size(), 1, "exactly one player")
	var asked: int = 0
	for cell: Vector2i in _on_her_and_beside():
		_prompt_at(IslandLayout.cell_center(cell))
		if hud.prompt.target == raft.work_point:
			asked += 1
			_walk_to_the_launch(cell)
	assert_gt(asked, 10, "her work has the button on most of her")
	var on_her: PackedStringArray = _prompt_at(raft.global_position)
	assert_same(hud.prompt.target, raft.interactable, "at her own cell, the launch")
	assert_eq(_way_said(), Vector2i.ZERO, "%s" % on_her)


# This reef's raft leans east and is worked from the south; nothing else lies about her.
func test_solo_the_same_on_a_raft_that_leans_the_other_way() -> void:
	var rig := PeopleRig.new(self, "test_con_algo_en_la_mano_solo")
	rig.before()
	ChainVariants.unpin_all()
	SetPieceSites.unpin_all()
	NpcPlacement.unpin_all()
	var shell: GameShell = rig.shell(7)
	await rig.go_to(shell, 5)
	WeatherManager.sky.start_at(NIGHT_S)
	WeatherManager.stop()
	session = shell.session
	hud = shell.hud
	body = session.body(1)
	body.set_physics_process(false)
	body.player_input.enabled = false
	shell.travel.island.beach_raft(100.0)
	raft = session.get_node_or_null("Raft") as Raft
	assert_eq(StructureArt.land_side(session.terrain, CreatureNav.cell_of(raft.position)), 1)
	var asked: int = 0
	for cell: Vector2i in RaftBed.under(session.terrain, CreatureNav.cell_of(raft.position)):
		_prompt_at(IslandLayout.cell_center(cell))
		if hud.prompt.target == raft.work_point:
			asked += 1
			_walk_to_the_launch(cell)
	assert_gt(asked, 10, "her work has the button on most of her")
	rig.after()


func test_solo_nothing_of_it_while_the_goal_is_another() -> void:
	_ashore(40.0)
	_prompt_at(raft.work_point.global_position)
	assert_eq(_way_said(), Vector2i.ZERO, "a loose raft: mend her")
	raft.integrity = 10.0
	_prompt_at(raft.work_point.global_position)
	assert_eq(_way_said(), Vector2i.ZERO, "one that won't sail")
	raft.integrity = 100.0
	_prompt_at(raft.work_point.global_position)
	assert_ne(_way_said(), Vector2i.ZERO)


# sin-soga-pero-zarpa: the last bar keeps a rope only for a raft too worn to leave, so with nothing to mend a loose
# one the goal there is to go, and her work says where from as it does for a sound one.
func test_solo_on_the_last_bar_a_loose_raft_and_no_rope_are_sent_off_too() -> void:
	_ashore(40.0)
	var bar := COAST_CAY.duplicate() as IslandLayoutData
	bar.set_meta(IslandLayoutWriter.CHAIN_META, &"final_sandbar")
	hud.island_layout = bar
	_prompt_at(raft.work_point.global_position)
	assert_same(hud.prompt.target, raft.work_point)
	assert_eq(Objective.from(session, 1, hud.objective_layout(), HudText.load_default(), "es").step, Objective.Step.LAUNCH, "the goal row")
	assert_ne(_way_said(), Vector2i.ZERO, "%s" % hud.prompt.lines())
	body.inventory.add(Objective.ROPE, 1)
	_prompt_at(raft.work_point.global_position)
	assert_eq(_way_said(), Vector2i.ZERO, "with a rope in the bag, mend her first")


# A fitting laid on her that nothing in the bag goes into holds nobody back, and takes the button from her work.
func test_solo_a_job_nobody_can_go_on_with_says_it_too() -> void:
	_ashore(100.0)
	body.global_position = raft.work_point.global_position
	hud.craft_list.open_raft(raft)
	var row: int = _row("Toldo")
	assert_true(hud.craft_list.choose(row), "a raft that can sail takes the job with nothing for it")
	assert_not_null(raft.job)
	_prompt_at(raft.work_point.global_position)
	assert_same(hud.prompt.target, raft.job.interactable)
	assert_ne(_way_said(), Vector2i.ZERO, "%s" % hud.prompt.lines())
	body.inventory.add(raft.job.recipe.inputs.keys()[0], 1)
	_prompt_at(raft.work_point.global_position)
	assert_eq(_way_said(), Vector2i.ZERO, "with something for it in the bag, the work comes first")


# A job's press is over at once and keeps the button while it is down, however far one walks with it.
func test_solo_there_with_the_button_still_down_it_sends_nobody_on() -> void:
	_ashore(100.0)
	body.global_position = raft.work_point.global_position
	hud.craft_list.open_raft(raft)
	assert_true(hud.craft_list.choose(_row("Toldo")))
	_prompt_at(raft.work_point.global_position)
	body.intent.interact_held = true
	_prompt_at(raft.work_point.global_position)
	assert_ne(_way_said(), Vector2i.ZERO, "%s" % hud.prompt.lines())
	_prompt_at(raft.global_position)
	assert_same(hud.prompt.target, raft.job.interactable, "still the job's")
	assert_eq(_way_said(), Vector2i.ZERO, "where she sails from: %s" % hud.prompt.lines())
	body.intent.interact_held = false
	_prompt_at(raft.global_position)
	assert_same(hud.prompt.target, raft.interactable, "let go, the launch")


func test_solo_whoever_the_guard_leads_away_reads_no_prompt() -> void:
	_ashore(100.0)
	assert_gt(_prompt_at(raft.work_point.global_position).size(), 0)
	body.captive = true
	assert_eq(_prompt_at(raft.work_point.global_position).size(), 0, "their hands are tied")
