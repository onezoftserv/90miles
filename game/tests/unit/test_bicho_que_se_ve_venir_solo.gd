extends GutTest
## bicho-que-se-ve-venir with exactly 1 player, offline (no hosting, no port, no second peer): notes are taken of an
## animal in peace and drawn clear of the player's figure (ui-shell "Apuntes"); what falls out of a beast is offered
## as it is seen (creatures-ai "Loot flies out of a kill"); a theft flies to the thief and is on it (art-pass "A theft
## is seen"); the boa goes round the one it holds; two animals on one spot are two; a dog turns only when it turns
## ("Long animals turn"); a bite waits on the one bitten while its harm is held ("A bite reaches the one bitten"); and
## a stroke strikes what comes into it (player-movement "The attack button"). Looks are stepped by hand.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
const FRAME: float = 1.0 / 60.0
const ME: int = CoopSession.HOST_ID

var settings_path: String = UserTmp.path("test_bicho_que_se_ve_venir_settings.cfg")
var rig: CreatureRig = null
var session: CoopSession = null
var me: PlayerBody = null


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	rig = CreatureRig.make(self)
	session = null
	me = null


func after_each() -> void:
	get_tree().paused = false
	WeatherManager.stop()
	NetManager.leave()
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


# A session with its one player on the rig's beach, stepped by the test.
func _start() -> void:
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


# A run on an island with no animals of its own, and its notes keeper stepped by the test.
func _notes() -> ApuntesKeeper:
	var shell := SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	shell.seed_source = func() -> int: return 7
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	session = shell.session
	me = session.body(ME)
	me.player_input.enabled = false
	me.auto_advance = false
	shell.island.with_creatures = false
	var keeper := ApuntesKeeper.of(session)
	keeper.set_process(false)
	return keeper


# A creature of the session `off` the player, its brain and its own drawing off.
func _beside(id: StringName, off: Vector2) -> Creature:
	var made := session.spawn_creature(GameState.content.get_entry(&"creatures", id) as CreatureData, session.to_local(me.global_position) + off)
	made.set_physics_process(false)
	made.world = rig.world
	_look(made).step(FRAME)
	return made


func _look(creature: Creature) -> CreatureLook:
	var look := creature.get_node(^"Look") as CreatureLook
	look.set_process(false)
	return look


func _state(creature: Creature, state: StringName) -> void:
	creature.state_id = creature.brain.names().find(state)
	assert_gte(creature.state_id, 0, "%s has the state %s" % [creature.data.id, state])


func _in_hand(id: StringName) -> ItemData:
	me.inventory.add(id, 1)
	for index: int in me.inventory.slots.size():
		if me.inventory.slots[index].item_id == id:
			me.held_slot = index
	return GameState.content.get_entry(&"items", id) as ItemData


# The swing the player makes now, its clock run by the test.
func _arc() -> SwingArc:
	for child: Node in me.get_children():
		if child is SwingArc and not child.is_queued_for_deletion():
			(child as SwingArc).set_process(false)
			return child as SwingArc
	return null


# --- the notes ------------------------------------------------------------------------------------

func test_solo_notes_are_of_an_animal_in_peace() -> void:
	var keeper := _notes()
	var peace: Dictionary[StringName, StringName] = {&"boa": &"HIDDEN", &"morena": &"HIDDEN", &"cocodrilo": &"HIDDEN", &"land_crab": &"WANDER", &"rata": &"WANDER", &"perro_jibaro": &"DEN", &"raid_crab": &"GATHER"}
	var upset: Dictionary[StringName, Array] = {
		&"boa": [&"RISE", &"HOLD", &"SINK"], &"morena": [&"RISE", &"SINK"], &"cocodrilo": [&"RISE", &"HOLD", &"SINK"],
		&"land_crab": [&"CHASE", &"FLEE"], &"rata": [&"FLEE"], &"perro_jibaro": [&"LIGHT_FLEE"],
		&"raid_crab": [&"PINCH", &"RETREAT"], &"pajarito": [&"LEAVE"], &"pajaro_bobo": [&"LEAVE"],
	}
	for id: StringName in upset:
		var beast := _beside(id, Vector2(32.0, 0.0))
		for state: StringName in upset[id]:
			assert_true(beast.brain.names().has(state), "%s knows %s" % [id, state])
		if peace.has(id) and beast.brain.names().has(peace[id]):
			_state(beast, peace[id])
			keeper.step(0.1)
			assert_eq(keeper.watching, [beast] as Array[Creature], "%s %s: in peace" % [id, peace[id]])
			beast.windup = 0.3
			keeper.step(0.1)
			assert_eq(keeper.watching, [] as Array[Creature], "%s: it is about to bite" % id)
			beast.windup = 0.0
		for state: StringName in upset[id]:
			_state(beast, state)
			keeper.step(0.1)
			assert_eq(keeper.watching, [] as Array[Creature], "%s %s" % [id, state])
		beast.free()


