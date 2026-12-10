extends GutTest
## las-consignas: the slogans' table (invented, formal, both languages, each with its mark), where
## they go as a pure pick from the seed, and then exactly 1 player, offline, through the shell:
## the slogans and the found note stand on the island, a slogan read through the sign note is
## kept by the libreta, reading out of order changes nothing, the note's order read whole shows
## the cache, and the cache is dug once for the table's contents.

const ISLAND: int = 5

var rig: PeopleRig


func before_each() -> void:
	rig = PeopleRig.new(self, "test_las_consignas")
	rig.before()


func after_each() -> void:
	rig.after()


# The host's count of a reading by the solo player standing at the slogan in `slot`.
func _read(shell: GameShell, slot: int) -> void:
	var consignas := NpcKeeper.of(shell.session).consignas
	shell.session.body(1).global_position = consignas.slogan(slot).global_position + Vector2(8.0, 0.0)
	consignas.advance(1.0)
	consignas.send_read(slot)


func _pickups(shell: GameShell) -> Dictionary[StringName, int]:
	var found: Dictionary[StringName, int] = {}
	for child: Node in shell.session.get_node(^"Pickups").get_children():
		var item := child as WorldItem
		if item != null and not item.is_queued_for_deletion():
			found[item.item_id] = found.get(item.item_id, 0) + item.count
	return found


func test_the_slogans_are_data_in_both_languages_each_with_its_mark() -> void:
	var table := ConsignaTable.standard()
	assert_gte(table.slogans.size(), 8, "eight slogans or more")
	assert_gt(table.slogans.size(), table.per_island, "more than one island shows: runs differ")
	assert_false(table.islands.is_empty())
	var ids: Dictionary[StringName, bool] = {}
	var marks: Dictionary[String, bool] = {}
	var digits := RegEx.create_from_string("[0-9]")
	for row: int in table.slogans.size():
		var slogan := table.slogans[row]
		assert_false(ids.has(slogan.id), "%s is one slogan" % slogan.id)
		ids[slogan.id] = true
		assert_false(marks.has(slogan.mark_the_es), "%s is one mark" % slogan.mark_the_es)
		marks[slogan.mark_the_es] = true
		for text: String in [slogan.text_es, slogan.text_en, slogan.mark_a_es, slogan.mark_a_en, slogan.mark_the_es, slogan.mark_the_en]:
			assert_false(text.strip_edges().is_empty(), "%s has every word in both languages" % slogan.id)
			assert_null(digits.search(text), "%s says no number in digits" % slogan.id)
		# Official paint: capitals and whole words, never the spoken contractions.
		assert_eq(slogan.text_es, slogan.text_es.to_upper(), "%s is painted in capitals" % slogan.id)
		assert_false(slogan.text_es.contains("'"), "%s is formal Spanish" % slogan.id)
		for locale: String in ["es", "en"]:
			var words: String = table.sign_text(row, locale)
			assert_true(words.contains(slogan.text_en if locale == "en" else slogan.text_es))
			assert_true(words.contains(slogan.mark_a_en if locale == "en" else slogan.mark_a_es), "the mark is on the wall")
			assert_lte(SignNote.wrap_count(words), SignNote.MAX_LINES, "%s fits the sign note (%s)" % [slogan.id, locale])
			assert_lte(SignNote.wrap_count(DeathLines.text(table.libreta_line(row), locale)), SignNote.MAX_LINES)
	# The found note fits whichever slogans the island drew: the longest marks, in order.
	var longest: Array[int] = []
	longest.assign(range(table.slogans.size()))
	longest.sort_custom(func(a: int, b: int) -> bool: return table.slogans[a].mark_the_en.length() > table.slogans[b].mark_the_en.length())
	for locale: String in ["es", "en"]:
		var note: String = table.hint_text(PackedInt32Array(longest.slice(0, table.per_island)), locale)
		assert_lte(SignNote.wrap_count(note), SignNote.MAX_LINES, "the note fits the sign note (%s): %s" % [locale, note])
		assert_false(note.contains("%"), "every blank is filled")
	assert_eq(table.loot_ids.size(), table.loot_counts.size())
	assert_gt(table.loot_ids.size(), 0, "the cache holds something")
	for id: StringName in table.loot_ids:
		assert_not_null(GameState.content.get_entry(&"items", id), "%s is an item" % id)


