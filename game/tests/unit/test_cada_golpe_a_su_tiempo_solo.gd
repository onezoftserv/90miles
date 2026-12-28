extends GutTest
## cada-golpe-a-su-tiempo with exactly 1 player, offline (no hosting, no port, no second peer): an animal killed by a
## swing is seen as it was until the stroke lands, with what was over it, and any other death is seen at once (art-pass
## "A swing, then its blow", "A death is seen"; ui-shell "A boss's bar arrives"); and what a thief takes beside its nest
## flies all the way there, though the thief is home already (art-pass "A theft is seen"). Looks are stepped by hand.

const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
const FRAME: float = 1.0 / 60.0
const LONG_FRAME: float = 0.2
const ME: int = CoopSession.HOST_ID
const DIE: StringName = &"die"


# How many of the one coconut are drawn, read after everything of each frame is.
class Counted:
	extends Node

	var count: Callable = Callable()
	var seen: Array[int] = []

	func _init() -> void:
		process_priority = 1000

	func _process(_delta: float) -> void:
		seen.append(count.call() as int)


var rig: CreatureRig = null
var session: CoopSession = null
var me: PlayerBody = null


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(120.0)


func after_each() -> void:
	WeatherManager.stop()
	NetManager.leave()
	rig = null
	session = null
	me = null


# A session with its one player on the rig's beach, stepped by the test.
func _start() -> void:
	rig = CreatureRig.make(self)
	session = SESSION_SCENE.instantiate() as CoopSession
	add_child_autofree(session)
	session.start()
	me = session.body(ME)
	me.player_input.enabled = false
	me.auto_advance = false
	me.set_physics_process(false)
	for slot: InventorySlot in me.inventory.slots:
		slot.clear()
	me.global_position = CreatureRig.center(Vector2i(3, 15))
	session.set_physics_process(false)


# A creature of the session `off` the player, its brain and its own drawing off, in `state`.
func _beside(id: StringName, off: Vector2, state: StringName = &"") -> Creature:
	var made := session.spawn_creature(GameState.content.get_entry(&"creatures", id) as CreatureData, session.to_local(me.global_position) + off)
	made.set_physics_process(false)
	made.world = rig.world
	if not state.is_empty():
		made.state_id = made.brain.names().find(state)
		assert_gte(made.state_id, 0, "%s has the state %s" % [id, state])
	for part: NodePath in [^"Look", ^"Tell", ^"Mood", ^"NetOver", ^"BleedDrops"]:
		made.get_node(part).set_process(false)
	_look(made).step(FRAME)
	return made


func _look(creature: Creature) -> CreatureLook:
	return creature.get_node(^"Look") as CreatureLook


# The player's one blow that kills `creature`, and its swing, its clock run by the test.
func _kill(creature: Creature) -> SwingArc:
	creature.health_left = 0.01
	me.meters.energy = SurvivalMeters.MAX_ENERGY
	session.pelea._ready_at.clear()
	assert_eq(session.attack_for(ME), Pelea.Outcome.KILLED, "%s: one blow" % creature.data.id)
	for child: Node in me.get_children():
		if child is SwingArc and not child.is_queued_for_deletion():
			child.set_process(false)
			return child as SwingArc
	return null


func _land(arc: SwingArc) -> void:
	arc._process(arc.blow_in_s() + 0.001)


func _fallen() -> FallenLook:
	for child: Node in session.entities.get_children():
		if child is FallenLook and not child.is_queued_for_deletion():
			child.set_process(false)
			return child as FallenLook
	return null


func _body(fallen: FallenLook) -> Sprite2D:
	return fallen.get_node(^"Body") as Sprite2D


