extends GutTest
## lo-que-se-prende (art-pass "What lights up lights up where its picture has it", "What cooks, catches and is
## pried is drawn"): the light, smoke and sound marks that the game draws over a picture fall on the part of the
## picture they belong to, which is painted unlit; a spit, a pot, a net and a nailed plate are pictures. Drawing
## only. The last tests play it with exactly 1 player, offline.

# The player's scene first (test_a_la_brasa.gd says why).
const PLAYER_SCENE: PackedScene = preload("res://scenes/player/player.tscn")
const FIRE_SCENE: PackedScene = preload("res://scenes/structures/fire.tscn")
const CREATURE_SCENE: PackedScene = preload("res://scenes/creatures/creature.tscn")
const ART: String = "res://assets/art/structures/"
## A place's picture stands on the foot of its cell, this far below its middle (DecorLook.offset).
const FOOT_PX: float = 8.0
## Master palette: unlit glass, the dial's dark window and its needle.
const GLASS: Color = Color("847e87")
const DIAL_DARK: Color = Color("663931")
const NEEDLE: Color = Color("d9a066")


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
	WeatherManager.stop()
	NetManager.leave()


func _generator(id: StringName) -> GeneratorData:
	return (GameState.content.get_entry(&"pois", id) as PoiData).generator


# The pixel of `picture` at `at` from the point its middle stands on, `foot` px over its last row.
func _pixel(picture: Image, at: Vector2, foot: float) -> Color:
	return picture.get_pixelv(Vector2i((at + Vector2(picture.get_width() / 2.0, picture.get_height() - foot)).floor()))


# --- lights -------------------------------------------------------------------------------------

func test_the_generators_bulb_and_smoke() -> void:
	var data: GeneratorData = _generator(&"planta_electrica")
	var shed: Image = ArtChecks.read_png(ART + "planta_electrica.png")
	assert_eq(DecorArtData.standard().look_for(&"planta_electrica", DataEnums.Terrain.SCRUB).offset, Vector2(0.0, FOOT_PX))
	for corner: Vector2 in [Vector2(-1.0, -1.0), Vector2(0.0, -1.0), Vector2(-1.0, 0.0), Vector2.ZERO]:
		assert_eq(_pixel(shed, data.lamp_offset + corner, FOOT_PX), GLASS, "the bulb's own glass, unlit")
	assert_gt(_pixel(shed, data.exhaust_offset, FOOT_PX).a, 0.5, "the smoke starts in the chimney's mouth")
	var top: int = shed.get_height() + int(data.exhaust_offset.y - FOOT_PX)
	assert_eq(top, shed.get_used_rect().position.y, "the highest thing of the shed")


func test_the_radios_dial_is_dark_until_it_is_lit() -> void:
	var cave: Image = ArtChecks.read_png(ART + "cueva_radio.png")
	for x: int in int(RadioSet.DIAL_AT.size.x):
		for y: int in int(RadioSet.DIAL_AT.size.y):
			var at: Vector2 = RadioSet.DIAL_AT.position + Vector2(x, y)
			assert_eq(_pixel(cave, at, FOOT_PX), NEEDLE if RadioSet.DIAL_NEEDLE.has_point(at) else DIAL_DARK, "dial at %s" % at)
	assert_true(RadioSet.DIAL_AT.encloses(RadioSet.DIAL_NEEDLE))
	assert_eq(ConcursoView.NOTE_FROM, RadioSet.AERIAL, "the show's notes leave the same aerial")
	assert_lt(RadioSet.AERIAL.y, RadioSet.DIAL_AT.position.y, "over the set")


func test_the_buoys_flame_is_behind_its_glass() -> void:
	var data: GeneratorData = _generator(&"mastil_de_la_boya")
	var mast: Image = ArtChecks.read_png(ART + "sign_boya.png")
	var here: Color = _pixel(mast, data.lamp_offset, 0.0)
	assert_gt(here.b, here.r, "blue glass at %s, not %s" % [data.lamp_offset, here])
	assert_lt(data.lamp_offset.y, -30.0, "over the board")


func test_the_dark_lighthouses_flame_is_in_its_lantern() -> void:
	var data: GeneratorData = _generator(&"lighthouse_tower")
	var tower := (load("res://scenes/art/faro_tower.tscn") as PackedScene).instantiate() as FaroTower
	autofree(tower)
	var size: Vector2 = tower.texture.get_size() if tower.texture != null else Vector2(ArtChecks.read_png(ART + "faro.png").get_size())
	var at := Vector2i((data.lamp_offset + Vector2(size.x / 2.0, size.y - FOOT_PX)).floor())
	var inside: bool = false
	for pane: Rect2i in tower.glass:
		inside = inside or pane.has_point(at)
	assert_true(inside, "%s is glass" % at)


