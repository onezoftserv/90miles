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
	var ids: Array[StringName] = [TUNING.take_off_id, TUNING.touch_down_id, TUNING.dive_splash_id, TUNING.skid_id, TUNING.fall_id, TUNING.fall_in_water_id, hands.tuning.dip_id, hands.tuning.line_out_id]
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
		if entry.bite_px <= 0.0 and entry.one_shots.is_empty():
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
	look.skidded.emit()
	assert_eq(_heard(), [&"wings_up", &"wings_down", &"skid"] as Array[StringName])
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
	critter.dug_in.emit()
	assert_eq(_heard(), [critter.kind.settle_sound_id] as Array[StringName])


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
