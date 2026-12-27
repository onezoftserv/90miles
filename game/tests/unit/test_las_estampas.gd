extends GutTest
## las-estampas (endings-progression "The ending's picture", "Who stands in the picture"; art-pass
## "Ending picture art"): every ending has a whole picture; the living players stand in it in entry
## order and in their own looks, then the companions who arrived in id order, the one whose arrival
## picked the ending at its lead spot; rows are centred and wrap; each loss of Los que llegamos gets
## an empty chair with what that companion left on it, and a dead player a bare one; Solo's
## footprints alternate feet; props show by vessel and by flag; a built picture is drawing only and
## comes out the same from the same summary, so every peer draws the same people in the same places.

const CHINO: StringName = &"el_chino"
const RAFT_ROUTE: StringName = &"raft"
const GULL: StringName = &"galleguito_a_bordo"
const ICON_PATHS: Dictionary[StringName, String] = {
	&"alfredo": "res://assets/art/items/pastillas_vencidas.png",
	&"dayana": "res://assets/art/items/aloe.png",
	&"el_chino": "res://assets/art/endings/tarjeta.png",
	&"marisol": "res://assets/art/items/coco.png",
	&"papo": "res://assets/art/endings/pomo.png",
	&"ramon": "res://assets/art/items/foto_del_hijo.png",
	&"tomas": "res://assets/art/endings/sombrero.png",
	&"yusnavy": "res://assets/art/endings/pelota.png",
}


func after_each() -> void:
	GameState.content._cache.erase("npcs/%s" % CHINO)


func _entry(peer: int, dead: bool = false, route_id: StringName = &"") -> Dictionary:
	var made: Dictionary = {"name": "P%d" % peer, "dead": dead, "cause": &"", "cause_label": "", "line": "", "line_id": &"", "peer": peer}
	if not route_id.is_empty():
		made["route"] = "Balsa"
		made["route_id"] = route_id
	return made


# A summary of `ending` with `peers` living players who left by the raft and the given dead ones.
func _made_summary(ending: int, peers: Array[int], dead_peers: Array[int] = []) -> RunSummary:
	var made := RunSummary.new()
	made.landed = ending != DataEnums.Ending.DEVUELTO
	made.ending = made.landed
	made.ending_id = ending
	for peer: int in peers:
		made.entries.append(_entry(peer, false, RAFT_ROUTE))
		made.looks[peer] = {"slot": (peer - 1) % NetPeers.MAX_PLAYERS, "pinta": ""}
	for peer: int in dead_peers:
		made.entries.append(_entry(peer, true))
		made.looks[peer] = {"slot": (peer - 1) % NetPeers.MAX_PLAYERS, "pinta": ""}
	return made


func _drawn(ending: int, summary: RunSummary) -> EndingPicture:
	var made := EndingPicture.new()
	made.build(EndingArtData.of(ending), summary, GameState.content)
	add_child_autofree(made)
	return made


func test_every_ending_has_a_whole_picture() -> void:
	for ending: int in EndingScene.IDS:
		var art: EndingArtData = EndingArtData.of(ending)
		assert_not_null(art, "%s has a picture" % EndingScene.IDS[ending])
		if art == null:
			continue
		assert_eq(art.problems(), PackedStringArray(), "%s is whole" % EndingScene.IDS[ending])
		for prop: EndingPropData in art.props:
			var size: Vector2 = prop.drawn_size()
			assert_true(size.x > 0.0 and size.y > 0.0, "every prop draws something")
	assert_not_null(EndingArtData.of(DataEnums.Ending.LOS_QUE_LLEGAMOS).chair, "Los que llegamos sets out chairs")
	for ending: int in [DataEnums.Ending.TODOS, DataEnums.Ending.SOLO, DataEnums.Ending.DEVUELTO, DataEnums.Ending.EL_NINO]:
		assert_null(EndingArtData.of(ending).chair, "%s has no chairs" % EndingScene.IDS[ending])
	assert_eq(EndingArtData.of(DataEnums.Ending.SOLO).trail.size() >= 2, true, "Solo walks a trail")
	assert_false(EndingArtData.of(DataEnums.Ending.DEVUELTO).guards.is_empty(), "Devuelto has its guards")
	assert_false(EndingArtData.of(DataEnums.Ending.DEVUELTO).lights.is_empty(), "and the coast's lights")
	assert_gt(EndingArtData.of(DataEnums.Ending.EL_NINO).lead_at.x, 0.0, "El Niño has a spot for the kid")
	assert_eq(EndingArtData.of(DataEnums.Ending.TODOS).pose, &"idle_up", "Todos walk up the beach")
	assert_eq(EndingArtData.of(DataEnums.Ending.DEVUELTO).pose, &"crouch_down", "Devuelto crouch on the deck")


