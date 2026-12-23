extends GutTest
## crafting-inventory, solo (CLAUDE.md): one offline player does everything alone.

const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
const PLAYER_SCENE: PackedScene = preload("res://scenes/player/player.tscn")
const STEP: float = 0.25

var arena: Node2D


func before_each() -> void:
	NetManager.start_solo()
	arena = Node2D.new()
	add_child_autofree(arena)


func _body() -> PlayerBody:
	var body := PLAYER_SCENE.instantiate() as PlayerBody
	add_child_autofree(body)
	return body


# An item id that carries `tag` or `capability`, from the real content.
func _item_with(tag: int, capability: int) -> StringName:
	for id: StringName in GameState.content.list_ids(&"items"):
		var item := GameState.content.get_entry(&"items", id) as ItemData
		if tag >= 0 and item.tags.has(tag) or capability > 0 and item.capabilities.has(capability):
			return id
	return &""


func _give_everything(body: PlayerBody, recipe: RecipeData) -> void:
	for id: StringName in recipe.inputs:
		body.inventory.add(id, recipe.inputs[id])
	for tag: DataEnums.ItemTag in recipe.input_tags:
		body.inventory.add(_item_with(tag, 0), recipe.input_tags[tag])
	for capability: DataEnums.Capability in recipe.tools:
		body.inventory.add(_item_with(-1, capability), 1)


func _raft() -> Raft:
	var raft := (load("res://scenes/structures/raft.tscn") as PackedScene).instantiate() as Raft
	raft.position = Vector2(64, 64)
	arena.add_child(raft)
	raft.on_built(GameState.content.get_entry(&"recipes", &"raft") as RecipeData)
	raft.integrity = 50.0
	return raft


# el-ciclon: a raft worn to 50 in a solo session whose storm key has warned its hurricane (the raft
# offers its tie only then).
func _raft_before_the_storm() -> Raft:
	var session := SESSION_SCENE.instantiate() as CoopSession
	add_child_autofree(session)
	session.start()
	var raft := (load("res://scenes/structures/raft.tscn") as PackedScene).instantiate() as Raft
	raft.position = Vector2(64, 64)
	session.add_child(raft)
	raft.on_built(GameState.content.get_entry(&"recipes", &"raft") as RecipeData)
	raft.integrity = 50.0
	var chain := GameState.content.get_entry(&"chains", &"storm_family") as ChainData
	assert_not_null(HurricaneKeeper.furnish(session, chain), "the storm key warns its hurricane")
	return raft


