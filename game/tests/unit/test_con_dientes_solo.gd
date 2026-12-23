extends GutTest
## con-dientes (art-pass "Animals have a picture for their moments", "A dive has its four pictures") with
## exactly 1 player, offline: the animals named have their own warning, bite and death, a few pictures each; a rat
## shows its own to the player it bites; a feral dog springs once and bites once; a shark's jaws are on the swimmer; a killed dog is thrown and then lies; a pelican's head goes under in water
## and never into the sand; a hidden crocodile blinks; and nobody is hurt or moved by a picture.

const ISLAND_SCENE: PackedScene = preload("res://scenes/levels/sandbar_island.tscn")
const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
const FRAME: float = 1.0 / 60.0
const WARN: Array[StringName] = [&"perro_jibaro", &"rata", &"iguana"]
const BITE: Array[StringName] = [&"perro_jibaro", &"rata", &"iguana", &"morena", &"serpiente", &"boa"]
const DIE: Array[StringName] = [
	&"perro_jibaro", &"stray_dog", &"rata", &"hutia", &"iguana", &"morena", &"serpiente", &"boa", &"reef_shark",
	&"tiburon_toro", &"cornuda", &"el_tigre", &"cocodrilo", &"el_viejo", &"pelican", &"rabihorcado",
]
const DIVE: Array[StringName] = [&"pelican", &"rabihorcado"]

var rig: CreatureRig


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
	WeatherManager.stop()
	NetManager.leave()


func _frames(id: StringName) -> SpriteFrames:
	return (GameState.content.get_entry(&"creatures", id) as CreatureData).sprite_frames


func _look(creature: Creature) -> CreatureLook:
	var look := creature.get_node(^"Look") as CreatureLook
	look.set_process(false)
	return look


func _state(creature: Creature, state: StringName) -> void:
	creature.state_id = creature.brain.names().find(state)
	assert_gte(creature.state_id, 0, "%s has %s" % [creature.data.id, state])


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


# A creature of the session at `at`, its brain and its own drawing off.
func _put(session: CoopSession, id: StringName, at: Vector2) -> Creature:
	var creature := session.spawn_creature(GameState.content.get_entry(&"creatures", id) as CreatureData, at)
	creature.set_physics_process(false)
	creature.world = CreatureWorld.new()
	creature.world.record = session.run_record
	_look(creature).step(FRAME)
	return creature


func test_every_animal_named_has_its_pictures() -> void:
	for row: Array in [[&"windup", WARN], [&"bite", BITE], [&"die", DIE], [&"dive", DIVE]]:
		var animation: StringName = row[0]
		for id: StringName in row[1]:
			var frames := _frames(id)
			assert_true(frames.has_animation(animation), "%s: %s" % [id, animation])
			if not frames.has_animation(animation):
				continue
			assert_between(frames.get_frame_count(animation), 2, 4, "%s: %s" % [id, animation])
			assert_false(frames.get_animation_loop(animation), "%s: %s goes by the moment, not round" % [id, animation])
			var seen: Array[Texture2D] = []
			for index: int in frames.get_frame_count(animation):
				var picture: Texture2D = frames.get_frame_texture(animation, index)
				assert_does_not_have(seen, picture, "%s: %s shows each once" % [id, animation])
				seen.append(picture)


func test_solo_a_rat_warns_and_bites_in_its_own_pictures() -> void:
	rig = CreatureRig.make(self)
	var body := rig.player(Vector2i(4, 10))
	var rat := rig.creature(&"rata", Vector2i(3, 10))
	var look := _look(rat)
	look.step(FRAME)
	var stood: Vector2 = rat.position
	var warned: Array[int] = []
	for windup: float in [0.2, 0.8]:
		rat.windup = windup
		look.step(FRAME)
		assert_eq(look.sprite.animation, &"windup", "its back goes up")
		warned.append(look.sprite.frame)
	assert_eq(warned, [0, 1] as Array[int], "with the warning")
	rat.windup = 0.0
	var bitten: Array[int] = []
	for frame: int in 12:
		look.step(FRAME)
		if look.sprite.animation == &"bite" and not bitten.has(look.sprite.frame):
			bitten.append(look.sprite.frame)
	assert_eq(bitten, [0, 1] as Array[int], "jaws open on the way out, shut on the way back")
	for frame: int in 20:
		look.step(FRAME)
	assert_ne(look.sprite.animation, &"bite", "and it is over")
	assert_eq(rat.position, stood, "it was never where it was drawn")
	assert_eq(body.meters.health, 100.0, "a picture hurts nobody")