# All that the eye gets of a picture: which it is, turned which way, where, in what colour, and what cuts it.
func _seen(sprite: CanvasItem) -> Array:
	var moving := sprite as AnimatedSprite2D
	var texture: Texture2D = moving.sprite_frames.get_frame_texture(moving.animation, moving.frame) if moving != null else (sprite as Sprite2D).texture
	var skin := sprite.material as ShaderMaterial
	var cut: Array = [skin.shader] if skin != null else []
	for part: StringName in [&"cut_y", &"water_line_y", &"under_water"] as Array[StringName]:
		cut.append(skin.get_shader_parameter(part) if skin != null else null)
	return [texture, sprite.get(&"flip_h"), (sprite as Node2D).global_position, sprite.visible, sprite.modulate, sprite.self_modulate, cut]


# --- the animal ---------------------------------------------------------------------------------------

func test_solo_an_animal_keeps_the_picture_it_had_until_the_blow() -> void:
	_start()
	for row: Array in [
		[&"perro_jibaro", &"DEN"], [&"rata", &"WANDER"], [&"iguana", &""], [&"hutia", &""], [&"land_crab", &"WANDER"],
		[&"morena", &"HIDDEN"], [&"boa", &"HIDDEN"], [&"serpiente", &"HIDDEN"], [&"cocodrilo", &"HIDDEN"], [&"reef_shark", &""], [&"hormigas", &""],
	]:
		var id: StringName = row[0]
		var beast := _beside(id, Vector2(12.0, 0.0), row[1])
		var was: Array = _seen(_look(beast).sprite)
		var frames: SpriteFrames = beast.data.sprite_frames
		var arc := _kill(beast)
		var left := _fallen()
		assert_not_null(left, "%s is dead on the tick of the press" % id)
		if left == null or arc == null:
			return
		for frame: int in 5:
			left.step(FRAME)
			assert_eq(_seen(_body(left)), was, "%s: as it was while the arm is back" % id)
		_land(arc)
		left.step(FRAME)
		if left.death == CreatureArtEntry.Death.PUFF:
			assert_true(left.is_queued_for_deletion(), "%s: it goes in its dust" % id)
		else:
			var body := _body(left)
			assert_true(body.visible)
			assert_gt(body.self_modulate.r, 1.0, "%s: white as the blow lands" % id)
			assert_eq(body.modulate, Color.WHITE)
			assert_not_null(body.material)
			if frames.has_animation(DIE):
				assert_eq(body.texture, frames.get_frame_texture(DIE, 0), "%s: and thrown back" % id)
		arc.free()
		left.free()
		beast.free()


# One that lies down to sleep is cut at the ground, one that rests after its bite is pale, one that warns is flushed.
func test_solo_what_was_low_or_pale_or_flushed_is_so_until_the_blow() -> void:
	_start()
	var asleep := _beside(&"hutia", Vector2(12.0, 0.0))
	asleep.asleep = true
	for frame: int in 30:
		if _look(asleep).motion.low_px <= 0.0:
			_look(asleep).step(FRAME)
	assert_gt(_look(asleep).motion.low_px, 0.0, "on its way down")
	var pale := _beside(&"morena", Vector2(12.0, 0.0), &"RISE")
	pale.state_id = pale.brain.names().find(&"SINK")
	for frame: int in 180:
		_look(pale).step(FRAME)
	assert_lt(_look(pale).sprite.self_modulate.a, 1.0, "at rest in its hole")
	var flushed := _beside(&"rata", Vector2(12.0, 0.0))
	_look(flushed).sprite.modulate = CreatureTell.BLINK_TINT
	var beasts: Array[Creature] = [asleep, pale, flushed]
	for beast: Creature in beasts:
		beast.position += Vector2(200.0, 0.0)
	while not beasts.is_empty():
		var beast: Creature = beasts.pop_back()
		beast.position -= Vector2(200.0, 0.0)
		var was: Array = _seen(_look(beast).sprite)
		var arc := _kill(beast)
		var left := _fallen()
		assert_not_null(left)
		if left == null or arc == null:
			return
		left.step(FRAME)
		assert_eq(_seen(_body(left)), was, "%s" % beast.data.id)
		_land(arc)
		left.step(FRAME)
		assert_eq([_body(left).modulate, _body(left).self_modulate.a], [Color.WHITE, 1.0])
		arc.free()
		left.free()
		beast.free()


