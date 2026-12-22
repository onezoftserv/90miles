extends GutTest
## cada-cual-con-lo-suyo (art-pass "Everyone in their own clothes" and "Clothes cut from a tracked
## outfit"): each named person of the islands wears a head nobody else has, no two people look the
## same, Tu pinta offers none of it, every outfit keeps the shades a gesture's arms take, and one
## offline player meets the lady of the cay in her own headscarf and dress. Drawing only.

const NPC_LOOKS: String = "res://scenes/npc/looks/"
const PLAYER_LOOKS: String = "res://assets/art/characters/looks/"
const TEE: StringName = &"outfit_tee_shorts"
const SENORA: StringName = &"senora_del_cayo"
## Who has a name and a head of their own since this change.
const HEADS: Dictionary[StringName, StringName] = {
	&"ramon": &"hair_ramon", &"fefa": &"hair_fefa", &"garrido": &"hair_garrido", &"el_loco": &"hair_el_loco",
	&"rosita": &"hair_rosita", &"senora_del_cayo": &"hair_senora_del_cayo", &"mirta": &"hair_mirta",
	&"tito": &"hair_tito", &"eusebio": &"hair_eusebio", &"turista": &"hair_turista", &"yamile": &"hair_yamile",
	&"suset": &"hair_suset", &"yoyo": &"hair_yoyo", &"lancheros": &"hair_lanchero",
	&"lancheros_del_fardo": &"hair_lanchero_rojo", &"balsera_novia": &"hair_novia", &"balsero_novio": &"hair_novio",
}
## Two people's standing frames differ in at least this many pixels (a figure draws about 330).
const APART_MIN: int = 60
## Where the drawn arms of a gesture take their cloth on the standing front frame, light to dark.
const SLEEVE_CELLS: Array[Vector2i] = [Vector2i(13, 22), Vector2i(15, 22), Vector2i(14, 22), Vector2i(12, 22)]

var rig: PeopleRig = PeopleRig.new(self, "test_cada_cual_con_lo_suyo")


func after_each() -> void:
	rig.after()


func after_all() -> void:
	LookComposer.clear_cache()


func _looks() -> Dictionary[StringName, NpcLookData]:
	var found: Dictionary[StringName, NpcLookData] = {}
	for file: String in DirAccess.get_files_at(NPC_LOOKS):
		if file.ends_with(".tres"):
			found[StringName(file.get_basename())] = load(NPC_LOOKS + file) as NpcLookData
	return found


func _image(texture: Texture2D) -> Image:
	var image: Image = texture.get_image()
	image.convert(Image.FORMAT_RGBA8)
	return image


func test_each_named_person_wears_a_head_nobody_else_has() -> void:
	var looks: Dictionary[StringName, NpcLookData] = _looks()
	for id: StringName in HEADS:
		assert_true(looks.has(id), "%s has a look" % id)
		assert_eq(looks[id].look.hair_id, HEADS[id], "%s wears their own head" % id)
		assert_eq(LookComposer.compose(looks[id].look).fallbacks, PackedStringArray(), "%s composes with every part" % id)
		for other: StringName in looks:
			if other != id:
				assert_ne(looks[other].look.hair_id, HEADS[id], "%s does not wear %s's head" % [other, id])
		assert_false(Pinta.HAIRS.has(HEADS[id]), "Tu pinta does not number %s" % HEADS[id])
		assert_null(Pinta.part_of(HEADS[id]), "nor offers it to be won")
	for file: String in DirAccess.get_files_at(PLAYER_LOOKS):
		if file.ends_with(".tres"):
			var look := load(PLAYER_LOOKS + file) as PlayerLookData
			assert_false(HEADS.values().has(look.hair_id), "%s keeps a head of the pack" % file)


func test_no_two_people_look_the_same() -> void:
	var frames: Dictionary[StringName, Image] = {}
	var worn: Dictionary[String, StringName] = {}
	var looks: Dictionary[StringName, NpcLookData] = _looks()
	for id: StringName in looks:
		frames[id] = _image(looks[id].frame())
		var both: String = "%s with %s" % [looks[id].look.hair_id, looks[id].look.outfit_id]
		assert_false(worn.has(both), "%s wears %s, and so does %s" % [id, both, worn.get(both, &"")])
		worn[both] = id
		assert_ne(looks[id].look.outfit_id, TEE, "%s has clothes of their own" % id)
	var ids: Array[StringName] = looks.keys()
	assert_gt(ids.size(), 30, "everyone is here")
	for a: int in ids.size():
		for b: int in range(a + 1, ids.size()):
			var differing: int = 0
			for y: int in 32:
				for x: int in 32:
					if frames[ids[a]].get_pixel(x, y) != frames[ids[b]].get_pixel(x, y):
						differing += 1
			if differing < APART_MIN:
				fail_test("%s and %s differ in %d pixels" % [ids[a], ids[b], differing])


func test_every_outfit_keeps_the_shades_a_gestures_arms_take() -> void:
	var ramps: Image = ArtTuning.standard().player_ramps.get_image()
	var catalog := ContentCatalog.new(LookComposer.DEFAULT_ROOT, {LookComposer.PARTS: LookPart})
	var read: int = 0
	for id: StringName in catalog.list_ids(LookComposer.PARTS):
		var part := catalog.get_entry(LookComposer.PARTS, id) as LookPart
		# The soldiers' olive is no key ramp, El Chino's tracksuit has a white trim there, and the boy's
		# sheet sits three rows lower.
		if part.layer != LookPart.Layer.OUTFIT or part.figure == LookPart.BOY or [&"outfit_uniform", &"outfit_tracksuit"].has(id):
			continue
		read += 1
		var sheet: Image = _image(part.sheet)
		for shade: int in PaletteSwap.SHADES:
			var at: Vector2i = SLEEVE_CELLS[shade]
			assert_eq(ArtChecks.hex(sheet.get_pixelv(at)), ArtChecks.hex(ramps.get_pixel(shade, PaletteSwap.KEY_ROW)), "%s keeps shade %d at %s" % [id, shade, at])
	assert_gt(read, 20, "the outfits are read")


func test_a_solo_player_meets_the_lady_of_the_cay_in_her_own_clothes() -> void:
	rig.before()
	NpcPlacement.pin(SENORA, true)
	var shell := rig.shell()
	await wait_process_frames(2)
	assert_eq(shell.session.peer_ids().size(), 1, "one offline player")
	var standing := NpcKeeper.of(shell.session).body_of(SENORA)
	assert_not_null(standing, "she stands by her palm")
	if standing != null:
		assert_same(standing.sprite.texture, NpcLookData.frame_of(SENORA), "drawn in her own look")
	assert_same(NpcBody.portrait_of(GameState.content.get_entry(&"npcs", SENORA) as NpcData), NpcLookData.frame_of(SENORA), "and so in the talk panel")
	var look: PlayerLookData = NpcLookData.of(SENORA).look
	assert_eq(look.hair_id, &"hair_senora_del_cayo")
	assert_eq(look.outfit_id, &"outfit_sayon")
