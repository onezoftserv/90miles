extends GutTest
## los-nombretes: what players get up to is counted and the summary leaves each with a nickname for it. With
## exactly 1 player offline, with a second one in the same session, and over ENet.

const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
const HERE: Vector2 = Vector2(100.0, 100.0)
const PAPO: int = 7
const D := Fechorias.Deed
const TIMEOUT_S: float = 6.0

var table: Nombretes = Nombretes.standard()


func before_each() -> void:
	NetManager.start_solo()


func _session(with_papo: bool) -> CoopSession:
	var session := SESSION_SCENE.instantiate() as CoopSession
	session.local_name = "Yuni"
	add_child_autofree(session)
	session.start()
	if with_papo:
		session._add_player(PAPO)
		session.roster[PAPO] = "Papo"
		session.body(PAPO).global_position = HERE + Vector2(48.0, 0.0)
	for peer_id: int in session.peer_ids():
		session.body(peer_id).player_input.enabled = false
	session.body(CoopSession.HOST_ID).global_position = HERE
	return session


func _counts(done: Dictionary[int, int]) -> PackedInt32Array:
	var row := PackedInt32Array()
	row.resize(D.size())
	for deed: int in done:
		row[deed] = done[deed]
	return row


# What each of `counted` reads, in Spanish.
func _deal(counted: Array[PackedInt32Array], run_seed: int) -> PackedStringArray:
	var lines := PackedStringArray()
	var given: Array[NombreteData] = table.deal(counted, run_seed)
	for index: int in given.size():
		lines.append(given[index].text(given[index].times_in(counted[index]), "es"))
	return lines


func test_solo_gets_one_too() -> void:
	var session := _session(false)
	assert_eq(session.peer_ids().size(), 1, "exactly one player")
	var yuni := session.body(CoopSession.HOST_ID)
	for _i: int in 5:
		Practica.award(yuni, DataEnums.Skill.FISHING, PracticaTuning.CAST_CATCH)
	assert_eq(Fechorias.of(yuni).count(D.FISHED), 5)
	var given := _deal([Fechorias.of(yuni).counts] as Array[PackedInt32Array], 1)
	assert_string_contains(given[0], "sacó 5 veces algo del agua")
	var none := _deal([_counts({})] as Array[PackedInt32Array], 1)
	assert_false(none[0].is_empty(), "somebody who did nothing much is called something too")
	assert_false(none[0].contains("%"))


# palabra-de-balsero: what counts for a nickname is what its words say.
func test_solo_getting_yourself_up_is_no_first_aid() -> void:
	var session := _session(false)
	var yuni := session.body(CoopSession.HOST_ID)
	yuni.inventory.add(&"rain_cup", 1)
	await wait_physics_frames(2)
	yuni.meters.add(DataEnums.Meter.HEALTH, -yuni.meters.health)
	assert_true(yuni.meters.last_stand)
	assert_true(session.use_for(CoopSession.HOST_ID, 0, UsePlan.choose(yuni, 0, session).use_index, 0), "they drink")
	assert_false(yuni.meters.last_stand, "and are up")
	assert_eq(Fechorias.of(yuni).count(D.RAISED), 0)


func test_solo_what_a_snare_caught_did_not_come_out_of_the_water() -> void:
	var session := _session(false)
	var yuni := session.body(CoopSession.HOST_ID)
	for id: StringName in [&"hutia_raw", &"crab_raw", &"lobster"]:
		var item: WorldItem = session.spawn_pickup(id, 1, HERE, 0.0, HERE)
		item.harvest_hold_s = 1.0
		item._on_interacted(yuni)
	assert_eq(yuni.inventory.count_id(&"hutia_raw"), 1)
	assert_eq(yuni.inventory.count_id(&"lobster"), 1)
	assert_eq(Fechorias.of(yuni).count(D.FISHED), 1, "the lobster")


func test_every_deed_is_counted_somewhere() -> void:
	var source: String = ""
	for path: String in _scripts("res://scripts") + _scripts("res://scenes"):
		if not path.ends_with("/fechorias.gd"):
			source += FileAccess.get_file_as_string(path)
	for deed: String in D.keys():
		assert_true(source.contains("Deed.%s" % deed), "nobody ever counts %s" % deed)


func _scripts(folder: String) -> PackedStringArray:
	var found := PackedStringArray()
	for file: String in DirAccess.get_files_at(folder):
		if file.ends_with(".gd"):
			found.append(folder.path_join(file))
	for under: String in DirAccess.get_directories_at(folder):
		found.append_array(_scripts(folder.path_join(under)))
	return found