func test_solo_after_a_hurt_or_a_swing_the_libreta_stays_shut_three_seconds() -> void:
	var keeper := _notes()
	_beside(&"boa", Vector2(32.0, 0.0))
	assert_eq(keeper.table.calm_after_s, 3.0)
	keeper.step(0.1)
	assert_eq(keeper.watching.size(), 1)
	me.meters.add(DataEnums.Meter.HEALTH, -10.0)
	keeper.step(0.1)
	assert_eq(keeper.watching.size(), 0, "hurt just now")
	keeper.step(2.8)
	assert_eq(keeper.watching.size(), 0, "nor just after it")
	keeper.step(0.3)
	assert_eq(keeper.watching.size(), 1, "three seconds later it is an animal in peace again")
	assert_almost_eq(keeper.apuntes.progress(&"boa"), 0.03, 0.001, "and the ten seconds begin again")
	assert_eq(session.attack_for(ME), Pelea.Outcome.MISSED)
	keeper.step(0.1)
	assert_eq(keeper.watching.size(), 0, "nor while they fight")
	_arc().free()
	keeper.step(2.9)
	assert_eq(keeper.watching.size(), 0)
	keeper.step(0.2)
	assert_eq(keeper.watching.size(), 1)
	me.gripped = true
	keeper.step(0.1)
	assert_eq(keeper.watching.size(), 0, "nor in its coils")
	me.gripped = false


func test_solo_the_scrap_is_beside_the_writers_head_and_never_on_it() -> void:
	var keeper := _notes()
	var boa := _beside(&"boa", Vector2.ZERO)
	var paper: Vector2 = keeper.table.scrap.get_size()
	# se-ve-al-preso: clear above its head, and the boa's is higher than the least the scrap is lifted.
	var free_spot := Vector2(0.0, -CreatureLook.top_of(boa) - ApuntesKeeper.OVER_HEAD_PX - paper.y)
	assert_gt(-free_spot.y, keeper.table.scrap_lift_px)
	for y: int in range(-40, 41, 4):
		for x: int in range(-40, 41, 4):
			boa.global_position = me.global_position + Vector2(x, y)
			var at: Vector2 = keeper.scrap_at(boa)
			var head: Rect2 = ApuntesKeeper.figure_of(me)
			head.size.y = ApuntesKeeper.HEAD_TALL_PX
			assert_false(Rect2(at, paper).intersects(head), "the animal at %s" % Vector2(x, y))
			assert_eq(at, at.round())
	boa.global_position = me.global_position + Vector2(64.0, 0.0)
	assert_almost_eq(keeper.scrap_at(boa) + Vector2(paper.x / 2.0, 0.0), boa.global_position + free_spot, Vector2.ONE, "clear of them it stands over the animal")


func test_solo_a_mark_at_the_players_feet_is_drawn_under_them() -> void:
	var keeper := _notes()
	var ray := _beside(&"raya", Vector2(0.0, 6.0))
	var row: Apunte = keeper.table.row_for(&"raya")
	keeper.apuntes.observe([&"raya"] as Array[StringName], keeper.table.watch_s)
	_state(ray, row.mark_states[0])
	keeper.step(0.1)
	assert_eq(keeper.aware_marks.size(), 1)
	assert_true(keeper.on_a_figure(keeper.marks()[0]), "it would be a brooch on their shirt")
	var under := keeper.get_child(0) as Node2D
	assert_eq(under.z_index, -1)
	assert_false(under.z_as_relative)
	assert_lt(under.z_index, me.z_index)
	var figure := ApuntesKeeper.figure_of(me)
	assert_true(figure.has_point(me.global_position + Vector2(0.0, -12.0)) and figure.has_point(me.global_position + Vector2(0.0, 2.0)), "head and feet are the figure")
	ray.global_position = me.global_position + Vector2(40.0, 0.0)
	keeper.step(0.1)
	assert_false(keeper.on_a_figure(keeper.marks()[0]), "elsewhere it is over everything, palms too")


