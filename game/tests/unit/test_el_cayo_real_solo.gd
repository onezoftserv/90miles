extends GutTest
## el-cayo-real with exactly 1 player, offline, through the game shell: on a run that holds the
## secret the map lies on the lower of its two islands and the compass on the higher; once the lone
## player carries both, the crossing out of the island lands on the secret cay, once, and the cay
## leads back to the journey.

var rig: PeopleRig = PeopleRig.new(self, "test_el_cayo_real_solo")
var tuning: SecretTuning = SecretTuning.standard()


func before_each() -> void:
	rig.before()


func after_each() -> void:
	rig.after()


## The first run seed from 1 on whose secret puts its map on island `map_index` (any when -1).
func _held_seed(map_index: int = -1) -> int:
	for run_seed: int in range(1, 2000):
		for index: int in range(tuning.index_min, tuning.index_max + 1):
			if SecretRun.piece_at(run_seed, index, tuning) == tuning.map_item_id and (map_index < 0 or index == map_index):
				return run_seed
	return 0


func test_the_map_lies_first_and_the_compass_after() -> void:
	var run_seed: int = _held_seed()
	assert_gt(run_seed, 0, "some run holds the secret")
	var map_at: int = -1
	var compass_at: int = -1
	for index: int in range(1, 7):
		var piece: StringName = SecretRun.piece_at(run_seed, index, tuning)
		if piece == tuning.map_item_id:
			map_at = index
		elif piece == tuning.compass_item_id:
			compass_at = index
	assert_between(map_at, tuning.index_min, tuning.index_max)
	assert_gt(compass_at, map_at, "the compass lies on a later island")
	assert_lte(compass_at, tuning.index_max)
	for index: int in range(1, 7):
		assert_eq(SecretRun.piece_at(0, index, tuning), &"", "an island as drawn holds nothing")


func test_the_compass_hides_by_the_kind_the_map_names() -> void:
	var built := IslandLayout.build(load("res://resources/islands/coast_cay.tres") as IslandLayoutData)
	var cell: Vector2i = SecretRun.spot_for(built, tuning.compass_item_id, tuning, 12345)
	assert_true(built.hiding_spots(tuning).has(cell), "on a hiding spot")
	assert_eq(built.spot_kind(cell, tuning), tuning.compass_spot_kind, "by a palm, as the map says")


func test_solo_the_map_lies_concealed_on_its_island() -> void:
	var shell := rig.shell(_held_seed(2))
	await rig.go_to(shell, 2)
	var found: WorldItem = null
	for node: Node in shell.session.pickups.get_children():
		var item := node as WorldItem
		if item != null and item.item_id == tuning.map_item_id:
			found = item
	assert_not_null(found, "the map lies on the coast cay")
	var hunt := shell.session.get_node(NodePath(SecretHunt.NAME)) as SecretHunt
	assert_eq(hunt.compass_kind, tuning.compass_spot_kind, "its hint names where the compass hides")


func test_solo_both_pieces_turn_the_crossing_to_the_cay_once() -> void:
	var shell := rig.shell()
	await rig.go_to(shell, 3)
	var body := shell.session.body(1)
	assert_ne(shell.travel.next_id(), tuning.cay_layout_id, "no pieces, no detour")
	body.inventory.add(tuning.map_item_id, 1)
	assert_ne(shell.travel.next_id(), tuning.cay_layout_id, "the map alone is no key")
	body.inventory.add(tuning.compass_item_id, 1)
	assert_eq(shell.travel.next_id(), tuning.cay_layout_id, "both pieces: the needle leads to the cay")
	shell.travel.travel(shell.travel.next_id())
	await wait_process_frames(2)
	assert_eq(shell.travel.history.current_id(), tuning.cay_layout_id, "on the secret cay")
	assert_eq(shell.travel.history.current_index(), 3, "it keeps the index it was reached from")
	var onward: StringName = shell.travel.next_id()
	assert_ne(onward, tuning.cay_layout_id)
	assert_false(onward.is_empty(), "the cay leads back to the journey")
	shell.travel.travel(onward)
	await wait_process_frames(2)
	assert_eq(shell.travel.history.current_index(), 4, "back on the journey at island 4")
	assert_ne(shell.travel.next_id(), tuning.cay_layout_id, "once a run")