func test_no_ending_has_no_picture() -> void:
	assert_null(EndingArtData.of(EndingScene.NONE))
	assert_null(EndingArtData.of(99))


func test_a_ground_that_leaves_the_view_bare_is_a_problem() -> void:
	var art := EndingArtData.new()
	art.rows = PackedStringArray(["~~", "~x"])
	art.terrain_glyphs = {"~": DataEnums.Terrain.DEEP}
	var found: PackedStringArray = art.problems()
	assert_true(Array(found).any(func(line: String) -> bool: return line.contains("glyph x")), "an unknown glyph")
	assert_true(Array(found).any(func(line: String) -> bool: return line.contains("does not cover")), "a ground smaller than the view")


func test_the_living_players_stand_in_entry_order_in_their_looks() -> void:
	var summary := _made_summary(DataEnums.Ending.LOS_QUE_LLEGAMOS, [5, 9], [3])
	summary.entries = [_entry(9), _entry(3, true), _entry(5)]
	summary.looks = {9: {"slot": 1, "pinta": "una pinta"}, 3: {"slot": 3, "pinta": ""}, 5: {"slot": 2, "pinta": ""}}
	summary.entries.append(_entry(0))
	var people: Array[Dictionary] = EndingPicture.standing(summary, GameState.content, summary.ending_id)
	assert_eq(people.size(), 3, "the dead one does not stand")
	assert_eq(people[0], {"kind": EndingPicture.Kind.PLAYER, "slot": 1, "pinta": "una pinta"}, "in entry order, in their look")
	assert_eq(people[1]["slot"], 2)
	assert_eq(people[2], {"kind": EndingPicture.Kind.PLAYER, "slot": 0, "pinta": ""}, "one with no look stands in slot 0's")


func test_arrived_companions_stand_after_the_players_in_id_order() -> void:
	var summary := _made_summary(DataEnums.Ending.LOS_QUE_LLEGAMOS, [1])
	summary.companion_fates = {
		&"tomas": EndingRoleData.NpcEndState.ARRIVED,
		&"alfredo": EndingRoleData.NpcEndState.ARRIVED,
		&"papo": EndingRoleData.NpcEndState.DIED,
		&"rodriguez": EndingRoleData.NpcEndState.ARRIVED,
	}
	assert_null(NpcLookData.of(&"rodriguez"), "the fixture: Rodríguez has no look file")
	var people: Array[Dictionary] = EndingPicture.standing(summary, GameState.content, summary.ending_id)
	var npcs: Array[StringName] = []
	for person: Dictionary in people.slice(1):
		assert_eq(person["kind"], EndingPicture.Kind.NPC)
		assert_false(person["lead"], "nobody's arrival picked Los que llegamos")
		npcs.append(person["npc"])
	assert_eq(people[0]["kind"], EndingPicture.Kind.PLAYER, "the players first")
	assert_eq(npcs, [&"alfredo", &"tomas"] as Array[StringName], "the arrived, in id order; the dead and the lookless left out")