# --- what falls out of it ---------------------------------------------------------------------------

func test_solo_what_a_blow_knocks_out_is_offered_as_it_is_seen() -> void:
	_start()
	var crab := _beside(&"land_crab", Vector2(14.0, 0.0))
	crab.health_left = 0.01
	assert_eq(session.attack_for(ME), Pelea.Outcome.KILLED)
	var arc := _arc()
	var loot: Array[Node] = session.pickups.get_children()
	assert_gt(loot.size(), 0, "it lies there on the tick of the hit")
	var meat := loot[0] as WorldItem
	meat.set_process(false)
	var handle := meat.interactable
	assert_true(handle.enabled, "the host's rules know it at once")
	assert_false(handle.usable_by(me), "but the prompt says nothing yet")
	meat.step(FRAME)
	assert_false(meat.look.visible)
	assert_false(handle.usable_by(me))
	assert_null(InteractionPicker.pick(meat.global_position, [handle] as Array[Interactable], me))
	var friend := rig.player(Vector2i(4, 15))
	friend.local_player = false
	assert_true(handle.usable_by(friend), "a friend's press is the host's to judge")
	arc._process(arc.life_s * SwingArc.BLOW_SHARE + 0.01)
	meat.step(arc.life_s * SwingArc.BLOW_SHARE + 0.01)
	meat.step(FRAME)
	assert_true(meat.look.visible, "it comes out with the blow")
	assert_true(handle.usable_by(me), "and is offered in the frame it is seen")
	assert_eq(InteractionPicker.pick(meat.global_position, [handle] as Array[Interactable], me), handle)
	var washed_up := session.spawn_pickup(&"coco", 1, session.to_local(me.global_position))
	assert_true(washed_up.interactable.usable_by(me), "what lay there all along has nothing to wait for")


# --- a theft ----------------------------------------------------------------------------------------

func test_solo_a_stolen_coconut_flies_to_the_crab_and_goes_home_on_it() -> void:
	_start()
	var crab := _beside(&"raid_crab", Vector2(20.0, 0.0))
	var carried := crab.get_node(^"Carried") as CarriedLook
	carried.step()
	assert_false(carried.visible)
	crab.carry(&"coco", 1, -1, -1.0, me)
	assert_eq([crab.haul, crab.haul_from, crab.haul_count], [&"coco", ME, 1])
	carried.step()
	var fly := _fly()
	assert_not_null(fly, "it leaves the player's hands")
	if fly == null:
		return
	assert_false(carried.visible, "and is not on the crab before it gets there")
	assert_almost_eq(fly.global_position, ThiefFly.hands_of(me), Vector2.ONE)
	var last: float = fly.global_position.distance_to(carried.middle())
	for step: int in 60:
		if fly.is_queued_for_deletion():
			break
		assert_false(carried.visible, "one coconut and not two")
		fly.step(FRAME)
		carried.step()
		assert_eq(fly.scale, Vector2.ONE, "whole: no hand closes on it")
		var gap: float = fly.global_position.distance_to(carried.middle())
		assert_lt(gap, last + 12.0)
		last = gap
	assert_true(fly.is_queued_for_deletion(), "in a quarter of a second")
	assert_lt(last, 6.0, "to where the crab holds it")
	assert_true(carried.visible, "and is on it in the same frame: never nowhere")
	await wait_process_frames(2)
	for facing: Vector2 in [Vector2.RIGHT, Vector2.LEFT, Vector2.UP]:
		crab.facing = facing
		_look(crab).step(0.3)
		carried.step()
		assert_true(carried.visible, "over its claws")
		var at: Vector2 = carried.global_position + carried.sprite.position - crab.global_position
		assert_eq(at, at.round())
		assert_between(at.y, -26.0, -6.0, "on the crab and not beside it")
		assert_between(at.x, -8.0, 8.0)
	crab.carried.clear()
	carried.step()
	assert_false(carried.visible, "gone from it as soon as it carries nothing")


