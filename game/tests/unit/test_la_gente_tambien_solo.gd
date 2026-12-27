extends GutTest
## la-gente-tambien with exactly 1 player, offline, through the game shell (no hosting, no port, no second
## peer): a companion walks after the lone player with its legs, stands beside them, swims, falls when it dies
## and never moves by its drawing (art-pass "Companions walk with their legs"); it steps up to the build its
## skill helps; it takes the seat across the board when they deal the dominoes; the lone player, caught, walks
## on their own feet with their hands tied and gets up in steps when somebody raises them; and with the art
## stripped the companion does the same.

const PAPO: StringName = &"papo"
const DAYANA: StringName = &"dayana"
const ANKLE: String = "tobillo"
const TILE: float = 16.0
const STEP_S: float = 1.0 / 60.0
## The cells of the island looked over for a place to stand.
const SEARCHED: Vector2i = Vector2i(60, 40)

var rig: PeopleRig


func before_each() -> void:
	rig = PeopleRig.new(self, "test_la_gente_tambien_solo")
	rig.before()


func after_each() -> void:
	rig.after()


# The lone player on the sandbar with companion `id` of their party at `off` from them, both held still.
func _with(shell: GameShell, id: StringName, off: Vector2) -> CompanionBody:
	var body := shell.session.body(1)
	body.auto_advance = false
	body.set_physics_process(false)
	body.global_position = _dry_spot(shell)
	var keeper := CompanionKeeper.of(shell.session)
	keeper.join_later(id, body.global_position + off)
	await wait_physics_frames(3)
	keeper.set_physics_process(false)
	var mate := keeper.body_of(id)
	assert_not_null(mate)
	if mate != null:
		mate.global_position = body.global_position + off
		mate.look.set_process(false)
	return mate


# The middle of the first stretch of dry ground nine cells wide and three deep.
func _dry_spot(shell: GameShell) -> Vector2:
	var session := shell.session
	for y: int in range(2, SEARCHED.y):
		for x: int in range(5, SEARCHED.x):
			var all_dry: bool = true
			for down: int in range(-1, 2):
				for along: int in range(-4, 5):
					all_dry = all_dry and GroundLook.is_dry(session, session.to_global(IslandLayout.cell_center(Vector2i(x + along, y + down))))
			if all_dry:
				return session.to_global(IslandLayout.cell_center(Vector2i(x, y)))
	fail_test("the sandbar has a stretch of dry ground")
	return Vector2.ZERO


func test_solo_a_companion_goes_on_its_legs_and_only_its_drawing_moves() -> void:
	var shell := rig.shell()
	var papo := await _with(shell, PAPO, Vector2(-40.0, 0.0))
	if papo == null:
		return
	var at: Vector2 = papo.global_position
	var shown: Dictionary[Texture2D, bool] = {}
	for i: int in 60:
		at.x += 4.0 * TILE * STEP_S
		papo.global_position = at
		papo.look.step(STEP_S)
		shown[papo.sprite.texture] = true
		assert_eq(papo.global_position, at, "the look never moves the body")
	assert_eq(papo.look.life.animation, &"walk_side")
	assert_gte(shown.size(), 5, "a walk of its own frames")
	for i: int in 60:
		papo.look.step(STEP_S)
	assert_false(papo.look.life.facing.moving())
	assert_true(String(papo.look.life.animation).begins_with("idle"), "%s" % papo.look.life.animation)
	# It is where it is: alone in the party, it is drawn on its own place.
	assert_eq(papo.look.apart, Vector2.ZERO)


func test_solo_dayana_limps_until_her_ankle_is_cured() -> void:
	var shell := rig.shell()
	var dayana := await _with(shell, DAYANA, Vector2(-40.0, 0.0))
	if dayana == null:
		return
	for hurt: bool in [true, false]:
		dayana.statuses = PackedStringArray([ANKLE]) if hurt else PackedStringArray()
		var low: int = 0
		var level: int = 0
		for i: int in 60:
			dayana.global_position.x += 2.0 * TILE * STEP_S * (1.0 if hurt else -1.0)
			dayana.look.step(STEP_S)
			if not dayana.look.life.facing.moving():
				continue
			if dayana.look.life.rise.y >= 1.0:
				low += 1
			else:
				level += 1
		if hurt:
			assert_gt(low, 15, "down at every other step")
			assert_gt(level, 15, "and up again")
		else:
			assert_lt(low * 4, level, "cured, she walks like anybody")


func test_solo_a_companion_dies_before_your_eyes() -> void:
	var shell := rig.shell()
	var papo := await _with(shell, PAPO, Vector2(-30.0, 0.0))
	if papo == null:
		return
	papo.look.step(STEP_S)
	watch_signals(papo.look)
	papo.alive = false
	papo.look.step(STEP_S)
	var turned: float = 0.0
	for i: int in 60:
		papo.look.step(STEP_S)
		turned = maxf(turned, absf(papo.sprite.rotation))
	assert_gt(turned, 0.3, "it falls over its feet")
	assert_signal_emit_count(papo.look, "fell_down", 1)
	assert_eq(papo.sprite.rotation, 0.0)
	assert_eq(papo.sprite.texture, NpcLookData.frames_of(PAPO).get_frame_texture(&"dead", 0), "and lies there")


