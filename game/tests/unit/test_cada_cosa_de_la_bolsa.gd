extends GutTest
## cada-cosa-de-la-bolsa (art-pass "An item is told by its picture"): the item icons drawn by
## tools/art/bag_icons.py. Each stands on one line, fills its box, steps through at least four tones
## and is no more than half outline; what is one kind of thing looks like one (raw and cooked, the
## lamp lit and dry, the jug full and empty); and a solo player sees the new picture on the ground, in
## the bag and beside a person at its true size.

const ICONS: String = "res://assets/art/items/%s.png"
const DRAWN: PackedStringArray = [
	"agua_de_piscina", "agua_hervida", "aloe", "azucar", "bidon", "binoculars", "bird_eggs", "bistec_toronja",
	"bolsa_de_agua", "bomba_achique", "botija", "bottle_note", "broken_bottle", "brujula_rota", "caldero",
	"camara_bici", "cancionero", "canned_food", "cargador_solar", "carnada_dormida", "carta_de_caridad",
	"cartas_de_caridad", "cartas_de_la_yuma", "casete_son", "cerveza", "charts", "chismosa", "chismosa_seca",
	"cloth", "coco", "compass", "compota", "conch", "conch_horn", "crab_cooked", "crab_raw", "cuaderno_maestra",
	"cuaderno_yunior", "cuc_coin", "cuchillo_abuelo", "diario_capitan", "diario_periodo_especial", "dominoes",
	"driftwood", "fardo", "fins", "fish_cooked", "fish_raw", "fishing_line", "flare", "flint_steel",
	"foto_del_hijo", "foto_familia", "fuel_hose", "gloves", "gps", "guanabana", "guao", "habanos", "hardwood",
	"hicaco", "hongo_playa", "hutia_cooked", "hutia_raw", "iguana_cooked", "iguana_raw", "inner_tube",
	"jaba_amarrada", "jaguey", "knife", "la_lista", "libreta_ramon",
]
## The row an icon's outline ends on: a thing stands on row 14, a low one hangs a row higher.
const FOOT_ROWS: Array[int] = [13, 14]
## The least an icon shows: enough to see on a beach, and enough tones to be more than a flat shape.
const LEAST_PIXELS: int = 80
const LEAST_TONES: int = 4
## A person is 16 px wide by 28 tall (docs/ART_RULES.md): nothing one carries is taller than half of them.
const PERSON_PX: int = 28
## Where the ground shows through the middle of a tube: a ring reads by its hole, 6x3 px of it at least.
const TUBE_HOLES: Dictionary[String, Rect2i] = {
	"inner_tube": Rect2i(5, 7, 6, 3),
	"camara_bici": Rect2i(5, 6, 6, 3),
}
const WORLD_ITEM_SCENE: PackedScene = preload("res://scenes/items/world_item.tscn")
const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
const HUD_SCENE: PackedScene = preload("res://scenes/ui/run_hud.tscn")


func _image(id: String) -> Image:
	return ArtChecks.read_png(ICONS % id)


# The colours of an icon but the outline's black, and how many pixels each has.
func _tones(image: Image) -> Dictionary[String, int]:
	var tones: Dictionary[String, int] = {}
	for y: int in image.get_height():
		for x: int in image.get_width():
			var colour: Color = image.get_pixel(x, y)
			if colour.a > 0.5 and colour.to_html(false) != "000000":
				var key: String = colour.to_html(false)
				tones[key] = tones.get(key, 0) + 1
	return tones


func _opaque(image: Image) -> int:
	var count: int = 0
	for y: int in image.get_height():
		for x: int in image.get_width():
			if image.get_pixel(x, y).a > 0.5:
				count += 1
	return count


# The share of the smaller icon's colours that the other has too.
func _shared_tones(a: String, b: String) -> float:
	var first: Dictionary[String, int] = _tones(_image(a))
	var second: Dictionary[String, int] = _tones(_image(b))
	var both: int = 0
	for key: String in first:
		if second.has(key):
			both += 1
	return float(both) / float(mini(first.size(), second.size()))


