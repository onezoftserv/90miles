extends GutTest
## cuando-toca-el-agua at sea (audio "A fall is heard as the body reaches the water", "Riders are heard", "People and places
## are heard", "What is slapped down or thrown is heard to land when it is seen to", "What has no room at sea is heard
## falling in", "Fins, mats and the current are heard", "Creature voices are data") with exactly 1 player, offline, and with
## friends in one session without a network: every drawing and every listener is stepped by hand, a sixtieth of a second at
## a time, so the times are exact.
## The island's side of the change is in test_cuando_toca_el_agua_isla_solo.gd. Sound only.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const SEA: SeaSoundTuning = preload("res://resources/sea_sounds.tres")
const BEASTS: CreatureSoundTuning = preload("res://resources/creature_sounds.tres")
const STEP_S: float = 1.0 / 60.0
const HOST: int = CoopSession.HOST_ID
const MATE: int = 2
const E := CrossingBeat.Side.EAST
const Rider := Crossing.Rider

## Stands in for the AudioManager: what was asked for, and when.
class Ear extends Node:
	var bank: SoundBank = load(SoundBank.STANDARD_PATH) as SoundBank
	var now_s: float = 0.0
	## Each one-shot: [id, db, pan, second].
	var shots: Array[Array] = []

	func play_sfx(id: StringName, db: float = 0.0) -> void:
		shots.append([id, db, 0.0, now_s])

	func play_sfx_at(id: StringName, db: float = 0.0, pan: float = 0.0, _pitch: float = 1.0, _take: int = -1, _guard: StringName = &"") -> void:
		shots.append([id, db, pan, now_s])

	func set_loop_level(_id: StringName, _level: float) -> void:
		pass

	func set_loop_pan(_id: StringName, _pan: float) -> void:
		pass

	func loop_pan(_id: StringName) -> float:
		return 0.0

	func of(id: StringName) -> Array[Array]:
		return shots.filter(func(shot: Array) -> bool: return shot[0] == id)

	func count(id: StringName) -> int:
		return of(id).size()

	## The second at which `id` was first heard, or -1.
	func at(id: StringName) -> float:
		return float(of(id)[0][3]) if count(id) > 0 else -1.0


var settings_path: String = UserTmp.path("test_cuando_toca_el_agua_solo.cfg")
var ear: Ear
var hull: SeaSounds
var signs: SeaSigns
var world: WorldSounds
var beasts: CreatureSounds
# All of them, in the order they run.
var ears: Array[Node] = []


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(120.0)
	ear = Ear.new()
	add_child_autofree(ear)


func after_each() -> void:
	WeatherManager.stop()
	FixtureRoutes.take_out()
	NetManager.leave()
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


# A raft with `players` aboard, heard by the first of them with all that listens at sea. Nothing runs by itself.
func _raft(players: int = 1, beats: Array[RefCounted] = [], route: StringName = &"raft") -> Crossing:
	var crossing := CrossingRig.make(self, route, players, 100.0, 90.0, beats)
	crossing.set_physics_process(false)
	CrossingSharks.of(crossing).set_process(false)
	for peer: int in crossing.peers():
		var body := crossing.body_of(peer)
		body.auto_advance = false
		body.set_physics_process(false)
		_look(body).set_process(false)
	hull = SeaSounds.new()
	hull.out.audio = ear
	signs = SeaSigns.new()
	signs.out.audio = ear
	world = WorldSounds.new()
	world.audio = ear
	beasts = CreatureSounds.new()
	beasts.audio = ear
	ears = [hull, signs, world, beasts]
	for node: Node in ears:
		add_child_autofree(node)
		node.set_process(false)
		node.call(&"bind", crossing.session(), HOST)
	_run(crossing, 0.1, false)
	ear.shots.clear()
	ear.now_s = 0.0
	return crossing


func _look(body: PlayerBody) -> PlayerLook:
	return body.get_node(^"Look") as PlayerLook


