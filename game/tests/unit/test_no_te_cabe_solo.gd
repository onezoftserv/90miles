extends GutTest
## no-te-cabe (crafting-inventory "A full bag says so") with exactly 1 player, offline: a lone player with
## a full or heavy bag read nothing over what it would not take, and a well gave nothing to a thirsty one
## whose cup had no room. The prompt now says why before they press (no slot, or the weight), and clean
## water is drunk where it stands: at the well, the rain catcher and the still, never the pool's.

const WELL_CUP: StringName = &"well_cup"
const POOL_WATER: StringName = &"agua_de_piscina"

var words: HudText = HudText.load_default()
var body: PlayerBody


func before_each() -> void:
	body = CreatureRig.make(self).player(Vector2i(3, 10))
	for slot: InventorySlot in body.inventory.slots:
		slot.clear()


# Every slot but the last `free` taken by something light that never stacks with what the test picks up.
func _fill(free: int = 0) -> void:
	for index: int in body.inventory.slots.size() - free:
		var slot := body.inventory.slots[index]
		slot.item_id = &"fishing_line"
		slot.count = 1
		slot.uses_left = 1


# As near the weight limit as whole stones of it go: heavy things in the first slots.
func _load_up(id: StringName) -> void:
	var item := body.inventory.item_for(id)
	while body.inventory.room_for(id) == Inventory.Room.ROOM_OK:
		assert_gt(item.weight, 0.0)
		if body.inventory.add(id, 1) < 1:
			return


func _lying(id: StringName) -> WorldItem:
	var item := (load("res://scenes/items/world_item.tscn") as PackedScene).instantiate() as WorldItem
	item.item_id = id
	item.count = 1
	body.get_parent().add_child(item)
	autofree(item)
	return item


func _rows(on: Interactable, locale: String = "es") -> PackedStringArray:
	return InteractPrompt.bag_lines(on, body, words, locale, "G")


func _well(poi_id: StringName) -> Well:
	var well: Well = autofree(Well.new())
	well.setup(null, GameState.content.get_entry(&"pois", poi_id) as PoiData)
	return well


func test_the_prompt_says_there_is_no_slot_before_the_press() -> void:
	var lying := _lying(&"rope")
	_fill(1)
	assert_eq(_rows(lying.interactable), PackedStringArray(), "with room it says nothing new")
	_fill()
	assert_eq(_rows(lying.interactable), PackedStringArray(["No te cabe: suelta algo con [G]."]))
	assert_eq(_rows(lying.interactable, "en"), PackedStringArray(["No room: drop something with [G]."]))
	lying.interactable.use(body)
	assert_eq(lying.count, 1, "and the press leaves it where it lies, as before")


func test_the_prompt_says_it_is_the_weight() -> void:
	_load_up(&"bidon")
	var lying := _lying(&"bidon")
	assert_eq(body.inventory.room_for(&"bidon"), Inventory.Room.TOO_HEAVY)
	assert_eq(_rows(lying.interactable), PackedStringArray(["Pesa mucho: suelta algo con [G]."]))
	assert_eq(_rows(lying.interactable, "en"), PackedStringArray(["Too heavy: drop something with [G]."]))


func test_a_thirsty_player_with_no_room_drinks_at_the_well() -> void:
	var well := _well(&"lighthouse_well")
	assert_eq(well.item_id, WELL_CUP)
	_fill()
	body.meters.thirst = 40.0
	assert_eq(_rows(well), PackedStringArray(["No te cabe: lo bebes aquí."]))
	well.use(body)
	assert_almost_eq(body.meters.thirst, 70.0, 0.01, "the cup's own thirty")
	assert_eq(body.inventory.count_id(WELL_CUP), 0)
	assert_eq(well.drawn, 1, "the bucket went down for it")
	assert_eq(_rows(well), PackedStringArray(), "and while it is down there is nothing to refuse")
	assert_false(well.bucket_up)
	well.use(body)
	assert_almost_eq(body.meters.thirst, 70.0, 0.01, "one cup a bucket")