func test_solo_what_was_over_it_stays_until_the_blow_and_goes_with_it() -> void:
	_start()
	var rat := _beside(&"rata", Vector2(12.0, 0.0))
	rat.tangled = true
	rat.bleeding = true
	rat.windup = 0.5
	_look(rat).step(FRAME)
	(rat.get_node(^"Tell") as CreatureTell).step(FRAME)
	(rat.get_node(^"NetOver") as NetOver)._process(FRAME)
	(rat.get_node(^"BleedDrops") as BleedDrops)._process(FRAME)
	var tell := rat.get_node(^"Tell") as CreatureTell
	assert_true(tell.marked, "it warns")
	var marks: Array[Node2D] = [tell, rat.get_node(^"NetOver") as Node2D, rat.get_node(^"BleedDrops") as Node2D]
	var places: Array = marks.map(func(mark: Node2D) -> Vector2: return mark.global_position)
	var arc := _kill(rat)
	var left := _fallen()
	assert_not_null(left)
	if left == null or arc == null:
		return
	rat.free()
	left.step(FRAME)
	for index: int in marks.size():
		assert_true(is_instance_valid(marks[index]) and marks[index].is_visible_in_tree(), "still over it")
		assert_almost_eq(marks[index].global_position, places[index], Vector2(0.01, 0.01), "where it was")
		assert_false(marks[index].is_queued_for_deletion())
	assert_true(tell.marked)
	_land(arc)
	left.step(FRAME)
	for mark: Node2D in marks:
		assert_true(mark.is_queued_for_deletion(), "and gone with the blow")


func test_solo_what_kills_with_no_swing_is_seen_at_once() -> void:
	_start()
	for id: StringName in [&"perro_jibaro", &"morena", &"land_crab"]:
		# A cut that bleeds it dry (a trap, a fire, a companion's stone, a shark's bite end in the same `struck`).
		for by_blood: bool in [true, false]:
			var beast := _beside(id, Vector2(12.0, 0.0))
			beast.health_left = 0.01
			if by_blood:
				beast.cut(1.0, 1.0)
				assert_true(beast.bleed(0.5))
			else:
				assert_true(beast.struck(5.0, null))
			var left := _fallen()
			assert_not_null(left)
			if left == null:
				return
			left.step(FRAME)
			assert_gt(left.age_s, 0.0, "%s falls in the first frame" % id)
			assert_gt(_body(left).self_modulate.r, 1.0)
			if beast.data.sprite_frames.has_animation(DIE):
				assert_eq(_body(left).texture, beast.data.sprite_frames.get_frame_texture(DIE, 0))
			left.free()
			beast.free()


func test_solo_a_swing_cut_short_or_a_long_frame_leaves_nothing_standing() -> void:
	_start()
	var dog := _beside(&"perro_jibaro", Vector2(12.0, 0.0))
	var die: Texture2D = dog.data.sprite_frames.get_frame_texture(DIE, 0)
	var arc := _kill(dog)
	var left := _fallen()
	left.step(FRAME)
	assert_ne(_body(left).texture, die)
	# Whoever swung has left the run.
	arc.free()
	left.step(FRAME)
	assert_eq(_body(left).texture, die, "with nobody swinging any more it falls")
	left.free()
	dog.free()
	# Another dog has bent their body: the blade is gone, and the blow it stood for lands in its time.
	dog = _beside(&"perro_jibaro", Vector2(12.0, 0.0))
	arc = _kill(dog)
	left = _fallen()
	(me.get_node(^"Look") as PlayerLook).gesture.now = BodyGesture.HURT
	arc._process(FRAME)
	left.step(FRAME)
	assert_false(arc.visible)
	assert_ne(_body(left).texture, die, "it stands until then")
	_land(arc)
	left.step(FRAME)
	assert_eq(_body(left).texture, die)
	arc.free()
	left.free()
	dog.free()
	dog = _beside(&"perro_jibaro", Vector2(12.0, 0.0))
	arc = _kill(dog)
	left = _fallen()
	arc._process(LONG_FRAME)
	left.step(LONG_FRAME)
	assert_ne(left.age_s, 0.0)
	var lasts: int = 0
	while not left.is_queued_for_deletion() and lasts < 20:
		left.step(LONG_FRAME)
		lasts += 1
	assert_lt(lasts, 8, "and is gone in its time")
	arc.free()
	left.free()
	dog.free()


