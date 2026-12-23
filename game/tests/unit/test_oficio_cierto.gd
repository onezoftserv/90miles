extends GutTest
## oficio-cierto: the oficio screen tells the truth. Each background's kit is data that names items
## that exist and is handed once, as the run sets the background; the skill lines say only what the
## game does; the Ex-militar's Stealth seam and quieter fights are read; the Pescador's manía pays
## only away from the water; and a background's own recipe taught in a run does not carry to the
## next. A bare player, exactly 1 player and offline (no session, no second peer). The shell and menu
## cases are in test_oficio_cierto_solo.gd, host and client in test_oficio_cierto_net.gd.

const PLAYER_SCENE: PackedScene = preload("res://scenes/player/player.tscn")
## Background -> its kit, as the oficio screen promises it.
const KITS: Dictionary[StringName, Dictionary] = {
	&"pescador": {&"fishing_line": 1},
	&"mecanico": {&"pliers": 1, &"nails": 4},
	&"medico": {&"aloe": 2, &"cloth": 2},
	&"maestro": {&"charts": 1},
	&"musico": {&"maracas": 1},
	&"ex_militar": {&"machete": 1, &"military_belt": 1},
	&"el_recomendado": {},
}
## Background -> its skill line, each a thing the game does for that background alone.
const SKILL_LINES: Dictionary[StringName, String] = {
	&"pescador": "Pesca: pesca más rápido y le va mejor con la nasa",
	&"mecanico": "Construcción: balsas más rápido, remienda en la mitad del tiempo",
	# fruta-roja (2026-12-13): the Médico names every unknown plant on sight.
	&"medico": "Medicina: cura mejor, conoce las plantas y, con ánimo, convence una vez a los guardias",
	&"maestro": "Navegación: lleva el rumbo en el mar y, con ánimo, convence una vez a los guardias",
	&"musico": "Ánimo: su música le levanta el ánimo al grupo",
	&"ex_militar": "Sigilo y combate: hace menos ruido, pega más duro",
	&"el_recomendado": "Ninguna: modo difícil. Habla en consignas",
}

var body: PlayerBody


func before_each() -> void:
	body = PLAYER_SCENE.instantiate() as PlayerBody
	add_child_autofree(body)


func _background(id: StringName) -> BackgroundData:
	return GameState.content.get_entry(&"backgrounds", id) as BackgroundData


func _count(player: PlayerBody, item_id: StringName) -> int:
	return player.inventory.count_id(item_id)


# A ground of beach with water on the cells `wet`.
func _ground(wet: Array[Vector2i]) -> GridTerrain:
	var cells: Dictionary[Vector2i, DataEnums.Terrain] = {}
	for cell: Vector2i in wet:
		cells[cell] = DataEnums.Terrain.SHALLOWS
	var ground := GridTerrain.new()
	ground.cells = cells
	return ground


# --- the screen ----------------------------------------------------------------------------------

func test_every_kit_is_items_that_exist() -> void:
	var ids := PackedStringArray()
	for id: StringName in GameState.content.list_ids(&"backgrounds"):
		ids.append(String(id))
		var data := _background(id)
		assert_eq(data.starting_items, KITS[id], "%s starts with its kit" % id)
		for item_id: StringName in data.starting_items:
			assert_true(GameState.content.has_entry(&"items", item_id), "%s is an item" % item_id)
	ids.sort()
	var expected := PackedStringArray()
	for id: StringName in KITS:
		expected.append(String(id))
	expected.sort()
	assert_eq(ids, expected, "every background has a kit line, empty or not")


func test_the_skill_lines_say_what_the_game_does() -> void:
	for id: StringName in SKILL_LINES:
		assert_eq(_background(id).skill_summary_es, SKILL_LINES[id], String(id))
		assert_false(_background(id).skill_summary_en.is_empty(), "%s has an English line" % id)


func test_the_screen_says_what_each_one_carries() -> void:
	assert_eq(OficioScreen.kit_line(GameState.content, &"pescador"), "Lleva: Nylon y anzuelo")
	assert_eq(OficioScreen.kit_line(GameState.content, &"mecanico"), "Lleva: Alicate, Clavos ×4")
	assert_eq(OficioScreen.kit_line(GameState.content, &"medico"), "Lleva: Sábila ×2, Trapo ×2")
	assert_eq(OficioScreen.kit_line(GameState.content, &"maestro"), "Lleva: Cartas náuticas")
	assert_eq(OficioScreen.kit_line(GameState.content, &"musico"), "Lleva: Maracas de coco")
	assert_eq(OficioScreen.kit_line(GameState.content, &"ex_militar"), "Lleva: Machete, Cinto militar")
	assert_eq(OficioScreen.kit_line(GameState.content, &"el_recomendado"), "Lleva: lo que tiene puesto")


# --- the kit -------------------------------------------------------------------------------------

func test_setting_the_background_hands_its_kit_once() -> void:
	var oficio := Oficio.of(body)
	assert_true(oficio.set_background(&"mecanico"))
	assert_eq(_count(body, &"pliers"), 1)
	assert_eq(_count(body, &"nails"), 4)
	assert_false(oficio.set_background(&"mecanico"), "the run keeps its first choice")
	assert_false(oficio.set_background(&"medico"))
	assert_eq(_count(body, &"pliers"), 1, "and hands nothing again")
	assert_eq(_count(body, &"nails"), 4)
	assert_eq(_count(body, &"aloe"), 0)


