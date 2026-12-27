extends GutTest
## los-bichos-vivos (art-pass "Animals move like animals") with exactly 1 player, offline: a crab's own claws give the
## warning and its pinch reaches the player as the damage lands; an ambusher holds its jaws open through
## its bite and is a hiding place after it; a fright holds the body for a hop; a blow pushes it; a killed animal is
## seen to fall and leaves nothing; and the animal itself is never where a beat drew it.

const ISLAND_SCENE: PackedScene = preload("res://scenes/levels/sandbar_island.tscn")
const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
const FRAME: float = 1.0 / 60.0

var rig: CreatureRig


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	rig = CreatureRig.make(self)


func after_each() -> void:
	HurtCues.reduce_flashes = false
	WeatherManager.stop()
	NetManager.leave()


func _look(creature: Creature) -> CreatureLook:
	var look := creature.get_node(^"Look") as CreatureLook
	look.set_process(false)
	return look


func _state(creature: Creature, state: StringName) -> void:
	creature.state_id = creature.brain.names().find(state)


func _session() -> CoopSession:
	var island := ISLAND_SCENE.instantiate() as SandbarIsland
	add_child_autofree(island)
	var session := SESSION_SCENE.instantiate() as CoopSession
	session.terrain = island.terrain
	session.spawn_points = island.spawn_points(true)
	add_child_autofree(session)
	island.with_creatures = false
	island.furnish(session)
	session.start()
	await wait_process_frames(1)
	return session


func _fallen(session: CoopSession) -> Array[FallenLook]:
	var out: Array[FallenLook] = []
	for node: Node in session.entities.get_children():
		if node is FallenLook and not node.is_queued_for_deletion():
			out.append(node as FallenLook)
	return out


# A creature of the session beside its one player, its brain and its own drawing off.
func _beside(session: CoopSession, id: StringName, off: Vector2 = Vector2(18.0, 0.0)) -> Creature:
	var data := GameState.content.get_entry(&"creatures", id) as CreatureData
	var made := session.spawn_creature(data, session.to_local(session.body(CoopSession.HOST_ID).global_position) + off)
	made.set_physics_process(false)
	made.world = CreatureWorld.new()
	made.world.record = session.run_record
	_look(made).step(FRAME)
	return made


# --- the warning and the bite ---------------------------------------------------------------------

func test_a_crab_raises_its_own_claws_and_its_pinch_reaches_the_player_as_it_lands() -> void:
	rig.world.phase = DataEnums.DayPhase.NIGHT
	var body := rig.player(Vector2i(4, 15))
	var crab := rig.creature(&"land_crab", Vector2i(4, 14))
	var look := _look(crab)
	var tell := crab.get_node(^"Tell") as CreatureTell
	watch_signals(look)
	var pictures: Array[int] = []
	var bitten_at: int = -1
	var reached: float = 0.0
	for tick: int in 30:
		rig.run(CreatureRig.STEP_S)
		var at: Vector2 = crab.position
		for frame: int in 6:
			look.step(FRAME)
			tell.step(FRAME)
			assert_false(tell.marked, "nothing floats over it: its claws say it")
			if look.sprite.animation == CreaturePace.WINDUP and not pictures.has(look.sprite.frame):
				pictures.append(look.sprite.frame)
			if look.sprite.animation == CreaturePace.BITE:
				reached = maxf(reached, look.position.dot((body.position - at).normalized()))
		assert_eq(crab.position, at, "drawing never moves the crab")
		if bitten_at < 0 and body.meters.health < 100.0:
			bitten_at = tick
			assert_eq(look.sprite.animation, CreaturePace.BITE, "it snaps on the tick the damage lands")
			break
	assert_eq(pictures, [0, 1, 2] as Array[int], "low, claws up, claws wide")
	assert_gt(bitten_at, 0)
	assert_signal_emit_count(look, "snapped", 1)
	assert_gte(reached, 3.0, "it goes to the player, not to one side")
	for frame: int in 20:
		look.step(FRAME)
	assert_eq(look.position, Vector2.ZERO, "and is back on its place in a third of a second")