# A thing thrown has its flight to make before it is felt.
func test_solo_a_ball_is_felt_as_it_gets_there() -> void:
	_start()
	session.terrain = rig.terrain
	me.inventory.add(&"pelota", 1)
	me.held_slot = me.inventory.slots.find_custom(func(slot: InventorySlot) -> bool: return not slot.is_empty())
	var dog := _beside(&"perro_jibaro", Vector2(0.0, -20.0))
	var was: Array = _seen(_look(dog).sprite)
	var arc := _kill(dog)
	assert_eq(arc.style, SwingArc.Style.THROW)
	var left := _fallen()
	arc._process(arc.life_s * SwingArc.BLOW_SHARE + 0.01)
	left.step(FRAME)
	assert_eq(_seen(_body(left)), was, "the ball has only left the hand")
	_land(arc)
	left.step(FRAME)
	assert_eq(_body(left).texture, dog.data.sprite_frames.get_frame_texture(DIE, 0))


# In the hand until it leaves it, and from that frame on in the air: in the game's own order of a frame.
func test_solo_a_ball_is_in_the_hand_or_in_the_air_in_every_frame() -> void:
	_start()
	session.terrain = rig.terrain
	me.inventory.add(&"pelota", 1)
	me.held_slot = me.inventory.slots.find_custom(func(slot: InventorySlot) -> bool: return not slot.is_empty())
	var dog := _beside(&"perro_jibaro", Vector2(0.0, -20.0))
	await get_tree().physics_frame
	var arc := _kill(dog)
	arc.set_process(true)
	var held: WeakRef = weakref(arc)
	var ball := session.pickups.get_children().filter(func(item: WorldItem) -> bool: return item.item_id == &"pelota")[0] as WorldItem
	assert_true(ball.thrown)
	var eye := Counted.new()
	eye.count = func() -> int:
		var swing := held.get_ref() as SwingArc
		return int(ball.look.visible) + int(swing != null and swing.blow_in_s() > WorldItem.THROW_S)
	add_child_autofree(eye)
	await wait_seconds(0.4)
	assert_true(ball.look.visible)
	assert_eq(eye.seen.count(1), eye.seen.size(), "%s" % [eye.seen])


func test_solo_ants_stand_until_the_blow_and_their_dust_is_not_quiet() -> void:
	_start()
	var ants := _beside(&"hormigas", Vector2(12.0, 0.0))
	var arc := _kill(ants)
	var puffs: Array[Node] = session.get_children().filter(func(node: Node) -> bool: return node is DeathPuff)
	assert_eq(puffs.size(), 1)
	assert_false((puffs[0] as DeathPuff).quiet, "only their dust is left of them")
	assert_true(_body(_fallen()).visible)
	assert_not_null(arc)


func test_solo_the_trees_that_opened_round_it_stay_open() -> void:
	_start()
	var growth: GrowthView = autofree(GrowthView.new())
	add_child(growth)
	growth.set_process(false)
	var wall := Sprite2D.new()
	wall.texture = ImageTexture.create_from_image(Image.create_empty(48, 64, false, Image.FORMAT_RGBA8))
	wall.offset = Vector2(0.0, -32.0)
	add_child_autofree(wall)
	wall.global_position = me.global_position + Vector2(12.0, 20.0)
	var through := SeeThrough.over(wall)
	var dog := _beside(&"perro_jibaro", Vector2(12.0, 0.0))
	var arc := _kill(dog)
	dog.free()
	var left := _fallen()
	var here := func(points: PackedVector3Array) -> bool:
		for point: Vector3 in points:
			if point.z == GrowthView.THING_RADIUS and Vector2(point.x, point.y).distance_to(left.global_position) < 0.01:
				return true
		return false
	for landed: bool in [false, true]:
		if landed:
			_land(arc)
		left.step(FRAME)
		assert_true(here.call(growth.seen_points()), "the growth")
		assert_true(here.call(through.points_behind()), "a wall or a palm")
	left.free()
	assert_eq(FallenLook.laid().size(), 0)


