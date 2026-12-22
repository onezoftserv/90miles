extends GutTest
## fuera-de-cuadro: a creature out of the picture is redrawn a few times a second, one in it every
## frame, and coming back into it shows it as it is at once. One offline screen.

const STEP_S: float = 1.0 / 60.0

var rig: CreatureRig


func before_each() -> void:
	rig = CreatureRig.make(self)


# How many of `frames` frames work the look out: the look forgets its animation before each.
func _drawn(look: CreatureLook, frames: int) -> int:
	var count: int = 0
	for i: int in frames:
		look.sprite.visible = false
		look._process(STEP_S)
		count += 1 if look.sprite.visible else 0
	return count


func test_near_every_frame_far_a_few_times_a_second() -> void:
	var crab := rig.creature(&"land_crab", Vector2i(2, 2))
	var look := crab.get_node(^"Look") as CreatureLook
	look.set_process(false)
	assert_true(look.in_picture())
	assert_eq(_drawn(look, 60), 60)
	crab.position = Vector2(9000.0, 9000.0)
	assert_false(look.in_picture())
	assert_between(_drawn(look, 60), 6, 8)
	crab.position = CreatureRig.center(Vector2i(2, 2))
	assert_eq(_drawn(look, 1), 1, "back in the picture: drawn at once")


func test_the_first_frame_is_drawn_wherever_it_is() -> void:
	var crab := rig.creature(&"land_crab", Vector2i(2, 2))
	var look := crab.get_node(^"Look") as CreatureLook
	look.set_process(false)
	crab.position = Vector2(9000.0, 9000.0)
	look._process(STEP_S)
	assert_true(look.sprite.visible)
	assert_not_null(look.sprite.sprite_frames)


func test_the_camera_decides_and_not_the_origin() -> void:
	var crab := rig.creature(&"land_crab", Vector2i(2, 2))
	var look := crab.get_node(^"Look") as CreatureLook
	look.set_process(false)
	var camera := Camera2D.new()
	add_child_autofree(camera)
	camera.position = Vector2(9000.0, 9000.0)
	await get_tree().process_frame
	camera.make_current()
	camera.force_update_scroll()
	assert_false(look.in_picture(), "the camera is elsewhere")
	crab.position = Vector2(9000.0, 9000.0)
	assert_true(look.in_picture())
