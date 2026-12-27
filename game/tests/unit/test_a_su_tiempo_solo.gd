extends GutTest
## a-su-tiempo (audio "A sound comes when what makes it is seen") with exactly 1 player, offline, in a run started from
## the shell: a swing is heard as the arm crosses and its hurt as the blow lands, jaws and claws as they shut, wings
## as they lift and touch down, a dive in the water and not on the sand, a body as it falls, the float as it dips; and
## nothing changed by listening. Sound only.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const TUNING: CreatureSoundTuning = preload("res://resources/creature_sounds.tres")
const TILE: float = 16.0
const STEP_S: float = 0.02
const NONE: Array[StringName] = []

## Stands in for the AudioManager: what was asked for.
class Ear extends Node:
	## Each one-shot: [id, db, pan].
	var shots: Array[Array] = []
	var loops: Dictionary[StringName, float] = {}
	var pans: Dictionary[StringName, float] = {}

	func play_sfx(id: StringName, db: float = 0.0) -> void:
		shots.append([id, db, 0.0])

	func play_sfx_at(id: StringName, db: float = 0.0, pan: float = 0.0, _pitch: float = 1.0, _take: int = -1) -> void:
		shots.append([id, db, pan])

	func set_loop_level(id: StringName, level: float) -> void:
		loops[id] = level

	func set_loop_pan(id: StringName, pan: float) -> void:
		pans[id] = pan


var settings_path: String = UserTmp.path("test_a_su_tiempo_solo.cfg")
var shell: GameShell
var session: CoopSession
var body: PlayerBody
var ear: Ear
var hands: HandSounds
var beasts: CreatureSounds


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	ear = Ear.new()
	add_child_autofree(ear)
	shell = SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	shell.seed_source = func() -> int: return 7
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	WeatherManager.stop()
	session = shell.session
	body = session.body(CoopSession.HOST_ID)
	body.player_input.enabled = false
	body.auto_advance = false
	shell.island.with_creatures = false
	await wait_physics_frames(2)
	body.set_physics_process(false)
	for node: Node in session.entities.get_children():
		if node is Creature:
			node.free()
	hands = shell.hud.get_node("HandSounds") as HandSounds
	hands.set_process(false)
	hands.out.audio = ear
	beasts = shell.hud.get_node("CreatureSounds") as CreatureSounds
	beasts.set_process(false)
	beasts.audio = ear
	_run(0.2)
	_heard()


func after_each() -> void:
	AudioManager.stop_loops()
	WeatherManager.stop()
	NetManager.leave()
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


# What was heard since the last look.
func _heard() -> Array[StringName]:
	var list: Array[StringName] = []
	for shot: Array in ear.shots:
		list.append(shot[0])
	ear.shots.clear()
	return list


func _run(seconds: float) -> void:
	for i: int in roundi(seconds / STEP_S):
		hands.step(STEP_S)
		beasts.step(STEP_S)


# A creature of kind `id`, `tiles` east of the player, held still.
func _creature(id: StringName, tiles: float = 1.5) -> Creature:
	var data := GameState.content.get_entry(&"creatures", id) as CreatureData
	var creature := session.spawn_creature(data, session.to_local(body.global_position) + Vector2(tiles * TILE, 0.0))
	creature.set_physics_process(false)
	_run(STEP_S * 2.0)
	_heard()
	return creature



# This player's swing at `target` (null: at the air) with `weapon` (null: a bare hand), stopped at its start.
func _swing(target: Creature, weapon: StringName = &"") -> SwingArc:
	var toward: Vector2 = target.global_position - body.global_position if target != null else Vector2.ZERO
	session.show_swing(CoopSession.HOST_ID, toward, target != null, String(weapon))
	var arc := body.get_child(body.get_child_count() - 1) as SwingArc
	arc.set_process(false)
	await wait_process_frames(1)
	return arc


func _look(creature: Creature) -> CreatureLook:
	return creature.get_node(^"Look") as CreatureLook