func test_solo_a_feral_dog_springs_once_and_bites_where_its_run_ends() -> void:
	rig = CreatureRig.make(self)
	rig.player(Vector2i(6, 10))
	var dog := rig.creature(&"perro_jibaro", Vector2i(3, 10))
	var look := _look(dog)
	_state(dog, &"SET")
	look.step(FRAME)
	watch_signals(look)
	for windup: float in [0.2, 0.9]:
		dog.windup = windup
		look.step(FRAME)
		assert_eq(look.sprite.animation, &"windup", "it crouches")
	# It lets go: a run-in with its jaws open, and nothing bitten yet.
	dog.windup = 0.0
	_state(dog, &"DART")
	for frame: int in 20:
		dog.position.x += 1.5
		look.step(FRAME)
		assert_eq(look.sprite.animation, &"dart", "one leap all the way")
	assert_signal_emit_count(look, "snapped", 0)
	_state(dog, &"BACK")
	var bitten: Array[int] = []
	for frame: int in 30:
		look.step(FRAME)
		if look.sprite.animation == &"bite" and not bitten.has(look.sprite.frame):
			bitten.append(look.sprite.frame)
	assert_eq(bitten, [0, 1, 2] as Array[int], "it opens, shuts and lands")
	assert_signal_emit_count(look, "snapped", 1)
	# Sent back by a blow as it circles, it bites nobody.
	_state(dog, &"STALK")
	look.step(FRAME)
	dog.hit_serial += 1
	_state(dog, &"BACK")
	for frame: int in 30:
		look.step(FRAME)
		assert_ne(look.sprite.animation, &"bite", "a blow is no bite")
	assert_signal_emit_count(look, "snapped", 1)
	# The last bite of its charge sends it straight home, and is seen as the others are.
	for state: StringName in [&"DART", &"HOME"]:
		_state(dog, state)
		look.step(FRAME)
	assert_signal_emit_count(look, "snapped", 2)
	for frame: int in 30:
		look.step(FRAME)
	for state: StringName in [&"STALK", &"HOME"]:
		_state(dog, state)
		look.step(FRAME)
	assert_signal_emit_count(look, "snapped", 2, "one that gives up bites nobody on its way home")


func test_solo_a_barracuda_bites_with_its_jaws_open_and_on_the_side_of_the_one_it_bites() -> void:
	rig = CreatureRig.make(self)
	rig.player(Vector2i(8, 10))
	var fish := rig.creature(&"picua", Vector2i(9, 10))
	var look := _look(fish)
	fish.facing = Vector2.LEFT
	_state(fish, &"DART")
	for frame: int in 6:
		look.step(FRAME)
	_state(fish, &"BACK")
	fish.facing = Vector2.RIGHT
	watch_signals(look)
	var bitten: Array[int] = []
	for frame: int in 30:
		look.step(FRAME)
		if look.sprite.animation == &"bite":
			assert_true(look.sprite.flip_h, "to the swimmer, though it already turns to go")
			if not bitten.has(look.sprite.frame):
				bitten.append(look.sprite.frame)
	assert_eq(bitten, [0, 1] as Array[int], "open, then shut")
	assert_eq(_frames(&"picua").get_frame_texture(&"bite", 0), _frames(&"picua").get_frame_texture(&"dart", 0), "the open jaws of its dart")
	assert_signal_emit_count(look, "snapped", 1)
	assert_false(look.sprite.flip_h, "and off it goes")