# --- the shark of a crossing's pass ---------------------------------------------------------------------

func test_solo_a_shark_under_the_water_is_seen_only_with_the_blow() -> void:
	var beats: Array[RefCounted] = [CrossingBeat.create(6.0, CrossingBeat.Kind.SHARK_PASS, 0, CrossingBeat.Side.EAST)] as Array[RefCounted]
	var crossing := CrossingRig.make(self, &"raft", 1, 100.0, 90.0, beats)
	crossing.set_physics_process(false)
	session = crossing.session()
	var sharks := CrossingSharks.of(crossing)
	sharks.set_process(false)
	while crossing.elapsed_s < 4.0:
		crossing.advance(FRAME)
		sharks.step(FRAME)
	var pass_shown: CrossingSharks.Shown = sharks.shown(0)
	var shark: Creature = pass_shown.creature
	assert_not_null(shark)
	if shark == null:
		return
	_look(shark).set_process(false)
	_look(shark).step(FRAME)
	sharks.step(0.0)
	var drawn: Array = _seen(pass_shown.sprite)
	assert_ne(drawn, _seen(_look(shark).sprite), "its pass is drawn by another sprite than its own")
	for under: bool in [false, true]:
		pass_shown.sprite.visible = not under
		var player := crossing.body_of(1)
		# The swing of a rider at it, as every peer is shown it.
		session._draw_swing(player, shark.global_position - player.global_position, true, null)
		var arc: SwingArc = null
		for child: Node in player.get_children():
			arc = child as SwingArc if child is SwingArc else arc
		arc.set_process(false)
		var was: Array = _seen(pass_shown.sprite)
		var left := FallenLook.lay(session.entities, shark.global_position, &"reef_shark", String(shark.name))
		left.set_process(false)
		left.step(FRAME)
		var kept: Array = _seen(_body(left))
		assert_almost_eq(kept[2] as Vector2, was[2] as Vector2, Vector2(0.01, 0.01), "where its pass had it")
		kept[2] = was[2]
		assert_eq(kept, was, "as its pass was drawn%s" % (": not at all" if under else ""))
		assert_eq(_body(left).visible, not under)
		_land(arc)
		left.step(FRAME)
		assert_true(_body(left).visible)
		assert_eq(_body(left).texture, shark.data.sprite_frames.get_frame_texture(DIE, 0))
		arc.free()
		left.free()
		_look(shark).visible = true


# --- a boss's bar ---------------------------------------------------------------------------------------

func test_solo_a_bosss_bar_empties_with_the_blow() -> void:
	_start()
	me.player_input.enabled = true
	var tiger := _beside(&"el_tigre", Vector2(16.0, 0.0))
	tiger.health_left = tiger.data.health * 0.1
	var bar := tiger.get_node(NodePath(BossBar.NODE_NAME)) as BossBar
	bar._process(FRAME)
	bar._process(BigBarCue.GROW_S)
	var was: Array = [bar.plate.share, bar.plate.line, bar.plate.mood]
	assert_gt(bar.plate.share, 0.0)
	# It is there for the rest of this frame, and its bar with it.
	var arc := _kill(tiger)
	bar._process(FRAME)
	await wait_process_frames(3)
	assert_false(is_instance_valid(tiger))
	var last := _last_bar()
	assert_not_null(last, "its bar outlives it")
	if last == null:
		return
	assert_true(last.plate.visible)
	assert_eq([last.plate.share, last.plate.line, last.plate.mood], was, "as it was while the arm is back")
	_land(arc)
	await wait_process_frames(2)
	assert_eq([last.plate.share, last.plate.line, last.plate.mood], [0.0, "", BossPlate.Mood.OUT], "and empty with the blow")
	await wait_seconds(1.2)
	assert_null(_last_bar(), "and gone")