func _fly() -> ThiefFly:
	for child: Node in session.get_children():
		if child is ThiefFly and not child.is_queued_for_deletion():
			child.set_process(false)
			return child as ThiefFly
	return null


func test_solo_what_it_took_off_the_ground_is_on_it_at_once() -> void:
	_start()
	var crab := _beside(&"raid_crab", Vector2(20.0, 0.0))
	var carried := crab.get_node(^"Carried") as CarriedLook
	carried.step()
	crab.carry(&"coco", 1)
	carried.step()
	assert_null(_fly())
	assert_true(carried.visible)
	assert_eq(carried.sprite.texture, (GameState.content.get_entry(&"items", &"coco") as ItemData).sprite)


func test_solo_a_thief_killed_drops_what_it_carried_as_the_blow_lands() -> void:
	_start()
	var crab := _beside(&"raid_crab", Vector2(14.0, 0.0))
	var carried := crab.get_node(^"Carried") as CarriedLook
	carried.step()
	crab.carry(&"coco", 1)
	carried.step()
	crab.health_left = 0.01
	assert_eq(session.attack_for(ME), Pelea.Outcome.KILLED)
	var arc := _arc()
	var fallen: FallenLook = null
	for child: Node in session.entities.get_children():
		if child is FallenLook:
			fallen = child as FallenLook
	assert_not_null(fallen)
	if fallen == null:
		return
	fallen.set_process(false)
	assert_false(carried.visible, "one coconut and not two")
	fallen.step(FRAME)
	assert_true(is_instance_valid(fallen._haul), "still over its claws while the arm is back")
	arc._process(arc.life_s * SwingArc.BLOW_SHARE + 0.01)
	fallen.step(FRAME)
	assert_null(fallen._haul, "and off it with the blow, as the real one flies out")
	assert_gt(session.pickups.get_children().filter(func(item: WorldItem) -> bool: return item.item_id == &"coco").size(), 0)


# Each thief by its own brain, for a brain that says nothing takes unseen.
func test_solo_every_thief_tells_what_it_took_and_from_whom() -> void:
	_start()
	rig.world.phase = DataEnums.DayPhase.NIGHT
	me.inventory.add(&"coco", 4)
	var raider := _beside(&"raid_crab", Vector2(0.0, -14.0))
	(raider.brain as NightRaid).release()
	_until_it_has(raider)
	assert_eq([raider.haul, raider.haul_from, raider.haul_count], [&"coco", ME, 1], "the raider")
	raider.free()
	rig.world.phase = DataEnums.DayPhase.DAY
	var gull := _beside(&"seagull", Vector2(0.0, -40.0))
	gull.nest = gull.position
	var held := _in_hand(&"coco")
	assert_not_null(held)
	_until_it_has(gull)
	assert_eq([gull.haul, gull.haul_from, gull.haul_count], [&"coco", ME, 1], "the gull")
	gull.free()
	for id: StringName in [&"pelican", &"rabihorcado"]:
		var bird := _beside(id, Vector2(0.0, -40.0))
		(bird.brain as CatchThief).target = me
		(bird.brain as CatchThief).took(bird, &"fish_raw")
		assert_eq([bird.haul, bird.haul_from, bird.haul_count], [&"fish_raw", ME, 1], id)
		bird.free()
	var rat := _beside(&"rata", Vector2(0.0, -40.0))
	rat.carry(&"coco", 1)
	assert_eq([rat.haul, rat.haul_from, rat.haul_count], [&"coco", 0, 1], "a rat, off the ground")


func _until_it_has(thief: Creature) -> void:
	for step: int in 200:
		thief.advance(CreatureRig.STEP_S)
		if not thief.carried.is_empty():
			return


