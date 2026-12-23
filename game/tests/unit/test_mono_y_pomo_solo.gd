extends GutTest
## mono-y-pomo with exactly 1 player, offline (no hosting, no port, no second peer), through the
## real shell: on a reef that offers the wreck (island 3), Papo stands by the launch with his flask
## at his hip, the talk panel shows the same figure, and once he joins he follows the player still
## carrying it; on the coast cay El Chino waits crouched in his tracksuit (el-escondite), and joins
## in it, standing. Drawing only.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const COPY_ID: StringName = &"test_sandbar_pomo"
const PAPO: StringName = &"papo"
const CHINO: StringName = &"el_chino"
const COAST: StringName = &"coast_cay"
const FLASK: StringName = &"item_flask_papo"
const TRACKSUIT: StringName = &"outfit_tracksuit"
const ROOT: String = "res://assets/art/characters"
const ARRIVAL: Dictionary = {"health": 100.0, "energy": 100.0}

var settings_path: String = UserTmp.path("test_mono_y_pomo_solo_settings.cfg")
var shell: GameShell


func before_each() -> void:
	LookComposer.clear_cache()
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(DayClock.NIGHT_START_S + 10.0)


func after_each() -> void:
	shell = null
	WeatherManager.stop()
	NetManager.leave()
	GameState.content._cache.erase("islands/%s" % COPY_ID)
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


func after_all() -> void:
	LookComposer.clear_cache()


func _image(texture: Texture2D) -> Image:
	var image: Image = texture.get_image()
	if image.get_format() != Image.FORMAT_RGBA8:
		image.convert(Image.FORMAT_RGBA8)
	return image


# The opaque pixels of `part` in the standing frame (cell 0, 0), or in frame 0 of `animation`, as
# frame-local positions.
func _standing_pixels(part: StringName, animation: StringName = NpcLookData.STILL_ANIMATION) -> Dictionary[Vector2i, Color]:
	var catalog := ContentCatalog.new(ROOT, {&"parts": LookPart})
	var sheet: Image = _image((catalog.get_entry(&"parts", part) as LookPart).sheet)
	var region := Rect2i((BodyArt.standard().frames.get_frame_texture(animation, 0) as AtlasTexture).region)
	var pixels: Dictionary[Vector2i, Color] = {}
	for y: int in region.size.y:
		for x: int in region.size.x:
			var texel: Color = sheet.get_pixel(region.position.x + x, region.position.y + y)
			if texel.a8 > 0:
				pixels[Vector2i(x, y)] = texel
	return pixels


# How many of the flask's pixels `texture` does not show in the flask's own colours.
func _flask_missing(texture: Texture2D) -> int:
	var image: Image = _image(texture)
	var pixels: Dictionary[Vector2i, Color] = _standing_pixels(FLASK)
	var wrong: int = 0
	for at: Vector2i in pixels:
		if image.get_pixelv(at) != pixels[at]:
			wrong += 1
	return wrong


# How many of the tracksuit's white pixels (trim and sneakers) `texture` shows white, standing or in
# frame 0 of `animation`.
func _white_suit(texture: Texture2D, animation: StringName = NpcLookData.STILL_ANIMATION) -> int:
	var image: Image = _image(texture)
	var pixels: Dictionary[Vector2i, Color] = _standing_pixels(TRACKSUIT, animation)
	var white: int = 0
	for at: Vector2i in pixels:
		if pixels[at] == Color.WHITE and image.get_pixelv(at) == Color.WHITE:
			white += 1
	return white


func _start(island: StringName, index: int, run_seed: int = 0) -> PlayerBody:
	shell = SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	var body := shell.session.body(1)
	body.player_input.enabled = false
	shell.island.with_creatures = false
	if run_seed > 0:
		shell.session.world_state["run_seed"] = run_seed
	shell.session.travel_to(String(island), index, "", {1: ARRIVAL}, 0.0)
	await wait_process_frames(2)
	WeatherManager.sky.start_at(DayClock.NIGHT_START_S + 10.0)
	return body