func test_the_things_friends_do() -> void:
	var session := _session(true)
	var yuni := session.body(CoopSession.HOST_ID)
	var papo := session.body(PAPO)
	yuni.inventory.add(&"coco", 4)
	session.toss_for(CoopSession.HOST_ID, 0, PAPO)
	papo.rest_state = 1
	session.toss_for(CoopSession.HOST_ID, 0, PAPO)
	papo.global_position = HERE + Vector2(8.0, 0.0)
	session.give_for(CoopSession.HOST_ID, 0, PAPO)
	assert_eq(Fechorias.of(yuni).count(D.THREW), 1)
	assert_eq(Fechorias.of(yuni).count(D.BONKED), 1)
	assert_eq(Fechorias.of(yuni).count(D.GAVE), 1)
	assert_eq(Fechorias.of(papo).count(D.GOT_BONKED), 1)
	papo.meters.solo = false
	papo.meters.add(DataEnums.Meter.HEALTH, -papo.meters.health)
	assert_true(papo.meters.downed)
	assert_eq(Fechorias.of(papo).count(D.WENT_DOWN), 1)
	yuni.inventory.add(&"rain_cup", 1)
	var slot: int = yuni.inventory.slots.find_custom(func(each: InventorySlot) -> bool: return each.item_id == &"rain_cup")
	assert_true(session.use_for(CoopSession.HOST_ID, slot, 1, PAPO), "a cup of water for Papo")
	assert_false(papo.meters.downed)
	assert_eq(Fechorias.of(yuni).count(D.RAISED), 1)


func test_nobody_shares_one_and_the_farthest_goes_first() -> void:
	var counted: Array[PackedInt32Array] = [_counts({D.THREW: 6, D.GAVE: 6}), _counts({D.THREW: 30}), _counts({}), _counts({})]
	var given := _deal(counted, 3)
	assert_string_starts_with(given[1], "Correo Aéreo: lanzó 30")
	assert_string_starts_with(given[0], "Manos Llenas: dio 6")
	assert_ne(given[2], given[3], "two who did nothing much are still told apart")
	assert_eq(_deal(counted, 3), given, "the same on every peer")


func test_the_table_is_whole() -> void:
	var plain: int = 0
	var seen: Dictionary[int, bool] = {}
	var ids: Dictionary[StringName, bool] = {}
	for row: NombreteData in table.rows:
		assert_true(String(row.id).begins_with("nick_") and not ids.has(row.id), "%s has an id of its own" % row.name_es)
		ids[row.id] = true
		for locale: String in ["es", "en"]:
			var line: String = row.text(12, locale)
			assert_false(line.begins_with(":") or line.ends_with(": "), line)
			assert_eq(line.contains("12"), row.least > 0, line)
		assert_ne(row.name_es, row.name_en)
		if row.least <= 0:
			plain += 1
		else:
			seen[row.deed] = true
	assert_gte(plain, 4, "one for each of four who did nothing much")
	assert_eq(seen.size(), D.size(), "every deed counted has its nickname")


func test_a_row_from_outside_is_checked() -> void:
	var kept := Fechorias.new()
	autofree(kept)
	kept.take(_counts({D.READ: 2}))
	kept.take(PackedInt32Array([1, 2]))
	kept.take(_counts({D.READ: -4}))
	kept.take(_counts({D.READ: Fechorias.MOST + 1}))
	assert_eq(kept.count(D.READ), 2)


func test_the_row_shows_it() -> void:
	var row := SummaryRow.new()
	add_child_autofree(row)
	row.show_entry({"name": "Papo", "nickname": "Carnada: recibió 9 mordidas."})
	assert_eq(row.nickname.text, "Carnada: recibió 9 mordidas.")
	assert_true(row.nickname.visible)
	row.show_entry({"name": "Papo"})
	assert_false(row.nickname.visible)


func test_a_client_and_who_joins_later_know_it() -> void:
	var net := NetHarness.new(self)
	var host := net.add_host()
	var client := await net.join()
	if client != null:
		var cid: int = net.peer_id(client)
		Fechorias.tally(host.body(cid), D.CLIMBED)
		var told := func() -> bool: return Fechorias.of(client.body(cid)).count(D.CLIMBED) == 1
		assert_true(await wait_until(told, TIMEOUT_S))
		Fechorias.tally(client.body(cid), D.CLIMBED)
		assert_eq(Fechorias.of(client.body(cid)).count(D.CLIMBED), 1, "a client counts nothing itself")
		var late := await net.join()
		if late != null:
			var knows := func() -> bool: return late.body(cid) != null and Fechorias.of(late.body(cid)).count(D.CLIMBED) == 1
			assert_true(await wait_until(knows, TIMEOUT_S), "who joins later is told")
	net.teardown()