# --- the data -----------------------------------------------------------------------------------

func test_every_sound_they_name_exists() -> void:
	var bank := load(SoundBank.STANDARD_PATH) as SoundBank
	var ids: Array[StringName] = [TUNING.take_off_id, TUNING.touch_down_id, TUNING.dive_splash_id, TUNING.fall_id, TUNING.fall_in_water_id, hands.tuning.dip_id, hands.tuning.line_out_id]
	ids.append_array(TUNING.swing_ids.values())
	for kind: WildlifeKind in (load("res://resources/wildlife_tuning.tres") as WildlifeTuning).kinds:
		ids.append(kind.settle_sound_id)
	for id: StringName in ids:
		assert_not_null(bank.entry(id), "%s is in the sound bank" % id)


func test_whatever_is_seen_to_bite_is_heard_to() -> void:
	var art := load("res://assets/art/creatures/creature_art.tres") as CreatureArt
	for id: StringName in GameState.content.list_ids(&"creatures"):
		var data := GameState.content.get_entry(&"creatures", id) as CreatureData
		var entry: CreatureArtEntry = art.entry(id)
		# 2026-12-27, change cuando-toca-el-agua: one that hunts swimmers bites with its whole body (HunterSwim), the
		# hammerhead too, which has no strike of its own in its sheet.
		var brain: CreatureBrain = CreatureBrain.for_behavior(data.behavior)
		var rushes: bool = brain is PatrolCircleStrike or brain is EscortStrike
		if entry.bite_px <= 0.0 and entry.one_shots.is_empty() and not rushes:
			assert_eq(data.bite_sound_id, &"", "%s is never seen to bite" % id)
		elif data.bite_sound_id.is_empty():
			var says := PackedStringArray(data.state_sound_ids.values())
			assert_true(says.has("croc_snap") or says.has("moray_bite") or says.has("shark_lunge"), "%s bites in silence" % id)


# --- a swing and its blow -----------------------------------------------------------------------

func test_a_hit_is_heard_when_its_blow_is_seen_to_land() -> void:
	var crab := _creature(&"land_crab")
	var arc: SwingArc = await _swing(crab, &"machete")
	crab.hit_serial += 1
	beasts.step(0.0)
	assert_eq(_heard(), NONE, "the arm is still going back")
	var stroke_s: float = arc.life_s * SwingArc.STROKE_FRAME / SwingArc.FRAMES
	beasts.step(stroke_s - TUNING.swing_lead_s + 0.001)
	assert_eq(_heard(), [&"swing"] as Array[StringName], "the whoosh swells into the stroke")
	beasts.step(TUNING.swing_lead_s)
	assert_eq(_heard(), NONE, "it has not landed yet")
	beasts.step(arc.life_s * SwingArc.BLOW_SHARE - stroke_s)
	assert_eq(_heard(), [&"hit_shell"] as Array[StringName], "now it hurts")
	_run(0.5)
	assert_eq(_heard(), NONE, "once")


func test_a_hurt_with_no_swing_about_is_heard_at_once() -> void:
	var crab := _creature(&"land_crab")
	crab.hit_serial += 1
	beasts.step(0.0)
	assert_eq(_heard(), [&"hit_shell"] as Array[StringName], "a trap, a fire, or a blow this screen saw already")


func test_what_a_hit_makes_it_do_waits_for_the_blow_too() -> void:
	var scorpion := _creature(&"alacran")
	var arc: SwingArc = await _swing(scorpion)
	scorpion.hit_serial += 1
	scorpion.state_id = scorpion.brain.names().find(&"BRISTLE")
	beasts.step(0.0)
	assert_eq(_heard(), NONE, "it comes out from under its stone when it is struck, and no sooner")
	beasts.step(arc.life_s * SwingArc.BLOW_SHARE + 0.001)
	assert_eq(_heard(), [&"swing_fist", &"crab_click", &"hit_shell"] as Array[StringName])