func _last_bar() -> BossBar:
	for child: Node in session.entities.get_children(true):
		if child is BossBar and not child.is_queued_for_deletion():
			return child as BossBar
	return null


# --- a theft beside the nest ------------------------------------------------------------------------------

func _fly() -> ThiefFly:
	for child: Node in session.get_children():
		if child is ThiefFly and not child.is_queued_for_deletion():
			child.set_process(false)
			return child as ThiefFly
	return null


# A raid crab called out of its nest at the player's feet, that has just taken their coconut; `seen` when this screen
# drew it before.
func _robbed(seen: bool) -> Creature:
	rig.world.phase = DataEnums.DayPhase.NIGHT
	me.inventory.add(&"coco", 1)
	var crab := _beside(&"raid_crab", Vector2(0.0, -14.0))
	crab.nest = crab.position
	var carried := crab.get_node(^"Carried") as CarriedLook
	carried.set_process(false)
	carried.step()
	(crab.brain as NightRaid).release()
	for step: int in 200:
		crab.advance(CreatureRig.STEP_S)
		if not crab.carried.is_empty():
			break
	assert_eq([crab.haul, crab.haul_from, crab.haul_count], [&"coco", ME, 1])
	if seen:
		carried.step()
	return crab


# The crab is home within a tick or two, and whoever called it takes it away.
func _goes_home(crab: Creature) -> void:
	for step: int in 3:
		crab.advance(FRAME)
	assert_true((crab.brain as NightRaid).gone, "home at once")
	Stir.collect([crab] as Array[Node2D])
	assert_false(crab.is_inside_tree())


func test_solo_what_a_crab_takes_beside_its_nest_goes_all_the_way_there() -> void:
	_start()
	# Its clock is the test's from its first frame on, however long the frames of this machine are.
	session.child_entered_tree.connect(func(child: Node) -> void:
		if child is ThiefFly:
			child.ready.connect(child.set_process.bind(false), CONNECT_ONE_SHOT))
	# The long frame: the crab has come home before a frame of the theft was drawn.
	for seen: bool in [true, false]:
		var crab := _robbed(seen)
		var fly := _fly()
		assert_eq(fly != null, seen)
		if seen:
			fly.step(FRAME)
		var mouth: Vector2 = crab.global_position
		_goes_home(crab)
		await wait_process_frames(2)
		assert_false(is_instance_valid(crab))
		fly = _fly()
		assert_not_null(fly, "it is on its way though the thief is gone")
		if fly == null:
			return
		var steps: int = 0
		var last: float = fly.global_position.distance_to(mouth)
		var whole: int = 0
		while steps < 60:
			fly.step(FRAME)
			if fly.is_queued_for_deletion():
				break
			steps += 1
			var gap: float = fly.global_position.distance_to(mouth)
			assert_lt(gap, last + 6.0)
			last = gap
			if fly.scale == Vector2.ONE:
				whole += 1
			assert_eq(fly.global_position, fly.global_position.round(), "in whole pixels")
		assert_between(whole * FRAME, ThiefFly.SNATCH_S - 0.06, ThiefFly.SNATCH_S + 0.02, "whole all the way")
		assert_between((steps - whole) * FRAME, ThiefFly.GOES_IN_S - 0.03, ThiefFly.GOES_IN_S + 0.03, "and then half in")
		assert_lt(last, 1.0, "in the mouth of the nest, where the thief was")
		fly.free()


func test_solo_a_long_frame_ends_the_flight_and_leaves_nothing() -> void:
	_start()
	var crab := _robbed(true)
	_goes_home(crab)
	var fly := _fly()
	assert_not_null(fly)
	fly.step(LONG_FRAME)
	assert_false(fly.is_queued_for_deletion(), "a frame of it is seen")
	fly.step(LONG_FRAME)
	assert_true(fly.is_queued_for_deletion())
	await wait_process_frames(1)


