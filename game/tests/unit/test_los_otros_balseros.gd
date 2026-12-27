extends GutTest
## los-otros-balseros, the pure parts: the group's data, its handwritten lines and its looks, where the
## camp's dice stand it, who is in it, what the pile draws, a mate's walk, and its lines in the credits.
## The camp itself, with exactly 1 player offline, is in test_los_otros_balseros_solo.gd.

const GROUP: StringName = &"otros_balseros"
const PIECE: StringName = &"balseros_camp"
const HELPED: StringName = &"balseros_ayudados"
const ROBBED: StringName = &"balseros_robados"
const VILLAGE: StringName = &"caserio"

var rig: PeopleRig
var data: BalserosData = BalserosData.of(GROUP)


func before_each() -> void:
	rig = PeopleRig.new(self, "test_los_otros_balseros")
	SetPieceSites.hold_off()


func after_each() -> void:
	SetPieceSites.hold_off()


func _npc() -> NpcData:
	return GameState.content.get_entry(&"npcs", GROUP) as NpcData


func _pages(ending: int, flags: Array[StringName]) -> Array[String]:
	var raised: Dictionary[StringName, bool] = {}
	for flag: StringName in flags:
		raised[flag] = true
	var fates: Dictionary[StringName, int] = {}
	var texts: Array[String] = []
	for page: Dictionary in EndingScene.pages(ending, GameState.content, "es", fates, DataEnums.Vessel.RAFT, 0, raised):
		texts.append(String(page["text"]))
	return texts


func _line(id: StringName) -> String:
	return NpcTalk.create(_npc(), GameState.content).line(id).text_es


func test_the_group_is_data() -> void:
	assert_not_null(data, "resources/npc_balseros_otros_balseros.tres")
	assert_null(BalserosData.of(&"tito"), "an NPC with no such file is no group")
	var trader := TraderData.of(GROUP)
	assert_not_null(trader, "the group trades")
	for item_id: StringName in data.gather_items:
		assert_true(trader.offers.any(func(offer: TradeOfferData) -> bool: return offer.item_id == item_id and offer.count == 1 and offer.stock > 0),
			"%s, which they walk out for, is one of their goods" % item_id)
	for offer: TradeOfferData in trader.offers:
		assert_not_null(GameState.content.get_entry(&"items", offer.item_id), "%s is an item" % offer.item_id)
	assert_eq(_npc().max_per_run, 2, "at most two islands a run")
	assert_not_null(GameState.content.get_entry(SetPieceSites.SET_PIECES, data.piece_id))


func test_their_lines_are_whole_and_cuban() -> void:
	assert_gt(rig.check_dialogue(&"otros_balseros_talk", GROUP), 30)
	assert_gt(rig.check_dialogue(&"otros_balseros_libreta", GROUP), 0)
	var talk := NpcTalk.create(_npc(), GameState.content)
	for state: StringName in [BalserosKeeper.ROBBED_TALK, BalserosKeeper.ROBBED_NOTICE, BalserosKeeper.CALL_HAIL, BalserosKeeper.CALL_ROBBED, BalserosKeeper.CALL_THIEVES]:
		assert_false(talk.state_lines(state, 0).is_empty(), "%s has a line" % state)


func test_every_look_composes_walks_and_is_its_own() -> void:
	var ids: Array[StringName] = data.mate_looks.duplicate()
	ids.append(GROUP)
	assert_gte(data.mate_looks.size(), data.crew_size.y - 1, "enough looks for the largest group")
	var clothes: Array[PackedColorArray] = []
	for id: StringName in ids:
		var look := NpcLookData.of(id)
		assert_not_null(look, "%s has a look" % id)
		if look == null:
			continue
		assert_eq(LookComposer.compose(look.look).fallbacks, PackedStringArray(), "%s composes with every part" % id)
		assert_false(clothes.has(look.clothing), "%s wears clothes of its own" % id)
		clothes.append(look.clothing)
		var frames: SpriteFrames = NpcLookData.frames_of(id)
		for animation: StringName in [&"idle_down", &"walk_side", &"walk_down", &"walk_up"]:
			assert_true(frames.has_animation(animation) and frames.get_frame_count(animation) > 0, "%s has %s" % [id, animation])
	assert_null(NpcLookData.frames_of(&"nobody"), "no look, no frames")


