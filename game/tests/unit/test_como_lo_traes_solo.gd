extends GutTest
## como-lo-traes, with exactly 1 player, offline, inside the game shell: what one more look at the first ten
## minutes of the newest game found. The rope tied into the raft's site has the colours of the rope that was
## carried there; the site's prompt stands over the site, not on it; the frame round a tick box leaves it some
## air; Ajustes opened in a run begins at its first row.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const ROPE: String = "res://assets/art/items/rope.png"
const STEP_S: float = 0.1
# As far from the raft's middle as somebody who has just walked up to it stands, in tiles.
const ASIDE: Array[float] = [-3.6, -3.0, 0.0, 3.0]

var settings_path: String = UserTmp.path("test_como_lo_traes_settings.cfg")
var shell: GameShell = null


func before_each() -> void:
	_forget()
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
	WeatherManager.stop()
	NetManager.leave()
	_forget()


func _forget() -> void:
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


func _start() -> PlayerBody:
	shell = SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	var body := shell.session.body(1)
	body.player_input.enabled = false
	body.set_physics_process(false)
	return body


func _stand(body: PlayerBody, at: Vector2) -> void:
	body.global_position = at
	body.camera.reset_smoothing()
	body.camera.force_update_scroll()
	shell.hud.prompt.tick(STEP_S)


func _raft_site() -> BuildSite:
	for node: Node in get_tree().get_nodes_in_group(BuildSite.GROUP):
		var site := node as BuildSite
		if site != null and site.recipe != null and site.recipe.id == BuildSite.RAFT:
			return site
	return null


func _page() -> LibretaCard:
	for child: Node in shell.hud.get_children():
		if child is LibretaCard:
			return child as LibretaCard
	return null


func _cell_of(site: BuildSite) -> Vector2i:
	return Vector2i((site.position / float(IslandLayout.TILE)).floor())


# The ground the raft is being built on, in HUD pixels.
func _bed_in_hud(site: BuildSite) -> Rect2:
	var deck: Rect2 = RaftBed.deck(shell.session.terrain, _cell_of(site))
	var from: Vector2 = site.get_global_transform_with_canvas() * (deck.position - site.position)
	return Rect2(shell.world_view.get_global_transform() * from, deck.size)


func test_solo_the_rafts_prompt_stands_over_its_site_and_not_on_it() -> void:
	var body := _start()
	await wait_process_frames(3)
	var site := _raft_site()
	assert_not_null(site)
	var deck: Rect2 = RaftBed.deck(shell.session.terrain, _cell_of(site))
	var prompt := shell.hud.prompt
	# The page the run opens with is still up there: the picture without it first.
	var windows: Callable = prompt.avoid
	prompt.avoid = func() -> Array[Rect2]: return []
	var seen: int = 0
	for tiles: float in ASIDE:
		var at := Vector2(deck.get_center().x + tiles * IslandLayout.TILE, deck.end.y - 4.0)
		_stand(body, body.global_position + at - body.position)
		if prompt.target == null or prompt.target.get_parent() != site:
			continue
		seen += 1
		var bed: Rect2 = _bed_in_hud(site)
		assert_gt(prompt.lines().size(), 1, "it says what is missing")
		assert_lte(prompt.prompt_rect().end.y, bed.position.y + 1.0, "%s tiles from its middle: %s over the raft's place %s" % [tiles, prompt.prompt_rect(), bed])
		assert_false(prompt.prompt_rect().intersects(prompt.body_rect(body)), "nor on whoever builds it")
	assert_gt(seen, 2, "it was offered from the sides too")
	# With no room for all of it over the raft it goes where any prompt goes (from a side where that is on nobody).
	_stand(body, body.global_position + Vector2(deck.get_center().x + ASIDE[0] * IslandLayout.TILE, deck.end.y - 4.0) - body.position)
	var over_it: Rect2 = prompt.prompt_rect()
	var band := Rect2(0.0, 0.0, 640.0, over_it.end.y - 20.0)
	prompt.avoid = func() -> Array[Rect2]: return [band]
	prompt.tick(STEP_S)
	var anchor: Vector2 = (prompt.to_hud.call(prompt.target.get_global_transform_with_canvas() * prompt.target.to_local(prompt.target.spot_for(body.global_position))) as Vector2).round()
	assert_eq(prompt.prompt_rect(), InteractPrompt.place(anchor, over_it.size, InteractPrompt.RISE_PX, prompt.avoid.call()))
	assert_ne(prompt.prompt_rect(), InteractPrompt.place(anchor, over_it.size, prompt._rises_over(anchor)[0], prompt.avoid.call()), "not half over it")
	prompt.avoid = windows


