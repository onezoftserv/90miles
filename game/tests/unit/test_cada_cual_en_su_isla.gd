extends GutTest
## cada-cual-en-su-isla with exactly 1 player, offline.

const CAY: StringName = &"cayo_sin_norte"

var rig: PeopleRig


func before_each() -> void:
	rig = PeopleRig.new(self, "test_cada_cual_en_su_isla")
	rig.before()


func after_each() -> void:
	rig.after()
	RunSave.new(Perfil.path_beside(rig.settings_path)).forget()


# The NPC figures standing in the run that the host did not place on the island it is on.
func _strays(shell: GameShell) -> Array[StringName]:
	var keeper := NpcKeeper.of(shell.session)
	var placed: Array[StringName] = keeper.cells_placed()
	var found: Array[StringName] = []
	for id: StringName in GameState.content.list_ids(&"npcs"):
		if keeper.body_of(id) != null and not placed.has(id):
			found.append(id)
	return found


func _go(shell: GameShell, to_id: StringName) -> void:
	shell.travel.travel(to_id)
	await wait_process_frames(2)


func test_solo_the_cay_holds_nothing_of_island_4_and_island_4_keeps_it() -> void:
	var shell := rig.shell()
	await rig.go_to(shell, 4)
	var keeper := NpcKeeper.of(shell.session)
	var people: Array[StringName] = keeper.cells_placed()
	assert_false(people.is_empty(), "island 4 has people")
	assert_not_null(keeper.locks.box(), "and the domino box")
	var box_at: Vector2 = keeper.locks.box().position
	keeper.locks._open_box(false)
	await _go(shell, CAY)
	assert_eq(shell.travel.history.current_index(), 4, "the cay keeps the number")
	assert_eq(_strays(shell), [] as Array[StringName], "nobody of island 4 stands on the cay")
	assert_null(keeper.locks.box(), "no box")
	assert_null(keeper.locks.clue(), "no clue")
	# A restart from the cay, and on to island 4 again.
	shell.travel.restart()
	await wait_process_frames(2)
	assert_eq(_strays(shell), [] as Array[StringName])
	await rig.go_to(shell, 4)
	assert_eq(keeper.cells_placed(), people, "island 4 has its people again")
	for id: StringName in people:
		assert_not_null(keeper.body_of(id), "%s stands" % id)
	assert_not_null(keeper.locks.box(), "and its box")
	if keeper.locks.box() != null:
		assert_eq(keeper.locks.box().position, box_at)
		assert_true(keeper.locks.box().opened, "still open")


func test_solo_the_cay_holds_nothing_of_island_5() -> void:
	var shell := rig.shell()
	await rig.go_to(shell, 5)
	var keeper := NpcKeeper.of(shell.session)
	assert_not_null(keeper.consignas.hint(), "island 5 has slogans")
	assert_not_null(keeper.body_of(TITO), "and Tito")
	await _go(shell, CAY)
	assert_eq(_strays(shell), [] as Array[StringName], "nobody of island 5 stands on the cay")
	assert_null(keeper.consignas.hint(), "no note")
	assert_null(keeper.consignas.slogan(0), "no slogan")


func test_solo_a_run_gone_on_with_on_the_cay_holds_nothing_of_island_5() -> void:
	RunSave.enabled = true
	var shell := rig.shell()
	await rig.go_to(shell, 5)
	await _go(shell, CAY)
	shell._leave_for_later()
	assert_true(shell.go_on_solo(), "the run goes on")
	await wait_process_frames(4)
	var keeper := NpcKeeper.of(shell.session)
	assert_eq(shell.travel.history.current_id(), CAY)
	assert_eq(_strays(shell), [] as Array[StringName])
	assert_null(keeper.consignas.slogan(0))
	assert_null(keeper.locks.box())
