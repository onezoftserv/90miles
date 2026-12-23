extends GutTest
## art-bestiario ("Every creature is drawn from frames", "El Tigre has its own frames", "Sleep and
## stir are drawn from frames"): the seven creatures that were drawn from rectangles (the hutía, the
## stray dog, the fisherman's tied dog, the gull colony, the moray, the man o' war and the picúas)
## and El Tigre have their own frames and art entries; every brain state picks its own animation; a
## sleeping creature plays `sleep` and a creature without a brain plays its stir step; a creature
## that still has only a `drawn_shape` is drawn from it; and with exactly 1 player, offline, the
## hutía, the dog and the colony on a beach are drawn by their looks and never by the mood's shapes.

const REDRAWN: Array[StringName] = [&"hutia", &"stray_dog", &"fisherman_dog", &"gull_colony", &"morena", &"aguaviva", &"picua", &"el_tigre"]
const FRAME_S: float = 1.0 / 60.0
## PassiveFlee's, HiddenAmbush's and DriftTrap's states, and the stray dog's.
const COWER: int = 2
const RISE: int = 1
const SINK: int = 2
const REST: int = 1
const HUNGRY: int = 3

var rig: CreatureRig


func before_each() -> void:
	rig = CreatureRig.make(self)


func after_each() -> void:
	NetManager.leave()


func _data(id: StringName) -> CreatureData:
	return GameState.content.get_entry(&"creatures", id) as CreatureData


func _names(id: StringName) -> PackedStringArray:
	return _data(id).sprite_frames.get_animation_names()


func _look(creature: Node) -> CreatureLook:
	return creature.get_node(^"Look") as CreatureLook


func _sprite(creature: Node) -> AnimatedSprite2D:
	return creature.get_node(^"Look/Sprite") as AnimatedSprite2D


func _mood(creature: Node) -> CreatureMood:
	return creature.get_node(^"Mood") as CreatureMood


# What `creature` is drawn as after a frame: its sprite's animation, or "" when it shows none.
func _drawn(creature: Creature) -> StringName:
	_look(creature).step(FRAME_S)
	var sprite := _sprite(creature)
	return sprite.animation if sprite.visible else &""


# What it plays `seconds` later.
func _drawn_after(creature: Creature, seconds: float) -> StringName:
	var last: StringName = &""
	for frame: int in ceili(seconds * 60.0):
		last = _drawn(creature)
	return last


func test_every_creature_that_was_drawn_from_shapes_has_frames_and_an_entry() -> void:
	var art := load(CreatureArt.STANDARD_PATH) as CreatureArt
	for id: StringName in REDRAWN:
		var data := _data(id)
		assert_not_null(data.sprite_frames, "%s has frames" % id)
		assert_eq(CreatureArt.frames_problems(data), PackedStringArray(), "%s has an idle" % id)
		assert_true(art.entries.has(id), "%s has its own art entry" % id)
	for id: StringName in GameState.content.list_ids(&"creatures"):
		var data := _data(id)
		if not data.drawn_shape.is_empty():
			assert_not_null(data.sprite_frames, "%s keeps its drawn shape only as a fallback" % id)


func test_el_tigre_has_its_own_frames_not_the_reef_sharks() -> void:
	var tigre := _data(&"el_tigre")
	assert_ne(tigre.sprite_frames.resource_path, _data(&"reef_shark").sprite_frames.resource_path)
	for name: String in ["idle", "idle_up", "idle_down", "move_side", "move_up", "move_down", "strike"]:
		assert_true(tigre.sprite_frames.has_animation(name), "El Tigre has %s" % name)
	assert_false(tigre.sprite_frames.get_animation_loop(&"strike"), "the strike plays once")
	var shark_frame: Texture2D = _data(&"reef_shark").sprite_frames.get_frame_texture(&"idle", 0)
	var tigre_frame: Texture2D = tigre.sprite_frames.get_frame_texture(&"idle", 0)
	assert_gt(tigre_frame.get_size().x, shark_frame.get_size().x, "a four-metre shark is drawn bigger")
	var entry := (load(CreatureArt.STANDARD_PATH) as CreatureArt).entry(&"el_tigre")
	assert_true(entry.water_line, "it is drawn at the water line")
	assert_false(entry.has_shadow)
	assert_eq(entry.one_shots.get(&"retreat", &""), &"strike", "it bites as it turns away, like the reef shark")


