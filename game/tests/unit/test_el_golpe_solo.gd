extends GutTest
## el-golpe with exactly 1 player, offline, through the game shell: the lone player swings the spear
## at nothing and the swing drawn on their body carries the spear's icon; with empty hands it
## carries none.

var rig: PeopleRig = PeopleRig.new(self, "test_el_golpe_solo")


func before_each() -> void:
	rig.before()


func after_each() -> void:
	rig.after()


func _arcs(body: PlayerBody) -> Array[SwingArc]:
	var found: Array[SwingArc] = []
	for child: Node in body.get_children():
		if child is SwingArc and not child.is_queued_for_deletion():
			found.append(child as SwingArc)
	return found


func test_solo_the_spear_swings_with_the_arc() -> void:
	var shell := rig.shell()
	assert_eq(shell.session.peer_ids().size(), 1, "one offline player")
	var body := shell.session.body(1)
	PeopleRig.hold(body, &"spear")
	shell.session.attack_for(1)
	var arcs := _arcs(body)
	assert_eq(arcs.size(), 1, "the swing is drawn")
	if arcs.size() == 1:
		var spear := GameState.content.get_entry(&"items", &"spear") as ItemData
		assert_eq(arcs[0].weapon, spear.sprite, "with the spear in it")
		arcs[0].free()


func test_solo_a_bare_hand_swings_the_arc_alone() -> void:
	var shell := rig.shell()
	var body := shell.session.body(1)
	shell.session.attack_for(1)
	var arcs := _arcs(body)
	assert_eq(arcs.size(), 1)
	if arcs.size() == 1:
		assert_null(arcs[0].weapon)