func test_the_companion_whose_arrival_picked_the_ending_leads() -> void:
	var npc := (GameState.content.get_entry(&"npcs", CHINO) as NpcData).duplicate(true) as NpcData
	npc.arrival_ending = DataEnums.Ending.EL_NINO
	GameState.content._cache["npcs/%s" % CHINO] = npc
	var summary := _made_summary(DataEnums.Ending.EL_NINO, [1, 2])
	summary.companion_fates = {CHINO: EndingRoleData.NpcEndState.ARRIVED, &"alfredo": EndingRoleData.NpcEndState.ARRIVED}
	var people: Array[Dictionary] = EndingPicture.standing(summary, GameState.content, DataEnums.Ending.EL_NINO)
	assert_eq(people.size(), 4)
	assert_eq(people[2]["npc"], &"alfredo")
	assert_false(people[2]["lead"])
	assert_eq(people[3]["npc"], CHINO)
	assert_true(people[3]["lead"], "the kid leads El Niño")
	var art: EndingArtData = EndingArtData.of(DataEnums.Ending.EL_NINO)
	var places: Array[Vector2] = EndingPicture.spots_for(art, people)
	assert_eq(places[3], art.lead_at.round(), "at the waterline in front")
	assert_eq(places.slice(0, 3), EndingPicture.spots(art, 3), "the others in the rows behind him")
	var todos: Array[Dictionary] = EndingPicture.standing(summary, GameState.content, DataEnums.Ending.TODOS)
	assert_false(todos[3]["lead"], "his arrival picks only his own ending")


func test_rows_are_centred_and_wrap() -> void:
	var art := EndingArtData.new()
	art.party_at = Vector2(100.0, 100.0)
	art.party_step = Vector2(18.0, 0.0)
	art.party_per_row = 4
	art.party_row_step = Vector2(9.0, 14.0)
	assert_eq(EndingPicture.spots(art, 1), [Vector2(100, 100)] as Array[Vector2], "one stands on the middle")
	assert_eq(EndingPicture.spots(art, 2), [Vector2(91, 100), Vector2(109, 100)] as Array[Vector2])
	assert_eq(EndingPicture.spots(art, 5), [Vector2(73, 100), Vector2(91, 100), Vector2(109, 100), Vector2(127, 100), Vector2(109, 114)] as Array[Vector2], "the fifth starts the next row, centred on it")
	assert_eq(EndingPicture.spots(art, 0), [] as Array[Vector2])


func test_each_loss_gets_a_chair_with_what_they_left() -> void:
	var summary := _made_summary(DataEnums.Ending.LOS_QUE_LLEGAMOS, [1], [2])
	summary.companion_fates = {
		&"papo": EndingRoleData.NpcEndState.LOST,
		&"alfredo": EndingRoleData.NpcEndState.LEFT_BEHIND,
		&"tomas": EndingRoleData.NpcEndState.STAYED,
		&"marisol": EndingRoleData.NpcEndState.ARRIVED,
		&"ramon": EndingRoleData.NpcEndState.DIED,
	}
	var chairs: Array[Texture2D] = EndingPicture.losses(summary, GameState.content, DataEnums.Ending.LOS_QUE_LLEGAMOS)
	assert_eq(chairs.size(), 4, "Alfredo, Papo and Ramón, then the dead player; Tomás stayed, Marisol arrived")
	assert_null(chairs[0], "Alfredo stayed behind with his pills: a bare chair")
	assert_eq(chairs[1].resource_path, ICON_PATHS[&"papo"], "Papo's flask")
	assert_eq(chairs[2].resource_path, ICON_PATHS[&"ramon"], "Ramón's son's photo")
	assert_null(chairs[3], "a dead player's chair is bare")
	var papo := GameState.content.get_entry(&"npcs", &"papo") as NpcData
	assert_null(EndingPicture.chair_icon_of(papo, DataEnums.Ending.TODOS, EndingRoleData.NpcEndState.LOST), "only in Los que llegamos")
	assert_null(EndingPicture.chair_icon_of(null, DataEnums.Ending.LOS_QUE_LLEGAMOS, EndingRoleData.NpcEndState.LOST))


func test_every_companion_with_an_empty_chair_leaves_what_their_line_names() -> void:
	for id: StringName in ICON_PATHS:
		var npc := GameState.content.get_entry(&"npcs", id) as NpcData
		assert_not_null(npc, String(id))
		if npc == null:
			continue
		var fate: int = EndingRoleData.NpcEndState.DIED
		var icon: Texture2D = EndingPicture.chair_icon_of(npc, DataEnums.Ending.LOS_QUE_LLEGAMOS, fate)
		assert_not_null(icon, "%s leaves something on the chair" % id)
		if icon == null:
			continue
		assert_eq(icon.resource_path, ICON_PATHS[id], String(id))
		assert_eq(Vector2i(icon.get_size()), Vector2i(16, 16), "an item-sized icon")


