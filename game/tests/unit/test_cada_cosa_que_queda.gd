extends GutTest
## cada-cosa-que-queda (art-pass "Icons that need no name", "The endings' things at people's size",
## "The two portraits"): a glass of water is one glass, told apart by what is in it, and so are the
## bowls of the pot; an icon fills its box and has three tones; the endings' chair, phone, pier and
## deck are the size of the people beside them, and one player who lost everybody still sees every
## chair and what lies on it; the two portraits fill their frame. The 1-player cases run offline.

const ITEMS_DIR: String = "res://assets/art/items/"
const ENDINGS_DIR: String = "res://assets/art/endings/"
const PORTRAITS_DIR: String = "res://assets/art/portraits/"
## A grown person's drawn size (docs/ART_RULES.md).
const PERSON: Vector2i = Vector2i(16, 28)
const ICON: int = 16
## The side the drawing of an icon stays inside.
const BOX: int = 14
## Cups of water that share the glass, and how far apart what is in them must look.
const GLASSES: Array[String] = ["rain_cup", "seawater_cup", "still_cup", "milordo"]
const FAR_APART: float = 0.1
const IN_THE_GLASS: Vector2i = Vector2i(5, 10)
const BESIDE_THE_GLASS: Rect2i = Rect2i(11, 0, 5, 16)
## Bowls of the pot, and the rows of the bowl they share.
const BOWLS: Array[String] = ["sancocho", "sancocho_salao", "sancocho_sazonao"]
const BOWL_ROWS: Array[int] = [11, 12, 13]
## Medicines carry a green cross: the red one is an emblem protected by law.
const MEDICINES: Array[String] = ["pastillas_vencidas", "receta_suero", "suero_casero"]
const GREENS: Array[Color] = [Color("#99e550"), Color("#6abe30"), Color("#37946e")]
const REDS: Array[Color] = [Color("#ac3232"), Color("#d95763")]
const PAIRS: Array[Array] = [["nevera", "nevera_cerrada"], ["net", "net_tangled"], ["tabla_surf", "tabla_vela"], ["sea_grapes", "uva_caleta_unripe"], ["pelota", "pelota_firmada"], ["pluma_galleguito", "plumas"], ["turtle_eggs", "turtle_eggs_cooked"], ["wreck_drum", "tanque_55"]]
## The highest the caption of Los que llegamos reaches over its picture, its longest two lines on show (px
## of the picture).
const CAPTION_TOP: float = 116.0
## The rows of the phone its handset takes (px from its top): the first and the one under it.
const HANDSET: Vector2 = Vector2(9.0, 18.0)
## How much of a chair's back shows over what lies on it.
const BACK_IN_SIGHT: float = 3.0
const LEFT_ON_CHAIRS: Array[String] = ["celular", "celular_cargado", "pelota", "pomo", "sombrero", "tarjeta"]
const CREW: Array[StringName] = [&"alfredo", &"dayana", &"el_chino", &"marisol", &"papo", &"ramon", &"tomas", &"yunior", &"yusnavy"]


func after_each() -> void:
	NetManager.leave()


func _image(path: String) -> Image:
	var image: Image = (load(path) as Texture2D).get_image()
	if image.is_compressed():
		image.decompress()
	image.convert(Image.FORMAT_RGBA8)
	return image


func _tones(image: Image) -> int:
	var seen: Dictionary[Color, bool] = {}
	for y: int in image.get_height():
		for x: int in image.get_width():
			var colour: Color = image.get_pixel(x, y)
			if colour.a > 0.0 and colour != Color.BLACK:
				seen[colour] = true
	return seen.size()


# One player's run that lost `lost`, with `dead` teammates; nobody else landed.
func _alone(ending: int, lost: Array[StringName], dead: int = 0) -> EndingPicture:
	var run := RunSummary.new()
	run.ending_id = ending
	run.landed = true
	for peer: int in range(1, dead + 2):
		run.entries.append({"name": "P%d" % peer, "dead": peer > 1, "peer": peer, "route_id": &"raft"})
		run.looks[peer] = {"slot": (peer - 1) % NetPeers.MAX_PLAYERS, "pinta": ""}
	for npc: StringName in lost:
		run.companion_fates[npc] = EndingRoleData.NpcEndState.LOST
	var picture := EndingPicture.new()
	picture.build(EndingArtData.of(ending), run, GameState.content)
	add_child_autofree(picture)
	return picture


# --- the icons -----------------------------------------------------------------------------------

