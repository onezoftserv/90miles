extends GutTest
## pa-remendar with exactly 1 player, offline (inventory-hud "The launch says where the mending is"; "Names in the
## middle of a prompt"): while the goal is to mend the raft, the prompt of her launch, which still answers round her
## own cell, says which way to stand to mend her, and that way the button is the mending's; the line is gone with the
## raft whole and with one that won't sail. A paper lying on the sand is named without the capital of its article.

const ISLAND_SCENE: PackedScene = preload("res://scenes/levels/sandbar_island.tscn")
const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
const HUD_SCENE: PackedScene = preload("res://scenes/ui/run_hud.tscn")
const COAST_CAY: IslandLayoutData = preload("res://resources/islands/coast_cay.tres")
const CON_ALGO := preload("res://tests/unit/test_con_algo_en_la_mano_solo.gd")
const STEP_S: float = 0.1
const NIGHT_S: float = 450.0
const DAY_S: float = 100.0
const TO_MEND: String = "Pa' remendar, párate más al %s."

var session: CoopSession
var hud: RunHud
var body: PlayerBody
var raft: Raft


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(NIGHT_S)
	Letra.size = Letra.Size.NORMAL


func after_each() -> void:
	TouchNames.on = false
	Letra.size = Letra.Size.NORMAL
	WeatherManager.stop()
	NetManager.leave()
	Habla.set_locale("es")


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
	assert_eq(session.peer_ids().size(), 1, "exactly one player")


func _prompt_at(spot: Vector2) -> PackedStringArray:
	body.global_position = spot
	hud.prompt.tick(STEP_S)
	return hud.prompt.lines()


func _way_said() -> Vector2i:
	for line: String in hud.prompt.lines():
		for heading: String in CON_ALGO.WAYS:
			if line == TO_MEND % heading:
				return CON_ALGO.WAYS[heading]
	return Vector2i.ZERO


func test_solo_the_launch_of_a_loose_raft_leads_to_her_mending() -> void:
	_ashore(40.0)
	assert_eq(Objective.from(session, 1, COAST_CAY, HudText.load_default(), "es").step, Objective.Step.MEND)
	var asked: int = 0
	for cell: Vector2i in RaftBed.under(session.terrain, CreatureNav.cell_of(raft.global_position)):
		var said: PackedStringArray = _prompt_at(IslandLayout.cell_center(cell))
		if hud.prompt.target != raft.interactable:
			assert_eq(_way_said(), Vector2i.ZERO, "%s is where she is mended" % cell)
			continue
		asked += 1
		var way: Vector2i = _way_said()
		assert_ne(way, Vector2i.ZERO, "from %s it says where: %s" % [cell, said])
		_prompt_at(IslandLayout.cell_center(cell + way))
		assert_same(hud.prompt.target, raft.work_point, "a step that way from %s and the button mends" % cell)
	assert_gt(asked, 0, "the launch still answers in her middle")


func test_solo_only_while_she_is_to_be_mended() -> void:
	_ashore(100.0)
	_prompt_at(raft.global_position)
	assert_same(hud.prompt.target, raft.interactable)
	assert_eq(_way_said(), Vector2i.ZERO, "whole: off you go")
	raft.integrity = 10.0
	_prompt_at(raft.global_position)
	assert_same(hud.prompt.target, raft.work_point, "one that won't sail is mended from anywhere")
	assert_eq(_way_said(), Vector2i.ZERO)


# Begins the job `recipe_id` on the raft from her list, with nothing in the bag.
func _begin(recipe_id: StringName) -> void:
	body.global_position = raft.work_point.global_position
	hud.craft_list.open_raft(raft)
	for index: int in hud.craft_list.recipe_count():
		if hud.craft_list._recipes[index].id == recipe_id:
			assert_true(hud.craft_list.choose(index), "%s is begun" % recipe_id)
	assert_not_null(raft.job)
	assert_eq(raft.job.recipe.id, recipe_id)