func test_who_is_not_thirsty_wastes_no_cup() -> void:
	var well := _well(&"lighthouse_well")
	_fill()
	body.meters.thirst = 100.0
	assert_eq(_rows(well), PackedStringArray(["No te cabe: suelta algo con [G]."]))
	well.use(body)
	assert_eq(well.drawn, 0)
	assert_true(well.bucket_up)


func test_with_room_the_cup_goes_in_the_bag_as_ever() -> void:
	var well := _well(&"lighthouse_well")
	body.meters.thirst = 40.0
	well.use(body)
	assert_eq(body.inventory.count_id(WELL_CUP), 1)
	assert_almost_eq(body.meters.thirst, 40.0, 0.01)


func test_nobody_drinks_the_pool_by_accident() -> void:
	var pool := _well(&"piscina")
	assert_eq(pool.item_id, POOL_WATER)
	_fill()
	body.meters.thirst = 10.0
	assert_eq(_rows(pool), PackedStringArray(["No te cabe: suelta algo con [G]."]), "it has to be boiled")
	pool.use(body)
	assert_almost_eq(body.meters.thirst, 10.0, 0.01)
	assert_eq(pool.drawn, 0)


func test_the_rain_catcher_and_the_still_pour_too() -> void:
	_fill()
	for scene: String in ["rain_catcher", "destilador"]:
		body.meters.thirst = 20.0
		var made: Node2D = (load("res://scenes/structures/%s.tscn" % scene) as PackedScene).instantiate() as Node2D
		body.get_parent().add_child(made)
		autofree(made)
		made.set(&"cups", 2)
		var on := made.get(&"interactable") as Interactable
		assert_eq(_rows(on), PackedStringArray(["No te cabe: lo bebes aquí."]), scene)
		on.use(body)
		assert_eq(int(made.get(&"cups")), 1, "%s: one cup drunk" % scene)
		assert_gt(body.meters.thirst, 20.0, scene)


func test_a_bare_palm_and_a_named_secret_refuse_nothing() -> void:
	_fill()
	var palm := (load("res://scenes/levels/palm.tscn") as PackedScene).instantiate() as Palm
	palm.coconuts = 1
	body.get_parent().add_child(palm)
	autofree(palm)
	assert_eq(_rows(palm.interactable), PackedStringArray(["No te cabe: suelta algo con [G]."]), "nobody climbs it for nothing")
	palm.coconuts = 0
	assert_eq(_rows(palm.interactable), PackedStringArray())
	palm.coconuts = 1
	palm.interactable.hides_contents = true
	assert_eq(_rows(palm.interactable), PackedStringArray(), "what the prompt does not name stays unnamed")


# lo-que-si-puedes: with a full bag the button goes to what the player can do. A log lying in the raft's
# site, nearer than the site, used to keep it with "Pesa mucho".
func test_what_does_not_fit_gives_way_to_the_raft() -> void:
	var lying := _lying(&"rope")
	lying.global_position = body.global_position
	var site := (load("res://scenes/structures/build_site.tscn") as PackedScene).instantiate() as BuildSite
	site.recipe = GameState.content.get_entry(&"recipes", &"raft") as RecipeData
	body.get_parent().add_child(site)
	autofree(site)
	site.global_position = body.global_position + Vector2(16.0, 0.0)
	var near: Array[Interactable] = [lying.interactable, site.interactable]
	assert_same(InteractionPicker.pick(body.global_position, near, body), lying.interactable, "with room, the nearest")
	_fill()
	assert_same(InteractionPicker.pick(body.global_position, near, body), site.interactable, "full, the one that answers")
	near = [lying.interactable] as Array[Interactable]
	assert_same(InteractionPicker.pick(body.global_position, near, body), lying.interactable, "alone, it still says why")


func test_a_thirsty_player_with_no_room_still_gets_the_well() -> void:
	var well := _well(&"lighthouse_well")
	_fill()
	body.meters.thirst = 40.0
	assert_true(InteractionPicker._fits(well, body), "a drink on the spot is something to do")
