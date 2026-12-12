extends GutTest
## el-polvo, with exactly 1 player, offline (no session: the solo build path): a finished build
## leaves a dust puff where the site was and the new structure's look lands with a squash that
## springs back to its own size; the structure itself is never scaled, and the puff frees itself.

const SITE_SCENE: PackedScene = preload("res://scenes/structures/build_site.tscn")
const FRAME: float = 1.0 / 60.0

var arena: Node2D


func before_each() -> void:
	NetManager.start_solo()
	arena = Node2D.new()
	add_child_autofree(arena)


func after_each() -> void:
	NetManager.leave()


func _built(recipe_id: StringName) -> Node2D:
	var site := SITE_SCENE.instantiate() as BuildSite
	site.recipe = load("res://resources/recipes/%s.tres" % recipe_id) as RecipeData
	site.position = Vector2(80.0, 60.0)
	arena.add_child(site)
	for id: StringName in site.recipe.inputs:
		site.deposited[id] = site.recipe.inputs[id]
	for tag: DataEnums.ItemTag in site.recipe.input_tags:
		site.tags_deposited[tag] = site.recipe.input_tags[tag]
	site.work(1.0)
	for child: Node in arena.get_children():
		if not (child is BuildSite) and not (child is BuildPuff) and child is Node2D:
			return child as Node2D
	return null


func _puff() -> BuildPuff:
	for child: Node in arena.get_children():
		if child is BuildPuff:
			return child as BuildPuff
	return null


func test_a_finished_build_puffs_and_its_look_lands_solo() -> void:
	var structure := _built(&"rain_catcher")
	assert_not_null(structure, "the rain catcher is built")
	var puff := _puff()
	assert_not_null(puff, "a dust puff where it was built")
	assert_eq(puff.position, Vector2(80.0, 60.0))
	var look := structure.get_node_or_null(^"Look") as Node2D
	assert_not_null(look)
	assert_same(puff.look, look)
	assert_lt(look.scale.y, 1.0, "the look lands squashed")
	assert_eq(structure.scale, Vector2.ONE, "the structure itself is never scaled")
	for i: int in ceili(BuildPuff.LIFE_S / FRAME) + 2:
		if is_instance_valid(puff):
			puff.step(FRAME)
	assert_eq(look.scale, Vector2.ONE, "back to its own size")
	await wait_process_frames(1)
	assert_false(is_instance_valid(puff), "the puff is gone")


func test_a_structure_without_a_look_still_puffs() -> void:
	var structure := _built(&"tendedero")
	assert_not_null(structure)
	var puff := _puff()
	assert_not_null(puff, "the puff alone")
	assert_null(puff.look)