# Talks the NPC into the party; returns their companion body.
func _join(body: PlayerBody, id: StringName) -> CompanionBody:
	var standing := NpcKeeper.of(shell.session).body_of(id)
	if standing == null:
		return null
	body.global_position = standing.global_position + Vector2(8.0, 0.0)
	standing.interactable.use(body)
	PeopleRig.say_yes(body, standing)
	await wait_process_frames(2)
	return CompanionKeeper.of(shell.session).body_of(id)


# la-gente-tambien: a companion walks with its legs and turns to who comes near, so its frame changes from
# one moment to the next. Steps `companion`'s look, with the player before it, until it stands and shows its
# standing picture; false when it never does.
func _stands_before(body: PlayerBody, companion: CompanionBody, id: StringName) -> bool:
	for i: int in 180:
		body.global_position = companion.global_position + Vector2(0.0, 12.0)
		companion.look.step(1.0 / 30.0)
		if companion.sprite.texture == NpcLookData.frame_of(id):
			return true
	return false


func test_a_solo_player_meets_papo_with_his_flask_and_he_keeps_it() -> void:
	var copy := (GameState.content.get_entry(&"islands", &"sandbar") as IslandLayoutData).duplicate() as IslandLayoutData
	copy.id = COPY_ID
	copy.route_ids = [&"raft", &"wreck_repair"] as Array[StringName]
	GameState.content._cache["islands/%s" % COPY_ID] = copy
	var body: PlayerBody = await _start(COPY_ID, 3)
	var standing := NpcKeeper.of(shell.session).body_of(PAPO)
	assert_not_null(standing, "Papo stands by the wreck on island 3")
	if standing == null or standing.sprite == null:
		return
	assert_same(standing.sprite.texture, NpcLookData.frame_of(PAPO), "drawn in his own look")
	assert_eq(_flask_missing(standing.sprite.texture), 0, "with his flask at his hip")
	var npc := GameState.content.get_entry(&"npcs", PAPO) as NpcData
	assert_same(NpcBody.portrait_of(npc), NpcLookData.frame_of(PAPO), "the talk panel shows the same figure")
	var papo: CompanionBody = await _join(body, PAPO)
	assert_not_null(papo, "one talk and he joins")
	if papo != null and papo.sprite != null:
		assert_true(_stands_before(body, papo, PAPO), "he follows in the same look")
		assert_eq(_flask_missing(papo.sprite.texture), 0, "still carrying it")


func test_a_solo_player_meets_el_chino_in_his_tracksuit() -> void:
	var run_seed: int = 0
	for candidate: int in range(1, 200):
		if CompanionLot.plan_for(candidate, GameState.content).has(CHINO):
			run_seed = candidate
			break
	assert_gt(run_seed, 0, "a run seed stands El Chino on the coast cay")
	var body: PlayerBody = await _start(COAST, 2, run_seed)
	var standing := NpcKeeper.of(shell.session).body_of(CHINO)
	assert_not_null(standing, "El Chino stands in his scrub on the coast cay")
	if standing == null or standing.sprite == null:
		return
	# el-escondite (2026-12-15): he waits crouched, hiding from the launch (his look's `waits_in`),
	# so the standing figure is his crouching frame; he stands once he joins.
	assert_same(standing.sprite.texture, NpcLookData.waiting_frame_of(CHINO), "drawn in his own look, crouched")
	assert_ne(NpcLookData.waiting_frame_of(CHINO), NpcLookData.frame_of(CHINO), "crouched, not standing")
	assert_gt(_white_suit(standing.sprite.texture, &"crouch_down"), 0, "in his tracksuit's white trim and sneakers")
	var chino: CompanionBody = await _join(body, CHINO)
	assert_not_null(chino, "one talk and he joins")
	if chino != null and chino.sprite != null:
		assert_true(_stands_before(body, chino, CHINO), "he follows in the same look")
		assert_gt(_white_suit(chino.sprite.texture), 0, "still in his tracksuit")