# `seconds` of the crossing as a peer lives them: the rules, then every drawing (unless `drawn` is false), then the ears.
func _run(crossing: Crossing, seconds: float, drawn: bool = true, each: Callable = Callable()) -> void:
	for i: int in roundi(seconds / STEP_S):
		crossing.advance(STEP_S)
		ear.now_s += STEP_S
		if drawn:
			CrossingRide.of(crossing).step(STEP_S)
			for peer: int in crossing.peers():
				_look(crossing.body_of(peer)).step(STEP_S)
			CrossingSharks.of(crossing).step(STEP_S)
		for node: Node in ears:
			node.call(&"step", STEP_S)
		if each.is_valid():
			each.call()


# When the drawing of `body` is seen to go through the water, from now on.
func _plunges_of(body: PlayerBody) -> Array[float]:
	var seen: Array[float] = []
	_look(body).water.plunged.connect(func(_at: Vector2, _hard: bool) -> void: seen.append(ear.now_s))
	return seen


# --- the data --------------------------------------------------------------------------------------

func test_what_waits_for_a_picture_waits_longer_than_any_picture_lasts() -> void:
	var water: WaterTuning = WaterTuning.standard()
	var longest: float = maxf(water.fall_s, maxf(water.cliff_s, water.step_off_s))
	for late_s: float in [SEA.splash_late_s, BEASTS.splash_late_s, (load("res://resources/hand_sounds.tres") as HandSoundTuning).splash_late_s]:
		assert_gt(late_s, longest, "it never speaks before the picture")
	assert_gt(SEA.plop_after_s, longest, "what was in their hand goes in after them")
	assert_eq(SEA.problems(), PackedStringArray())
	assert_eq(BEASTS.problems(), PackedStringArray())


# --- a body that falls in -------------------------------------------------------------------------

func test_solo_the_splash_comes_as_the_body_is_seen_to_reach_the_water() -> void:
	var crossing := _raft()
	_run(crossing, 0.5)
	ear.shots.clear()
	var seen := _plunges_of(crossing.body_of(HOST))
	var from_s: float = ear.now_s
	crossing.throw_in(HOST)
	_run(crossing, 3.0)
	assert_eq(seen.size(), 1, "one fall is drawn")
	assert_eq(ear.count(SEA.fall_id), 1, "and heard once: %s" % [ear.shots])
	assert_almost_eq(ear.at(SEA.fall_id), seen[0], STEP_S * 1.5, "in the frame of the picture")
	assert_between(ear.at(SEA.fall_id) - from_s, 0.2, 0.5, "not while they are in the air")
	assert_eq(float(ear.of(SEA.fall_id)[0][1]), 0.0, "their own")


func test_solo_a_fall_nobody_sees_drawn_is_heard_once_all_the_same() -> void:
	for looks: bool in [true, false]:
		var crossing := _raft()
		if not looks:
			_look(crossing.body_of(HOST)).free()
		ear.shots.clear()
		var from_s: float = ear.now_s
		crossing.throw_in(HOST)
		_run(crossing, 3.0, false)
		assert_eq(ear.count(SEA.fall_id), 1, "a look: %s" % looks)
		assert_almost_eq(ear.at(SEA.fall_id) - from_s, SEA.splash_late_s, STEP_S * 2.0)
		_put_away(crossing)


# The listeners of one crossing, before the next.
func _put_away(crossing: Crossing) -> void:
	for node: Node in ears:
		node.free()
	crossing.get_parent().free()


func test_solo_whoever_is_back_on_the_planks_first_made_no_splash() -> void:
	var crossing := _raft()
	crossing.throw_in(HOST)
	_run(crossing, 0.05)
	crossing.bring_aboard(HOST)
	_run(crossing, 2.0)
	assert_eq([ear.count(SEA.fall_id), ear.count(SEA.climb_id)], [0, 1])
	# And the next fall is a fall again.
	crossing.throw_in(HOST)
	_run(crossing, 2.0)
	assert_eq(ear.count(SEA.fall_id), 1)


func test_solo_the_raft_that_breaks_under_a_falling_rider_is_everybodys_splash() -> void:
	var crossing := _raft()
	crossing.throw_in(HOST)
	_run(crossing, 0.1)
	crossing.hit_vessel(crossing.integrity.value)
	_run(crossing, 2.0)
	assert_eq(ear.count(SEA.break_id), 1)
	assert_eq(ear.count(SEA.fall_id), 0, "%s" % [ear.shots])


