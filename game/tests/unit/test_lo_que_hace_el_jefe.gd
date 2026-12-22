extends GutTest
## lo-que-hace-el-jefe (creatures-ai "A boss's bar says what that boss is doing", "The boss bar sits under
## the HUD's rows"), with exactly 1 player, offline: El Viejo's bar tells the nest he guards, the open jaws,
## the moment to hit, his hunt, his flight and his sleep, never the tiger's words; every boss's lines fit
## the view in both languages; the bar goes under a tall card of the libreta.

const VIEW_PX: float = 640.0

var rig: CreatureRig


func before_each() -> void:
	NetManager.start_solo()
	rig = CreatureRig.make(self)
	rig.terrain.fill_rect(Rect2i(0, 0, 40, 30), DataEnums.Terrain.BRACKISH)


func after_each() -> void:
	NetManager.leave()


func _said(creature: Creature) -> StringName:
	creature.state_id = creature.brain.state
	return BossBar.key_of(creature)


func test_el_viejos_bar_follows_what_he_does() -> void:
	var croc: Creature = rig.creature(&"el_viejo", Vector2i(10, 10))
	var brain := croc.brain as NestGuard
	rig.player(Vector2i(11, 10))
	assert_eq(_said(croc), BossBar.DEFAULT, "lying by the boat")
	rig.run(0.1)
	assert_eq(_said(croc), &"rise", "his jaws open")
	assert_true(BossBar.WARNINGS.has(&"rise"), "in the warning colour")
	rig.run(croc.data.windup_s + 0.1)
	assert_eq(_said(croc), &"sink", "and shut")
	croc.health_left = 1.0
	assert_eq(_said(croc), &"sink", "badly hurt, he is still not the tiger")
	brain.go_hunting(croc)
	assert_eq(_said(croc), &"hunt", "the boat is alone")
	brain.enter(NestGuard.State.RETURN)
	assert_eq(_said(croc), &"return")
	brain.drive_off(croc, croc.position + Vector2.LEFT)
	assert_eq(_said(croc), &"driven_off")
	croc.asleep = true
	assert_eq(_said(croc), &"asleep")


func test_the_tigers_bar_warns_the_swimmer() -> void:
	var tiger: Creature = rig.creature(&"el_tigre", Vector2i(10, 10))
	assert_eq(_said(tiger), BossBar.DEFAULT)
	assert_eq(tiger.data.bar_lines[BossBar.DEFAULT][0], "Ronda el cayo: sigue la balsa que sale")
	tiger.brain.enter(TigerHunt.State.CIRCLE)
	assert_eq(_said(tiger), &"circle", "round a swimmer")
	tiger.windup = 0.5
	assert_eq(_said(tiger), BossBar.WINDUP, "the moment for the gills")
	tiger.windup = 0.0
	tiger.brain.enter(TigerHunt.State.STRIKE)
	assert_eq(_said(tiger), &"strike")
	for key: StringName in [&"circle", BossBar.WINDUP, &"strike"]:
		assert_true(BossBar.WARNINGS.has(key), "%s in the warning colour" % key)
	tiger.brain.enter(TigerHunt.State.PATROL)
	tiger.health_left = tiger.data.health * TigerHunt.RAGE_SHARE - 1.0
	assert_eq(_said(tiger), BossBar.ENRAGED)
	(tiger.brain as TigerHunt).drive_off(tiger, tiger.global_position + Vector2.LEFT)
	assert_eq(_said(tiger), &"driven_off", "gone, however hurt")


func test_every_bodied_boss_has_its_own_lines_and_they_fit() -> void:
	var seen: Dictionary[String, StringName] = {}
	var bosses: int = 0
	for id: StringName in GameState.content.list_ids(&"creatures"):
		var data := GameState.content.get_entry(&"creatures", id) as CreatureData
		if data.boss_kind != CreatureData.BossKind.CREATURE:
			continue
		bosses += 1
		assert_true(data.bar_lines.has(BossBar.DEFAULT), "%s says something" % data.id)
		for key: StringName in data.bar_lines:
			assert_eq(data.bar_lines[key].size(), 2, "%s %s in both languages" % [data.id, key])
			for words: String in data.bar_lines[key]:
				assert_false(words.is_empty())
				assert_false(seen.has(words), "%s: its own words, not %s's" % [data.id, seen.get(words, &"")])
				seen[words] = data.id
				assert_lte(BossBar.rect_of(VIEW_PX, words).end.x, VIEW_PX - 4.0, words)
	assert_gte(bosses, 2)


func test_the_bar_goes_under_a_card_that_would_cover_it() -> void:
	var piece := Control.new()
	add_child_autofree(piece)
	var words: String = "Sube el mar: lejos de la orilla"
	assert_eq(BossBar.top_px(piece, words), BossBar.TOP_PX, "its usual place")
	var libreta := (load("res://scenes/ui/libreta_card.tscn") as PackedScene).instantiate() as LibretaCard
	add_child_autofree(libreta)
	libreta.show_page("Día 1", "Desde el hueco se oye primero y se ve después: el mar sube tres pasos y se lleva lo que no 'tá amarrao. A los cuatro minutos se calla de golpe. No es el ojo: es que se fue. Y después viene la brisa, que es una bendición pa'l que tiene vela.")
	await wait_process_frames(3)
	var card: Rect2 = libreta.card.get_global_rect()
	assert_gt(card.end.y, BossBar.TOP_PX - BossBar.FONT_PX, "a tall card")
	assert_gte(BossBar.rect_of(VIEW_PX, words, BossBar.top_px(piece, words)).position.y, card.end.y, "title, bar and line under it")
	libreta.clear()
	await wait_process_frames(2)
	assert_eq(BossBar.top_px(piece, words), BossBar.TOP_PX, "and back")


func test_the_nearest_shelter() -> void:
	var ground := GridTerrain.new()
	assert_eq(ground.nearest_shelter(Vector2i(3, 3)), TerrainQuery.NO_CELL, "none on this island")
	ground.set_shaded(Rect2i(Vector2i(10, 3), Vector2i.ONE))
	assert_eq(ground.nearest_shelter(Vector2i(3, 3)), Vector2i(10, 3), "the only roof")
	ground.structure_shade[Vector2i(3, 6)] = 1
	assert_eq(ground.nearest_shelter(Vector2i(3, 3)), Vector2i(3, 6), "a pit is nearer")
	assert_eq(ground.nearest_shelter(Vector2i(10, 3)), Vector2i(10, 3), "already under it")
