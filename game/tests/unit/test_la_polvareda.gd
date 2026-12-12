extends GutTest
## la-polvareda (Don't Starve Together's footstep dust), with exactly 1 player, offline: a running
## body kicks up sand at its heels, two puffs as it sets off and then one every PUFF_EVERY_S; a
## walking or standing body kicks up none; the puffs stay where they were kicked up and are gone
## after LIFE_S; and none of it moves the body.

const PLAYER_PATH: String = "res://scenes/player/player.tscn"
const FRAME: float = 1.0 / 60.0


func before_each() -> void:
	NetManager.start_solo()


func after_each() -> void:
	NetManager.leave()


func _spawn() -> PlayerBody:
	var body := (load(PLAYER_PATH) as PackedScene).instantiate() as PlayerBody
	body.local_player = true
	body.position = Vector2(100.0, 100.0)
	add_child_autofree(body)
	body.player_input.enabled = false
	return body


func _look(body: PlayerBody) -> PlayerLook:
	return body.get_node(^"Look") as PlayerLook


# Moves the body `per_frame` each frame and steps its look, as the host's sync would.
func _run(body: PlayerBody, frames: int, per_frame: Vector2) -> void:
	var look := _look(body)
	for i: int in frames:
		body.global_position += per_frame
		look.step(FRAME)


func test_the_pure_dust_kicks_and_fades() -> void:
	var dust := RunDust.new()
	add_child_autofree(dust)
	dust.step(FRAME, true, Vector2.RIGHT)
	assert_eq(dust.puff_count(), 2, "two puffs as it sets off")
	for i: int in int(ceil(RunDust.PUFF_EVERY_S / FRAME)):
		dust.step(FRAME, true, Vector2.RIGHT)
	assert_gt(dust.puff_count(), 2, "one more each PUFF_EVERY_S")
	for i: int in int(ceil((RunDust.LIFE_S + 0.05) / FRAME)):
		dust.step(FRAME, false, Vector2.RIGHT)
	assert_eq(dust.puff_count(), 0, "gone after LIFE_S once it stops")


func test_a_running_solo_body_kicks_up_dust_and_a_walking_one_does_not() -> void:
	var body := _spawn()
	var look := _look(body)
	assert_not_null(look.run_dust, "the look has its dust")
	body.movement_state = MovementStep.Move.WALK
	_run(body, 30, Vector2(1.0, 0.0))
	assert_eq(look.run_dust.puff_count(), 0, "walking kicks up none")
	body.movement_state = MovementStep.Move.RUN
	var before: Vector2 = body.global_position
	_run(body, 30, Vector2(2.0, 0.0))
	assert_eq(look.pose, PlayerPose.Pose.RUN)
	assert_gt(look.run_dust.puff_count(), 0, "running kicks up sand")
	assert_eq(body.global_position, before + Vector2(60.0, 0.0), "the dust never moves the body")
	_run(body, int(ceil((RunDust.LIFE_S + 0.1) / FRAME)), Vector2.ZERO)
	assert_eq(look.run_dust.puff_count(), 0, "standing still, the dust settles")