# Where each kind has it: every one that carries has a place for it, but the two that hide it.
func test_every_thief_has_its_place_for_what_it_carries() -> void:
	var art: CreatureArt = load("res://assets/art/creatures/creature_art.tres") as CreatureArt
	var hides: Array[StringName] = []
	for id: StringName in GameState.content.list_ids(&"creatures"):
		var data := GameState.content.get_entry(&"creatures", id) as CreatureData
		if not Creature.steals(data):
			assert_eq(art.entry(id).carry_px, Vector2.ZERO, "%s steals nothing" % id)
		elif art.entry(id).carry_px == Vector2.ZERO:
			hides.append(id)
	hides.sort_custom(func(a: StringName, b: StringName) -> bool: return String(a) < String(b))
	assert_eq(hides, [&"pelican", &"remora"] as Array[StringName], "one swallows it, the other is under the water")


# --- the boa ----------------------------------------------------------------------------------------

func test_solo_the_boa_is_drawn_round_the_one_it_holds() -> void:
	_start()
	var boa := _beside(&"boa", Vector2(18.0, 6.0))
	var look := _look(boa)
	var hole: Vector2 = boa.position
	_state(boa, &"HOLD")
	me.gripped = true
	var steps: Array[Vector2] = []
	for frame: int in 40:
		look.step(FRAME)
		if steps.is_empty() or steps[-1] != look.position:
			steps.append(look.position)
	assert_between(steps.size(), 3, 4, "it slides there in a few pictures: %s" % [steps])
	assert_eq(look.global_position, me.global_position - Vector2(0.0, CoilSlide.BEHIND_PX), "round them, and they stand in the coils")
	for step: Vector2 in steps:
		assert_eq(step, step.round())
	assert_eq(boa.position, hole, "the boa itself has not moved")
	me.gripped = false
	_state(boa, &"SINK")
	look.step(FRAME)
	assert_ne(look.position, Vector2.ZERO, "back the way it came")
	for frame: int in 40:
		look.step(FRAME)
	assert_eq(look.position, Vector2.ZERO)


func test_solo_only_what_holds_from_its_hole_slides() -> void:
	_start()
	var croc := _beside(&"cocodrilo", Vector2(18.0, 6.0))
	_state(croc, &"HOLD")
	me.gripped = true
	for frame: int in 20:
		_look(croc).coil.step(croc, FRAME)
	assert_eq(_look(croc).coil.offset, Vector2.ZERO, "the crocodile drags them itself")
	var boa := _beside(&"boa", Vector2(18.0, 6.0))
	_state(boa, &"HIDDEN")
	for frame: int in 20:
		_look(boa).coil.step(boa, FRAME)
	assert_eq(_look(boa).coil.offset, Vector2.ZERO, "nor one that holds nobody")
	me.gripped = false


# --- two on one spot --------------------------------------------------------------------------------

func test_solo_two_crabs_on_one_spot_are_two_and_neither_trembles() -> void:
	var one := rig.creature(&"raid_crab", Vector2i(3, 10))
	var two := rig.creature(&"raid_crab", Vector2i(3, 10))
	var three := rig.creature(&"raid_crab", Vector2i(3, 10))
	var beasts: Array[Creature] = [one, two, three]
	var changes: Array[int] = [0, 0, 0]
	var last: Array[Vector2] = [Vector2.ZERO, Vector2.ZERO, Vector2.ZERO]
	for frame: int in 180:
		for index: int in 3:
			# As they are on the way: a little apart, never still.
			beasts[index].position = CreatureRig.center(Vector2i(3, 10)) + Vector2(sin(float(frame + index * 7) * 0.4), cos(float(frame) * 0.3))
			var elbow: Elbowroom = _look(beasts[index]).elbow
			elbow.step(beasts[index], FRAME)
			assert_eq(elbow.offset, elbow.offset.round(), "whole pixels")
			assert_lte((elbow.offset - last[index]).abs().x, 1.0, "one at a time")
			if frame > 60 and elbow.offset != last[index]:
				changes[index] += 1
			last[index] = elbow.offset
	assert_eq(changes, [0, 0, 0], "once in their places they keep them")
	for a: int in 3:
		for b: int in a:
			assert_gte(absf(last[a].x - last[b].x), CreatureMotionTuning.standard().crowd_gap_px.x, "crabs %d and %d" % [a, b])
	two.position += Vector2(60.0, 0.0)
	three.position += Vector2(-60.0, 0.0)
	for frame: int in 90:
		for beast: Creature in beasts:
			_look(beast).elbow.step(beast, FRAME)
	for beast: Creature in beasts:
		assert_eq(_look(beast).elbow.offset, Vector2.ZERO, "alone again, each is where it is")


