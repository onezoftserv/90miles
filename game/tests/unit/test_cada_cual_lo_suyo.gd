extends GutTest
## cada-cual-lo-suyo (ui-shell "Each friend looks for something else"): on a staged raft each place in the
## party is sent for a different thing; alone, the row reads as it always did.

const SITE_SCENE: PackedScene = preload("res://scenes/structures/build_site.tscn")

var text: HudText = HudText.load_default()
var site: BuildSite


func before_each() -> void:
	site = SITE_SCENE.instantiate() as BuildSite
	site.recipe = GameState.content.get_entry(&"recipes", &"raft") as RecipeData
	add_child_autofree(site)


func _bag() -> Inventory:
	var bag := Inventory.new()
	for id: StringName in site.recipe.inputs:
		bag.register(GameState.content.get_entry(&"items", id) as ItemData)
	return bag


func _line(own: Inventory, mates: Array[Inventory], seat: int) -> String:
	return Objective.for_site(site, own, text, "es", mates, seat).line


func test_four_friends_look_for_three_things_and_two_of_them_for_the_wood() -> void:
	var bags: Array[Inventory] = [_bag(), _bag(), _bag(), _bag()]
	var lines: Array[String] = []
	for seat: int in 4:
		var mates: Array[Inventory] = bags.duplicate()
		mates.remove_at(seat)
		lines.append(_line(bags[seat], mates, seat))
	assert_eq(lines, ["Arma la balsa: 0/2 cámaras", "Arma la balsa: 0/3 sogas", "Arma la balsa: 0/6 madera", "Arma la balsa: 0/6 madera"] as Array[String])


func test_nobody_changes_errand_because_a_friend_finished_theirs() -> void:
	var mine := _bag()
	var other := _bag()
	other.add(&"inner_tube", 2)
	assert_eq(_line(mine, [other], 1), "Arma la balsa: 0/3 sogas", "still the rope")
	mine.add(&"rope", 3)
	assert_eq(_line(mine, [other], 1), "Lleva to' pa' la balsa", "the first stage waits for this rope")
	site.deposited = {&"rope": 3, &"inner_tube": 2} as Dictionary[StringName, int]
	assert_eq(_line(_bag(), [_bag()], 1), "Arma la balsa: 0/6 madera", "one lashes, the other brings the wood")
	assert_eq(_line(_bag(), [_bag()], 0), "Dale a la balsa: 0%")


func test_alone_the_stage_says_what_comes_first() -> void:
	var mine := _bag()
	assert_eq(_line(mine, [], 0), "Arma la balsa: 0/2 cámaras")
	mine.add(&"inner_tube", 2)
	assert_eq(_line(mine, [], 0), "Arma la balsa: 0/1 sogas")
	mine.add(&"rope", 1)
	assert_eq(_line(mine, [], 0), "Lleva to' pa' la balsa")
	site.deposited = {&"rope": 1, &"inner_tube": 2} as Dictionary[StringName, int]
	assert_eq(_line(mine, [], 0), "Dale a la balsa: 0%")


func test_the_crew_list_says_what_a_friend_looks_for_until_something_happens_to_them() -> void:
	var block := (load("res://scenes/ui/teammate_block.tscn") as PackedScene).instantiate() as TeammateBlock
	add_child_autofree(block)
	block.show_teammate("Papo", 100.0, "", 0, "sogas")
	assert_eq(block.state_label.text, "sogas")
	assert_eq(block.summary(), "Papo 100", "it is no state")
	block.show_teammate("Papo", 0.0, "Caído", 0, "sogas")
	assert_eq(block.state_label.text, "Caído")
	block.show_teammate("Papo", 100.0, "", 0)
	assert_eq(block.state_label.text, "")