func test_a_solo_player_completes_every_recipe_alone() -> void:
	var body := _body()
	var bench := Workbench.new()
	bench.position = Vector2(8, 0)
	add_child_autofree(bench)
	var ids: Array[StringName] = GameState.content.list_ids(&"recipes")
	assert_gt(ids.size(), 1)
	for id: StringName in ids:
		var recipe := GameState.content.get_entry(&"recipes", id) as RecipeData
		body.inventory.from_net([])
		body.global_position = Vector2.ZERO
		# Re-pinned 2026-12-10 (recetas-de-oficio): a recipe only some backgrounds know is made alone
		# by a solo player of one of them; every other recipe by a player with no background at all.
		body.background_id = recipe.backgrounds[0] if recipe.is_oficio() else &""
		_give_everything(body, recipe)
		var done: bool = false
		var placed: BuildSite = null
		if Raft.is_job_recipe(recipe):
			# island-stop: a mend or a fitting is worked on a raft, here one worn to 50.
			# Re-pinned 2026-12-14 (el-ciclon): the raft offers its tie only while an island's hurricane
			# is warned, so the tie is worked on a raft in a solo session whose storm key warned it.
			var raft := _raft_before_the_storm() if recipe.output_kind == RecipeData.OutputKind.VESSEL_TIE else _raft()
			body.global_position = raft.work_point.global_position
			if raft.open_job_for(body, recipe):
				raft.job.deposit(body)
				done = body.crafter.start_work(raft.job)
		elif recipe.build_site:
			placed = body.crafter.place_site(recipe, Vector2(8, 8), arena)
			placed.deposit(body)
			done = body.crafter.start_work(placed)
		elif recipe.ground_craft:
			# fire-anywhere: a ground recipe is made where the player stands, clear of everything built.
			body.global_position = Vector2(400, 400)
			# Re-pinned 2026-12-10 (la-nasa, salpreso): a ground recipe that asks for an item in hand
			# (the rope for the trap, the catch for the rack) is made by a player who has it in hand.
			body.held_slot = -1
			if not recipe.ground_in_hand_ids.is_empty():
				var in_hand: StringName = recipe.ground_in_hand_ids[0]
				if body.inventory.count_id(in_hand) == 0:
					body.inventory.add(in_hand, 1)
				for index: int in body.inventory.slots.size():
					if body.inventory.slots[index].item_id == in_hand:
						body.held_slot = index
			# Re-pinned 2026-12-14 (el-ciclon): a recipe made only in a weather (the pit by hand, in the
			# hurricane) is made while that weather is warned.
			body.climate.pending_weather_id = recipe.only_in_weather[0] if not recipe.only_in_weather.is_empty() else &""
			var made: Node2D = body.crafter.make_on_ground(body.position)
			body.climate.pending_weather_id = &""
			done = made != null
			if made != null:
				made.queue_free()
		elif recipe.station == RecipeData.Station.WORKBENCH:
			done = body.crafter.start(recipe, bench)
		assert_true(done, "%s starts with one player" % id)
		# island-pressure: a staged build is worked by holding interact, and its work costs energy (the
		# raft's 120 s cost 120, more than a full bar: a meal's worth stands in halfway).
		body.intent = MoveIntent.create(Vector2.ZERO, false, false, recipe.is_staged())
		# Re-pinned 2026-12-10 (recetas-de-oficio): a background's manía may slow its own recipe (the
		# Músico's maracas take 25 s, not 20), so the work lasts the longer of the two times.
		var work_s: float = maxf(recipe.time_s, body.crafter.recipe_time(recipe)) + 1.0
		body.crafter.advance(work_s / 2.0)
		body.meters.energy = SurvivalMeters.MAX_ENERGY
		body.crafter.advance(work_s / 2.0)
		body.intent = MoveIntent.new()
		assert_false(body.crafter.is_crafting(), "%s completes" % id)
		if placed != null:
			assert_true(not is_instance_valid(placed) or placed.built, "%s is built, not just let go" % id)
	assert_eq(multiplayer.get_peers(), PackedInt32Array(), "no second peer")


func test_solo_night_by_own_fire() -> void:
	var body := _body()
	body.climate.phase = DataEnums.DayPhase.NIGHT
	body.inventory.add(&"driftwood", 3)
	body.inventory.add(&"dry_grass", 1)
	var recipe := GameState.content.get_entry(&"recipes", &"fire") as RecipeData
	var site := body.crafter.place_site(recipe, Vector2(8, 0), arena)
	site.deposit(body)
	body.crafter.start_work(site)
	body.crafter.advance(30.0)
	body.position = Vector2(-40, 0)
	body.meters.morale = 50.0
	for i: int in roundi(180.0 / STEP):
		body._physics_process(STEP)
	assert_almost_eq(body.meters.morale, 62.0, 0.01, "the fire keeps them company, and lifts: +4 a minute")


func test_a_solo_session_crafts_through_the_same_code() -> void:
	var session := SESSION_SCENE.instantiate() as CoopSession
	add_child_autofree(session)
	session.start()
	var body := session.body(1)
	body.player_input.enabled = false
	var bench := Workbench.new()
	bench.name = "Bench"
	session.add_child(bench)
	bench.global_position = body.global_position
	var recipe := RecipeData.new()
	recipe.id = &"fixture_solo"
	recipe.station = RecipeData.Station.WORKBENCH
	recipe.inputs = {&"driftwood": 1} as Dictionary[StringName, int]
	recipe.time_s = 0.1
	recipe.output_item_id = &"dry_grass"
	body.crafter.register(recipe)
	body.inventory.add(&"driftwood", 1)
	session.craft(&"fixture_solo", NodePath("Bench"))
	body.crafter.advance(0.2)
	assert_eq(body.inventory.count_id(&"dry_grass"), 1)