func test_solo_a_swell_that_breaks_the_raft_splashes_for_whoever_it_sweeps() -> void:
	for drawn: bool in [true, false]:
		var crossing := _raft(1, [CrossingBeat.create(4.0, CrossingBeat.Kind.SWELL, 0, E)] as Array[RefCounted])
		crossing.integrity.value = 10.0
		_run(crossing, 7.0, drawn)
		assert_true(crossing.integrity.broken, "its blow is more than she had left")
		assert_eq(crossing.rider_state(HOST), Rider.IN_WATER)
		assert_eq([ear.count(BEASTS.swell_crash_id), ear.count(SEA.break_id)], [1, 1])
		assert_eq([ear.count(BEASTS.swell_swept_id), ear.count(SEA.fall_id)], [0, 0], "drawn: %s, the raft that comes apart is their splash: %s" % [drawn, ear.shots])
		_put_away(crossing)
		ear.shots.clear()


func test_a_friend_in_the_same_session_falls_in_softer_and_in_time_too() -> void:
	var crossing := _raft(2)
	_run(crossing, 0.5)
	ear.shots.clear()
	var seen := _plunges_of(crossing.body_of(MATE))
	crossing.throw_in(MATE)
	_run(crossing, 3.0)
	assert_eq(seen.size(), 1)
	assert_eq(ear.count(SEA.fall_id), 1)
	assert_almost_eq(ear.at(SEA.fall_id), seen[0], STEP_S * 1.5)
	assert_almost_eq(float(ear.of(SEA.fall_id)[0][1]), SEA.mate_db, 0.6)


# --- a swell ---------------------------------------------------------------------------------------

func test_solo_a_swell_crashes_now_and_whoever_it_sweeps_splashes_as_they_land() -> void:
	for drawn: bool in [true, false]:
		var crossing := _raft(1, [CrossingBeat.create(4.0, CrossingBeat.Kind.SWELL, 0, E)] as Array[RefCounted])
		var seen := _plunges_of(crossing.body_of(HOST))
		var swept_s: Array[float] = []
		_run(crossing, 8.0, drawn, func() -> void:
			if swept_s.is_empty() and crossing.rider_state(HOST) == Rider.IN_WATER:
				swept_s.append(ear.now_s))
		assert_eq(swept_s.size(), 1, "nobody held on")
		assert_eq([ear.count(BEASTS.swell_crash_id), ear.count(BEASTS.swell_swept_id), ear.count(SEA.fall_id)], [1, 1, 0], "one crash, one splash and no other: %s" % [ear.shots])
		assert_almost_eq(ear.at(BEASTS.swell_crash_id), swept_s[0], STEP_S * 1.5, "the sea breaks at once")
		var due_s: float = seen[0] if drawn else swept_s[0] + BEASTS.splash_late_s
		assert_almost_eq(ear.at(BEASTS.swell_swept_id), due_s, STEP_S * 2.5, "drawn: %s" % drawn)
		assert_gt(ear.at(BEASTS.swell_swept_id) - ear.at(BEASTS.swell_crash_id), 0.2)
		_put_away(crossing)
		ear.shots.clear()


func test_a_friend_swept_off_beside_you_has_a_splash_of_their_own() -> void:
	var crossing := _raft(2, [CrossingBeat.create(4.0, CrossingBeat.Kind.SWELL, 0, E)] as Array[RefCounted])
	_run(crossing, 8.0)
	assert_eq([crossing.rider_state(HOST), crossing.rider_state(MATE)], [Rider.IN_WATER, Rider.IN_WATER])
	assert_eq([ear.count(BEASTS.swell_swept_id), ear.count(SEA.fall_id)], [1, 1], "yours is the big one, theirs the soft")
	assert_almost_eq(float(ear.of(SEA.fall_id)[0][1]), SEA.mate_db, 0.6)


# --- things that fall in ---------------------------------------------------------------------------