func test_the_glasses_are_one_glass_told_apart_by_the_water() -> void:
	var glasses: Array[Image] = []
	for id: String in GLASSES:
		glasses.append(_image(ITEMS_DIR + id + ".png"))
		for y: int in ICON:
			for x: int in 3:
				assert_eq(glasses[-1].get_pixel(x, y).a, glasses[0].get_pixel(x, y).a, "%s: the same glass at %s" % [id, Vector2i(x, y)])
	for one: int in glasses.size():
		for other: int in one:
			var water: Color = glasses[one].get_pixelv(IN_THE_GLASS) - glasses[other].get_pixelv(IN_THE_GLASS)
			var beside: bool = glasses[one].get_region(BESIDE_THE_GLASS).get_data() != glasses[other].get_region(BESIDE_THE_GLASS).get_data()
			assert_true(beside or Vector3(water.r, water.g, water.b).length() > FAR_APART, "%s and %s look different" % [GLASSES[one], GLASSES[other]])
	assert_lt(glasses[1].get_pixelv(IN_THE_GLASS).get_luminance(), glasses[0].get_pixelv(IN_THE_GLASS).get_luminance() - FAR_APART, "the sea's water is darker than the rain's")


func test_the_pots_dishes_share_a_bowl() -> void:
	var first: Image = _image(ITEMS_DIR + BOWLS[0] + ".png")
	for id: String in BOWLS:
		var image: Image = _image(ITEMS_DIR + id + ".png")
		for y: int in BOWL_ROWS:
			for x: int in ICON:
				assert_eq(image.get_pixel(x, y), first.get_pixel(x, y), "%s: the bowl at %s" % [id, Vector2i(x, y)])
	assert_ne(_image(ITEMS_DIR + BOWLS[1] + ".png").get_data(), first.get_data(), "the salt shows on top")


func test_a_pair_never_reads_as_one_thing() -> void:
	for pair: Array in PAIRS:
		var one: Image = _image(ITEMS_DIR + String(pair[0]) + ".png")
		var other: Image = _image(ITEMS_DIR + String(pair[1]) + ".png")
		var differ: int = 0
		for y: int in ICON:
			for x: int in ICON:
				if one.get_pixel(x, y) != other.get_pixel(x, y):
					differ += 1
		assert_gt(differ, 24, "%s and %s differ at a glance" % pair)
		for image: Image in [one, other]:
			assert_gte(_tones(image), 3, "%s: three tones and more" % str(pair))


func test_no_icon_is_more_than_half_black() -> void:
	for id: String in ["lobster", "lure", "pliers", "spear", "nails", "snare", "net", "maracas", "llave_almendron", "sunglasses"]:
		var image: Image = _image(ITEMS_DIR + id + ".png")
		var opaque: int = 0
		var black: int = 0
		for y: int in ICON:
			for x: int in ICON:
				var colour: Color = image.get_pixel(x, y)
				opaque += int(colour.a > 0.0)
				black += int(colour == Color.BLACK)
		assert_lte(black * 2, opaque, "%s: %d of %d" % [id, black, opaque])


func test_a_medicine_has_a_green_cross_and_never_a_red_one() -> void:
	for id: String in MEDICINES:
		var image: Image = _image(ITEMS_DIR + id + ".png")
		assert_eq(_crosses(image, GREENS), 1, "%s: one green cross" % id)
		assert_eq(_crosses(image, REDS), 0, "%s: no red cross" % id)


# The crosses of five px drawn in `colours`, each with none of them at its corners.
func _crosses(image: Image, colours: Array[Color]) -> int:
	var found: int = 0
	for y: int in range(1, image.get_height() - 1):
		for x: int in range(1, image.get_width() - 1):
			var at := Vector2i(x, y)
			var arms: bool = image.get_pixelv(at) in colours
			for side: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
				arms = arms and image.get_pixelv(at + side) in colours
			for corner: Vector2i in [Vector2i(-1, -1), Vector2i(1, -1), Vector2i(-1, 1), Vector2i(1, 1)]:
				arms = arms and image.get_pixelv(at + corner) not in colours
			found += int(arms)
	return found


func test_what_is_left_on_a_chair_is_drawn_like_an_icon() -> void:
	for id: String in LEFT_ON_CHAIRS:
		var image: Image = _image(ENDINGS_DIR + id + ".png")
		assert_eq(image.get_size(), Vector2i(ICON, ICON), id)
		var used: Rect2i = image.get_used_rect()
		assert_true(used.size.x <= BOX + 2 and used.size.y <= BOX + 2 and used.size.y >= 10, "%s fills its box" % id)
		assert_gte(_tones(image), 3, "%s: three tones and more" % id)
	assert_eq(_image(ENDINGS_DIR + "pelota.png").get_data(), _image(ITEMS_DIR + "pelota_firmada.png").get_data(), "the same ball the run could find")


# --- the endings' things ---------------------------------------------------------------------------