func test_an_ambusher_holds_its_jaws_open_through_the_bite_then_is_a_hiding_place() -> void:
	var body := rig.player(Vector2i(4, 10))
	var eel := rig.creature(&"morena", Vector2i(3, 10))
	eel.facing = Vector2.RIGHT
	var look := _look(eel)
	_state(eel, &"HIDDEN")
	look.step(FRAME)
	_state(eel, &"RISE")
	var seen: Array[int] = []
	for windup: float in [0.1, 0.5, 0.9]:
		eel.windup = windup
		look.step(FRAME)
		assert_eq(look.sprite.animation, &"rise")
		seen.append(look.sprite.frame)
	assert_eq(seen, [0, 1, 2] as Array[int], "its head comes out with the warning, never by a clock")
	eel.windup = 0.0
	_state(eel, &"SINK")
	look.step(FRAME)
	look.step(FRAME * 3.0)
	assert_eq(look.sprite.animation, &"bite", "it bites with its own picture, jaws wide")
	assert_eq(look.sprite.frame, 0)
	assert_gte(look.position.x, 4.0, "and they are on the player")
	watch_signals(look)
	for frame: int in 60:
		look.step(FRAME)
	assert_eq(look.sprite.animation, &"hidden", "a second later no head is left frozen on the water")
	assert_lt(look.sprite.self_modulate.a, 1.0, "spent: its bubbles are pale")
	assert_signal_emit_count(look, "submerged", 1)
	_state(eel, &"HIDDEN")
	look.step(FRAME)
	assert_eq(look.sprite.self_modulate, Color.WHITE, "ready again")
	assert_eq(body.meters.health, 100.0)


func test_a_crocodile_opens_its_jaws_widest_as_it_bites() -> void:
	rig.player(Vector2i(4, 10))
	var croc := rig.creature(&"cocodrilo", Vector2i(3, 10))
	croc.facing = Vector2.RIGHT
	var look := _look(croc)
	_state(croc, &"RISE")
	croc.windup = 0.9
	look.step(FRAME)
	croc.windup = 0.0
	_state(croc, &"SINK")
	for frame: int in 6:
		look.step(FRAME)
		assert_eq(look.sprite.animation, &"sink")
		assert_eq(look.sprite.frame, 0, "the widest picture is what follows its warning, held while it bites")
	assert_gt(look.position.x, 3.0)
	for frame: int in 30:
		look.step(FRAME)
	assert_eq(look.position, Vector2.ZERO)


func test_a_warning_points_at_the_one_it_will_bite_and_not_at_whoever_is_nearest() -> void:
	var near := rig.player(Vector2i(2, 10))
	rig.player(Vector2i(5, 10))
	var iguana := rig.creature(&"iguana", Vector2i(3, 10))
	var look := _look(iguana)
	look.step(FRAME)
	iguana.facing = Vector2.RIGHT
	iguana.windup = 0.9
	look.step(FRAME)
	assert_eq(look.motion.heading, Vector2.RIGHT, "its brain turned it to the one it goes for")
	# bicho-que-se-ve-venir: a rat turns to the ankle it wants too.
	var rat := rig.creature(&"rata", Vector2i(3, 10))
	var low := _look(rat)
	rat.facing = Vector2.RIGHT
	rat.windup = 0.9
	low.step(FRAME)
	assert_eq(low.motion.heading, Vector2.RIGHT)
	# Whoever has no way to point has the nearest, who has to be one that can be bitten.
	assert_eq(low.motion.toward(rat), Vector2.LEFT)
	near.captive = true
	assert_eq(low.motion.toward(rat), Vector2.RIGHT, "nobody bites one the coast guard has")
	near.captive = false
	near.meters.dead = true
	assert_eq(low.motion.toward(rat), Vector2.RIGHT, "nor one who is gone")


func test_a_warning_a_body_cannot_say_alone_has_a_small_mark_yellow_then_red() -> void:
	var rat := rig.creature(&"rata", Vector2i(3, 10))
	var tell := rat.get_node(^"Tell") as CreatureTell
	_look(rat).step(FRAME)
	tell.step(FRAME)
	assert_true(tell.by_body)
	assert_false(tell.marked)
	rat.windup = 0.1
	tell.step(FRAME)
	assert_true(tell.marked, "from the start of the windup")
	var bird := rig.creature(&"pelican", Vector2i(3, 12))
	var over := bird.get_node(^"Tell") as CreatureTell
	_state(bird, &"WATCH")
	bird.windup = 0.8
	_look(bird).step(FRAME)
	over.step(FRAME)
	assert_false(over.fin, "no fin in the air")
	assert_true(over.marked)
	var lift_px: float = _look(bird).art.entry(&"pelican").air_lift_px
	assert_eq(over.position.y, CreatureTell.SORT_PX - lift_px, "over the bird, not over its shadow")


# --- frights, blows, sleep ------------------------------------------------------------------------

