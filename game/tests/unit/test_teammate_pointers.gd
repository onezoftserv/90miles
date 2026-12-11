extends GutTest
## teammate-pointers, ui-shell "Off-screen teammate pointers": where a pointer goes when its place
## is taken, where a downed teammate's name goes, and, with exactly 1 player, offline, that there
## is nothing to point at while the raft-site arrow works as before.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const FRAME: Rect2 = Rect2(8.0, 96.0, 624.0, 204.0)

var settings_path: String = UserTmp.path("test_teammate_pointers_settings.cfg")


func after_each() -> void:
	WeatherManager.stop()
	NetManager.leave()
	if FileAccess.file_exists(settings_path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(settings_path))
	# The profile beside it carries levels and keepsakes from run to run.
	if FileAccess.file_exists(Perfil.path_beside(settings_path)):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(Perfil.path_beside(settings_path)))


func test_the_numbers_are_data() -> void:
	var tuning := load(TeammatePointers.TUNING_PATH) as TeammatePointerTuning
	assert_not_null(tuning)
	assert_gt(tuning.blink_hz, 0.0)
	assert_lte(tuning.blink_hz, 3.0, "no faster than three blinks a second")
	assert_gte(tuning.slide_step_px, SiteArrow.ARROW_SIZE.x, "a step clears an arrow")
	assert_ne(tuning.tint, tuning.downed_tint)


func test_a_free_place_is_kept() -> void:
	var rect := SiteArrow.place(SiteArrow.CENTRE + Vector2(900.0, 0.0))
	assert_eq(TeammatePointers.clear_place(rect, [] as Array[Rect2], 11.0, 6), rect)


func test_a_taken_place_steps_along_the_edge() -> void:
	for step: int in 16:
		var point: Vector2 = SiteArrow.CENTRE + Vector2.from_angle(TAU * float(step) / 16.0) * 2000.0
		var taken := SiteArrow.place(point)
		var blocked: Array[Rect2] = [taken]
		var moved := TeammatePointers.clear_place(taken, blocked, 11.0, 6)
		assert_true(moved.has_area(), "a place for %s" % point)
		assert_false(moved.intersects(taken), "clear of the taken place for %s" % point)
		assert_true(FRAME.encloses(moved), "inside the frame for %s" % point)
		var on_side: bool = taken.position.x <= FRAME.position.x or taken.end.x >= FRAME.end.x
		if on_side:
			assert_eq(moved.position.x, taken.position.x, "it stays on its side edge")
		else:
			assert_eq(moved.position.y, taken.position.y, "it stays on its top or bottom edge")
		# A third pointer at the same place clears both.
		blocked.append(moved)
		var third := TeammatePointers.clear_place(taken, blocked, 11.0, 6)
		assert_true(third.has_area())
		assert_false(third.intersects(taken) or third.intersects(moved))


func test_no_place_means_no_pointer() -> void:
	var rect := SiteArrow.place(SiteArrow.CENTRE + Vector2(-900.0, 0.0))
	var wall: Array[Rect2] = [Rect2(0.0, 0.0, 40.0, 360.0)]
	assert_false(TeammatePointers.clear_place(rect, wall, 11.0, 6).has_area())


func test_the_name_sits_inside_the_frame_beside_the_arrow() -> void:
	for step: int in 32:
		var point: Vector2 = SiteArrow.CENTRE + Vector2.from_angle(TAU * float(step) / 32.0) * 2000.0
		var arrow := SiteArrow.place(point)
		var direction: Vector2i = SiteArrow.DIRECTIONS[SiteArrow.octant_of(point)]
		var beside := TeammatePointers.name_place(arrow, direction, 48.0, 2.0)
		assert_true(FRAME.encloses(beside), "the name is inside the frame for %s" % point)
		assert_false(beside.intersects(arrow), "the name is off the arrow for %s" % point)
		assert_eq(beside.position, beside.position.floor(), "whole pixels")


func test_alone_there_is_nothing_to_point_at() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	var shell := SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	var body := shell.session.body(1)
	body.player_input.enabled = false
	var pointers := shell.hud.get_node_or_null(^"TeammatePointers") as TeammatePointers
	assert_not_null(pointers)
	if pointers == null:
		return
	body.global_position = Vector2(shell.island.built.size) * 16.0 / 2.0
	body.camera.reset_smoothing()
	var site := shell.session.get_node(^"RaftSite") as Node2D
	site.global_position = body.global_position - Vector2(900.0, 0.0)
	await wait_process_frames(3)
	assert_eq(shell.session.peer_ids().size(), 1, "exactly one player")
	assert_eq(pointers.targets(), [] as Array[int])
	assert_eq(pointers.pointers().size(), 0, "no pointer alone")
	assert_true((shell.hud.get_node(^"SiteArrow") as SiteArrow).shown(), "the raft-site arrow is as before")
