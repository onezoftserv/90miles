extends GutTest
## la-cara-del-jefe (ui-shell "A boss's window"), with exactly 1 player, offline: every boss has a face; its
## window turns red for a blow and not for a bad temper; it stays as wide whatever it says, under the rows, and
## goes under a note; a mark's words keep clear of a bubble.

const RUN_HUD_SCENE: PackedScene = preload("res://scenes/ui/run_hud.tscn")
const VIEW_PX: float = 640.0
## The meters' window ends before this, and the teammates' starts after its mirror.
const SIDES_PX: float = 140.0

var rig: CreatureRig


func before_each() -> void:
	NetManager.start_solo()
	rig = CreatureRig.make(self)
	rig.terrain.fill_rect(Rect2i(0, 0, 40, 30), DataEnums.Terrain.BRACKISH)


func after_each() -> void:
	Habla.set_locale("es")
	NetManager.leave()


func _bosses() -> Array[CreatureData]:
	var found: Array[CreatureData] = []
	for id: StringName in GameState.content.list_ids(&"creatures"):
		var data := GameState.content.get_entry(&"creatures", id) as CreatureData
		if data.boss_kind == CreatureData.BossKind.CREATURE:
			found.append(data)
	return found


func _bar(boss: Creature) -> BossBar:
	var bar := boss.get_node(NodePath(String(BossBar.NODE_NAME))) as BossBar
	boss.state_id = boss.brain.state
	bar.step()
	return bar


func test_every_boss_has_a_face_for_each_mood() -> void:
	for data: CreatureData in _bosses():
		assert_not_null(data.bar_face, "%s has a face" % data.id)
		if data.bar_face != null:
			assert_eq(Vector2(data.bar_face.get_size()), Vector2(BossPlate.CELL.x * 3.0, BossPlate.CELL.y), "%s: calm, about to hurt, out" % data.id)
	var storm := load("res://resources/hurricane_tuning.tres") as HurricaneTuning
	assert_eq(Vector2(storm.bar_face.get_size()), Vector2(BossPlate.CELL.x * 2.0, BossPlate.CELL.y), "the sea going down, and coming up")


func test_solo_the_window_turns_red_for_a_blow() -> void:
	var tiger: Creature = rig.creature(&"el_tigre", Vector2i(10, 10))
	var body: PlayerBody = rig.player(Vector2i(12, 10))
	body.local_player = true
	body.player_input.enabled = true
	var bar: BossBar = _bar(tiger)
	assert_true(bar.shown, "near her")
	assert_eq(bar.plate.title, tiger.data.name_es)
	assert_eq(bar.plate.cell(), BossPlate.Mood.CALM)
	assert_false(bar.plate.alarmed())
	assert_eq(bar.plate.notch, TigerHunt.RAGE_SHARE, "a mark where she gets furious")
	tiger.windup = 0.5
	_bar(tiger)
	assert_eq(bar.plate.cell(), BossPlate.Mood.ABOUT_TO_HURT, "her mouth open")
	assert_true(bar.plate.alarmed(), "the window's edge red")
	tiger.windup = 0.0
	tiger.health_left = float(tiger.data.health) * TigerHunt.RAGE_SHARE - 1.0
	_bar(tiger)
	assert_true(bar.plate.warned, "furious, in the warning colour")
	assert_false(bar.plate.alarmed(), "and the edge kept for her blows")
	(tiger.brain as TigerHunt).drive_off(tiger, tiger.global_position + Vector2.LEFT)
	_bar(tiger)
	assert_eq(bar.plate.cell(), BossPlate.Mood.OUT, "only her fin, going")
	assert_true(bar.drawn_rect().has_area())
	body.player_input.enabled = false
	bar.step()
	assert_false(bar.drawn_rect().has_area(), "nobody here to show it to")


func test_a_boss_with_no_temper_has_no_mark() -> void:
	var croc: Creature = rig.creature(&"el_viejo", Vector2i(10, 10))
	assert_lt(_bar(croc).plate.notch, 0.0)
	croc.asleep = true
	assert_eq(BossBar.mood_of(BossBar.key_of(croc)), BossPlate.Mood.OUT, "asleep, eyes shut")