func test_every_icon_drawn_is_an_items_own() -> void:
	for id: String in DRAWN:
		var item := load("res://resources/items/%s.tres" % id) as ItemData
		assert_not_null(item, id)
		if item != null:
			assert_eq(item.sprite.resource_path, ICONS % id)


func test_each_stands_on_the_line_and_fills_its_box() -> void:
	for id: String in DRAWN:
		var image: Image = _image(id)
		var used: Rect2i = image.get_used_rect()
		assert_true(Rect2i(1, 1, 14, 14).encloses(used), "%s keeps to the 14x14 box: %s" % [id, used])
		assert_has(FOOT_ROWS, used.end.y - 1, "%s stands on the line" % id)
		assert_gte(_opaque(image), LEAST_PIXELS, "%s is big enough to see" % id)
		assert_lte(used.size.y * 2, PERSON_PX, "%s is at most half a person tall" % id)


func test_none_is_flat_and_none_is_mostly_outline() -> void:
	for id: String in DRAWN:
		var tones: Dictionary[String, int] = _tones(_image(id))
		var coloured: int = 0
		for key: String in tones:
			coloured += tones[key]
		assert_gte(tones.size(), LEAST_TONES, "%s has its light, middle and shade" % id)
		assert_gte(coloured * 2, _opaque(_image(id)), "%s is no more than half outline" % id)


func test_what_is_one_kind_of_thing_looks_like_one() -> void:
	for pair: Array in [["agua_de_piscina", "agua_hervida"], ["chismosa", "chismosa_seca"], ["bidon", "botija"],
			["broken_bottle", "rum"], ["cloth", "gloves"], ["cloth", "jaba_amarrada"], ["fish_raw", "carnada_dormida"],
			["charts", "cartas_de_caridad"], ["conch", "conch_horn"], ["compass", "brujula_rota"]]:
		assert_gte(_shared_tones(pair[0], pair[1]), 0.5, "%s and %s share their materials" % pair)


func test_the_ground_shows_through_a_tube() -> void:
	for id: String in TUBE_HOLES:
		var hole: Rect2i = TUBE_HOLES[id]
		assert_true(_image(id).get_region(hole).is_invisible(), "%s is open in the middle" % id)


func test_raw_and_cooked_are_told_apart_by_colour() -> void:
	for pair: Array in [["crab_raw", "crab_cooked"], ["fish_raw", "fish_cooked"], ["iguana_raw", "iguana_cooked"]]:
		assert_lte(_shared_tones(pair[0], pair[1]), 0.5, "%s is another colour than %s" % pair)


func test_solo_the_new_picture_lies_on_the_ground_and_sits_in_the_bag() -> void:
	NetManager.start_solo()
	var session := SESSION_SCENE.instantiate() as CoopSession
	session.local_name = "Yuni"
	add_child_autofree(session)
	session.start()
	var body: PlayerBody = session.body(CoopSession.HOST_ID)
	body.player_input.enabled = false
	var hud := HUD_SCENE.instantiate() as RunHud
	add_child_autofree(hud)
	hud.bind(session, CoopSession.HOST_ID, true)
	for id: StringName in [&"cloth", &"driftwood", &"agua_hervida"]:
		var lying := WORLD_ITEM_SCENE.instantiate() as WorldItem
		lying.item_id = id
		add_child_autofree(lying)
		await wait_frames(2)
		var icon := lying.get_node(^"Look/Icon") as Sprite2D
		assert_eq(icon.texture.resource_path, ICONS % id, "%s on the ground" % id)
		assert_eq(icon.global_scale, Vector2.ONE, "at its own size")
		body.inventory.slots[0].clear()
		assert_eq(body.inventory.add(id, 1), 1)
		hud.strip.refresh()
		assert_eq(hud.strip.slot_view(0).icon.texture, icon.texture, "%s in the bag" % id)