func test_solo_a_thing_thrown_over_plops_where_it_lands_and_when() -> void:
	var crossing := _raft()
	var body := crossing.body_of(HOST)
	body.inventory.add(&"rope", 1)
	_run(crossing, 0.5)
	ear.shots.clear()
	var from_s: float = ear.now_s
	crossing.session().set_down_for(HOST, 0)
	assert_eq(crossing.overboard.adrift.size(), 1)
	_run(crossing, 2.0)
	assert_eq(ear.count(SEA.plop_id), 1)
	assert_almost_eq(ear.at(SEA.plop_id) - from_s, AdriftPoint.FLY_S, STEP_S * 2.0, "as its picture lands")
	var way: float = crossing.overboard.position_of(crossing, crossing.overboard.adrift[0]).x - body.global_position.x
	assert_eq(signf(float(ear.of(SEA.plop_id)[0][2])), signf(way), "from the side it floats on")


func test_solo_what_was_caught_in_the_air_never_fell_in() -> void:
	var crossing := _raft()
	crossing.body_of(HOST).inventory.add(&"rope", 1)
	_run(crossing, 0.5)
	crossing.session().set_down_for(HOST, 0)
	_run(crossing, 0.1)
	crossing.overboard.take(crossing, int(crossing.overboard.adrift[0]["id"]), HOST)
	_run(crossing, 2.0)
	assert_eq(ear.count(SEA.plop_id), 0)


func test_solo_what_they_held_goes_in_after_them() -> void:
	var crossing := _raft()
	var body := crossing.body_of(HOST)
	for slot: InventorySlot in body.inventory.slots:
		slot.clear()
	body.inventory.add(&"rope", 1)
	body.held_slot = 0
	_run(crossing, 0.5)
	ear.shots.clear()
	crossing.throw_in(HOST)
	assert_true(crossing.overboard.dropped_at.has(HOST), "it left their hand")
	body.global_position = crossing.deck_center() + Vector2(120.0, -120.0)
	_run(crossing, 2.0)
	assert_eq([ear.count(SEA.fall_id), ear.count(SEA.plop_id)], [1, 1])
	assert_gte(ear.at(SEA.plop_id), ear.at(SEA.fall_id), "two splashes, in their order")


# --- a shark ---------------------------------------------------------------------------------------

func _shark(at_s: float, players: int = 1) -> Crossing:
	return _raft(players, [CrossingBeat.create(at_s, CrossingBeat.Kind.SHARK_PASS, 0, E)] as Array[RefCounted])


# When each part of the pass is seen, by the signals of its drawing.
func _shark_seen(crossing: Crossing) -> Dictionary[StringName, Array]:
	var seen: Dictionary[StringName, Array] = {&"lunged": [], &"bit": []}
	CrossingSharks.of(crossing).lunged.connect(func(_at: Vector2) -> void: seen[&"lunged"].append(ear.now_s))
	CrossingSharks.of(crossing).bit.connect(func(_at: Vector2, _swimmer: bool) -> void: seen[&"bit"].append(ear.now_s))
	return seen


func _said() -> Array[int]:
	return [ear.count(SEA.fin_id), ear.count(SEA.lunge_id), ear.count(SEA.bite_id)]


func test_solo_one_pass_at_the_raft_is_one_fin_one_rush_and_no_jaws() -> void:
	var crossing := _shark(7.0)
	var seen := _shark_seen(crossing)
	_run(crossing, 13.0)
	assert_eq([seen[&"lunged"].size(), seen[&"bit"].size()], [1, 1], "it is drawn to rush and to strike")
	assert_eq(_said(), [1, 1, 0], "one shark sounds like one, and the hull says the bite: %s" % [ear.shots])
	assert_almost_eq(ear.at(SEA.lunge_id), float(seen[&"lunged"][0]), STEP_S * 1.5, "as it is drawn to")
	var hits: int = 0
	for id: StringName in [SEA.hit_id, SEA.hit_sticks_id, SEA.hit_rock_id, SEA.hit_big_id]:
		hits += ear.count(id)
	assert_eq(hits, 1)


func test_solo_jaws_shut_on_a_swimmer_as_they_are_seen_to() -> void:
	var crossing := _shark(6.0)
	var body := crossing.body_of(HOST)
	crossing.throw_in(HOST)
	body.global_position = Vector2(crossing.deck_rect().end.x + 3.0, crossing.deck_center().y)
	body.meters.set_status(DataEnums.Status.BLEEDING, true)
	var seen := _shark_seen(crossing)
	_run(crossing, 12.0)
	assert_eq(seen[&"bit"].size(), 1)
	assert_eq(_said(), [1, 1, 1], "%s" % [ear.shots])
	assert_almost_eq(ear.at(SEA.bite_id), float(seen[&"bit"][0]), STEP_S * 1.5)
	assert_gt(ear.at(SEA.bite_id), ear.at(SEA.lunge_id), "it comes, and then it bites")