func test_solo_two_that_draw_apart_stay_on_the_sides_they_are_on() -> void:
	# The one on the right is the first by name.
	var right := rig.creature(&"raid_crab", Vector2i(3, 10))
	var left := rig.creature(&"raid_crab", Vector2i(3, 10))
	right.name = &"Creature1"
	left.name = &"Creature2"
	right.position += Vector2(5.0, 0.0)
	for frame: int in 120:
		if frame > 60 and right.position.x - left.position.x < 9.0:
			right.position += Vector2(0.2, 0.0)
		for beast: Creature in [right, left] as Array[Creature]:
			_look(beast).elbow.step(beast, FRAME)
		var apart: float = (right.position + _look(right).elbow.offset).x - (left.position + _look(left).elbow.offset).x
		assert_gte(apart, 5.0, "never nearer than they are")
	assert_gt(_look(right).elbow.offset.x, 0.0)
	assert_lt(_look(left).elbow.offset.x, 0.0)


func test_solo_a_nest_and_a_perched_bird_keep_their_place() -> void:
	var nest := rig.creature(&"crab_nest", Vector2i(3, 10))
	var crab := rig.creature(&"raid_crab", Vector2i(3, 10))
	var gulls: Array[Creature] = [rig.creature(&"seagull", Vector2i(2, 5)), rig.creature(&"seagull", Vector2i(2, 5))]
	for gull: Creature in gulls:
		_state(gull, &"PERCH")
	for frame: int in 60:
		for beast: Creature in [nest, crab, gulls[0], gulls[1]] as Array[Creature]:
			_look(beast).elbow.step(beast, FRAME)
	for beast: Creature in [nest, crab, gulls[0], gulls[1]] as Array[Creature]:
		assert_eq(_look(beast).elbow.offset, Vector2.ZERO, beast.data.id)


# --- a stroke that finds it -------------------------------------------------------------------------

func test_solo_a_stroke_strikes_what_comes_into_it_once() -> void:
	_start()
	for id: StringName in [&"", &"machete"]:
		var weapon: ItemData = _in_hand(id) if not id.is_empty() else null
		var dog := _beside(&"perro_jibaro", Vector2(120.0, 0.0))
		dog.health_left = 1000.0
		var health: float = dog.health_left
		me.meters.energy = SurvivalMeters.MAX_ENERGY
		assert_eq(session.attack_for(ME), Pelea.Outcome.MISSED, "nothing in reach at the press")
		var energy: float = me.meters.energy
		var arc := _arc()
		assert_false(arc.landed)
		dog.position = session.to_local(me.global_position) + Vector2(-12.0, 0.0)
		var due: float = session.pelea.damage_for(me, weapon, dog)
		session._cross_strokes(SwingArc.stroke_at_s() - 0.02)
		assert_eq(dog.health_left, health, "not before the blade is drawn across")
		arc._process(SwingArc.stroke_at_s() + 0.001)
		session._cross_strokes(0.021)
		assert_eq(arc.frame(), SwingArc.STROKE_FRAME)
		assert_eq(dog.hit_serial, 1, "%s: the dog in the air is struck" % id)
		assert_almost_eq(health - dog.health_left, due, 0.01, "as hard as at the press")
		assert_true(arc.landed)
		assert_eq(arc.direction, Vector2.LEFT, "and the stroke goes to it")
		assert_gt(arc.blow_in_s(), 0.0, "its spark still waits for the blow")
		assert_eq(me.meters.energy, energy, "one swing's work")
		for step: int in 30:
			session._cross_strokes(FRAME)
		assert_eq(dog.hit_serial, 1, "once a swing")
		assert_eq(session.attack_for(ME), Pelea.Outcome.REFUSED, "and the arm rests as after any swing")
		session.pelea._ready_at.clear()
		arc.free()
		dog.free()