func test_the_endings_things_are_the_size_of_people() -> void:
	var chair: Vector2i = _image(ENDINGS_DIR + "silla.png").get_size()
	assert_between(chair.y, PERSON.y - 9, PERSON.y - 6, "a chair's back comes to the shoulder of whoever stands")
	assert_between(chair.x, ICON + 2, PERSON.x + 3, "it shows on both sides of what lies on it, and is no wider than a person with their arms")
	var phone: Vector2i = _image(ENDINGS_DIR + "telefono.png").get_size()
	assert_between(phone.y, PERSON.y + 6, PERSON.y + 12, "the phone stands over a person's head, and its handset within their reach")
	assert_gte(_image(ENDINGS_DIR + "muelle.png").get_width(), PERSON.x * 2 + 8, "two walk the pier side by side")
	assert_gte(_image(ENDINGS_DIR + "cubierta.png").get_width(), EndingArtData.VIEW.x, "the deck runs off both sides")


func test_solo_one_player_who_lost_everybody_sees_every_chair() -> void:
	NetManager.start_solo()
	var picture := _alone(DataEnums.Ending.LOS_QUE_LLEGAMOS, CREW)
	await wait_process_frames(1)
	assert_eq(picture.places.size(), 1, "one player stands")
	_check_chairs(picture, CREW.size())


func test_ten_chairs_fit_the_picture() -> void:
	var picture := _alone(DataEnums.Ending.LOS_QUE_LLEGAMOS, CREW, 1)
	await wait_process_frames(1)
	_check_chairs(picture, CREW.size() + 1)


# `count` chairs, each whole in the picture, clear of whoever landed and of the next one, and as wide as
# what lies on it.
func _check_chairs(picture: EndingPicture, count: int) -> void:
	assert_eq(picture.chair_places.size(), count, "a chair each")
	var chair: Vector2 = picture.art.chair.get_size()
	var view := Rect2(Vector2.ZERO, Vector2(EndingArtData.VIEW))
	var player := Rect2(picture.places[0] - Vector2(PERSON.x * 0.5, PERSON.y), Vector2(PERSON))
	for index: int in picture.chair_places.size():
		var seat := Rect2(picture.chair_places[index] - Vector2(chair.x * 0.5, chair.y), chair)
		assert_true(view.encloses(seat), "chair %d is whole in the picture" % index)
		assert_false(seat.intersects(player), "chair %d stands clear of the player" % index)
		assert_lt(seat.end.y, CAPTION_TOP, "and of the caption under it")
		if index > 0:
			assert_gte(picture.chair_places[index].x - picture.chair_places[index - 1].x, chair.x - 1.0, "no chair hides the next")
		var icon := Rect2(picture.chair_places[index] + picture.art.chair_icon_offset - Vector2(ICON, ICON) * 0.5, Vector2(ICON, ICON))
		assert_true(seat.encloses(icon), "what they left lies on chair %d" % index)
		assert_gte(icon.position.y - seat.position.y, BACK_IN_SIGHT, "and leaves the top of its back in sight")


func test_solo_the_phone_stands_over_the_player_and_nobody_is_lost_on_the_deck() -> void:
	NetManager.start_solo()
	var alone := _alone(DataEnums.Ending.SOLO, [])
	for prop: EndingPropData in alone.shown_props:
		if prop.texture.resource_path.ends_with("telefono.png"):
			var top: float = prop.at.y - prop.drawn_size().y
			assert_lt(top, alone.places[0].y - PERSON.y - HANDSET.x - 1.0, "the phone's hood shows over the player's head")
			assert_gte(top, 0.0, "and is whole in the picture")
			assert_lte(top + HANDSET.y, alone.places[0].y - PERSON.y, "nothing hides its handset")
			assert_lte(alone.places[0].y - prop.at.y, 12.0, "and the player stands at it, not a step away")
	var caught := _alone(DataEnums.Ending.DEVUELTO, [])
	var deck := Rect2()
	for prop: EndingPropData in caught.shown_props:
		if prop.texture.resource_path.ends_with("cubierta.png"):
			deck = Rect2(prop.at - Vector2(prop.drawn_size().x * 0.5, prop.drawn_size().y), prop.drawn_size())
	var standing: Array[Vector2] = caught.places.duplicate()
	standing.append_array(caught.art.guards)
	for feet: Vector2 in standing:
		assert_true(deck.grow_individual(0.0, -12.0, 0.0, -12.0).has_point(feet), "%s stands on the deck, inside its rails" % feet)


# --- the portraits ---------------------------------------------------------------------------------

func test_the_portraits_fill_their_frame() -> void:
	for id: String in ["rodriguez", "teniente_delgado"]:
		var image: Image = _image(PORTRAITS_DIR + id + ".png")
		assert_eq(image.get_size(), Vector2i(32, 32), id)
		var used: Rect2i = image.get_used_rect()
		assert_gte(used.size.x, 28, "%s: the shoulders reach the sides" % id)
		assert_eq(used.end.y, 32, "%s: the bust runs off the foot" % id)
		assert_gte(_tones(image), 12, "%s: a face with light and shade" % id)