# One player's raft, launched from the shell as a player does it, with one shark on its way.
func _shell_with_a_shark(at_s: float) -> GameShell:
	var shell := SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	WeatherManager.stop()
	var body := shell.session.body(HOST)
	body.player_input.enabled = false
	var site := shell.session.get_node("RaftSite") as BuildSite
	body.global_position = site.global_position
	body.inventory.add(&"driftwood", 6)
	body.inventory.add(&"inner_tube", 2)
	body.inventory.add(&"rope", 3)
	site.deposit(body)
	site.work(1.0)
	(shell.session.get_node("Raft") as Raft).interactable.interacted.emit(body)
	var crossing := shell.crossings[0] as Crossing
	crossing.set_physics_process(false)
	crossing.plan = CrossingPlan.create(60.0, [CrossingBeat.create(at_s, CrossingBeat.Kind.SHARK_PASS, 0, E)] as Array[RefCounted])
	return shell


# In the water, bleeding, with less health than a bite takes.
func _at_its_mercy(crossing: Crossing, peer: int) -> PlayerBody:
	var body := crossing.body_of(peer)
	crossing.throw_in(peer)
	body.global_position = Vector2(crossing.deck_rect().end.x + 3.0, crossing.deck_center().y)
	body.meters.set_status(DataEnums.Status.BLEEDING, true)
	body.meters.health = crossing.tuning.shark_swimmer_damage - 5.0
	body.meters.solo = true
	return body


func test_solo_the_bite_that_ends_the_run_is_heard_though_the_hud_goes_with_it() -> void:
	# A hair past a step of the clock, as nearly every beat is.
	var shell := _shell_with_a_shark(6.01)
	var crossing := shell.crossings[0] as Crossing
	await wait_physics_frames(3)
	var body := crossing.body_of(HOST)
	body.auto_advance = false
	body.set_physics_process(false)
	var sharks := CrossingSharks.of(crossing)
	sharks.set_process(false)
	signs = shell.hud.get_node("SeaSigns") as SeaSigns
	signs.set_process(false)
	signs.out.audio = ear
	_at_its_mercy(crossing, HOST)
	var seen := _shark_seen(crossing)
	for i: int in roundi(8.0 / STEP_S):
		# The rules, and only then what is drawn and heard.
		crossing.advance(STEP_S)
		if body.meters.dead:
			break
		sharks.step(STEP_S)
		signs.step(STEP_S)
	assert_true(body.meters.dead, "alone at sea nobody has a second wind")
	assert_eq(shell.flow, GameShell.Flow.SUMMARY)
	assert_eq(seen[&"bit"].size(), 0, "its jaws are not drawn shut yet")
	await wait_process_frames(2)
	assert_false(is_instance_valid(signs), "and the HUD is gone, with whoever listened to that")
	for i: int in 30:
		sharks.step(STEP_S)
	assert_eq(seen[&"bit"].size(), 1, "the last picture shows them")
	assert_eq(ear.count(SEA.bite_id), 1, "%s" % [ear.shots])


func test_solo_a_last_bite_is_heard_once_where_the_ears_live_on() -> void:
	# The rules bite and the jaws are drawn in one frame.
	var crossing := _shark(6.01)
	var body := _at_its_mercy(crossing, HOST)
	var seen := _shark_seen(crossing)
	_run(crossing, 9.0)
	assert_true(body.meters.dead)
	assert_eq([seen[&"bit"].size(), ear.count(SEA.bite_id)], [1, 1], "%s" % [ear.shots])


