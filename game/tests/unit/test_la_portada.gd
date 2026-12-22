extends GutTest
## la-portada (art-pass "The title's picture"): the painted sky ends at the sea's first row, the title
## and the other menus' backdrop share one picture, the horizon stands above the menu and the
## description so a solo player sees the sun and the shore with the menu open, and the bank of cloud
## wraps. (That every colour is the master palette's is `test_art_checks.gd`'s.)

const TITLE: PackedScene = preload("res://scenes/shell/title_screen.tscn")
const SHELL: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const MATERIAL: ShaderMaterial = preload("res://scenes/shell/sea_material.tres")


func _picture(uniform_name: StringName) -> Texture2D:
	return MATERIAL.get_shader_parameter(uniform_name) as Texture2D


func test_the_sky_ends_where_the_sea_starts() -> void:
	var view: Vector2 = MATERIAL.get_shader_parameter(&"view_size")
	assert_eq(view, Vector2(640.0, 360.0))
	assert_eq(_picture(&"sky").get_size(), Vector2(view.x, MATERIAL.get_shader_parameter(&"horizon")))
	assert_eq(_picture(&"clouds").get_size(), Vector2(view.x, 64.0), "the shader's CLOUDS_HIGH")
	assert_eq(_picture(&"city").get_size(), Vector2(320.0, 56.0), "the shader's CITY")


func test_a_solo_player_sees_the_sun_and_the_shore_over_the_menu() -> void:
	var title := TITLE.instantiate() as TitleScreen
	add_child_autofree(title)
	var horizon: float = MATERIAL.get_shader_parameter(&"horizon")
	assert_same(title.sea.material, MATERIAL)
	assert_lte(horizon, title.buttons()[0].get_global_rect().position.y, "the first button starts under the horizon")
	assert_gt(title.raft.get_global_rect().position.y, horizon, "the raft is on the water")
	var sun: float = MATERIAL.get_shader_parameter(&"sun_x")
	assert_between(sun, title.raft.get_global_rect().position.x, title.raft.get_global_rect().end.x, "on the sun's road")


func test_the_other_menus_share_the_picture() -> void:
	var state: SceneState = SHELL.get_state()
	var found: int = 0
	for node: int in state.get_node_count():
		for property: int in state.get_node_property_count(node):
			if is_same(state.get_node_property_value(node, property), MATERIAL):
				found += 1
	assert_eq(found, 1, "the shell's backdrop")


func test_the_bank_of_cloud_wraps() -> void:
	var image: Image = ArtChecks.read_png("res://assets/art/ui/title_clouds.png")
	var broken: int = 0
	for y: int in image.get_height():
		var first: bool = image.get_pixel(0, y).a > 0.0
		var last: bool = image.get_pixel(image.get_width() - 1, y).a > 0.0
		if first != last:
			broken += 1
	assert_lte(broken, 3, "the outline runs on over the seam")