func test_a_fright_holds_the_body_for_a_hop_and_then_it_catches_up() -> void:
	var hutia := rig.creature(&"hutia", Vector2i(3, 10))
	var look := _look(hutia)
	look.step(FRAME)
	var stood: Vector2 = hutia.position
	watch_signals(look)
	_state(hutia, &"FLEE")
	hutia.facing = Vector2.RIGHT
	var top: float = 0.0
	for frame: int in 7:
		hutia.position.x += 80.0 * FRAME
		look.step(FRAME)
		top = maxf(top, look.motion.height_px)
		assert_almost_eq(hutia.position.x + look.position.x, stood.x, 2.0, "still where it took fright")
	assert_eq(top, 2.0, "with a hop")
	assert_signal_emit_count(look, "startled", 1)
	for frame: int in 12:
		hutia.position.x += 80.0 * FRAME
		look.step(FRAME)
	assert_eq(look.position, Vector2.ZERO, "and with its body again in a quarter of a second")


func test_a_run_that_stops_skids_once() -> void:
	var dog := rig.creature(&"stray_dog", Vector2i(2, 10))
	var look := _look(dog)
	watch_signals(look)
	for frame: int in 40:
		dog.position.x += 72.0 * FRAME
		look.step(FRAME)
	assert_signal_not_emitted(look, "skidded")
	for frame: int in 20:
		look.step(FRAME)
	assert_signal_emit_count(look, "skidded", 1)
	assert_eq(look.sprite.material, null, "standing at its height again")


func test_a_sleeper_goes_down_standing_and_gets_up_from_the_ground() -> void:
	var dog := rig.creature(&"stray_dog", Vector2i(2, 10))
	var look := _look(dog)
	look.step(FRAME)
	var rest: float = look.sprite.position.y
	dog.asleep = true
	look.step(FRAME)
	assert_eq(look.sprite.animation, &"idle", "not asleep in one frame")
	assert_gt(look.sprite.position.y, rest)
	for frame: int in 40:
		look.step(FRAME)
	assert_eq(look.sprite.animation, &"sleep")
	assert_eq(look.sprite.position.y, rest)
	dog.asleep = false
	look.step(FRAME)
	assert_eq(look.sprite.position.y, rest + 3.0, "it gets up from its belly")
	for frame: int in 40:
		look.step(FRAME)
	assert_eq(look.sprite.position.y, rest)
	# A drugged shark has no picture of lying down, so it has nothing to go down to.
	var shark := rig.creature(&"reef_shark", Vector2i(8, 10))
	var swims := _look(shark)
	swims.step(FRAME)
	for asleep: bool in [true, false]:
		shark.asleep = asleep
		for frame: int in 40:
			swims.step(FRAME)
			assert_eq(swims.motion.low_px, 0.0)


# --- death ----------------------------------------------------------------------------------------

func test_solo_a_killed_animal_falls_away_from_the_blow_lies_and_leaves_nothing() -> void:
	var session := await _session()
	var body := session.body(CoopSession.HOST_ID)
	var hutia := _beside(session, &"hutia")
	var at: Vector2 = hutia.position
	assert_true(hutia.struck(500.0, body))
	var fallen: Array[FallenLook] = _fallen(session)
	assert_eq(fallen.size(), 1, "one picture of it is left")
	assert_false(_look(hutia).visible, "and only one is drawn")
	var left := fallen[0]
	left.set_process(false)
	assert_eq(left.get_groups().filter(func(group: StringName) -> bool: return not String(group).begins_with("_")), [], "nothing the simulation looks for")
	watch_signals(left)
	var sprite := left.get_node(^"Body") as Sprite2D
	left.step(FRAME)
	assert_gt(sprite.self_modulate.r, 1.0, "white for an instant")
	for frame: int in 14:
		left.step(FRAME)
	assert_signal_emit_count(left, "fell", 1)
	var frames: SpriteFrames = hutia.data.sprite_frames
	assert_eq(sprite.texture, frames.get_frame_texture(&"die", 1), "it lies on its back")
	assert_false(sprite.flip_v, "in a picture of its own, not one turned over")
	assert_almost_eq(left.position.x, at.x + 5.0, 0.6, "knocked away from the player")
	var steps: Array[int] = []
	var life: float = 0.25
	while life < left.life_s() - 0.01:
		left.step(0.02)
		life += 0.02
		if not steps.has(left.thinned()):
			steps.append(left.thinned())
	assert_eq(steps, [0, 1, 2, 3] as Array[int], "gone in three steps")
	assert_lt(left.life_s(), 1.0)
	left.step(0.1)
	assert_true(left.is_queued_for_deletion())