# A fitting begun and nothing in the bag for it: at her work the button is the fitting's, and no mend can be chosen.
func test_solo_not_while_a_fitting_lies_half_done() -> void:
	_ashore(40.0)
	_begin(&"raft_toldo")
	_prompt_at(raft.global_position)
	assert_same(hud.prompt.target, raft.interactable)
	assert_eq(_way_said(), Vector2i.ZERO, "%s" % hud.prompt.lines())
	assert_has(hud.prompt.lines(), "Pa' remendar, acaba primero: Toldo.", "what stands before the mend")


func test_solo_a_mend_begun_is_still_where_it_says() -> void:
	_ashore(40.0)
	_begin(&"raft_mend")
	_prompt_at(raft.global_position)
	assert_same(hud.prompt.target, raft.interactable)
	assert_ne(_way_said(), Vector2i.ZERO, "%s" % hud.prompt.lines())


## la-jaba-dice-que-no: with a phone's large letters eight rows reached down over the player's face.
func test_solo_on_a_phone_the_rows_of_a_launch_leave_the_face_alone() -> void:
	WeatherManager.sky.start_at(DAY_S)
	WeatherManager.sky.weather.start_weather(&"calm")
	_ashore(42.0)
	var boat := Creature.make(GameState.content.get_entry(&"creatures", &"patrol_boat") as CreatureData)
	boat.set_physics_process(false)
	session.entities.add_child(boat)
	raft.fittings.append_array([&"raft_vela", &"raft_toldo"] as Array[StringName])
	body.meters.energy = 5.0
	body.meters.thirst = 20.0
	body.inventory.add(&"agua_hervida", 1)
	var words: HudText = HudText.load_default()
	Letra.size = Letra.Size.LARGE
	var all: PackedStringArray = _prompt_at(raft.global_position)
	assert_gt(all.size(), InteractPrompt.PHONE_ROWS, "on a computer it says it all: %s" % all)
	assert_true(all.has(words.line(&"launch_day_hint", "es")))
	TouchNames.on = true
	var said: PackedStringArray = _prompt_at(raft.global_position)
	assert_eq(said.size(), InteractPrompt.PHONE_ROWS, "%s" % said)
	assert_eq(hud.prompt.prompt_rect().size.y, InteractPrompt.PHONE_ROWS * Letra.row_px())
	for key: StringName in [&"raft_warning", &"launch_day", &"launch_tired", &"launch_eat"]:
		assert_true(said.has(words.line(key, "es")), "%s stays: %s" % [key, said])
	assert_true(said.has(InteractPrompt.raft_state_line(raft, words, "es")))
	assert_ne(_way_said(), Vector2i.ZERO)
	Letra.size = Letra.Size.NORMAL
	assert_eq(_prompt_at(raft.global_position).size(), all.size(), "small letters have the room")


func test_solo_a_paper_is_named_as_in_a_sentence() -> void:
	_ashore(100.0)
	var paper := (load("res://scenes/items/world_item.tscn") as PackedScene).instantiate() as WorldItem
	paper.item_id = &"cancionero"
	session.add_child(paper)
	var words: HudText = HudText.load_default()
	assert_eq(InteractPrompt.head_text(paper.interactable, body, "E", words, "es"), "[E] Recoger el cancionero")
	assert_eq(InteractPrompt.head_text(paper.interactable, body, "E", words, "en"), "[E] Pick up the songbook")
	paper.free()


func test_only_an_article_gives_up_its_capital() -> void:
	assert_eq(Habla.inside("Una botella con papeles"), "una botella con papeles")
	assert_eq(Habla.inside("A bottle of notes"), "a bottle of notes")
	assert_eq(Habla.inside("Coco"), "Coco")
	assert_eq(Habla.inside("Alicate"), "Alicate")
	assert_eq(Habla.inside("Andrea"), "Andrea")
	assert_eq(Habla.inside(""), "")