func test_solo_a_blow_that_landed_does_not_look_again() -> void:
	_start()
	var weapon := _in_hand(&"machete")
	var near := _beside(&"reef_shark", Vector2(12.0, 0.0))
	near.health_left = 1000.0
	assert_eq(session.attack_for(ME), Pelea.Outcome.HIT)
	var uses: int = me.inventory.slots[me.held_slot].uses_left
	var other := _beside(&"reef_shark", Vector2(-12.0, 0.0))
	for step: int in 30:
		session._cross_strokes(FRAME)
	assert_eq([near.hit_serial, other.hit_serial], [1, 0])
	assert_eq(me.inventory.slots[me.held_slot].uses_left, uses)
	assert_not_null(weapon)


func test_solo_a_stroke_at_nobody_stays_a_miss() -> void:
	_start()
	_in_hand(&"machete")
	var uses: int = me.inventory.slots[me.held_slot].uses_left
	assert_eq(session.attack_for(ME), Pelea.Outcome.MISSED)
	var arc := _arc()
	for step: int in 30:
		session._cross_strokes(FRAME)
	assert_false(arc.landed)
	assert_eq(me.inventory.slots[me.held_slot].uses_left, uses, "the air wears no blade")
	# The machete put away before it crosses strikes nobody.
	session.pelea._ready_at.clear()
	assert_eq(session.attack_for(ME), Pelea.Outcome.MISSED)
	me.held_slot = (me.held_slot + 1) % me.inventory.slots.size()
	var shark := _beside(&"reef_shark", Vector2(12.0, 0.0))
	for step: int in 30:
		session._cross_strokes(FRAME)
	assert_eq(shark.hit_serial, 0)


func test_solo_a_ball_leaves_the_hand_for_what_comes_into_its_reach() -> void:
	_start()
	var ball := _in_hand(&"pelota")
	assert_true(Pelea.is_thrown(ball))
	session.terrain = rig.terrain
	assert_eq(session.attack_for(ME), Pelea.Outcome.MISSED)
	assert_eq(me.inventory.count_id(&"pelota"), 1, "a miss keeps it")
	var arc := _arc()
	var crab := _beside(&"reef_shark", Vector2(0.0, -20.0))
	for step: int in 10:
		session._cross_strokes(FRAME)
	assert_eq(crab.hit_serial, 1)
	assert_eq(me.inventory.count_id(&"pelota"), 0, "it has gone")
	assert_eq(session.pickups.get_children().filter(func(item: WorldItem) -> bool: return item.item_id == &"pelota").size(), 1, "and lies there once")
	assert_eq(arc.style, SwingArc.Style.THROW, "and is seen to go")


# --- turning ----------------------------------------------------------------------------------------

func test_solo_a_dog_going_round_somebody_does_not_turn_its_face_to_us() -> void:
	var dog := rig.creature(&"perro_jibaro", Vector2i(3, 10))
	var look := _look(dog)
	var frames: SpriteFrames = dog.data.sprite_frames
	assert_true(frames.has_animation(&"turn"), "it has a picture of its turn")
	_state(dog, &"PROWL")
	look.step(FRAME)
	# On the same side of us all the way, steeper and shallower over the diagonal, as it goes round.
	var turned: int = 0
	for frame: int in 240:
		dog.facing = Vector2.from_angle(PI + sin(float(frame) * 0.2) * 1.3)
		look.step(FRAME)
		turned += 1 if look.sprite.animation == &"turn" else 0
		assert_true(look.sprite.flip_h, "it looks left")
	assert_eq(turned, 0, "it never came round, so it never showed its face")
	# A side it has for a moment only (its bite aims it for a few frames) is no turn.
	for frame: int in 5:
		dog.facing = Vector2.RIGHT
		look.step(FRAME)
	assert_true(look.sprite.flip_h)
	dog.facing = Vector2.LEFT
	for frame: int in 20:
		look.step(FRAME)
		assert_ne(look.sprite.animation, &"turn")
	# The other side for good: by its face, then round.
	dog.facing = Vector2.RIGHT
	var seen: Array[StringName] = []
	var waited: int = 0
	for frame: int in 30:
		look.step(FRAME)
		if look.sprite.flip_h:
			waited += 1
		if seen.is_empty() or seen[-1] != look.sprite.animation:
			seen.append(look.sprite.animation)
	assert_true(seen.has(&"turn"), "a real turn shows it: %s" % [seen])
	assert_false(look.sprite.flip_h)
	assert_between(waited * FRAME, 0.1, 0.3, "after the side has lasted")


