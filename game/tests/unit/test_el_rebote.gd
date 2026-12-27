extends GutTest
## el-rebote (Don't Starve Together's squash and stretch), with exactly 1 player, offline: the spring
## settles a kick in about a quarter of a second, a standing body breathes one pixel, a hit squashes
## the drawn body, the feet stay on their line, a swimmer never squashes, a take dips the body as the
## item reaches the hands, a drink nods it, and none of it moves the body itself.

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


func _frames(look: PlayerLook, count: int) -> void:
	for i: int in count:
		look.step(FRAME)


# --- the pure spring ------------------------------------------------------------------------------

func test_a_kick_squashes_then_settles() -> void:
	var bounce := BodyBounce.new()
	assert_eq(bounce.scale(28.0), Vector2.ONE, "its own size at rest")
	bounce.kick(0.2)
	var squashed: Vector2 = bounce.scale(28.0)
	assert_lt(squashed.y, 1.0, "shorter")
	assert_gt(squashed.x, 1.0, "and wider")
	for i: int in 30:
		bounce.step(FRAME, false)
	assert_almost_eq(bounce.share, 0.0, 0.02, "settled within half a second")
	bounce.kick(-0.1)
	assert_gt(bounce.scale(28.0).y, 1.0, "a negative kick stretches")


# por-encima-de-lo-dicho: eight frames a second for a minute, and frames of half a second.
func test_a_slow_machine_settles_too() -> void:
	for frame_s: float in [0.125, 0.5]:
		var bounce := BodyBounce.new()
		for i: int in 480:
			if i % 40 == 0:
				bounce.kick(0.2)
			bounce.step(frame_s, false)
			if i % 40 > 8:
				assert_almost_eq(bounce.scale(28.0), Vector2.ONE, Vector2(0.02, 0.02), "at rest a second later, frame %d of %.3f s" % [i, frame_s])
				if is_failing():
					return


func test_kicks_never_pass_the_limit() -> void:
	var bounce := BodyBounce.new()
	for i: int in 10:
		bounce.kick(0.2)
	assert_eq(bounce.share, bounce.tuning.max_share)


func test_a_still_body_breathes_one_pixel_stepped() -> void:
	var bounce := BodyBounce.new()
	var heights: Dictionary[float, bool] = {}
	for i: int in 300:
		bounce.step(FRAME, true)
		heights[roundf(bounce.scale(28.0).y * 28.0)] = true
	assert_eq(heights.keys().size(), 2, "two heights only, a pixel apart: %s" % [heights.keys()])
	bounce.step(FRAME, false)
	assert_eq(bounce.breath_px(), 0.0, "moving stops the breath")


func test_the_tuning_is_data() -> void:
	var tuning := BounceTuning.standard()
	assert_not_null(tuning)
	assert_gt(tuning.hit_kick, tuning.take_kick, "a hit is the biggest kick")
	assert_lt(tuning.start_kick, 0.0, "setting off stretches")


# --- on a solo body -------------------------------------------------------------------------------

func test_a_hit_squashes_a_solo_body_with_its_feet_on_the_line() -> void:
	var body := _spawn()
	var look := _look(body)
	_frames(look, 2)
	body.meters.harm(5.0, &"land_crab")
	look.step(FRAME)
	assert_lt(look.sprite.scale.y, 1.0, "squashed by the hit")
	var feet_y: float = look.sprite.position.y + PlayerLook.FEET_PX * look.sprite.scale.y
	assert_almost_eq(feet_y, PlayerLook.FEET_PX, 0.5, "the feet line stays where it was")
	_frames(look, 40)
	assert_almost_eq(look.sprite.scale.x, 1.0, 0.01, "settled")
	assert_eq(body.position, Vector2(100.0, 100.0), "drawing only: the body never moved")


func test_a_swimmer_never_squashes() -> void:
	var body := _spawn()
	var look := _look(body)
	body.movement_state = MovementStep.Move.SWIM
	look.step(FRAME)
	body.meters.harm(5.0, &"land_crab")
	look.step(FRAME)
	assert_false(look.bounces())
	assert_eq(look.sprite.scale, Vector2.ONE)


func test_a_take_dips_the_body_when_the_item_reaches_the_hands() -> void:
	var body := _spawn()
	var look := _look(body)
	_frames(look, 2)
	var fly := TakeFly.new()
	fly.from = body.global_position + Vector2(10.0, 0.0)
	fly.target = body
	add_child_autofree(fly)
	fly.step(TakeFly.LIFE_S / 2.0)
	assert_eq(look.bounce.share, 0.0, "not yet: still in the air")
	fly.step(TakeFly.LIFE_S)
	assert_gt(look.bounce.share, 0.0, "a dip as it lands")


func test_a_drink_nods_the_body() -> void:
	var body := _spawn()
	var look := _look(body)
	body.meters.thirst = 50.0
	_frames(look, 2)
	body.meters.thirst = 65.0
	look.step(FRAME)
	assert_gt(look.bounce.share, 0.0, "a nod on the drink")


# --- creatures (CreatureRig: no session, the offline case) ---------------------------------------

func test_a_creature_crouches_in_its_windup_lunges_on_release_and_recoils_when_struck_in_whole_pixels() -> void:
	# los-bichos-vivos: an animal's picture is never squeezed or stretched. Its beats are whole pixels of its
	# place and of its legs in the ground, and a one-pixel outline stays one pixel.
	var rig := CreatureRig.make(self)
	var rat := rig.creature(&"rata", Vector2i(3, 10))
	var player := rig.player(Vector2i(4, 10))
	var look := rat.get_node(^"Look") as CreatureLook
	look.step(FRAME)
	var rest: Vector2 = look.sprite.position
	# Its brain turns it to the one it pinches (bicho-que-se-ve-venir).
	rat.facing = Vector2.RIGHT
	rat.windup = 0.6
	look.step(FRAME)
	assert_gt(look.sprite.position.y, rest.y, "crouched in the windup")
	assert_lt(look.position.x, 0.0, "and drawn back, away from the player at its right")
	rat.windup = 0.0
	for i: int in 4:
		look.step(FRAME)
		assert_eq(look.sprite.scale, Vector2.ONE)
	assert_gt(look.position.x, 3.0, "it lunges at the player as the strike goes")
	for i: int in 60:
		look.step(FRAME)
	assert_eq(look.position, Vector2.ZERO, "back on its place")
	assert_eq(look.sprite.position, rest, "and on its feet line")
	rat.hit_serial += 1
	look.step(FRAME)
	assert_eq(look.position, Vector2(-3.0, 0.0), "a blow pushes it three pixels away from the player")
	assert_eq(look.sprite.scale, Vector2.ONE)
	for i: int in 20:
		look.step(FRAME)
	assert_eq(look.position, Vector2.ZERO)
	assert_eq(rat.position, CreatureRig.center(Vector2i(3, 10)), "drawing only")
	assert_eq(player.meters.health, 100.0)

func test_a_swing_lunges_the_body() -> void:
	var body := _spawn()
	var look := _look(body)
	_frames(look, 2)
	var arc := SwingArc.new()
	body.add_child(arc)
	assert_lt(look.bounce.share, 0.0, "a stretch into the swing")
	arc.free()