func test_what_burns_is_not_darkened_by_the_night() -> void:
	var generator := Generator.new()
	add_child_autofree(generator)
	generator.setup(null, GameState.content.get_entry(&"pois", &"planta_electrica") as PoiData)
	var glow := generator.get_node(NodePath(Generator.GLOW_NODE)) as Node2D
	assert_eq((glow.material as CanvasItemMaterial).light_mode, CanvasItemMaterial.LIGHT_MODE_UNSHADED)
	assert_null(generator.material, "its smoke is a thing in the night")
	var radio := RadioSet.new()
	add_child_autofree(radio)
	assert_eq((radio.material as CanvasItemMaterial).light_mode, CanvasItemMaterial.LIGHT_MODE_UNSHADED)


# --- pictures -----------------------------------------------------------------------------------

func test_the_plate_has_a_look_for_every_nail_left() -> void:
	var data := PryData.new()
	data.pulls = 4
	data.per_pull = 3
	var plate := PrySpot.new()
	add_child_autofree(plate)
	plate.data = data
	var seen: Dictionary[int, bool] = {}
	for left: int in range(plate.full(), -1, -1):
		plate.left = left
		seen[plate.heads_shown()] = true
		assert_not_null(PropLook.frame_of(PrySpot.ART, StringName("nails_%d" % plate.heads_shown())), "%d left" % left)
	assert_eq(seen.size(), PrySpot.NAIL_HEADS + 1, "four nails to none")


func test_the_raft_cooks_in_the_same_pot() -> void:
	var point := StovePoint.new()
	add_child_autofree(point)
	point.stove = CrossingStove.new()
	assert_eq(point.pot_look(), &"empty")
	for portions: int in range(1, 7):
		point.stove.portions = portions
		assert_eq(point.pot_look(), StringName("broth_%d" % mini(portions, 3)))
		assert_not_null(PropLook.frame_of(StovePoint.POT, point.pot_look()))


# --- one player, offline ------------------------------------------------------------------------

func test_solo_a_fish_hangs_at_its_own_size_over_the_flame() -> void:
	var session := CrossingRig.make_session(self, 1)
	var body: PlayerBody = session.body(1)
	body.set_physics_process(false)
	var fire := FIRE_SCENE.instantiate() as Fire
	session.add_child(fire)
	fire.set_physics_process(false)
	fire.global_position = body.global_position
	fire.roast.set_physics_process(false)
	fire.light()
	for slot: InventorySlot in body.inventory.slots:
		slot.clear()
	body.inventory.add(&"fish_raw", 3)
	body.held_slot = 0
	fire.roast.interactable.interacted.emit(body)
	assert_gt(fire.roast.count, 0, "it is on the spit")
	var fish: Texture2D = (GameState.content.get_entry(&"items", &"fish_raw") as ItemData).sprite
	var most: float = float(fire.roast.slots() - 1) * Asador.ART_STEP_PX
	assert_lte(most + fish.get_width(), float(StructureArtData.standard().spit.get_width()), "as many as fit hang between the forks")
	var bar: float = Asador.ART_FOOT_PX - StructureArtData.standard().spit.get_height() + 6.0
	assert_between(Asador.ART_RISE_PX, bar - 2.0, bar + 4.0, "on the bar")


func test_solo_a_net_lies_at_the_feet_of_what_it_caught() -> void:
	for id: StringName in [&"land_crab", &"rata", &"perro_jibaro"]:
		var creature := CREATURE_SCENE.instantiate() as Creature
		creature.data = GameState.content.get_entry(&"creatures", id) as CreatureData
		add_child_autofree(creature)
		creature.set_physics_process(false)
		var net := creature.get_node(NodePath(NetOver.NODE_NAME)) as NetOver
		await wait_process_frames(2)
		assert_false(net.visible, "%s is free" % id)
		creature.tangled_s = 5.0
		await wait_process_frames(2)
		assert_true(net.visible, "%s is caught" % id)
		var picture: Rect2 = net.drawn()
		assert_almost_eq(net.position.y, picture.end.y + NetOver.LEADS_PX, 0.01)
		assert_gte(float(NetOver.art_for(picture.size).get_width()), picture.size.x - 8.0, "it covers %s" % id)
		creature.tangled_s = 0.0
		await wait_process_frames(2)
		assert_false(net.visible, "%s got out" % id)