func test_footprints_alternate_feet_every_step() -> void:
	var straight: Array[Dictionary] = EndingPicture.trail_marks(PackedVector2Array([Vector2(0, 0), Vector2(14, 0)]), 7.0)
	assert_eq(straight.size(), 3)
	var sides: Array[float] = []
	for mark: Dictionary in straight:
		sides.append(mark["side"])
		assert_eq(mark["along"], Vector2.RIGHT)
	assert_eq(sides, [-1.0, 1.0, -1.0] as Array[float], "left, right, left")
	assert_eq(straight[1]["at"], Vector2(7, 0))
	var turned: Array[Dictionary] = EndingPicture.trail_marks(PackedVector2Array([Vector2(0, 0), Vector2(10, 0), Vector2(10, 10)]), 7.0)
	assert_eq(turned.size(), 3, "the step carries round the turn")
	assert_eq(turned[2]["at"], Vector2(10, 4))
	assert_eq(turned[2]["along"], Vector2.DOWN)
	assert_eq(EndingPicture.trail_marks(PackedVector2Array([Vector2(3, 3)]), 7.0), [] as Array[Dictionary], "one point is no trail")


func test_props_show_by_vessel_and_by_flag() -> void:
	var prop := EndingPropData.new()
	assert_false(prop.shows(DataEnums.Vessel.RAFT, {}), "no texture, nothing to show")
	prop.texture = load("res://assets/art/endings/silla.png") as Texture2D
	assert_true(prop.shows(EndingScene.NO_VESSEL, {}), "no vessel asked: always")
	prop.vessel = DataEnums.Vessel.RAFT
	assert_true(prop.shows(DataEnums.Vessel.RAFT, {}))
	assert_false(prop.shows(DataEnums.Vessel.BOAT, {}), "another vessel's hull")
	assert_false(prop.shows(EndingScene.NO_VESSEL, {}))
	prop.flag = GULL
	assert_false(prop.shows(DataEnums.Vessel.RAFT, {}), "its flag does not hold")
	assert_true(prop.shows(DataEnums.Vessel.RAFT, {GULL: true}))
	assert_eq(prop.drawn_size(), prop.texture.get_size(), "the whole texture")
	prop.region = Rect2i(0, 0, 8, 4)
	assert_eq(prop.drawn_size(), Vector2(8, 4), "or its region")


func test_todos_draws_the_party_their_raft_and_the_gull() -> void:
	var summary := _made_summary(DataEnums.Ending.TODOS, [1, 2])
	summary.flags = {GULL: true}
	var picture := _drawn(DataEnums.Ending.TODOS, summary)
	await wait_process_frames(2)
	assert_eq(picture.landed_in, DataEnums.Vessel.RAFT, "they left by the raft")
	assert_eq(picture.figures().size(), 2, "both players stand")
	var textures: Array[String] = []
	for prop: EndingPropData in picture.shown_props:
		textures.append(prop.texture.resource_path)
	assert_true(textures.has("res://assets/art/structures/raft.png"), "the raft at the waterline")
	assert_false(textures.has("res://assets/art/structures/boat_deck.png"), "no other hull")
	assert_false(textures.has("res://assets/art/structures/car.png"))
	assert_true(textures.has("res://assets/art/creatures/seagull.png"), "the gull came along")
	var ground := picture.get_node(NodePath(EndingPicture.GROUND_NAME)) as TerrainView
	assert_gt(ground.grid_size.x, 0, "the ground is drawn")
	assert_eq((picture.get_node(NodePath(EndingPicture.TINT_NAME)) as CanvasModulate).color, picture.art.tint, "at its hour")
	for figure: Node2D in picture.figures():
		assert_not_null((figure.get_node(^"Sprite") as Sprite2D).texture, "every figure has a still")
		assert_not_null(figure.get_node_or_null(^"Shadow"), "and a shadow")
	summary.flags = {}
	var without := _drawn(DataEnums.Ending.TODOS, summary)
	for prop: EndingPropData in without.shown_props:
		assert_ne(prop.flag, GULL, "no gull without its flag")