func test_solo_an_animal_killed_by_a_swing_falls_when_its_stroke_lands() -> void:
	var session := await _session()
	var me := session.body(CoopSession.HOST_ID)
	var crab := _beside(session, &"land_crab")
	crab.health_left = 0.01
	assert_eq(session.attack_for(CoopSession.HOST_ID), Pelea.Outcome.KILLED)
	var found: Array[Node] = me.get_children().filter(func(child: Node) -> bool: return child is SwingArc)
	assert_eq(found.size(), 1)
	assert_eq(_fallen(session).size(), 1, "it is dead on the tick of the press")
	if found.is_empty() or _fallen(session).is_empty():
		return
	var arc := found.back() as SwingArc
	arc.set_process(false)
	var left := _fallen(session)[0]
	left.set_process(false)
	left.step(FRAME)
	assert_eq(left.age_s, 0.0, "and stands as it was while the arm is back")
	arc._process(arc.life_s * 0.5)
	left.step(FRAME)
	assert_gt(left.age_s, 0.0, "it falls as the stroke lands")


func test_solo_the_one_killed_is_the_one_hidden() -> void:
	var session := await _session()
	var near := _beside(session, &"land_crab")
	var far := _beside(session, &"land_crab", Vector2(40.0, 0.0))
	# As a client hears of it: its copies stand where they were, and the one next to the place is another.
	session.draw_kill(near.global_position, "land_crab", String(far.name))
	assert_true(_look(near).visible, "the living one is still there")
	assert_false(_look(far).visible)
	assert_eq(_fallen(session).size(), 1)
	assert_eq(_fallen(session)[0].position.x, far.position.x, "and falls where it was seen")
	session.draw_kill(near.global_position, "land_crab", "NobodyByThatName")
	assert_true(_look(near).visible, "a name already gone takes no neighbour with it")
	assert_eq(_fallen(session).size(), 1)
	session.draw_kill(near.global_position, "land_crab", "../../" + String(near.name))
	assert_true(_look(far).get_parent() == far and _fallen(session).size() <= 2, "a path is no name")


func test_solo_on_dry_ground_nothing_splashes_or_floats() -> void:
	var session := await _session()
	var kinds := func() -> Array[StringName]:
		var out: Array[StringName] = []
		for node: Node in session.entities.get_children():
			if node is BeastFx and not node.is_queued_for_deletion():
				out.append((node as BeastFx).animation)
				node.free()
		return out
	for row: Array in [[&"boa", &"", [&"puff"]], [&"aguaviva", &"BEACHED", [&"puff"]], [&"aguaviva", &"DRIFT", [&"ring"]], [&"morena", &"", [&"splash"]]]:
		var dead := _beside(session, row[0])
		if not (row[1] as StringName).is_empty():
			dead.brain.state = dead.brain.names().find(row[1])
		kinds.call()
		dead.struck(500.0, session.body(CoopSession.HOST_ID))
		var left := _fallen(session)[0]
		left.set_process(false)
		for frame: int in 20:
			left.step(FRAME)
		assert_eq(kinds.call(), row[2], "%s %s" % [row[0], row[1]])
		left.free()


func test_solo_with_fewer_flashes_the_dead_are_never_white() -> void:
	var session := await _session()
	HurtCues.reduce_flashes = true
	var crab := _beside(session, &"land_crab")
	crab.struck(500.0, session.body(CoopSession.HOST_ID))
	var left := _fallen(session)[0]
	left.set_process(false)
	left.step(FRAME)
	assert_eq((left.get_node(^"Body") as Sprite2D).self_modulate, Color.WHITE)
	assert_gt(left.position.x, crab.position.x, "it is still knocked away")


func test_solo_a_boss_goes_down_slowly_and_a_nest_leaves_only_its_puff() -> void:
	var session := await _session()
	var tiger := _beside(session, &"el_tigre")
	tiger.struck(5000.0, session.body(CoopSession.HOST_ID))
	var left := _fallen(session)[0]
	assert_eq(left.death, CreatureArtEntry.Death.BIG)
	assert_eq(left.life_s(), 1.5)
	left.free()
	var puffs: int = 0
	session.draw_kill(session.body(CoopSession.HOST_ID).global_position, "")
	for node: Node in session.get_children():
		var puff := node as DeathPuff
		if puff != null and not puff.quiet:
			puffs += 1
	assert_eq(puffs, 1, "with no animal to fall, the dust is the whole of it")
	assert_eq(_fallen(session).size(), 0)


func test_solo_a_raids_worth_of_dead_is_never_more_than_eight() -> void:
	var session := await _session()
	for index: int in 10:
		var crab := _beside(session, &"raid_crab", Vector2(20.0 + 40.0 * float(index % 5), 40.0 * float(index / 5)))
		crab.struck(500.0, session.body(CoopSession.HOST_ID))
	assert_eq(_fallen(session).size(), 8)
	await wait_seconds(1.3)
	assert_eq(_fallen(session).size(), 0, "and none stays")