func test_a_friends_blow_that_has_landed_does_not_hurry_ones_own() -> void:
	var crab := _creature(&"land_crab")
	var first: SwingArc = await _swing(crab, &"machete")
	var second: SwingArc = await _swing(crab, &"machete")
	for own_last: bool in [true, false]:
		first._process(first.life_s * 0.6 if own_last else 0.0)
		second._process(0.0)
		if not own_last:
			body.move_child(first, second.get_index())
		assert_eq(first.blow_in_s(), 0.0)
		assert_gt(second.blow_in_s(), 0.0)
		assert_eq(SwingArc.until_blow(session, crab.global_position), second.blow_in_s(), "whichever comes first in the tree")


func test_a_fist_a_spear_and_a_throw_go_through_the_air_their_own_way() -> void:
	var crab := _creature(&"land_crab")
	for pair: Array in [[&"", &"swing_fist"], [&"spear", &"swing_thrust"], [&"machete", &"swing"]]:
		if not StringName(pair[0]).is_empty() and GameState.content.get_entry(&"items", pair[0]) == null:
			fail_test("no item %s" % pair[0])
			continue
		var arc: SwingArc = await _swing(crab, pair[0])
		beasts.step(0.2)
		assert_eq(_heard(), [pair[1]] as Array[StringName], "%s" % [pair])
		arc.free()
	var throw: SwingArc = await _swing(crab, &"pelota")
	assert_eq(throw.style, SwingArc.Style.THROW)
	beasts.step(0.2)
	assert_eq(_heard(), [&"throw_out"] as Array[StringName])


func test_a_dead_animal_is_heard_at_the_blow_and_again_as_it_comes_down() -> void:
	var crab := _creature(&"land_crab")
	var arc: SwingArc = await _swing(crab, &"machete")
	beasts.step(0.1)
	_heard()
	session.show_kill(crab.global_position, &"land_crab", crab.name)
	crab.free()
	await wait_process_frames(1)
	beasts.step(0.0)
	assert_eq(_heard(), NONE, "it stands until the blow lands")
	beasts.step(arc.life_s)
	assert_eq(_heard(), [&"creature_death"] as Array[StringName])
	arc.free()
	var fallen: FallenLook = null
	for node: Node in session.entities.get_children():
		if node is FallenLook:
			fallen = node as FallenLook
	assert_not_null(fallen)
	fallen.set_process(false)
	fallen.step(0.01)
	fallen.step(CreatureMotionTuning.standard().fall_s)
	assert_eq(_heard(), [&"body_fall"] as Array[StringName])


func test_a_boa_killed_in_the_scrub_falls_on_the_ground_and_a_shark_goes_under() -> void:
	for pair: Array in [[&"boa", &"body_fall"], [&"reef_shark", &"drop_plop"]]:
		var beast := _creature(pair[0])
		await wait_process_frames(2)
		session.show_kill(beast.global_position, pair[0], beast.name)
		beast.free()
		var fallen: FallenLook = null
		for node: Node in session.entities.get_children():
			fallen = node as FallenLook if node is FallenLook and (node as FallenLook).id == pair[0] else fallen
		assert_not_null(fallen)
		fallen.set_process(false)
		await wait_process_frames(1)
		_run(0.1)
		_heard()
		fallen.step(0.01)
		fallen.step(CreatureMotionTuning.standard().fall_s)
		assert_eq(_heard(), [pair[1]] as Array[StringName], "%s" % [pair])


# --- what an animal is seen to do ---------------------------------------------------------------

func test_claws_are_heard_as_they_shut_and_from_their_side() -> void:
	var crab := _creature(&"land_crab", 6.0)
	_look(crab).snapped.emit()
	assert_eq(ear.shots.size(), 1)
	assert_eq(ear.shots[0][0], &"crab_pinch")
	assert_gt(float(ear.shots[0][2]), 0.0, "from the east")
	_heard()
	var croc := _creature(&"cocodrilo", 6.0)
	_look(croc).snapped.emit()
	assert_eq(_heard(), NONE, "its state says it already")