func test_the_window_is_as_wide_whatever_it_says() -> void:
	for data: CreatureData in _bosses():
		for locale: int in 2:
			var lines := PackedStringArray()
			for key: StringName in data.bar_lines:
				lines.append(data.bar_lines[key][locale])
			var longest: String = BossPlate.longest(lines)
			var window: Rect2 = BossBar.rect_of(VIEW_PX, longest)
			for words: String in lines:
				assert_lte(HudStyle.text_px(words), window.size.x - BossPlate.COLUMN_X - BossPlate.END_PAD, words)
			assert_gte(window.position.x, SIDES_PX, "%s: clear of the meters' window: %s" % [data.id, longest])
			assert_lte(window.end.x, VIEW_PX - SIDES_PX)
			assert_gte(window.position.y, ObjectiveRow.BAND.end.y, "under the rows")
	assert_eq(BossPlate.longest(PackedStringArray()), "")


func test_the_window_goes_under_a_note() -> void:
	var piece := Control.new()
	add_child_autofree(piece)
	assert_eq(BossBar.top_px(piece, ""), BossBar.TOP_PX)
	var note := PanelContainer.new()
	note.position = NoteLabel.POSITION
	note.size = Vector2(NoteLabel.WIDTH, 26.0)
	note.add_to_group(NoteLabel.GROUP)
	add_child_autofree(note)
	assert_gte(BossBar.top_px(piece, ""), note.get_global_rect().end.y, "the chest's note is read")
	note.hide()
	assert_eq(BossBar.top_px(piece, ""), BossBar.TOP_PX, "and back up when it goes")


# A found page is read in the hurricane, minutes under a roof: its bar stood over the words and over how to put it away.
func test_solo_a_paper_being_read_is_not_covered() -> void:
	var session: CoopSession = CrossingRig.make_session(self, 1)
	var hud := RUN_HUD_SCENE.instantiate() as RunHud
	add_child_autofree(hud)
	hud.bind(session, CoopSession.HOST_ID, true)
	hud.refresh()
	var piece: BossPlate = hud.storm_bar.plate
	assert_eq(BossBar.top_px(piece, "La mar sube"), BossBar.TOP_PX)
	var board := IslandSign.new()
	board.line_es = "Mamá: si lees esto es que llegué. " .repeat(4)
	board.line_en = board.line_es
	add_child_autofree(board)
	session.body(CoopSession.HOST_ID).global_position = board.global_position
	hud.sign_note.open(board)
	assert_true(hud.sign_note.is_open())
	assert_gte(BossBar.top_px(piece, "La mar sube"), hud.sign_note.card_rect().end.y, "the bar goes under the page")
	hud.sign_note.close()
	assert_eq(BossBar.top_px(piece, "La mar sube"), BossBar.TOP_PX, "and back up when it is put away")


func test_a_sliver_of_health_is_seen() -> void:
	assert_eq(BossPlate.lit_px(0.0, 164.0), 0.0)
	assert_eq(BossPlate.lit_px(0.001, 164.0), 1.0, "never empty while it lives")
	assert_eq(BossPlate.lit_px(0.5, 164.0), 82.0)
	assert_eq(BossPlate.lit_px(1.0, 164.0), 164.0)


func test_a_marks_words_keep_clear_of_a_bubble() -> void:
	var marks := PartyMarks.new()
	add_child_autofree(marks)
	var size := Vector2(80.0, PartyMarks.PLATE_HEIGHT)
	var point := Vector2(320.0, 180.0)
	var over: Rect2 = marks._beside(point, size, [])
	assert_lt(over.end.y, point.y, "over the spot")
	var bubble := Rect2(over.position - Vector2(10.0, 10.0), Vector2(120.0, 24.0))
	var moved: Rect2 = marks._beside(point, size, [bubble])
	assert_false(moved.intersects(bubble), "what the player says stays whole")
	assert_true(SiteArrow.VIEW.encloses(moved))