func test_each_state_picks_its_own_frames() -> void:
	var right := Vector2.RIGHT
	assert_eq(CreatureAnim.pick(_names(&"hutia"), &"cower", right, false), &"cower")
	assert_eq(CreatureAnim.pick(_names(&"hutia"), &"flee", right, true), &"move", "a fleeing hutía runs")
	assert_eq(CreatureAnim.pick(_names(&"stray_dog"), &"bark", right, false), &"bark")
	assert_eq(CreatureAnim.pick(_names(&"stray_dog"), &"hungry", right, false), &"hungry")
	assert_eq(CreatureAnim.pick(_names(&"stray_dog"), &"follow", right, true), &"move")
	assert_eq(CreatureAnim.pick(_names(&"morena"), &"hidden", right, false), &"hidden")
	assert_eq(CreatureAnim.pick(_names(&"morena"), &"rise", right, false), &"rise")
	assert_eq(CreatureAnim.pick(_names(&"morena"), &"sink", right, false), &"sink")
	assert_eq(CreatureAnim.pick(_names(&"aguaviva"), &"rest", right, false), &"rest")
	assert_eq(CreatureAnim.pick(_names(&"aguaviva"), &"drift", right, true), &"idle", "a drifting float bobs")
	assert_eq(CreatureAnim.pick(_names(&"picua"), &"dart", right, true), &"dart")
	assert_eq(CreatureAnim.pick(_names(&"picua"), &"mill", right, true), &"move")
	assert_eq(CreatureAnim.pick(_names(&"el_tigre"), &"circle", Vector2.UP, true), &"move_up")
	assert_eq(CreatureAnim.pick(_names(&"el_tigre"), &"patrol", Vector2.UP, false), &"idle_up")
	for id: StringName in [&"morena", &"el_tigre"]:
		var frames: SpriteFrames = _data(id).sprite_frames
		for name: String in frames.get_animation_names():
			assert_lte(frames.get_animation_speed(name), 12.0, "%s %s within the frame budget" % [id, name])


func test_a_sleeping_creature_plays_sleep_and_one_without_a_brain_its_stir_step() -> void:
	var hutia := rig.creature(&"hutia", Vector2i(2, 4))
	assert_eq(_drawn(hutia), &"idle")
	hutia.asleep = true
	assert_eq(_drawn(hutia), &"idle", "los-bichos-vivos: it lies down first")
	assert_eq(_drawn_after(hutia, 0.4), &"sleep", "a sleeping hutía curls up")
	hutia.asleep = false
	hutia.state_id = COWER
	assert_eq(_drawn(hutia), &"cower")
	var colony := rig.creature(&"gull_colony", Vector2i(3, 10))
	assert_null(colony.brain, "the colony is stirred, not driven by a brain")
	var steps: Array[StringName] = [&"idle", &"rustle", &"alert", &"swarm"]
	for level: int in [0, 1, 2, 3]:
		colony.stir_level = level
		assert_eq(_drawn(colony), steps[level], "stir step %d" % level)
	var tied := rig.creature(&"fisherman_dog", Vector2i(3, 16))
	tied.stir_level = Stir.Level.SWARM
	assert_eq(_drawn(tied), &"swarm", "the tied dog barks at the end of its rope")
	tied.asleep = true
	assert_ne(_drawn(tied), &"swarm", "asleep wins over the stir step")
	assert_eq(_drawn_after(tied, 0.4), &"sleep")
	var dog := rig.creature(&"stray_dog", Vector2i(2, 20))
	dog.stir_level = Stir.Level.ALERT
	dog.state_id = HUNGRY
	assert_eq(_drawn(dog), &"hungry", "a creature with a brain plays its state, whatever its stir")


func test_the_water_creatures_play_their_states_at_the_water_line() -> void:
	var morena := rig.creature(&"morena", Vector2i(10, 4))
	assert_eq(_drawn(morena), &"hidden")
	morena.state_id = RISE
	assert_eq(_drawn(morena), &"rise")
	assert_not_null(_sprite(morena).material, "the moray is cut at the water line")
	morena.state_id = SINK
	assert_eq(_drawn(morena), &"sink")
	var float_look := rig.creature(&"aguaviva", Vector2i(12, 8))
	float_look.state_id = REST
	assert_eq(_drawn(float_look), &"rest")
	assert_false((float_look.get_node(^"Look/Shadow") as DropShadow).visible, "nothing on the water casts a shadow")


func test_a_creature_with_only_a_drawn_shape_is_still_drawn_from_it() -> void:
	var bare := _data(&"gull_colony").duplicate() as CreatureData
	bare.sprite_frames = null
	var colony := rig.creature(&"gull_colony", Vector2i(2, 6), bare)
	assert_eq(_drawn(colony), &"", "no frames: the look shows nothing")
	_mood(colony).step(0.1)
	assert_eq(_mood(colony).shape, &"gull_colony", "and the mood draws its shape")


func test_solo_offline_the_beach_creatures_are_drawn_by_their_looks() -> void:
	NetManager.start_solo()
	assert_false(NetManager.is_online(), "one player, offline: no host, no port, no second peer")
	assert_eq(multiplayer.get_peers().size(), 0)
	for id: StringName in [&"hutia", &"stray_dog", &"gull_colony", &"fisherman_dog"]:
		var made := rig.creature(id, Vector2i(2, 2 + REDRAWN.find(id) * 3))
		assert_eq(_drawn(made), &"idle", "%s stands drawn from its frames" % id)
		_mood(made).step(0.1)
		assert_eq(_mood(made).shape, &"", "%s is not drawn from rectangles any more" % id)