func test_devuelto_draws_the_guards_over_the_crouched_party() -> void:
	var summary := _made_summary(DataEnums.Ending.DEVUELTO, [1, 2, 3])
	var picture := _drawn(DataEnums.Ending.DEVUELTO, summary)
	await wait_process_frames(1)
	var art: EndingArtData = picture.art
	assert_eq(picture.figures().size(), 3 + art.guards.size(), "the party and the guards")
	assert_not_null(picture.get_node_or_null(NodePath(EndingPicture.LAMPS_NAME)), "the coast's lights")
	var deck_on_ground: bool = false
	for child: Node in picture.get_node(NodePath(EndingPicture.FLAT_NAME)).get_children():
		deck_on_ground = deck_on_ground or (child is Sprite2D and (child as Sprite2D).texture.resource_path.ends_with("cubierta.png"))
	assert_true(deck_on_ground, "the deck lies under everyone")
	assert_eq(picture.chair_places.size(), 0, "no chairs out at sea")


func test_los_que_llegamos_sets_a_chair_per_loss_beside_the_survivors() -> void:
	var summary := _made_summary(DataEnums.Ending.LOS_QUE_LLEGAMOS, [1], [2])
	summary.companion_fates = {&"papo": EndingRoleData.NpcEndState.LOST, &"marisol": EndingRoleData.NpcEndState.ARRIVED}
	var picture := _drawn(DataEnums.Ending.LOS_QUE_LLEGAMOS, summary)
	await wait_process_frames(1)
	assert_eq(picture.figures().size(), 2, "the living player and Marisol")
	assert_eq(picture.chairs.size(), 2, "Papo's chair and the dead player's")
	var stage := picture.get_node(NodePath(EndingPicture.STAGE_NAME))
	var first := stage.get_node(^"Chair0")
	assert_not_null(first.get_node_or_null(^"Icon"), "Papo's flask lies on his")
	assert_null(stage.get_node(^"Chair1").get_node_or_null(^"Icon"), "the other is bare")
	assert_eq(picture.chair_places[1] - picture.chair_places[0], picture.art.chairs_step, "side by side")


func test_solo_walks_from_the_water_to_the_phone() -> void:
	var summary := _made_summary(DataEnums.Ending.SOLO, [1])
	var picture := _drawn(DataEnums.Ending.SOLO, summary)
	await wait_process_frames(1)
	assert_eq(picture.figures().size(), 1)
	var trail := picture.get_node(NodePath(EndingPicture.FLAT_NAME)).get_node_or_null(^"Trail") as EndingPicture.Footprints
	assert_not_null(trail, "the footprints lie on the sand")
	if trail != null:
		assert_gt(trail.marks.size(), 10)
	var phone: bool = false
	for prop: EndingPropData in picture.shown_props:
		phone = phone or prop.texture.resource_path.ends_with("telefono.png")
	assert_true(phone, "the phone at the scrub's edge")


func test_the_same_summary_draws_the_same_picture_and_nothing_syncs() -> void:
	var summary := _made_summary(DataEnums.Ending.LOS_QUE_LLEGAMOS, [1, 2, 3])
	summary.companion_fates = {&"yusnavy": EndingRoleData.NpcEndState.ARRIVED, &"dayana": EndingRoleData.NpcEndState.LOST}
	var one := _drawn(DataEnums.Ending.LOS_QUE_LLEGAMOS, summary)
	var two := _drawn(DataEnums.Ending.LOS_QUE_LLEGAMOS, summary)
	assert_eq(one.people, two.people)
	assert_eq(one.places, two.places)
	assert_eq(one.chair_places, two.chair_places)
	assert_true(one.is_in_group(&"art_view"), "drawing only")
	var stack: Array[Node] = [one]
	while not stack.is_empty():
		var node: Node = stack.pop_back()
		assert_false(node is MultiplayerSynchronizer or node is MultiplayerSpawner, "nothing in it syncs")
		stack.append_array(node.get_children())