func test_where_they_go_is_a_pure_pick_from_the_seed() -> void:
	var shell := rig.shell()
	await rig.go_to(shell, ISLAND)
	var built: IslandLayout = shell.travel.island.built
	var table := ConsignaTable.standard()
	var first: Dictionary = ConsignaKeeper.spots(built, table, 11)
	assert_eq(first, ConsignaKeeper.spots(built, table, 11), "the same island and seed, the same places")
	var cells: Array[Vector2i] = first["cells"]
	assert_eq(cells.size(), table.per_island)
	var landing: Vector2i = built.landing_cells()[0]
	var free: Array[Vector2i] = NpcPlacement.free_cells(built)
	var all: Array[Vector2i] = cells.duplicate()
	all.append_array([first["hint"], first["cache"]] as Array[Vector2i])
	for at: int in all.size():
		assert_true(free.has(all[at]), "on a free dry cell a player can walk to")
		assert_eq(all.count(all[at]), 1, "nothing shares a cell")
	for at: int in cells.size():
		assert_gte(Vector2(cells[at] - landing).length(), table.min_landing_tiles, "away from the landing")
		for other: int in at:
			assert_gte(Vector2(cells[at] - cells[other]).length(), table.min_apart_tiles, "spread over the island")
	var order: PackedInt32Array = first["order"]
	var sorted_order: Array = Array(order)
	sorted_order.sort()
	assert_eq(sorted_order, range(table.per_island), "the order names every slogan once")
	var last: Vector2i = cells[order[order.size() - 1]]
	assert_lte(Vector2(first["cache"] - last).length(), table.cache_tiles.y, "the cache lies where the order ends")
	var rows: PackedInt32Array = first["rows"]
	for row: int in rows:
		assert_eq(Array(rows).count(row), 1, "no slogan twice")
	var differs: bool = false
	for other_seed: int in range(12, 20):
		var other: Dictionary = ConsignaKeeper.spots(built, table, other_seed)
		differs = differs or other["order"] != first["order"] or other["rows"] != first["rows"]
	assert_true(differs, "another seed, another order or other slogans")
	# The keeper avoids what stands there already.
	var avoided: Dictionary = ConsignaKeeper.spots(built, table, 11, cells)
	for cell: Vector2i in avoided["cells"]:
		assert_false(cells.has(cell))


func test_solo_the_island_carries_slogans_and_a_found_note() -> void:
	var shell := rig.shell()
	await rig.go_to(shell, ISLAND - 1)
	var keeper := NpcKeeper.of(shell.session)
	var consignas := keeper.consignas
	assert_null(consignas.hint(), "an island off the table carries none")
	await rig.go_to(shell, ISLAND)
	var table := consignas.table
	var spot: Dictionary = consignas.placement(ISLAND)
	assert_eq(shell.session.peer_ids().size(), 1, "exactly one player")
	assert_false(spot.is_empty(), "the island of the table carries them")
	var order: PackedInt32Array = spot["order"]
	var rows: PackedInt32Array = spot["rows"]
	assert_eq(rows.size(), table.per_island)
	var taken: Array[Vector2] = [keeper.body_of(&"eusebio").position, keeper.body_of(&"yoyo").position]
	for slot: int in rows.size():
		var painted := consignas.slogan(slot)
		assert_not_null(painted, "slogan %d stands" % slot)
		assert_eq(painted.look, ConsignaKeeper.SLOGAN_LOOK, "drawn as a painted slogan")
		assert_eq(painted.line("es"), table.sign_text(rows[slot], "es"))
		assert_eq(painted.line("en"), table.sign_text(rows[slot], "en"))
		assert_false(taken.has(painted.position), "not on a person")
		taken.append(painted.position)
	var note := consignas.hint()
	assert_not_null(note, "the found note lies there")
	assert_false(taken.has(note.position))
	# The note names the marks in the order the host follows.
	var at: int = 0
	for slot: int in order:
		var mark: String = table.slogans[rows[slot]].mark_the_es
		var found: int = note.line("es").find(mark, at)
		assert_gt(found, -1, "the note names %s in its place" % mark)
		at = found + mark.length()
	assert_null(consignas.cache(), "no cache shows before the order is read")
	# Leaving and coming back (a restart) keeps them where they were.
	var where: Vector2 = consignas.slogan(0).position
	consignas.island_ready()
	assert_eq(consignas.placement(ISLAND), spot, "told again, the same")
	assert_eq(consignas.slogan(0).position, where)