func test_solo_a_companion_wades_where_you_wade_and_swims_where_you_swim() -> void:
	var shell := rig.shell()
	var papo := await _with(shell, PAPO, Vector2(-30.0, 0.0))
	if papo == null:
		return
	var session := shell.session
	var ground := GridTerrain.new()
	ground.default_terrain = DataEnums.Terrain.BEACH
	for x: int in range(3, 12):
		for y: int in 9:
			ground.set_cell(Vector2i(x, y), DataEnums.Terrain.SHALLOWS if x < 8 else DataEnums.Terrain.DEEP)
	session.terrain = ground
	var last: int = 0
	var waded: bool = false
	for x: int in range(40, 160, 2):
		var at := Vector2(x, 72.0)
		papo.global_position = session.to_global(at)
		papo.look.step(STEP_S)
		var sink: int = WadeDepth.sink_at(ground, at, WaterTuning.standard())
		var shown: float = papo.sprite.position.y
		if sink == 0:
			assert_null(papo.sprite.material, "dry at %d" % x)
			continue
		assert_gte(sink, last, "deeper all the way out")
		last = sink
		assert_not_null(papo.sprite.material, "cut where the water stands")
		if sink < WaterTuning.SWIM_SINK - 1:
			waded = true
			assert_eq(papo.look.life.sunk_px, sink, "as deep as a player beside it")
			assert_true(String(papo.look.life.animation).get_slice("_", 0) in ["idle", "walk", "run"], "on its feet: %s" % papo.look.life.animation)
			assert_eq(shown, float(sink))
	assert_true(waded, "it wades before it swims")
	assert_true(papo.look.life.afloat, "and swims out there")
	# The sea takes it: it does not stand up on the water to fall over.
	watch_signals(papo.look)
	papo.alive = false
	for i: int in 60:
		papo.look.step(STEP_S)
		assert_eq(papo.sprite.rotation, 0.0)
	assert_signal_not_emitted(papo.look, "fell_down")


func test_solo_a_light_in_the_hand_goes_with_the_figure_drawn_aside() -> void:
	var shell := rig.shell()
	var body := shell.session.body(1)
	var look := body.get_node(^"Look") as PlayerLook
	body.set_physics_process(false)
	look.set_process(false)
	look.step(STEP_S)
	look.acts.aside = Vector2(6.0, -3.0)
	look.acts.place(look)
	assert_eq(look.acts.off_px, Vector2(6.0, -3.0))
	look.acts.aside = Vector2.ZERO
	look.acts.place(look)
	assert_eq(look.acts.off_px, Vector2.ZERO)


func test_solo_papo_works_at_the_raft_beside_you() -> void:
	var shell := rig.shell()
	var papo := await _with(shell, PAPO, Vector2(-30.0, 0.0))
	if papo == null:
		return
	var body := shell.session.body(1)
	var site := shell.session.get_node_or_null(^"RaftSite") as BuildSite
	assert_not_null(site)
	if site == null:
		return
	body.global_position = site.global_position + Vector2(-20.0, 6.0)
	var stands := Vector2.ZERO
	# Beside the raft as it is drawn, a step and more from it.
	for way: Vector2 in [Vector2.DOWN, Vector2.UP, Vector2.LEFT, Vector2.RIGHT]:
		for px: float in [40.0, 48.0, 56.0]:
			var at: Vector2 = site.global_position + way * px
			var gap: float = site.interactable.distance_from(at)
			if stands == Vector2.ZERO and gap >= 8.0 and gap <= 40.0 and GroundLook.is_dry(papo, at) and GroundLook.is_dry(papo, at - way * 20.0):
				stands = way * px
	assert_ne(stands, Vector2.ZERO, "dry ground beside the site")
	papo.global_position = site.global_position + stands
	for need: Array in [[&"driftwood", 6], [&"inner_tube", 2], [&"rope", 3]]:
		body.inventory.add(need[0], need[1])
	site.deposit(body)
	body.set_physics_process(false)
	assert_true(body.crafter.start_work(site))
	var worked: Dictionary[StringName, bool] = {}
	for i: int in 120:
		site.work(0.004)
		papo.look.step(STEP_S)
		worked[papo.look.life.animation] = true
	assert_gt(site.progress(), 0.0, "the raft comes on")
	var hands: Array = worked.keys().filter(func(shown: StringName) -> bool: return String(shown).begins_with("work"))
	assert_eq(hands.size(), 1, "his hands on it: %s" % [worked.keys()])
	var gap: float = site.interactable.distance_from(papo.global_position)
	assert_almost_eq(site.interactable.distance_from(papo.global_position + papo.look.apart), maxf(gap - 20.0, 0.0), 2.0, "stepped up to it, and not onto it")
	for i: int in 180:
		papo.look.step(STEP_S)
	assert_eq(papo.look.apart, Vector2.ZERO, "and back when nobody works")