func test_the_kit_reads_the_data() -> void:
	var oficio := Oficio.of(body)
	assert_true(oficio.kit().is_empty(), "no background, no kit")
	body.background_id = &"medico"
	assert_eq(oficio.kit(), {&"aloe": 2, &"cloth": 2} as Dictionary[StringName, int])


func test_el_recomendado_starts_with_nothing() -> void:
	assert_true(Oficio.of(body).set_background(&"el_recomendado"))
	for slot: InventorySlot in body.inventory.slots:
		assert_true(slot.is_empty(), "hard mode carries nothing")


func test_a_full_pack_takes_what_fits() -> void:
	var heavy := body.inventory.tuning.weight_limit - 0.5
	body.inventory.tuning = body.inventory.tuning.duplicate()
	body.inventory.tuning.weight_limit = 0.6
	assert_true(Oficio.of(body).set_background(&"mecanico"))
	assert_eq(_count(body, &"pliers"), 1, "the pliers (0.5) fit")
	assert_eq(_count(body, &"nails"), 1, "then one nail (0.1) and no more")
	assert_gt(heavy, 0.0)


# --- the Ex-militar ------------------------------------------------------------------------------

func test_the_ex_militar_is_harder_to_spot() -> void:
	assert_eq(SpotMeter.stealth_level_of(body), 0, "no background, no Stealth")
	body.background_id = &"pescador"
	assert_eq(SpotMeter.stealth_level_of(body), 0)
	body.background_id = &"ex_militar"
	assert_eq(SpotMeter.stealth_level_of(body), 1, "Stealth is his own skill, at its start level")
	assert_eq(SpotMeter.stealth_bonus_s(SpotMeter.stealth_level_of(body)), 1.0, "a second longer to spot")
	assert_eq(SpotMeter.stealth_level_of(Node2D.new()), 0, "a node that is no player")


func test_the_ex_militar_spot_meter_needs_three_seconds() -> void:
	body.background_id = &"ex_militar"
	var meter := SpotMeter.new()
	var bonus: float = SpotMeter.stealth_bonus_s(SpotMeter.stealth_level_of(body))
	for i: int in 25:
		meter.step(true, false, 0.1, bonus)
	assert_almost_eq(meter.fraction(bonus), 2.5 / 3.0, 0.001, "2.5 s of light fills 5/6 of his 3 s")


func test_the_ex_militar_fights_quieter() -> void:
	assert_eq(Pelea.noise_factor(body), 1.0)
	body.background_id = &"ex_militar"
	assert_eq(Pelea.noise_factor(body), 0.5, "his swings and blows carry half as far")
	assert_eq(Pelea.melee_factor(body), 1.5, "and still hit harder")
	body.background_id = &"maestro"
	assert_eq(Pelea.noise_factor(body), 1.0)


# --- the Pescador's manía -----------------------------------------------------------------------

func test_water_within_reads_the_ground() -> void:
	body.terrain = _ground([Vector2i(3, 0)])
	body.global_position = Vector2(8.0, 8.0)
	assert_eq(body.cell(), Vector2i(0, 0))
	assert_true(Oficio.water_within(body, 3), "water three tiles off")
	assert_false(Oficio.water_within(body, 2))
	body.terrain = _ground([Vector2i(4, 4)])
	assert_false(Oficio.water_within(body, 3), "four tiles off is away from the water")
	assert_false(Oficio.water_within(null, 3))


func test_the_pescador_pines_only_away_from_the_water() -> void:
	body.background_id = &"pescador"
	body.global_position = Vector2(8.0, 8.0)
	body.terrain = _ground([Vector2i(2, 1)])
	var morale: float = body.meters.morale
	body.crafter.advance(60.0)
	assert_eq(body.meters.morale, morale, "by the water he is fine")
	body.terrain = _ground([Vector2i(0, 0)])
	body.crafter.advance(60.0)
	assert_eq(body.meters.morale, morale, "standing in it too")
	body.terrain = _ground([Vector2i(9, 9)])
	body.crafter.advance(60.0)
	assert_almost_eq(morale - body.meters.morale, 0.5, 0.001, "inland he loses 0.5 a minute")


func test_another_mania_pays_by_the_water_too() -> void:
	body.background_id = &"mecanico"
	body.global_position = Vector2(8.0, 8.0)
	body.terrain = _ground([Vector2i(1, 0)])
	var thirst: float = body.meters.thirst
	body.crafter.advance(60.0)
	assert_almost_eq(thirst - body.meters.thirst, 0.6, 0.001, "the Mecánico sweats wherever he stands")


# --- what carries --------------------------------------------------------------------------------

func test_a_background_recipe_does_not_carry() -> void:
	assert_true(Herencia.carries(&"raft_amarre"), "a recipe of nobody's oficio carries")
	assert_false(Herencia.carries(&"raft_calafateo"), "the Mecánico's caulking does not")
	assert_false(Herencia.carries(&"pescado_salao"), "nor the Pescador's salting")
	assert_false(Herencia.carries(&"no_such_recipe"))