func test_solo_a_slogan_read_in_the_sign_note_is_kept_by_the_libreta() -> void:
	var shell := rig.shell()
	await rig.go_to(shell, ISLAND)
	var consignas := NpcKeeper.of(shell.session).consignas
	var libreta := LibretaKeeper.of(shell.session)
	var body := shell.session.body(1)
	var spot: Dictionary = consignas.placement(ISLAND)
	var rows: PackedInt32Array = spot["rows"]
	var slot: int = (spot["order"] as PackedInt32Array)[2]
	var slogan: ConsignaData = consignas.table.slogans[rows[slot]]
	var key := StringName(ConsignaKeeper.NOTE_KEY % slogan.id)
	# Too far to read it: the host counts nothing.
	body.global_position = consignas.slogan(slot).global_position + Vector2((consignas.table.reach_tiles + 2.0) * IslandLayout.TILE, 0.0)
	consignas.send_read(slot)
	assert_eq(consignas.kept_rows.size(), 0, "a reading from afar is refused by the host")
	# The real way: the player's press opens the sign note on the slogan.
	body.global_position = consignas.slogan(slot).global_position + Vector2(8.0, 0.0)
	consignas.advance(1.0)
	watch_signals(consignas)
	shell.hud.sign_note.open(consignas.slogan(slot))
	assert_true(shell.hud.sign_note.is_open())
	assert_eq(shell.hud.sign_note.text_shown(), consignas.table.sign_text(rows[slot], "es"))
	assert_signal_emitted_with_parameters(consignas, "slogan_kept", [ISLAND, slot])
	assert_eq(consignas.kept_rows, PackedInt32Array([rows[slot]]))
	assert_false(libreta.book().has_note(key), "the libreta writes when the note is put away")
	shell.hud.sign_note.close()
	assert_true(libreta.book().has_note(key), "the libreta keeps the slogan")
	var entry: Dictionary = libreta.book().entries[libreta.book().entries.size() - 1]
	assert_true((entry["es"] as String).contains(slogan.text_es))
	assert_true((entry["en"] as String).contains(slogan.text_en))
	assert_eq(entry["index"], ISLAND)
	# Read again: kept once.
	var entries: int = libreta.book().entries.size()
	consignas.advance(1.0)
	shell.hud.sign_note.open(consignas.slogan(slot))
	shell.hud.sign_note.close()
	assert_eq(libreta.book().entries.size(), entries)
	assert_eq(consignas.kept_rows.size(), 1)
	# Any other sign is not a slogan.
	assert_eq(consignas.slot_of(consignas.hint()), -1)
	assert_null(consignas.cache(), "one slogan out of order shows nothing")


func test_solo_out_of_order_is_harmless_and_the_order_shows_the_cache() -> void:
	var shell := rig.shell()
	await rig.go_to(shell, ISLAND)
	var consignas := NpcKeeper.of(shell.session).consignas
	var libreta := LibretaKeeper.of(shell.session)
	var body := shell.session.body(1)
	var table := consignas.table
	var order: PackedInt32Array = consignas.placement(ISLAND)["order"]
	var before: Dictionary[StringName, int] = _pickups(shell)
	var health: float = body.meters.health
	# Backwards, then a broken start: nothing happens, however often.
	for at: int in range(order.size() - 1, -1, -1):
		_read(shell, order[at])
	assert_eq(consignas.progress(ISLAND), 1, "read backwards, only the first counts, last")
	_read(shell, order[1])
	_read(shell, order[3])
	assert_eq(consignas.progress(ISLAND), 0, "a slogan out of its place starts the order over")
	assert_null(consignas.cache())
	assert_eq(_pickups(shell), before, "nothing is given or taken")
	assert_eq(body.meters.health, health, "and nobody is hurt")
	assert_eq(consignas.kept_rows.size(), order.size(), "the libreta kept every one read all the same")
	# Too fast is not counted (one reading per gap).
	_read(shell, order[0])
	body.global_position = consignas.slogan(order[1]).global_position + Vector2(8.0, 0.0)
	consignas.send_read(order[1])
	assert_eq(consignas.progress(ISLAND), 1)
	# The note's order, whole.
	watch_signals(consignas)
	for slot: int in order:
		_read(shell, slot)
	assert_signal_emitted_with_parameters(consignas, "revealed", [ISLAND])
	assert_true(consignas.placement(ISLAND)["revealed"])
	var cache := consignas.cache()
	assert_not_null(cache, "the cache shows where the order ends")
	assert_eq(cache.position, consignas.placement(ISLAND)["cache"])
	var last := consignas.slogan(order[order.size() - 1])
	assert_lte(cache.position.distance_to(last.position), (table.cache_tiles.y + 0.5) * IslandLayout.TILE)
	assert_true(libreta.book().has_note(StringName(ConsignaKeeper.SOLVED_KEY % ISLAND)), "the libreta says so")
	assert_eq(cache.prompt_id, BuriedCache.PROMPT_ID, "dug like any buried cache")
	assert_eq(cache.tool_kind, BuriedCache.KIND, "with the same tool verb")
	# Dug once: the table's contents lie round the hole.
	body.global_position = cache.global_position
	var energy: float = body.meters.energy
	cache.use(body)
	assert_true(cache.dug)
	assert_true(consignas.placement(ISLAND)["dug"])
	assert_lt(body.meters.energy, energy, "by hand it costs energy, as any cache")
	var after: Dictionary[StringName, int] = _pickups(shell)
	for at: int in table.loot_ids.size():
		assert_eq(after.get(table.loot_ids[at], 0) - before.get(table.loot_ids[at], 0), table.loot_counts[at], "%s lies by the hole" % table.loot_ids[at])
	cache.interacted.emit(body)
	assert_eq(_pickups(shell), after, "a cache is dug once")
	# Reading on changes nothing more.
	for slot: int in order:
		_read(shell, slot)
	assert_eq(_pickups(shell), after)
	assert_false(get_tree().paused)
