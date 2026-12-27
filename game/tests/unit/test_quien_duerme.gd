extends GutTest
## quien-duerme: over the lines of the closed eyes stands who sleeps, by what they sleep by, with the night
## going by under them (ui-shell "Who sleeps is seen"); the dominoes table's lines stand in a window.

const By = RestPicture.By

var overlay: RestOverlay


func before_each() -> void:
	overlay = RestOverlay.new()
	add_child_autofree(overlay)


func after_each() -> void:
	Engine.time_scale = 1.0
	Letra.size = Letra.Size.NORMAL


func _who(count: int) -> Array[Dictionary]:
	var who: Array[Dictionary] = []
	for slot: int in count:
		who.append({"slot": slot, "pinta": ""})
	return who


func _rest(count: int, by: RestPicture.By) -> RestPicture:
	overlay.show_resting("Durmiendo…", "", "Cualquier tecla pa' levantarte", "02:40")
	overlay.show_sleepers(_who(count), by, 620.0)
	return overlay.picture()


func _people() -> Array[Node]:
	return overlay.picture()._people.get_children()


func test_one_player_sleeps_by_their_fire() -> void:
	var picture: RestPicture = _rest(1, By.FIRE)
	assert_true(picture.visible)
	assert_eq(picture.sleepers_shown(), 1)
	assert_eq(_people().size(), 2, "the fire and the sleeper")
	assert_eq((_people()[0] as AnimatedSprite2D).animation, &"lit")
	assert_eq((_people()[1] as AnimatedSprite2D).animation, RestPicture.NAP, "asleep where they sat")
	assert_eq(picture.strip.marker_px, DayStrip.marker_px(620.0))
	assert_eq(overlay.zs_shown(), RestOverlay.Z_COUNT)


func test_what_stands_by_them() -> void:
	_rest(1, By.ROOF)
	assert_eq(_people().size(), 2)
	assert_eq((_people()[0].get_child(0) as Sprite2D).texture, RestPicture.ROOF_ART, "a roof, which gives the shade a siesta asks for")
	_rest(3, By.BED)
	assert_eq(_people().size(), 1, "the bed holds them under its net")
	assert_eq((_people()[0] as AnimatedSprite2D).animation, Bed.LOOK_SLEPT)
	_rest(1, By.NOTHING)
	assert_eq(_people().size(), 1, "under a roof with no fire")


func test_a_party_sits_round_its_fire() -> void:
	for count: int in range(1, NetPeers.MAX_PLAYERS + 1):
		var places: Array[float] = RestPicture.places_of(count, true)
		assert_eq(places.size(), count + 1)
		var hearth: float = places[-1]
		for i: int in count:
			assert_gte(absf(places[i] - hearth), RestPicture.APART_PX, "nobody sleeps in the fire")
			assert_gte(absf(places[i] - hearth), absf(places[0] - hearth), "this player is next to it")
			assert_lte(absf(places[i]) + RestPicture.FRAME_PX, RestPicture.SIZE_PX.x * 0.5, "inside the picture")
	assert_eq(RestPicture.places_of(2, false), [-20.0, 20.0] as Array[float])


func test_it_is_built_again_only_when_somebody_lies_down() -> void:
	_rest(1, By.FIRE)
	var fire: Node = _people()[0]
	overlay.show_sleepers(_who(1), By.FIRE, 640.0)
	assert_same(_people()[0], fire)
	assert_eq(overlay.picture().strip.marker_px, DayStrip.marker_px(640.0), "only the night went on")
	overlay.show_sleepers(_who(2), By.FIRE, 640.0)
	assert_eq(_people().size(), 3)


func test_the_rows_stand_under_it_in_both_sizes() -> void:
	for size: Letra.Size in [Letra.Size.NORMAL, Letra.Size.LARGE]:
		Letra.size = size
		overlay.show_awake()
		_rest(2, By.FIRE)
		overlay.show_resting("Durmiendo…", "2 de 3 durmiendo", "Cualquier tecla o botón pa' levantarte", "02:40")
		var above: float = overlay.picture().position.y + RestPicture.STRIP_Y + DayStripView.BOX_SIZE.y
		for row: Label in [overlay._clock, overlay._title, overlay._count, overlay._wake]:
			assert_gte(row.position.y, above, row.text)
			above = row.position.y + Letra.row_px()
		assert_lt(above, RestOverlay.VIEW.y)


func test_the_picture_goes_with_the_eyes_open() -> void:
	_rest(1, By.FIRE)
	overlay.show_awake()
	assert_false(overlay.picture().visible)
	assert_false(overlay.table_shown())


func test_the_table_s_lines_stand_in_a_window_off_the_players() -> void:
	for size: Letra.Size in [Letra.Size.NORMAL, Letra.Size.LARGE]:
		Letra.size = size
		overlay.show_awake()
		overlay.show_resting("Jugando dominó…", "2 de 3 jugando o durmiendo", "Cualquier tecla o botón pa' levantarte (se acaba la partida)", "", true)
		assert_false(overlay.picture().visible, "their eyes are open")
		assert_true(overlay.table_shown())
		var window: Rect2 = overlay.table_rect()
		assert_gte(window.position.y, RestOverlay.HUD_ROWS_END_Y)
		assert_lt(window.end.y, RestOverlay.VIEW.y * 0.5 - 48.0, "over the player's head")
		for row: Label in [overlay._title, overlay._count, overlay._wake]:
			assert_gte(row.position.y, window.position.y)
			assert_lte(row.position.y + Letra.row_px(), window.end.y)
			assert_lte(Letra.width_px(row.text), window.size.x)


# A party that rests runs the world six times faster, and the fire over the closed eyes went with it.
func test_solo_the_fire_burns_at_its_own_pace() -> void:
	var picture: RestPicture = _rest(1, By.FIRE)
	Engine.time_scale = 6.0
	picture._process(0.1)
	for piece: Node in _people():
		assert_almost_eq((piece as AnimatedSprite2D).speed_scale, 1.0 / 6.0, 0.001, piece.name)
	Engine.time_scale = 1.0
	picture._process(0.1)
	assert_eq((_people()[0] as AnimatedSprite2D).speed_scale, 1.0)


func test_the_table_s_window_goes_under_a_note() -> void:
	NetManager.start_solo()
	var session: CoopSession = CrossingRig.make_session(self, 1)
	var hud := (load("res://scenes/ui/run_hud.tscn") as PackedScene).instantiate() as RunHud
	add_child_autofree(hud)
	hud.bind(session, CoopSession.HOST_ID, true)
	overlay.session = session
	overlay.show_resting("Jugando dominó…", "", "Cualquier tecla pa' levantarte", "", true)
	var place: Rect2 = overlay.table_rect()
	assert_eq(place.position.y, RestOverlay.LINE_RECT.position.y)
	var note := PanelContainer.new()
	note.theme_type_variation = &"HudPanel"
	note.position = NoteLabel.POSITION
	note.size = Vector2(NoteLabel.WIDTH, 26.0)
	note.add_to_group(RunHud.AVOID_GROUP)
	hud.add_child(note)
	overlay.show_resting("Jugando dominó…", "", "Cualquier tecla pa' levantarte", "", true)
	assert_false(overlay.table_rect().intersects(note.get_global_rect()), "a friend's find is read")
	assert_gte(overlay._title.position.y, note.get_global_rect().end.y, "and the lines go with their window")
	note.free()
	overlay.show_resting("Jugando dominó…", "", "Cualquier tecla pa' levantarte", "", true)
	assert_eq(overlay.table_rect(), place)
	NetManager.leave()
