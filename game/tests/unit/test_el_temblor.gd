extends GutTest
## el-temblor, with exactly 1 player, offline: the local player's camera shakes on a big hit (a
## shark's strike), not on a small one or a drain, settles in a moment, and stays still with
## "Reducir destellos" on.

const PLAYER_SCENE: PackedScene = preload("res://scenes/player/player.tscn")

var body: PlayerBody
var shake: ScreenShake


func before_each() -> void:
	NetManager.start_solo()
	body = PLAYER_SCENE.instantiate() as PlayerBody
	body.local_player = true
	add_child_autofree(body)
	body.player_input.enabled = false
	body.camera.enabled = true
	shake = body.get_node(NodePath(ScreenShake.NODE_NAME)) as ScreenShake
	shake.set_process(false)
	shake.step(0.0)


func after_each() -> void:
	HurtCues.shake_share = 1.0
	NetManager.leave()


func test_every_player_has_one() -> void:
	assert_not_null(shake)


func test_a_big_hit_shakes_and_settles() -> void:
	body.meters.harm(25.0, &"reef_shark")
	shake.step(0.016)
	assert_gt(shake.trauma, 0.3)
	assert_ne(body.camera.offset, Vector2.ZERO, "the camera moves")
	assert_lte(body.camera.offset.length(), ScreenShake.MAX_PX * 1.5)
	shake.step(1.0)
	assert_eq(shake.trauma, 0.0)
	assert_eq(body.camera.offset, Vector2.ZERO, "and settles")


func test_a_small_hit_does_not() -> void:
	body.meters.harm(4.0, &"picua")
	shake.step(0.016)
	assert_eq(shake.trauma, 0.0)
	assert_eq(body.camera.offset, Vector2.ZERO)


func test_the_shake_setting_softens_it_or_keeps_it_still() -> void:
	HurtCues.shake_share = 0.4
	body.meters.harm(25.0, &"reef_shark")
	for _i: int in 10:
		shake.step(0.001)
		assert_lte(absf(body.camera.offset.x), ScreenShake.MAX_PX * 0.4)
	HurtCues.shake_share = 0.0
	body.meters.harm(25.0, &"reef_shark")
	shake.step(0.016)
	assert_eq(body.camera.offset, Vector2.ZERO)