func test_a_bird_lifts_lands_and_dives() -> void:
	var gull := _creature(&"seagull")
	var look: CreatureLook = _look(gull)
	look.took_off.emit()
	look.landed.emit()
	assert_eq(_heard(), [&"wings_up", &"wings_down"] as Array[StringName])
	assert_false(BeastFx.over_water(gull))
	look.splashed.emit()
	assert_eq(_heard(), NONE, "a dive that ends on the sand has no splash")
	gull.position = _water()
	look.splashed.emit()
	assert_eq(_heard(), [&"bird_splash"] as Array[StringName])


func test_one_out_of_hearing_is_not_heard() -> void:
	var gull := _creature(&"seagull", TUNING.hear_tiles + 5.0)
	_look(gull).took_off.emit()
	_look(gull).snapped.emit()
	assert_eq(_heard(), NONE)


func test_the_flock_comes_down_and_the_crabs_dig_in() -> void:
	var world := shell.hud.get_node("WorldSounds") as WorldSounds
	world.set_process(false)
	world.audio = ear
	var view: WildlifeView = null
	for node: Node in get_tree().get_nodes_in_group(WildlifeView.GROUP):
		view = node as WildlifeView if view == null and not (node as WildlifeView).critters.is_empty() else view
	assert_not_null(view, "the island has its small animals")
	world.step(STEP_S)
	_heard()
	var critter := view.critters[0] as WildlifeCritter
	critter.global_position = body.global_position
	critter.landed.emit()
	assert_eq(_heard(), [critter.kind.settle_sound_id] as Array[StringName])
	critter.digs.emit()
	assert_eq(_heard(), [critter.kind.settle_sound_id] as Array[StringName])


func test_a_dog_is_heard_to_brake_and_a_crab_is_not() -> void:
	_look(_creature(&"perro_jibaro")).skidded.emit()
	assert_eq(_heard(), [&"skid"] as Array[StringName])
	_look(_creature(&"raid_crab")).skidded.emit()
	assert_eq(_heard(), NONE, "a night raid stops and goes sixty times a minute")


# At 60 frames a second the drawn height is 0 a frame before the landing is over: it is told all the same, once.
func test_a_bird_that_lands_is_heard_at_any_frame_rate() -> void:
	for height: float in [8.0, 15.0, 22.0]:
		for fps: float in [30.0, 60.0, 75.0, 144.0]:
			var flight := BirdFlight.new(CreaturePace.new(&"pajarito"))
			var up: int = 0
			var down: int = 0
			for frame: int in roundi(6.0 * fps):
				var second: float = frame / fps
				var aloft: bool = second >= 1.0 and second < 3.5
				flight.step(1.0 / fps, height if aloft else 0.0, false, false, 0.0, not aloft)
				up += int(flight.took_off)
				down += int(flight.landed)
			assert_eq([up, down], [1, 1], "from %d px at %d frames a second" % [roundi(height), roundi(fps)])
	# A gull in the air goes up to its palm and sits there: a landing too. Another height in the air is none.
	for perched: bool in [true, false]:
		var flight := BirdFlight.new(CreaturePace.new(&"seagull"))
		var down: int = 0
		for frame: int in 180:
			var aloft: bool = frame < 60 or not perched
			flight.step(1.0 / 60.0, 15.0 if frame < 60 else 39.0, false, false, 0.0, not aloft)
			down += int(flight.landed)
		assert_eq(down, 1 if perched else 0)


func test_a_gull_that_comes_back_beside_the_raft_lands_on_nothing() -> void:
	var kind: WildlifeKind = null
	for one: WildlifeKind in (load("res://resources/wildlife_tuning.tres") as WildlifeTuning).kinds:
		kind = one if one.at_sea > 0 else kind
	assert_not_null(kind)
	for at_sea: bool in [true, false]:
		var gull := WildlifeCritter.make(kind, Vector2.ZERO, 0.1)
		gull.at_sea = at_sea
		add_child_autofree(gull)
		watch_signals(gull)
		var fright := PackedVector3Array([Vector3(8.0, 0.0, 40.0)])
		for frame: int in roundi((kind.return_s + 30.0) * 10.0):
			gull.step(0.1, fright if frame < 10 else PackedVector3Array(), PackedVector2Array(), true)
		assert_eq([gull.scatters, gull.state], [1, WildlifeCritter.State.IDLE], "it came back")
		assert_signal_emit_count(gull, "landed", 0 if at_sea else 1)