func test_a_friends_work_does_not_shake_the_words_beside_it() -> void:
	var body := _start()
	await wait_process_frames(3)
	var site := _raft_site()
	var deck: Rect2 = RaftBed.deck(shell.session.terrain, _cell_of(site))
	var prompt := shell.hud.prompt
	prompt.avoid = func() -> Array[Rect2]: return []
	_stand(body, body.global_position + Vector2(deck.get_center().x + ASIDE[0] * IslandLayout.TILE, deck.end.y - 4.0) - body.position)
	var still: Rect2 = prompt.prompt_rect()
	# What WorkFx does to the picture of a thing being worked, each time a blow lands.
	(site.get_node(NodePath(StructureLook.NODE_NAME)) as StructureLook).sprite.position.y += 1.0
	prompt.tick(STEP_S)
	assert_eq(prompt.prompt_rect(), still)


func test_solo_the_words_over_a_raft_leave_its_awning_in_sight() -> void:
	var body := _start()
	await wait_process_frames(3)
	var site := _raft_site()
	var raft := (load("res://scenes/structures/raft.tscn") as PackedScene).instantiate() as Raft
	raft.name = "RaftToTry"
	raft.position = site.position
	shell.session.entities.add_child(raft)
	site.visible = false
	site.queue_free()
	raft.recipe_id = BuildSite.RAFT
	raft.refit([&"raft_toldo"] as Array[StringName])
	raft.integrity = raft.max_integrity
	await wait_process_frames(3)
	var prompt := shell.hud.prompt
	prompt.avoid = func() -> Array[Rect2]: return []
	var look := raft.get_node(NodePath(RaftFittingsLook.NODE_NAME)) as RaftFittingsLook
	var deck: Rect2 = RaftBed.deck(shell.session.terrain, Vector2i((raft.position / float(IslandLayout.TILE)).floor()))
	var seen: int = 0
	for tiles: float in ASIDE:
		_stand(body, body.global_position + Vector2(deck.get_center().x + tiles * IslandLayout.TILE, deck.end.y - 4.0) - body.position)
		if prompt.target == null or not (prompt.target.get_parent() == raft or prompt.target.get_parent() is RaftJob):
			continue
		seen += 1
		var awning: float = (prompt.to_hud.call(raft.get_global_transform_with_canvas() * Vector2(0.0, look.top())) as Vector2).y
		assert_lte(prompt.prompt_rect().end.y, awning + 1.0, "%s tiles from its middle" % tiles)
		assert_has(shell.hud.smoke.avoid.call(), prompt.prompt_rect(), "that high, the signs along the top make room for it")
	assert_gt(seen, 2)
	assert_lt(look.top(), (raft.get_node(NodePath(StructureLook.NODE_NAME)) as StructureLook).frame_top(), "it stands higher than the deck")


func test_solo_other_prompts_stand_as_near_as_ever() -> void:
	var body := _start()
	await wait_process_frames(2)
	var spot := IslandLayout.cell_center(Vector2i(54, 18))
	var wood := shell.session.spawn_pickup(&"driftwood", 1, spot + Vector2(0.0, -22.0))
	var prompt := shell.hud.prompt
	prompt.avoid = func() -> Array[Rect2]: return []
	_stand(body, spot)
	assert_same(prompt.target, wood.interactable)
	var at: Vector2 = (shell.world_view.get_global_transform() * wood.interactable.get_global_transform_with_canvas().origin).round()
	assert_eq(prompt.prompt_rect().end.y, at.y - InteractPrompt.RISE_PX)


func test_the_rope_in_the_site_has_the_colours_of_the_rope_in_the_bag() -> void:
	var data := StructureArtData.standard()
	var frame: Vector2i = data.site_piece_frames[&"rope"]
	var size := Vector2i(data.site_piece_size)
	var laid: Image = data.site_pieces.get_image().get_region(Rect2i(Vector2i(frame.x * size.x, 0), size))
	var carried: Dictionary[Color, bool] = _colours((load(ROPE) as Texture2D).get_image())
	var shared: int = 0
	var all: int = 0
	for y: int in size.y:
		for x: int in size.x:
			var pixel: Color = laid.get_pixel(x, y)
			if pixel.a > 0.5 and pixel.get_luminance() > 0.2:
				all += 1
				shared += int(carried.has(pixel))
				assert_gt(pixel.r, pixel.b, "no grey in it")
	assert_gt(all, 60)
	assert_gt(shared * 2, all, "most of it in the item's own tones")


func _colours(image: Image) -> Dictionary[Color, bool]:
	var found: Dictionary[Color, bool] = {}
	for y: int in image.get_height():
		for x: int in image.get_width():
			if image.get_pixel(x, y).a > 0.5:
				found[image.get_pixel(x, y)] = true
	return found


