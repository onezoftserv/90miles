extends GutTest
## los-bichos-de-nuevo (art-pass "Animals at one size beside a person", "A body shows through the water",
## "Foam keeps no outline"): the animals keep their order of size, a shark's body shows under the line on an
## island and passes under the deck on a crossing, a land animal has no water line, and a drop of water keeps
## its colour. Exactly 1 player, offline, throughout.

const STEP_S: float = 0.1
const FAR_BAND := DataEnums.DistanceBand.FAR
const COAST := DataEnums.ChainFamily.COAST
const ART: CreatureArt = preload("res://assets/art/creatures/creature_art.tres")
## Each animal is drawn longer than the one before it.
const BY_SIZE: Array[Array] = [
	[&"rata", &"idle"], [&"hutia", &"idle"], [&"stray_dog", &"idle"], [&"tiburon_toro", &"move_side"],
	[&"el_tigre", &"move_side"], [&"cachalote", &"idle"],
]
const PERSON_WIDTH_PX: int = 16
const FOAM: Array[Color] = [Color8(0xFF, 0xFF, 0xFF), Color8(0xCB, 0xDB, 0xFC)]


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()


func after_each() -> void:
	WeatherManager.stop()
	NetManager.leave()


func _data(id: StringName) -> CreatureData:
	return GameState.content.get_entry(&"creatures", id) as CreatureData


func _cell(id: StringName, animation: StringName, index: int = 0) -> Image:
	var texture := _data(id).sprite_frames.get_frame_texture(animation, index) as AtlasTexture
	return texture.atlas.get_image().get_region(Rect2i(texture.region))


func _length(id: StringName, animation: StringName) -> int:
	return _cell(id, animation).get_used_rect().size.x


func _look(creature: Creature) -> CreatureLook:
	return creature.get_node(^"Look") as CreatureLook


func test_the_animals_keep_their_order_of_size() -> void:
	var before: int = 0
	for row: Array in BY_SIZE:
		var length: int = _length(row[0], row[1])
		assert_gt(length, before, "%s is %d px long, longer than the one before (%d)" % [row[0], length, before])
		before = length
	var shark: int = _length(&"reef_shark", &"move_side")
	assert_gt(shark, PERSON_WIDTH_PX, "a reef shark is longer than a person is wide")
	assert_gt(_length(&"tiburon_toro", &"move_side"), shark, "a bull shark is longer than a reef shark")


func test_a_lone_player_sees_the_sharks_body_through_the_water_of_the_beach() -> void:
	var rig := CreatureRig.make(self)
	var shark := rig.creature(&"reef_shark", Vector2i(3, 10))
	var look := _look(shark)
	look.step(STEP_S)
	var water := look.sprite.material as ShaderMaterial
	assert_not_null(water, "it is drawn at the water line")
	assert_gt(float(water.get_shader_parameter(&"under_water")), 0.0, "its body shows below the line")
	assert_eq(look.z_index, 0, "ashore it sorts as every other creature")


func test_a_lone_riders_hammerhead_passes_under_the_deck() -> void:
	var session := CrossingRig.make_session(self, 1)
	session.creature_catalog = GameState.content
	var crossing := CrossingRig.launch_on(session, &"raft", [1] as Array[int], 100.0, 180.0)
	var data := _data(&"cornuda").duplicate() as CreatureData
	var rules: Array[CreatureSpawnRuleData] = []
	for rule: CreatureSpawnRuleData in data.spawn_rules:
		var sure := rule.duplicate() as CreatureSpawnRuleData
		sure.chance = 1.0
		rules.append(sure)
	data.spawn_rules = rules
	var riding := CrossingCreatures.attach(crossing, COAST, FAR_BAND, [data] as Array[CreatureData])
	assert_eq(riding.creatures().size(), 1, "the hammerhead rides along")
	if riding.creatures().is_empty():
		return
	var look := _look(riding.creatures()[0])
	look.step(STEP_S)
	assert_eq(look.z_index, CreatureLook.UNDER_DECK_Z, "under the boards")
	assert_eq(CreatureLook.UNDER_DECK_Z, PlayerLook.UNDER_DECK_Z, "where a swimmer behind the raft is")


func test_a_rat_has_a_shadow_and_no_water_line() -> void:
	var rig := CreatureRig.make(self)
	var rat := rig.creature(&"rata", Vector2i(3, 10))
	var look := _look(rat)
	look.step(STEP_S)
	assert_null(look.sprite.material, "no water line on land")
	assert_true((look.get_node(^"Shadow") as DropShadow).visible, "a shadow on the ground")
	assert_eq(ART.entry(&"rata").under_water, 0.0)


func test_the_feral_dog_eats_lies_and_slinks_in_frames_of_its_own() -> void:
	var frames := _data(&"perro_jibaro").sprite_frames
	for animation: StringName in [&"den", &"feast", &"calm", &"cowed", &"growl", &"set", &"move"] as Array[StringName]:
		assert_true(frames.has_animation(animation), "it has `%s`" % animation)
	assert_ne(_cell(&"perro_jibaro", &"feast").get_data(), _cell(&"perro_jibaro", &"den").get_data(), "eating is not lying")


func test_a_drop_beside_a_leaping_fish_keeps_its_foam_colour() -> void:
	var drops: int = 0
	for index: int in _data(&"agujon").sprite_frames.get_frame_count(&"leap"):
		var cell := _cell(&"agujon", &"leap", index)
		for y: int in cell.get_height():
			for x: int in cell.get_width():
				if _loose(cell, x, y):
					drops += 1
					assert_has(FOAM, cell.get_pixel(x, y), "the drop at (%d, %d) of leap[%d]" % [x, y, index])
	assert_gt(drops, 0, "the leap throws drops")


# Whether the drawn pixel (x, y) has nothing drawn on its four sides.
static func _loose(cell: Image, x: int, y: int) -> bool:
	if cell.get_pixel(x, y).a <= 0.0:
		return false
	for side: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN] as Array[Vector2i]:
		var at := Vector2i(x, y) + side
		if at.x >= 0 and at.y >= 0 and at.x < cell.get_width() and at.y < cell.get_height() and cell.get_pixelv(at).a > 0.0:
			return false
	return true