func test_the_camps_dice() -> void:
	SetPieceSites.unpin_all()
	var stood: int = 0
	for run_seed: int in range(1, 1001):
		assert_false(BalserosKeeper.camps(data, run_seed, 1, &""), "never on the first island")
		assert_false(BalserosKeeper.camps(data, run_seed, Journey.island_count(), VILLAGE), "never on the last")
		assert_true(BalserosKeeper.camps(data, run_seed, 2, VILLAGE), "always in the village")
		stood += 1 if BalserosKeeper.camps(data, run_seed, 2, &"") else 0
	assert_between(stood, 440, 560, "on half the islands")
	assert_false(BalserosKeeper.camps(data, 0, 2, VILLAGE), "the island as drawn has none")
	SetPieceSites.pin(PIECE, false)
	assert_false(BalserosKeeper.camps(data, 5, 2, VILLAGE), "a pin holds it off the village too")
	SetPieceSites.hold_off()
	assert_false(BalserosKeeper.camps(data, 5, 2, VILLAGE), "and so does the GUT hook")


func test_the_same_run_has_the_same_people() -> void:
	var sizes: Dictionary[int, bool] = {}
	for run_seed: int in range(1, 101):
		var mates: Array[StringName] = data.mates(run_seed, GROUP)
		assert_eq(mates, data.mates(run_seed, GROUP), "one run, one group")
		sizes[mates.size()] = true
		for look: StringName in mates:
			assert_eq(mates.count(look), 1, "no two alike")
	assert_eq(sizes.size(), 2, "one mate in some runs, two in others")
	assert_true(sizes.has(1) and sizes.has(2))


func test_the_pile_draws_what_there_is() -> void:
	var pile := BalserosPile.new()
	add_child_autofree(pile)
	pile.show_goods({&"inner_tube": 2, &"coco": 1} as Dictionary[StringName, int])
	assert_eq(pile.units(), 3)
	assert_eq(pile.shown(), [&"inner_tube", &"coco", &"inner_tube"] as Array[StringName], "one of each kind first")
	assert_true(pile.enabled and pile.visible)
	pile.show_goods({&"coco": 40} as Dictionary[StringName, int])
	assert_eq(pile.shown().size(), BalserosPile.SPOTS.size(), "a heap has only so many spots")
	pile.show_goods({} as Dictionary[StringName, int])
	assert_false(pile.enabled or pile.visible, "nothing left, no pile")


func test_a_mate_walks_its_path_with_what_it_carries() -> void:
	var mate := BalseroMate.new()
	mate.setup(data.mate_looks[0], 0, Vector2.ZERO)
	add_child_autofree(mate)
	mate.set_process(false)
	assert_eq(mate.sprite.animation, &"idle_down")
	var icon: Texture2D = (GameState.content.get_entry(&"items", &"coco") as ItemData).sprite
	mate.walk(PackedVector2Array([Vector2.ZERO, Vector2(-32.0, 0.0), Vector2(-32.0, 32.0)]), 2.0, icon)
	mate.step(0.5)
	assert_almost_eq(mate.position, Vector2(-16.0, 0.0), Vector2(0.01, 0.01))
	# la-gente-tambien: its hands are full, and hold it up as it walks.
	assert_eq(mate.sprite.animation, &"carry_side")
	assert_true(mate.sprite.flip_h, "left is the side frames mirrored")
	assert_eq(mate.carried.texture, icon)
	mate.step(0.5)
	mate.step(0.5)
	assert_almost_eq(mate.position, Vector2(-32.0, 16.0), Vector2(0.01, 0.01))
	assert_eq(mate.sprite.animation, &"carry_down")
	mate.step(5.0)
	assert_almost_eq(mate.position, Vector2(-32.0, 32.0), Vector2(0.01, 0.01))
	assert_false(mate.is_walking())
	assert_eq(mate.sprite.animation, &"idle_down")
	assert_null(mate.carried.texture, "it put it down")


func test_their_line_in_the_credits() -> void:
	var thanks: String = _line(&"otros_balseros_ending_helped_1")
	var grudge: String = _line(&"otros_balseros_ending_robbed_1")
	for ending: int in [DataEnums.Ending.TODOS, DataEnums.Ending.LOS_QUE_LLEGAMOS, DataEnums.Ending.SOLO, DataEnums.Ending.DEVUELTO, DataEnums.Ending.EL_NINO, DataEnums.Ending.SE_QUEDARON]:
		var none: Array[String] = _pages(ending, [])
		assert_false(none.has(thanks) or none.has(grudge), "strangers are not in the credits")
		var helped: Array[String] = _pages(ending, [HELPED])
		assert_eq(helped.count(thanks), 0 if ending == DataEnums.Ending.DEVUELTO else 1, "helped, in the endings with an arrival (%d)" % ending)
		assert_false(helped.has(grudge))
		var both: Array[String] = _pages(ending, [HELPED, ROBBED])
		assert_false(both.has(thanks), "robbed after being helped")
		assert_eq(both.count(grudge), 1)