func test_solo_any_other_death_in_the_water_has_no_jaws() -> void:
	for how: StringName in [DeathCause.DROWNING, CreatureThreats.SHARK_ID]:
		var crossing := _shark(60.0)
		var body := _at_its_mercy(crossing, HOST)
		_run(crossing, 1.0)
		if how == CreatureThreats.SHARK_ID:
			# Bitten some time ago, and it is only now that nobody came.
			body.meters.downed_bonus_s = 1.0
		body.meters.harm(100.0, how)
		if how == CreatureThreats.SHARK_ID:
			assert_true(body.meters.last_stand)
			body.meters._die(how)
		_run(crossing, 1.0)
		assert_true(body.meters.dead)
		assert_eq(ear.count(SEA.bite_id), 0, how)
		_put_away(crossing)
		ear.shots.clear()


func test_whoever_watches_the_last_of_their_party_hears_the_bite_that_takes_them() -> void:
	var crossing := _shark(6.0, 2)
	var body := _at_its_mercy(crossing, MATE)
	crossing.body_of(HOST).meters.dead = true
	crossing.session().watched = body
	_run(crossing, 9.0)
	assert_true(body.meters.dead)
	assert_eq(ear.count(SEA.bite_id), 1, "%s" % [ear.shots])


func test_solo_a_shark_with_nobody_to_bite_never_goes_for_them() -> void:
	var crossing := _shark(6.0)
	crossing.hit_vessel(crossing.integrity.value)
	_run(crossing, 12.0)
	assert_eq(_said(), [1, 0, 0], "it looks and it goes: %s" % [ear.shots])


func test_solo_a_pass_that_is_not_drawn_goes_by_its_clock() -> void:
	var crossing := _shark(6.0)
	# With no picture there is no animal that stands for it, and that one speaks for itself.
	ears.erase(beasts)
	_run(crossing, 10.0, false)
	assert_eq(_said(), [1, 1, 0])
	assert_almost_eq(ear.at(SEA.lunge_id), 6.0 - SEA.lunge_lead_s, STEP_S * 10.0)


# The animal the rules keep for the pass that is drawn, or null.
func _stand_in(crossing: Crossing) -> Creature:
	for node: Node in crossing.session().entities.get_children():
		if node is Creature and CrossingSharks.stands_in(crossing.session(), node as Creature):
			return node as Creature
	return null


func test_solo_the_animal_of_a_pass_is_still_heard_hurt() -> void:
	var crossing := _shark(6.0)
	_run(crossing, 5.6)
	var stands := _stand_in(crossing)
	assert_not_null(stands, "the rules keep an animal for the pass")
	if stands == null:
		return
	ear.shots.clear()
	stands.hit_serial += 1
	_run(crossing, 0.3)
	var hurt: StringName = stands.data.hurt_sound_id if not stands.data.hurt_sound_id.is_empty() else BEASTS.default_hurt_id
	assert_eq(ear.count(hurt), 1, "%s" % [ear.shots])


func test_solo_a_shark_killed_in_its_pass_is_heard_to_die_and_not_to_rush() -> void:
	var crossing := _shark(6.0)
	_run(crossing, 5.0)
	var stands := _stand_in(crossing)
	assert_not_null(stands)
	if stands == null:
		return
	# Its own look has a picture by then, as in the game.
	(stands.get_node(^"Look") as CreatureLook).step(STEP_S)
	var died: StringName = stands.data.death_sound_id
	assert_false(died.is_empty())
	ear.shots = ear.shots.filter(func(shot: Array) -> bool: return shot[0] != died)
	stands.struck(9999.0, crossing.body_of(HOST))
	await wait_process_frames(2)
	assert_true(CrossingSharks.of(crossing).shown(0).felled)
	# Past the moment of its strike.
	_run(crossing, 5.0)
	assert_eq(_said(), [1, 0, 0], "nothing goes for them: %s" % [ear.shots])
	assert_eq(ear.count(died), 1, "the rider killed it, and hears that")


