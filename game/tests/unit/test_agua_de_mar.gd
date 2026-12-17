extends GutTest
## agua-de-mar (crafting-inventory "Seawater in a cup"; ITEMS "Seawater cup": anywhere, the desperate
## option), with exactly 1 player, offline, on a reef: the plastic jug in hand in the wading water
## fills a seawater cup with a short hold; the jug stays, and dry ground and an empty hand fill
## nothing. The cup drinks as it always did (test_food_items_solo.gd).

const T := DataEnums.Terrain
const JUG: StringName = &"plastic_jug"
const SEA_CUP: StringName = &"seawater_cup"

var settings_path: String = UserTmp.path("test_agua_de_mar_settings.cfg")
var tuning: FoodTuning = FoodTuning.standard()
var reef: FoodReef


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	reef = FoodReef.new()


func after_each() -> void:
	WeatherManager.stop()
	NetManager.leave()
	if FileAccess.file_exists(settings_path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(settings_path))
	if FileAccess.file_exists(Perfil.path_beside(settings_path)):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(Perfil.path_beside(settings_path)))


func test_the_numbers_are_data() -> void:
	assert_eq(tuning.scoop_container_ids, [JUG] as Array[StringName], "the jug holds the sea")
	assert_eq(tuning.scoop_item_id, SEA_CUP)
	assert_eq(tuning.scoop_terrain, [T.SHALLOWS, T.REEF_FLAT] as Array[T], "the wading water")
	assert_almost_eq(tuning.scoop_hold_s, 2.0, 0.001)
	var words := HudText.load_default()
	assert_eq(words.prompt_verb(&"sea_scoop", "es"), "Llenar")
	assert_eq(words.prompt_label(&"sea_scoop", "es"), "un vaso de agua de mar")


func test_one_player_fills_a_seawater_cup_with_the_jug_in_the_shallows() -> void:
	await reef.land(self, settings_path)
	var body := reef.body
	var work: HandWork = body.crafter.hand_work
	var slot: int = reef.in_hand(JUG)
	reef.stand_on(reef.built().landing_cells()[0])
	assert_eq(work.verb_for(body), HandWork.Verb.NONE, "on dry sand the jug fills nothing")
	var shallows: Vector2i = reef.cell_of([T.SHALLOWS])
	assert_gte(shallows.x, 0)
	reef.stand_on(shallows)
	assert_eq(work.verb_for(body), HandWork.Verb.SCOOP)
	assert_eq(work.prompt_id_for(body), &"sea_scoop")
	assert_almost_eq(work.hold_time_for(body), tuning.scoop_hold_s, 0.001)
	assert_eq(reef.pick(), work, "nothing else there: filling is what a press reaches")
	reef.hold(tuning.scoop_hold_s - 0.5)
	reef.let_go()
	assert_eq(body.inventory.count_id(SEA_CUP), 0, "a hold cut short fills nothing")
	reef.hold(tuning.scoop_hold_s + 0.2)
	reef.let_go()
	assert_eq(body.inventory.count_id(SEA_CUP), 1, "one seawater cup")
	assert_eq(body.inventory.count_id(JUG), 1, "the jug stays")
	assert_eq(body.inventory.slots[slot].item_id, JUG, "and stays in hand")
	# With nothing in hand the water still offers nothing (la-pesquera).
	body.held_slot = -1
	assert_eq(work.verb_for(body), HandWork.Verb.NONE)