func test_the_frame_round_a_tick_box_leaves_it_air() -> void:
	var theme := load("res://scenes/ui/theme/game_theme.tres") as Theme
	var ring := theme.get_stylebox(&"focus", &"CheckBox") as StyleBoxTexture
	# A tick box is drawn from the first pixel of its row: the ring is 1 px thick and stands 2 px off it.
	assert_gte(ring.expand_margin_left, ring.texture_margin_left + 1.0)
	assert_eq(ring.expand_margin_left, ring.expand_margin_right, "the same on both sides")


func test_solo_ajustes_in_a_run_begins_at_its_first_row() -> void:
	var screen := (load("res://scenes/shell/settings_screen.tscn") as PackedScene).instantiate() as SettingsScreen
	add_child_autofree(screen)
	screen.bind(GameSettings.new(settings_path))
	screen.hide_name()
	await wait_process_frames(2)
	var first: Control = get_viewport().gui_get_focus_owner()
	assert_eq(first, screen.language_picker)
	for row: Control in [screen.scale_picker, screen.filter_picker, screen.fullscreen_box, screen.comfort_button]:
		assert_gt(row.global_position.y, first.global_position.y, "%s comes after it" % row.name)


func test_solo_a_word_beside_a_bar_is_not_cut_by_the_note_at_the_top() -> void:
	_start()
	await wait_process_frames(2)
	var hud := shell.hud
	var tags := hud.meters.why_tags()
	Letra.size = Letra.Size.LARGE
	hud.note_label.show_text("The plane saw you. Now it's dropping you a box... and it has called you in: the American cutter will be looking for you.")
	Letra.size = Letra.Size.NORMAL
	hud.note_label.custom_minimum_size.x = NoteLabel.WIDTH
	hud.note_label.position.x = NoteLabel.POSITION.x
	hud.note_label.size.x = NoteLabel.WIDTH
	var note: Rect2 = hud.note_label.get_global_rect()
	var rows: Dictionary[int, Rect2] = {
		DataEnums.Meter.HEALTH: Rect2(note.position.x - 6.0, note.position.y - 20.0, 0.0, 8.0),
		DataEnums.Meter.MORALE: Rect2(note.position.x - 6.0, note.position.y + 4.0, 0.0, 8.0),
	}
	for meter: DataEnums.Meter in [DataEnums.Meter.HEALTH, DataEnums.Meter.MORALE]:
		tags.say(meter, "company", HudStyle.GREEN)
	tags.place(rows)
	assert_eq(tags.word_of(DataEnums.Meter.HEALTH), "company", "clear of the note")
	assert_eq(tags.word_of(DataEnums.Meter.MORALE), "", "under it: no last letters sticking out")
	assert_eq(tags.plates_shown().size(), 1)
	hud.note_label.visible = false
	tags.place(rows)
	assert_eq(tags.word_of(DataEnums.Meter.MORALE), "company", "and it is said once the note has gone")
	# A page of the libreta over it, and the same page while it waits, not drawn, for a list to close.
	var card: LibretaCard = _page()
	card.clear()
	card.show_page("Libreta", "Con sed no se rema.")
	await wait_process_frames(2)
	assert_true(card.visible)
	tags.say(DataEnums.Meter.MORALE, "company", HudStyle.GREEN)
	rows.erase(DataEnums.Meter.HEALTH)
	rows[DataEnums.Meter.MORALE] = Rect2(card.card_rect().position + Vector2(-6.0, 4.0), Vector2(0.0, 8.0))
	tags.place(rows)
	assert_eq(tags.word_of(DataEnums.Meter.MORALE), "")
	card.visible = false
	assert_true(card.is_showing(), "it still has its time to come")
	tags.place(rows)
	assert_eq(tags.word_of(DataEnums.Meter.MORALE), "company", "nothing lies on it")