# Another thread's reader, 2026-12-27: the rules bring nothing once the small shark that stands for the tiger is dead.
func test_solo_the_tiger_turns_and_goes_as_her_small_shark_is_killed() -> void:
	var crossing := _shark(6.0)
	crossing.boss_pass = 0
	var seen := _shark_seen(crossing)
	_run(crossing, 5.0)
	var stands := _stand_in(crossing)
	assert_not_null(stands)
	if stands == null:
		return
	(stands.get_node(^"Look") as CreatureLook).step(STEP_S)
	stands.struck(9999.0, crossing.body_of(HOST))
	await wait_process_frames(2)
	_run(crossing, 0.2)
	var her: CrossingSharks.Shown = CrossingSharks.of(crossing).shown(0)
	assert_eq(her.data.id, &"el_tigre")
	assert_false(her.felled, "she is not dead")
	assert_eq(her.part, SharkPass.Part.FLEEING, "she turns")
	assert_eq(ear.count(SEA.shooed_id), 1, "and is heard to go: %s" % [ear.shots])
	var whole: float = crossing.integrity.value
	_run(crossing, 5.0)
	assert_eq(crossing.integrity.value, whole, "the rules bring nothing")
	assert_eq([seen[&"lunged"].size(), seen[&"bit"].size()], [0, 0], "and nothing is seen to")
	assert_eq([ear.count(SEA.boss_fin_id), ear.count(SEA.lunge_id), ear.count(SEA.bite_id), ear.count(SEA.shooed_id)], [1, 0, 0, 1], "nor heard: %s" % [ear.shots])
	assert_false(her.sprite.visible)


func test_solo_the_tiger_who_has_struck_goes_her_own_way() -> void:
	var crossing := _shark(6.0)
	crossing.boss_pass = 0
	_run(crossing, 6.3)
	var stands := _stand_in(crossing)
	assert_not_null(stands)
	if stands == null:
		return
	(stands.get_node(^"Look") as CreatureLook).step(STEP_S)
	stands.struck(9999.0, crossing.body_of(HOST))
	await wait_process_frames(2)
	_run(crossing, 0.3)
	assert_ne(CrossingSharks.of(crossing).shown(0).part, SharkPass.Part.FLEEING)
	assert_eq(ear.count(SEA.shooed_id), 0, "%s" % [ear.shots])


func test_solo_a_hammerhead_that_swims_under_the_raft_speaks_for_itself() -> void:
	var crossing := _raft()
	var cornuda := GameState.content.get_entry(&"creatures", &"cornuda") as CreatureData
	var riders := CrossingCreatures.attach(crossing, DataEnums.ChainFamily.COAST, DataEnums.DistanceBand.FAR, [cornuda] as Array[CreatureData])
	if riders.creatures().is_empty():
		riders.place([cornuda] as Array[CreatureData])
	var shark: Creature = riders.creatures()[0]
	var look := shark.get_node(^"Look") as CreatureLook
	shark.set_physics_process(false)
	look.set_process(false)
	var body := crossing.body_of(HOST)
	crossing.throw_in(HOST)
	body.movement_state = MovementStep.Move.SWIM
	_run(crossing, STEP_S * 2.0)
	ear.shots.clear()
	var bites: Array[float] = []
	look.swim.bit.connect(func(_at: Vector2) -> void: bites.append(ear.now_s))
	for step: int in 60 * 8:
		shark.advance(STEP_S)
		look.step(STEP_S)
		for node: Node in ears:
			node.call(&"step", STEP_S)
		ear.now_s += STEP_S
	assert_false(CrossingSharks.stands_in(crossing.session(), shark), "it is no pass")
	assert_eq(bites.size(), 1)
	assert_eq([ear.count(BEASTS.lunge_id), ear.count(cornuda.bite_sound_id)], [1, 1], "%s" % [ear.shots])
	assert_almost_eq(ear.at(cornuda.bite_sound_id), bites[0], STEP_S * 1.5)


func test_listening_changes_nothing() -> void:
	var ends: Array[Array] = []
	for listened: bool in [false, true]:
		var crossing := _raft(1, [CrossingBeat.create(5.0, CrossingBeat.Kind.SHARK_PASS, 0, E), CrossingBeat.create(12.0, CrossingBeat.Kind.SWELL, 0, E)] as Array[RefCounted])
		for i: int in roundi(16.0 / STEP_S):
			if listened:
				_run(crossing, STEP_S)
			else:
				crossing.advance(STEP_S)
		var body := crossing.body_of(HOST)
		ends.append([crossing.integrity.value, crossing.elapsed_s, crossing.rider_state(HOST), body.global_position - crossing.origin, body.meters.value(DataEnums.Meter.HEALTH), crossing.play_state()])
		_put_away(crossing)
	assert_eq(ends[0], ends[1])