func test_solo_the_dominoes_are_played_across_a_table() -> void:
	var shell := rig.shell()
	var papo := await _with(shell, PAPO, Vector2(30.0, 10.0))
	if papo == null:
		return
	var body := shell.session.body(1)
	var table := DominoTable.furnish(shell.session)
	table.set_process(false)
	body.rest_state = PlayerBody.REST_TABLE
	table.step(1.0)
	assert_true(table.visible)
	assert_true(table.sitters.has(papo), "a companion holds the other hand")
	for i: int in 180:
		table.step(STEP_S)
		papo.look.step(STEP_S)
	assert_eq(papo.look.life.animation, &"sit_side", "sitting across from you")
	assert_ne(table.facing_of(body), table.facing_of(papo))
	var stirred: Dictionary[StringName, bool] = {}
	var leant: bool = false
	for i: int in 600:
		table.step(STEP_S)
		papo.look.step(STEP_S)
		stirred[papo.look.life.animation] = true
		leant = leant or table.lean_px(papo) != Vector2.ZERO
	assert_true(leant, "he leans over to lay a tile")
	assert_eq(stirred.keys(), [&"sit_side"], "and stays in his seat")
	body.rest_state = 0
	for i: int in 180:
		table.step(STEP_S)
		papo.look.step(STEP_S)
	assert_false(table.visible)
	assert_true(String(papo.look.life.animation).begins_with("idle"))


func test_solo_the_night_at_the_table_races_and_the_tiles_do_not() -> void:
	var shell := rig.shell()
	var body := shell.session.body(1)
	var table := DominoTable.furnish(shell.session)
	table.set_process(false)
	body.rest_state = PlayerBody.REST_TABLE
	table.step(1.0)
	var slaps: Array[int] = [0]
	table.slapped.connect(func() -> void: slaps[0] += 1)
	var was: float = Engine.time_scale
	Engine.time_scale = (shell.session.get_node(NodePath(RestKeeper.NODE_NAME)) as RestKeeper).tuning.table_rate
	# Ten seconds of the player's, while the world runs a minute.
	for i: int in 600:
		table._process(Engine.time_scale / 60.0)
	Engine.time_scale = was
	assert_between(slaps[0], 3, 6, "a tile every two seconds or so, as a hand lays them")


func test_solo_caught_you_walk_with_your_hands_tied() -> void:
	var shell := rig.shell()
	var body := shell.session.body(1)
	var look := body.get_node(^"Look") as PlayerLook
	body.set_physics_process(false)
	look.set_process(false)
	look.step(STEP_S)
	body.captive = true
	body.movement_state = MovementStep.Move.DRAGGED
	for i: int in 20:
		body.global_position.x += 0.6
		look.step(STEP_S)
		look.acts.place(look)
	assert_false(PlayerPose.lies(look.pose), "nobody on their feet is drawn as a body dragged")
	assert_eq(look.sprite.animation, &"carry_side", "their hands before them")
	body.captive = false
	body.movement_state = MovementStep.Move.WALK
	for i: int in 30:
		look.step(STEP_S)
	assert_false(look.acts.hands_full)


func test_solo_getting_up_takes_a_moment_and_a_step_cuts_it() -> void:
	var shell := rig.shell()
	var body := shell.session.body(1)
	var look := body.get_node(^"Look") as PlayerLook
	body.set_physics_process(false)
	look.set_process(false)
	look.step(STEP_S)
	body.downed = true
	for i: int in 60:
		look.step(STEP_S)
	assert_true(PlayerPose.lies(look.pose))
	body.downed = false
	var shown: Array[String] = []
	for i: int in 60:
		look.step(STEP_S)
		var now: String = String(look.sprite.animation).get_slice("_", 0)
		if shown.is_empty() or shown[shown.size() - 1] != now:
			shown.append(now)
	assert_eq(shown.slice(0, 3), ["sit", "crouch", "idle"] as Array[String], "%s" % [shown])
	body.downed = true
	look.step(STEP_S)
	body.downed = false
	look.step(STEP_S)
	for i: int in 6:
		body.global_position.x += 1.2
		look.step(STEP_S)
	assert_eq(String(look.sprite.animation).get_slice("_", 0) in ["walk", "run"], true, "nobody waits for it: %s" % look.sprite.animation)


func test_solo_with_the_art_stripped_a_companion_is_the_same() -> void:
	var stripped := (load(CompanionBody.SCENE_PATH) as PackedScene).instantiate() as CompanionBody
	stripped.npc_id = PAPO
	stripped.data = GameState.content.get_entry(&"npcs", PAPO) as NpcData
	stripped.get_node(^"Sprite").free()
	add_child_autofree(stripped)
	await wait_process_frames(2)
	assert_null(stripped.look, "nothing to draw")
	assert_true(stripped.alive)