func test_a_crab_is_heard_as_it_begins_to_dig() -> void:
	var kind: WildlifeKind = null
	for one: WildlifeKind in (load("res://resources/wildlife_tuning.tres") as WildlifeTuning).kinds:
		kind = one if one.escape == WildlifeKind.Escape.BURROW else kind
	assert_not_null(kind)
	var crab := WildlifeCritter.make(kind, Vector2.ZERO, 0.1)
	add_child_autofree(crab)
	var told: Array[StringName] = []
	crab.digs.connect(func() -> void: told.append(&"digs"))
	crab.dug_in.connect(func() -> void: told.append(&"in"))
	var began_s: float = -1.0
	var second: float = 0.0
	while not told.has(&"in") and second < 10.0:
		crab.step(1.0 / 60.0, PackedVector3Array([Vector3(8.0, 0.0, 40.0)]), PackedVector2Array(), true)
		second += 1.0 / 60.0
		began_s = second if told.size() == 1 and began_s < 0.0 else began_s
	assert_eq(told, [&"digs", &"in"] as Array[StringName], "once each")
	assert_almost_eq(second - began_s, kind.burrow_s, 0.05, "a scoop with each picture of it")


# --- the line -----------------------------------------------------------------------------------

func test_the_float_is_heard_at_a_nibble_and_as_it_leaves_the_water() -> void:
	var fishing: FishingLook = (body.get_node(^"Look") as PlayerLook).hands.fishing
	var at: Vector2 = body.global_position + Vector2(3.0 * TILE, 0.0)
	fishing.kind = FishingLook.Kind.LINE
	fishing.ended_s = -1.0
	fishing.splashed.emit(at)
	assert_eq(_heard(), NONE, "the cast's own sound has its plop")
	fishing.float_dipped.emit(at)
	assert_eq(_heard(), [&"float_dip"] as Array[StringName])
	fishing.ended_s = 0.0
	fishing.splashed.emit(at)
	assert_eq(_heard(), [&"float_plop"] as Array[StringName], "the line comes back")
	fishing.kind = FishingLook.Kind.SPEAR
	fishing.splashed.emit(at)
	assert_eq(_heard(), NONE, "a spear has its own jab")
	fishing.kind = FishingLook.Kind.NONE


# --- only listening -----------------------------------------------------------------------------

func test_listening_changes_nothing() -> void:
	var crab := _creature(&"land_crab")
	var before: Array = [crab.position, crab.health_left, crab.hit_serial, crab.state_id, body.position, body.meters.health]
	var arc: SwingArc = await _swing(crab, &"machete")
	_look(crab).snapped.emit()
	_run(0.5)
	assert_eq([crab.position, crab.health_left, crab.hit_serial, crab.state_id, body.position, body.meters.health], before)
	assert_false(arc.is_queued_for_deletion())


# The nearest deep water to the player, in the session's coordinates.
func _water() -> Vector2:
	var from := Vector2i((body.position / TILE).floor())
	for ring: int in range(1, 60):
		for x: int in range(-ring, ring + 1):
			for y: int in [-ring, ring]:
				for cell: Vector2i in [from + Vector2i(x, y), from + Vector2i(y, x)]:
					if TerrainQuery.is_water(session.terrain.terrain_at(cell)) and Vector2(cell - from).length() < TUNING.hear_tiles - 2.0:
						return (Vector2(cell) + Vector2(0.5, 0.5)) * TILE
	fail_test("no water near")
	return body.position