func test_solo_el_viejo_never_freezes_while_it_waits_for_you() -> void:
	rig = CreatureRig.make(self)
	rig.player(Vector2i(5, 10))
	var old := rig.creature(&"el_viejo", Vector2i(8, 10))
	var look := _look(old)
	_state(old, &"HUNT")
	look.step(FRAME)
	look.sprite.play(&"hunt")
	for frame: int in 30:
		look.step(FRAME)
	assert_eq(look.sprite.animation, &"hunt")
	assert_gt(look.sprite.speed_scale, 0.0, "its tail goes on, though it stays off the shore")


func test_solo_a_shark_bites_the_one_it_strikes_and_not_the_open_sea() -> void:
	for id: StringName in [&"reef_shark", &"tiburon_toro", &"el_tigre"]:
		rig = CreatureRig.make(self)
		var body := rig.player(Vector2i(6, 10))
		body.terrain = rig.terrain
		var shark := rig.creature(id, Vector2i(8, 10))
		var look := _look(shark)
		var nose: float = FishSize.of(shark.data, look.art.entry(id)).nose_px
		_state(shark, &"CIRCLE")
		shark.facing = Vector2.UP
		shark.windup = 0.95
		look.step(FRAME)
		watch_signals(look)
		# As the host does it: the lunge, the bite and the turn away, all in one moment.
		shark.position = body.position + Vector2(16.0, 0.0)
		shark.facing = Vector2.RIGHT
		shark.windup = 0.0
		_state(shark, &"RETREAT")
		var struck: int = 0
		for frame: int in 60:
			shark.position.x += 0.8
			look.step(FRAME)
			if look.swim.act != HunterSwim.Act.BITING:
				break
			struck += 1
			assert_eq(look.sprite.animation, &"strike", String(id))
			assert_true(look.sprite.flip_h, "%s: its jaws are turned to the one it bites" % id)
			assert_almost_eq(shark.position.x + look.position.x - nose - HunterSwim.PREY_PX, body.position.x, 1.0, "%s: and beside their head, though its body leaves" % id)
		assert_between(struck, 20, 32, "%s: for as long as the picture lasts" % id)
		assert_signal_emit_count(look, "snapped", 1)
		for frame: int in 40:
			look.step(FRAME)
		assert_eq(look.position.x, 0.0, "%s: then it is drawn where it is" % id)
		assert_false(look.sprite.flip_h, "%s: swimming off" % id)
		assert_eq(body.meters.health, 100.0, "a picture hurts nobody")


# lo-esquivaste: for a friend from another house the strike is seen first and the harm comes after their line.
func test_a_shark_that_waits_for_a_friends_line_bites_once_and_at_once() -> void:
	rig = CreatureRig.make(self)
	var body := rig.player(Vector2i(6, 10))
	body.movement_state = MovementStep.Move.SWIM
	for id: StringName in [&"reef_shark", &"tiburon_toro", &"el_tigre"]:
		var shark := rig.creature(id, Vector2i(8, 10))
		var look := _look(shark)
		var tell := shark.get_node(^"Tell") as CreatureTell
		_state(shark, &"CIRCLE")
		shark.windup = 0.9
		look.step(FRAME)
		watch_signals(look)
		shark.position = body.position + Vector2(16.0, 0.0)
		shark.facing = Vector2.RIGHT
		shark.windup = 1.0
		_state(shark, &"STRIKE")
		look.step(FRAME)
		tell.step(FRAME)
		assert_eq(tell.windup_shown, 0.0, "%s: its warning is over" % id)
		assert_eq(look.sprite.animation, &"strike", "%s: and its jaws are out" % id)
		assert_signal_emit_count(look, "snapped", 1)
		for frame: int in 12:
			look.step(FRAME)
		shark.windup = 0.0
		_state(shark, &"RETREAT")
		for frame: int in 40:
			look.step(FRAME)
		assert_signal_emit_count(look, "snapped", 1, "%s: one bite, whenever its harm falls" % id)
		assert_ne(look.sprite.animation, &"strike")