# --- the bite that waits ------------------------------------------------------------------------------

func test_solo_a_bite_whose_harm_is_held_keeps_its_claws_on_the_one_bitten() -> void:
	for id: StringName in [&"land_crab", &"boa"]:
		var body := rig.player(Vector2i(4, 15))
		var beast := rig.creature(id, Vector2i(4, 14))
		var look := _look(beast)
		var tuning := CreatureMotionTuning.standard()
		_state(beast, &"PINCH" if id == &"land_crab" else &"RISE")
		for windup: float in [0.0, 0.4, 0.8, 0.95]:
			beast.windup = windup
			look.step(FRAME)
		# The warning is over and the host still holds the harm for the line of whoever is bitten.
		beast.windup = 1.0
		var on_them: int = 0
		for frame: int in roundi(0.3 / FRAME):
			look.step(FRAME)
			on_them += 1 if look.position.length() >= tuning.bite_least_px - 0.5 else 0
		assert_gte(on_them, roundi(0.24 / FRAME), "%s: its jaws stay there" % id)
		beast.windup = 0.0
		for frame: int in 30:
			look.step(FRAME)
		assert_eq(look.position, Vector2.ZERO, "%s: and let go with the harm" % id)
		beast.free()
		body.free()


# 2026-12-27, change la-orilla-del-cangrejo: the last bite of a raid, and the one that robs food, turn it for home in the
# next step, and a peer may see both in one frame.
func test_solo_a_bite_reaches_though_the_crab_has_turned_for_home() -> void:
	var body := rig.player(Vector2i(4, 15))
	var reached: Array[float] = []
	for home: Vector2 in [Vector2.DOWN, Vector2.UP]:
		var crab := rig.creature(&"land_crab", Vector2i(4, 14))
		var look := _look(crab)
		_state(crab, &"PINCH")
		crab.facing = Vector2.DOWN
		for windup: float in [0.0, 0.4, 0.8, 0.95]:
			crab.windup = windup
			look.step(FRAME)
		crab.windup = 0.0
		crab.facing = home
		var most: float = 0.0
		for frame: int in roundi(0.3 / FRAME):
			look.step(FRAME)
			most = maxf(most, look.position.y)
		reached.append(most)
		crab.free()
	assert_gt(reached[0], CreatureMotionTuning.standard().bite_least_px, "more than the least there is")
	assert_eq(reached[1], reached[0], "and no less for having turned")
	body.free()


func test_solo_a_crab_turns_to_the_one_it_pinches() -> void:
	var body := rig.player(Vector2i(4, 15))
	var crab := rig.creature(&"land_crab", Vector2i(4, 14))
	crab.facing = Vector2.UP
	rig.run(0.2)
	assert_eq(crab.state_name(), &"PINCH")
	assert_almost_eq(crab.facing.dot((body.global_position - crab.global_position).normalized()), 1.0, 0.001, "so every screen knows whose bite it is")


func test_solo_whoever_stepped_out_of_it_sees_a_miss() -> void:
	var body := rig.player(Vector2i(4, 15))
	var crab := rig.creature(&"land_crab", Vector2i(4, 14))
	var look := _look(crab)
	_state(crab, &"PINCH")
	for windup: float in [0.0, 0.4, 0.8, 0.95, 1.0]:
		crab.windup = windup
		look.step(FRAME)
	body.global_position += Vector2(0.0, 48.0)
	var out: int = 0
	for frame: int in 60:
		look.step(FRAME)
		out += 1 if look.position != Vector2.ZERO else 0
	assert_lt(out * FRAME, 0.35, "no claw hangs in the air over nobody")
	# Nor for ever on one who stays, should the host's word never come.
	body.global_position -= Vector2(0.0, 48.0)
	crab.windup = 0.0
	look.step(FRAME)
	for windup: float in [0.4, 0.8, 1.0]:
		crab.windup = windup
		look.step(FRAME)
	for frame: int in roundi((CreatureMotionTuning.standard().bite_waits_s + 0.35) / FRAME):
		look.step(FRAME)
	assert_eq(look.position, Vector2.ZERO)
