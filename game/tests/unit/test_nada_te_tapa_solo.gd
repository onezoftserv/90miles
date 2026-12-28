extends GutTest
## nada-te-tapa (inventory-hud "The prompt never covers a player"; art-pass "You are seen through a friend's words") with
## exactly 1 player, offline (no hosting, no port, no second peer): the words of an empty rack are clear of the fish on
## the fire beside it, and one's own words stay whole. The prompt about a friend is read here too, with a friend's body
## put into the run by hand.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const RACK_SCENE: PackedScene = preload("res://scenes/structures/tendedero.tscn")
const HOST: int = CoopSession.HOST_ID
const TEAMMATE: int = 7
const OPEN_SAND: Vector2i = Vector2i(50, 18)
const FRAME: float = 1.0 / 60.0
const LINE: String = "Tengo un hambre que no veo, y lo que veo me lo comería también."

var settings_path: String = UserTmp.path("test_nada_te_tapa_solo.cfg")
var shell: GameShell = null
var session: CoopSession = null
var body: PlayerBody = null
var prompt: InteractPrompt = null


func before_each() -> void:
	_forget()
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
	Letra.size = Letra.Size.NORMAL
	WeatherManager.stop()
	NetManager.leave()
	_forget()


func _forget() -> void:
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


# A run as the player sees it, large letters or not, with no window of the HUD in the way.
func _start(large: bool = false) -> void:
	shell = SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	session = shell.session
	body = session.body(HOST)
	body.player_input.enabled = false
	body.auto_advance = false
	body.set_physics_process(false)
	for slot: InventorySlot in body.inventory.slots:
		slot.clear()
	Letra.size = Letra.Size.LARGE if large else Letra.Size.NORMAL
	prompt = shell.hud.prompt
	prompt.set_physics_process(false)
	prompt.avoid = func() -> Array[Rect2]: return [] as Array[Rect2]


func _read_from(at: Vector2) -> void:
	body.global_position = at
	body.camera.reset_smoothing()
	body.camera.force_update_scroll()
	prompt.tick(0.1)


func _in_hud(of: Node2D, rect: Rect2) -> Rect2:
	var canvas: Transform2D = shell.world_view.get_global_transform() * of.get_global_transform_with_canvas()
	return Rect2(canvas * rect.position, canvas * rect.end - canvas * rect.position)


func test_solo_an_empty_racks_words_are_clear_of_the_fish_beside_it() -> void:
	for large: bool in [false, true]:
		_start(large)
		var spot: Vector2 = IslandLayout.cell_center(OPEN_SAND)
		var fire := session.spawn_structure(GameState.content.get_entry(&"recipes", &"fire") as RecipeData, spot) as Fire
		fire.set_physics_process(false)
		fire.roast.set_physics_process(false)
		fire.pot.set_physics_process(false)
		fire.light()
		fire.roast.item_id = &"fish_raw"
		fire.roast.count = 1
		var rack := RACK_SCENE.instantiate() as Tendedero
		session.entities.add_child(rack)
		rack.set_physics_process(false)
		var read: int = 0
		var gave_way: int = 0
		for off: Vector2 in [Vector2(0.0, 24.0), Vector2(16.0, 20.0), Vector2(-16.0, 28.0), Vector2(8.0, 32.0), Vector2(0.0, 36.0)]:
			rack.global_position = spot + off
			for at: Vector2 in [Vector2(0.0, 6.0), Vector2(4.0, 12.0), Vector2(-10.0, 3.0)]:
				_read_from(rack.global_position + at)
				if not prompt.only_waits():
					continue
				read += 1
				var words: Rect2 = prompt.prompt_rect()
				var fish: Rect2 = _in_hud(fire.roast, fire.roast.picture_rect())
				var named: String = "rack at %s, feet at %s, large %s: %s" % [off, at, large, words]
				assert_false(words.intersects(fish), "%s clear of the fish at %s" % [named, fish])
				assert_false(words.intersects(prompt.body_rect(body)), "%s and of the body" % named)
				fire.roast.count = 0
				prompt.tick(0.1)
				if prompt.prompt_rect() != words:
					gave_way += 1
				fire.roast.count = 1
		assert_gt(read, 5, "its words were read, large letters %s" % large)
		assert_gt(gave_way, 0, "and without the fish some of them stand where it was")
		shell.free()


func test_the_prompt_to_drag_a_friend_is_never_on_whoever_pulls() -> void:
	for large: bool in [false, true]:
		_start(large)
		session._add_player(TEAMMATE)
		session.roster[TEAMMATE] = "Yuli"
		var yuli := session.body(TEAMMATE)
		yuli.player_input.enabled = false
		yuli.set_physics_process(false)
		yuli.meters.health = 40.0
		yuli.set_downed(true)
		var spot: Vector2 = IslandLayout.cell_center(OPEN_SAND)
		yuli.global_position = spot
		(yuli.get_node(^"NameTag") as NameTag).refresh()
		_read_from(spot + Vector2(14.0, 0.0))
		assert_same(prompt.over_player(), yuli)
		assert_lt(prompt.prompt_rect().end.y, prompt.body_rect(yuli).position.y, "beside them it is over the friend")
		# Up the beach, and down again: it changes sides once each way, and is never on either of them.
		var sides: Array[bool] = []
		var ups: Array[float] = []
		for px: int in range(0, 25):
			ups.append(-float(px))
		for px: int in range(24, -1, -1):
			ups.append(-float(px))
		for up: float in ups:
			_read_from(spot + Vector2(14.0 if up > -4.0 else 3.0, up))
			if prompt.over_player() != yuli:
				continue
			var plate: Rect2 = prompt.prompt_rect()
			assert_false(plate.intersects(prompt.body_rect(body)), "%d px over them, %s on the puller at %s" % [-up, plate, prompt.body_rect(body)])
			assert_false(plate.intersects(prompt.body_rect(yuli)), "%d px over them, %s on the friend" % [-up, plate])
			var under: bool = plate.position.y >= prompt.body_rect(yuli).end.y
			if sides.is_empty() or sides[-1] != under:
				sides.append(under)
		assert_has(sides, true, "over them it goes under the friend")
		assert_lte(sides.size(), 3, "and does not hop")
		shell.free()


func test_solo_ones_own_words_stay_whole() -> void:
	_start()
	_read_from(IslandLayout.cell_center(OPEN_SAND))
	var bubble: SpeechBubble = session.show_bubble(body, LINE)
	bubble.set_process(false)
	for _step: int in 30:
		bubble._process(FRAME)
	assert_false(bubble.covers_you())
	assert_eq(bubble.thinness(), 1.0)