func test_solo_a_boss_is_drawn_at_its_own_size() -> void:
	var session := await _session()
	for id: StringName in [&"el_tigre", &"el_viejo"]:
		var boss := _put(session, id, session.body(CoopSession.HOST_ID).position + Vector2(40.0, 0.0))
		assert_not_null(boss.get_node_or_null(NodePath(BossBar.NODE_NAME)) if id == &"el_tigre" else boss, "%s has its bar" % id)
		await wait_process_frames(1)
		assert_eq(_look(boss).get_global_transform().get_scale(), Vector2.ONE, "%s: one pixel of its sheet is one of the screen's" % id)
		boss.queue_free()


func test_solo_a_killed_dog_is_thrown_and_then_lies() -> void:
	var session := await _session()
	var body := session.body(CoopSession.HOST_ID)
	var dog := _put(session, &"perro_jibaro", body.position + Vector2(18.0, 0.0))
	assert_true(dog.struck(500.0, body))
	var frames := _frames(&"perro_jibaro")
	var fallen: FallenLook = null
	for node: Node in session.entities.get_children():
		if node is FallenLook:
			fallen = node as FallenLook
	assert_not_null(fallen)
	if fallen == null:
		return
	fallen.set_process(false)
	var sprite := fallen.get_node(^"Body") as Sprite2D
	fallen.step(FRAME)
	assert_eq(sprite.texture, frames.get_frame_texture(&"die", 0), "thrown by the blow")
	for frame: int in 20:
		fallen.step(FRAME)
	assert_eq(sprite.texture, frames.get_frame_texture(&"die", 1), "then on its side")
	assert_false(sprite.flip_v, "and not turned over")


func test_solo_a_pelican_wets_its_head_and_never_buries_it() -> void:
	var session := await _session()
	var body := session.body(CoopSession.HOST_ID)
	var wet := Vector2.INF
	for x: int in range(0, 60):
		for y: int in range(0, 40):
			if wet == Vector2.INF and session.terrain.terrain_at(Vector2i(x, y)) == DataEnums.Terrain.DEEP:
				wet = (Vector2(x, y) + Vector2(0.5, 0.5)) * IslandLayout.TILE
	assert_ne(wet, Vector2.INF)
	for over: Array in [[wet, [0, 1, 2, 3]], [body.position + Vector2(24.0, 0.0), [0, 1, 3]]]:
		var bird := _put(session, &"pelican", over[0])
		var look := _look(bird)
		_state(bird, &"WATCH")
		for frame: int in 60:
			look.step(FRAME)
		_state(bird, &"DIVE")
		var shown: Array = []
		for frame: int in 50:
			look.step(FRAME)
			if look.sprite.animation == &"dive" and (shown.is_empty() or shown.back() != look.sprite.frame):
				shown.append(look.sprite.frame)
		assert_eq(shown, over[1], "over the water" if over[0] == wet else "over the sand")
		bird.queue_free()


func test_a_hidden_crocodile_blinks() -> void:
	for row: Array in [[&"cocodrilo", &"hidden"], [&"el_viejo", &"guard"]]:
		var frames := _frames(row[0])
		var open: Texture2D = frames.get_frame_texture(row[1], 0)
		var count: int = frames.get_frame_count(row[1])
		assert_true(frames.get_animation_loop(row[1]))
		var shut: int = 0
		for index: int in count:
			if frames.get_frame_texture(row[1], index) != open and frames.get_frame_texture(row[1], index) == frames.get_frame_texture(row[1], count - 1):
				shut += 1
		assert_eq(shut, 1, "%s: once a round" % row[0])
		assert_almost_eq(float(count) / frames.get_animation_speed(row[1]), 2.7, 0.4, "%s: every three seconds or so" % row[0])
