extends GutTest
## lo-que-me-pidieron (npcs-dialogue "What people asked, in the libreta") with exactly 1 player, offline,
## through the real shell: the libreta page keeps what Ramón asked, with how much of it is carried; it
## goes once it is done, or when his island is left behind; the photo is listed once it is in the bag; at
## sea and before anyone asks there is no such section. And the shipped content: every ask has its words.

const RAMON: StringName = &"ramon"
const PAGE: PackedScene = preload("res://scenes/shell/libreta_page.tscn")
const WOOD: String = "Llévale a Ramón 2 de madera de la costa. %d/2."
const TRAPS: String = "Hálale a Ramón sus cuatro nasas de boya roja, en el borde del arrecife. %d/4."
const PHOTO: String = "Llévale a Ramón la foto de la balsa azul. 1/1."

var rig: PeopleRig = PeopleRig.new(self, "test_lo_que_me_pidieron_solo")


func before_each() -> void:
	rig.before()
	var journey := (load(Journey.PATH) as JourneyData).duplicate() as JourneyData
	journey.islands = [&"sandbar", &"coast_cay", &"reef_traps", &"reef_traps"] as Array[StringName]
	journey.island_miles = PackedInt32Array([0, 6, 20, 40])
	journey.act_starts = PackedInt32Array([1])
	Journey.use(journey)


func after_each() -> void:
	Journey.use(null)
	rig.after()


func test_solo_what_ramon_asks_is_kept_until_it_is_done() -> void:
	var shell := rig.shell(7)
	var body := shell.session.body(1)
	await rig.go_to(shell, 3)
	var keeper := NpcKeeper.of(shell.session)
	assert_true(keeper.errand_lines().is_empty(), "nobody has asked for anything")
	PeopleRig.talk(shell, RAMON)
	assert_eq(keeper.errand_lines(), PackedStringArray([WOOD % 0]))
	body.inventory.add(&"driftwood", 1)
	assert_eq(keeper.errand_lines(), PackedStringArray([WOOD % 1]))
	body.inventory.add(&"driftwood", 1)
	PeopleRig.talk(shell, RAMON)
	assert_eq(keeper.errand_lines(), PackedStringArray([TRAPS % 0]), "the wood is done, the traps are asked")
	# The page shows it under its own heading.
	var page := PAGE.instantiate() as LibretaPage
	add_child_autofree(page)
	page.session = shell.session
	page.hud = shell.hud
	page.follow()
	var shown := PackedStringArray()
	for label: Node in page.find_children("*", "Label", true, false):
		shown.append((label as Label).text)
	assert_true(shown.has("Lo que te pidieron"))
	assert_true(shown.has(TRAPS % 0))
	# On the last cay he stands again, and his traps stayed behind: nothing to do about them there.
	await rig.go_to(shell, 4)
	assert_not_null(keeper.body_of(RAMON))
	assert_true(keeper.errand_lines().is_empty())
	body.inventory.add(&"foto_del_hijo", 1)
	assert_eq(keeper.errand_lines(), PackedStringArray([PHOTO]), "the photo, once it is in the bag")


func test_solo_left_behind_it_is_not_asked_any_more() -> void:
	var shell := rig.shell(7)
	await rig.go_to(shell, 3)
	var keeper := NpcKeeper.of(shell.session)
	PeopleRig.talk(shell, RAMON)
	assert_eq(keeper.errand_lines().size(), 1)
	keeper.withdraw(RAMON)
	assert_true(keeper.errand_lines().is_empty(), "nobody here to bring it to")


func test_solo_a_run_left_for_later_goes_on_with_what_was_asked() -> void:
	var shell := rig.shell(7)
	await rig.go_to(shell, 3)
	var keeper := NpcKeeper.of(shell.session)
	PeopleRig.talk(shell, RAMON)
	var kept := RunSnapshot.take(shell.travel)
	keeper.offers_heard.clear()
	assert_true(keeper.errand_lines().is_empty())
	PeopleRig.talk(shell, RAMON)
	assert_eq(keeper.errand_lines(), PackedStringArray([WOOD % 0]), "a reminder brings it back too")
	keeper.offers_heard.clear()
	RunSnapshot.put(shell.travel, bytes_to_var(var_to_bytes(kept)))
	assert_eq(keeper.errand_lines(), PackedStringArray([WOOD % 0]))


func test_every_favour_asked_has_its_words() -> void:
	var asked: int = 0
	for id: StringName in GameState.content.list_ids(&"npcs"):
		var talk := NpcTalk.create(GameState.content.get_entry(&"npcs", id) as NpcData, GameState.content)
		for favour: QuestData in talk.favours:
			if not talk.has_offer(favour):
				continue
			asked += 1
			assert_gt(favour.steps.size(), 0, "%s has a step" % favour.id)
			for step: QuestStepData in favour.steps:
				assert_false(step.description_es.is_empty() or step.description_en.is_empty(), "%s says what to bring" % favour.id)
	assert_gte(asked, 9)