func test_a_name_at_the_edge_of_the_picture_is_read_whole() -> void:
	# A friend: alone nobody has a name over their head.
	var body := _start()
	shell.session._add_player(7)
	shell.session.roster[7] = "Yunisleidys"
	var friend: PlayerBody = shell.session.body(7)
	friend.player_input.enabled = false
	friend.set_physics_process(false)
	friend.meters.health = 40.0
	_stand(body, IslandLayout.cell_center(Vector2i(50, 18)))
	var tag := friend.get_node(^"NameTag") as NameTag
	tag.player_name = "Yunisleidys"
	var wide: float = HudStyle.text_px("Yunisleidys")
	var room: Rect2 = tag.get_viewport_rect()
	for at: float in [6.0, wide / 2.0 - 3.0, room.size.x / 2.0, room.size.x - 6.0]:
		friend.global_position += Vector2(at, 200.0) - friend.get_global_transform_with_canvas().origin
		tag.refresh()
		var left: float = at + tag.aside_px() - wide / 2.0
		assert_gte(left, 0.0, "a friend %s px from the left" % at)
		assert_lte(left + wide, room.size.x)
		assert_eq(tag.label.position.x + tag.label.size.x / 2.0, tag.aside_px(), "the words stand there")
	# The longest name there is, wider than the label the scene gives it.
	tag.label.text = "MMMMMMMMMMMMMMMM"
	await wait_process_frames(2)
	wide = HudStyle.text_px(tag.label.text)
	assert_gt(wide, 80.0)
	for at: float in [6.0, room.size.x / 2.0, room.size.x - 6.0]:
		friend.global_position += Vector2(at, 200.0) - friend.get_global_transform_with_canvas().origin
		tag.refresh()
		var middle: float = at + tag.label.position.x + tag.label.size.x / 2.0
		assert_gte(middle - wide / 2.0, 0.0, "a long name %s px from the left" % at)
		assert_lte(middle + wide / 2.0, room.size.x)
		assert_almost_eq(middle, at + tag.aside_px(), 0.5, "where the others think it is")
	tag.label.text = "Yunisleidys"
	assert_eq(_aside_at(friend, tag, room.size.x / 2.0), 0.0, "over their head everywhere else")
	assert_almost_eq(_aside_at(friend, tag, 0.0), _aside_at(friend, tag, -30.0), 3.0, "and goes out of the picture with them")
	# At the top there is no side to step to: half a row of letters is not drawn, and the strip still is.
	friend.global_position += Vector2(room.size.x / 2.0, 20.0) - friend.get_global_transform_with_canvas().origin
	tag.refresh()
	assert_false(tag.label.visible, "cut by the top edge")
	var up: float = -tag.position.y - NameTag.LABEL_TOP_PX
	# To the right of the clock, under which a name goes too.
	for above_px: float in [0.0, 1.0, 2.0]:
		friend.global_position += Vector2(room.size.x * 0.78, up - above_px) - friend.get_global_transform_with_canvas().origin
		tag.refresh()
		assert_eq(tag.label.visible, above_px == 0.0, "whole under the top edge, not cut by it: %s" % above_px)
	# Beside the belt, under which a name goes anyway.
	for below_px: float in [0.0, 1.0, 2.0, 6.0]:
		friend.global_position += Vector2(room.size.x * 0.1, room.size.y + up - HudStyle.ROW_PX + below_px) - friend.get_global_transform_with_canvas().origin
		tag.refresh()
		assert_eq(tag.label.visible, below_px == 0.0, "whole over the bottom edge, not cut by it: %s" % below_px)
	friend.global_position += Vector2(room.size.x * 0.3, 200.0) - friend.get_global_transform_with_canvas().origin
	tag.refresh()
	assert_true(tag.label.visible)


func test_a_strip_is_not_drawn_over_the_name_of_whoever_stands_in_front() -> void:
	var body := _start()
	var tags: Array[NameTag] = []
	for peer: int in [7, 8]:
		shell.session._add_player(peer)
		var friend: PlayerBody = shell.session.body(peer)
		friend.player_input.enabled = false
		friend.set_physics_process(false)
		friend.meters.health = 40.0
		var tag := friend.get_node(^"NameTag") as NameTag
		tag.player_name = "Balsera" if peer == 7 else "Balsero"
		tags.append(tag)
	_stand(body, IslandLayout.cell_center(Vector2i(50, 18)))
	for behind_px: float in [0.0, 3.0, 6.0, 9.0]:
		(tags[0].get_parent() as Node2D).global_position = body.global_position + Vector2(-60.0, 30.0)
		(tags[1].get_parent() as Node2D).global_position = body.global_position + Vector2(-58.0, 30.0 - behind_px)
		for tag: NameTag in tags:
			tag.refresh()
		for tag: NameTag in tags:
			for other: NameTag in tags:
				assert_false(tag.name_rect(tag.raised_px()).intersects(other.strip_rect()), "%s px behind: a strip on %s" % [behind_px, tag.player_name])
		assert_false(tags[0].name_rect(tags[0].raised_px()).intersects(tags[1].name_rect(tags[1].raised_px())))


func _aside_at(friend: PlayerBody, tag: NameTag, at: float) -> float:
	friend.global_position += Vector2(at, 200.0) - friend.get_global_transform_with_canvas().origin
	tag.refresh()
	return tag.aside_px()