# Killed with the coconut still on its way to it: one coconut and never two, and never none.
func test_solo_a_thief_killed_before_it_has_it_drops_it_with_the_blow() -> void:
	_start()
	var crab := _robbed(true)
	var fly := _fly()
	fly.step(FRAME)
	var arc := _kill(crab)
	crab.free()
	for item: WorldItem in session.pickups.get_children():
		item.set_process(false)
	var coco := session.pickups.get_children().filter(func(item: WorldItem) -> bool: return item.item_id == &"coco")[0] as WorldItem
	coco.step(FRAME)
	assert_false(coco.look.visible)
	for frame: int in 30:
		fly.step(FRAME)
		assert_false(fly.is_queued_for_deletion(), "it is in the air, or at its claws, until the blow")
	_land(arc)
	fly.step(FRAME)
	assert_true(fly.is_queued_for_deletion())
	coco.step(1.0)
	coco.step(FRAME)
	assert_true(coco.look.visible, "and there it lies")


# The coconut that is drawn now: in the air, on the thief, on what is left of it, on the ground.
func _cocos_drawn() -> int:
	var drawn: int = 0
	for child: Node in session.get_children():
		drawn += int(child is ThiefFly and not child.is_queued_for_deletion())
	for child: Node in session.entities.get_children():
		var carried := child.get_node_or_null(^"Carried") as CarriedLook
		var left := child as FallenLook
		drawn += int(carried != null and carried.is_visible_in_tree())
		drawn += int(left != null and left._haul != null)
	for item: WorldItem in session.pickups.get_children():
		drawn += int(item.item_id == &"coco" and item.look.visible)
	return drawn


# In the game's own order of a frame, and not stepped by hand: who runs before whom is what is asked here.
func test_solo_there_is_one_coconut_in_every_frame_of_a_thiefs_death() -> void:
	_start()
	for how: String in ["on its claws", "in the air", "a swinger who leaves the run", "a friend's blow beside it"]:
		var crab: Creature = null
		if how == "in the air":
			crab = _robbed(true)
		else:
			crab = _beside(&"raid_crab", Vector2(14.0, 0.0))
			var carried := crab.get_node(^"Carried") as CarriedLook
			carried.step()
			crab.carry(&"coco", 1)
			carried.step()
		assert_eq(_cocos_drawn(), 1)
		var toward: Vector2 = crab.global_position - me.global_position
		await get_tree().physics_frame
		var arc := _kill(crab)
		arc.set_process(true)
		var eye := Counted.new()
		eye.count = _cocos_drawn
		add_child(eye)
		while is_instance_valid(arc) and arc.blow_in_s() > arc.life_s * 0.2:
			await get_tree().process_frame
		if how == "a swinger who leaves the run" and is_instance_valid(arc):
			arc.free()
		elif how == "a friend's blow beside it":
			session._draw_swing(me, toward + Vector2(5.0, 0.0), true, null)
		await wait_seconds(0.35)
		assert_gt(eye.seen.size(), 1)
		assert_eq(eye.seen.count(1), eye.seen.size(), "%s: never none and never two: %s" % [how, eye.seen])
		var lies := session.pickups.get_children().filter(func(item: WorldItem) -> bool: return item.item_id == &"coco")
		assert_true(lies.size() == 1 and (lies[0] as WorldItem).look.visible, "%s: and there it lies" % how)
		eye.free()
		for parent: Node in [session.pickups, session.entities]:
			for child: Node in parent.get_children():
				child.free()


func test_solo_an_island_left_in_the_middle_of_a_theft_leaves_no_flight_behind() -> void:
	_start()
	var crab := _robbed(false)
	assert_not_null(crab)
	session.free()
	await wait_process_frames(2)
	assert_eq(get_tree().root.find_children("*", "ThiefFly", true, false).size(), 0)
	session = SESSION_SCENE.instantiate() as CoopSession
	add_child_autofree(session)
