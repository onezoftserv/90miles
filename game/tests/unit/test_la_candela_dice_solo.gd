extends GutTest
## la-candela-dice (crafting-inventory "The fire says what it can take"), with exactly 1 player, offline,
## on the sandbar with its HUD: a lit fire says which raw thing or pot of the bag has to be in hand, that
## what is on the sticks is not done, what the pot takes and when the hand has to be empty; it says
## nothing once the hand is right or the fire is out. And a raw thing's card says what the fire and the
## sun make of it. The prompt is ticked by hand.

const ISLAND_SCENE: PackedScene = preload("res://scenes/levels/sandbar_island.tscn")
const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
const HUD_SCENE: PackedScene = preload("res://scenes/ui/run_hud.tscn")
const TILE: float = 16.0
const STEP_S: float = 0.1
## Open sand three tiles south of the hut's bench (the solo spawn), nothing within 7 tiles.
const OPEN_SAND: Vector2i = Vector2i(50, 18)
const FISH: StringName = &"fish_raw"
const FIRE: StringName = &"fire"

var island: SandbarIsland
var session: CoopSession
var hud: RunHud
var body: PlayerBody


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
	WeatherManager.stop()
	NetManager.leave()


# A solo run on the sandbar with its HUD, no creatures, and a lit fire built on open sand by the
# host's own build path; the body stands a tile from it, stepped by hand, with nothing in its bags.
func _by_a_fire() -> Fire:
	island = ISLAND_SCENE.instantiate() as SandbarIsland
	add_child_autofree(island)
	session = SESSION_SCENE.instantiate() as CoopSession
	session.terrain = island.terrain
	session.climate = island.climate
	session.spawn_points = island.spawn_points(true)
	add_child_autofree(session)
	island.with_creatures = false
	island.furnish(session)
	session.start()
	body = session.body(1)
	body.player_input.enabled = false
	body.set_physics_process(false)
	for slot: InventorySlot in body.inventory.slots:
		slot.clear()
	hud = HUD_SCENE.instantiate() as RunHud
	add_child_autofree(hud)
	hud.bind(session, 1, true)
	var recipe := GameState.content.get_entry(&"recipes", FIRE) as RecipeData
	var fire := session.spawn_structure(recipe, IslandLayout.cell_center(OPEN_SAND)) as Fire
	assert_not_null(fire, "the host built a fire")
	fire.set_physics_process(false)
	fire.roast.set_physics_process(false)
	body.global_position = fire.global_position + Vector2(TILE, 0.0)
	return fire


const HAND: String = "Pa' la candela, cógelo en la mano: %s"


# What the fire adds to the prompt with screen slot `index` in hand.
func _said(fire: Fire, index: int) -> PackedStringArray:
	body.held_slot = index
	return Candela.lines(fire.roast.interactable, body, HudText.load_default(), "es")


func test_solo_the_fire_names_the_raw_thing_in_the_bag() -> void:
	var fire := _by_a_fire()
	assert_eq(_said(fire, 0), PackedStringArray(), "nothing to cook, nothing said")
	body.inventory.add(&"knife", 1)
	body.inventory.add(FISH, 2)
	assert_eq(_said(fire, 0), PackedStringArray([HAND % "Pescado crudo"]), "the knife is in hand")
	assert_eq(_said(fire, 5), PackedStringArray([HAND % "Pescado crudo"]), "nothing is in hand")
	assert_eq(_said(fire, 1), PackedStringArray(), "the fish is in hand")
	# The prompt of the fire itself (putting it out) carries the row.
	_said(fire, 0)
	hud.prompt.tick(STEP_S)
	assert_string_contains("\n".join(hud.prompt.lines()).replace("\n", " "), "cógelo en la mano: Pescado crudo")
	fire.put_out()
	assert_eq(_said(fire, 0), PackedStringArray(), "a dead fire cooks nothing")


func test_solo_what_is_still_raw_on_the_sticks_says_so() -> void:
	var fire := _by_a_fire()
	body.inventory.add(FISH, 1)
	_said(fire, 0)
	assert_true(fire.roast.put_from(body))
	assert_eq(_said(fire, 0), PackedStringArray(["Todavía le falta candela."]))
	fire.roast.advance(30.0)
	assert_eq(_said(fire, 0), PackedStringArray())


func test_solo_the_pot_says_what_it_takes() -> void:
	var fire := _by_a_fire()
	var pot := fire.get_node(NodePath(Caldero.NODE_NAME)) as Caldero
	body.inventory.add(&"knife", 1)
	body.inventory.add(&"caldero", 1)
	assert_eq(_said(fire, 0), PackedStringArray([HAND % "Caldero de lata"]), "the pot goes on from the hand")
	assert_eq(_said(fire, 1), PackedStringArray())
	assert_true(pot.mount(body))
	assert_eq(_said(fire, 0), PackedStringArray(["Con 2 cosas de comer ya se cocina."]))
	body.inventory.add(&"salt", 1)
	body.inventory.add(FISH, 3)
	assert_eq(_said(fire, 0), PackedStringArray(["Pa'l caldero, cógelo en la mano: Pescado crudo"]), "food before salt")
	var fish_at: int = body.inventory.slots.find_custom(func(slot: InventorySlot) -> bool: return slot.item_id == FISH)
	assert_eq(_said(fire, fish_at), PackedStringArray())
	assert_true(pot.add_from(body))
	assert_true(pot.add_from(body))
	assert_eq(_said(fire, 0), PackedStringArray(["Pa' cocinar, con la mano vacía."]), "the knife is in the way")
	assert_eq(_said(fire, 7), PackedStringArray(), "an empty hand cooks")


func test_the_card_of_a_raw_thing_says_what_it_becomes() -> void:
	var tuning := load(ItemCardTuning.STANDARD_PATH) as ItemCardTuning
	var fish := GameState.content.get_entry(&"items", FISH) as ItemData
	assert_eq(ItemCardText.turned_rows(fish, tuning, "es"), PackedStringArray(["Candela 20 s: Pescado asado", "Tendido al sol: Pescao salao"]))
	assert_eq(ItemCardText.turned_rows(GameState.content.get_entry(&"items", &"coco") as ItemData, tuning, "es"), PackedStringArray())
	for id: StringName in GameState.content.list_ids(&"items"):
		var item := GameState.content.get_entry(&"items", id) as ItemData
		for locale: String in ["es", "en"]:
			for row: String in ItemCardText.turned_rows(item, tuning, locale):
				assert_false(row.contains("%"), "%s in %s" % [id, locale])
