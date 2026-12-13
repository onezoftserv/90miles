extends GutTest
## a-la-brasa (crafting-inventory "Roasting at a fire"), with exactly 1 player, offline (no hosting,
## no port, no second peer), on the sandbar with its HUD: a lone player with a raw fish builds a fire
## and stands by it with the fish in hand; the prompt reads "Asar: Pescado crudo" and a press puts it
## on the sticks; it roasts in the fish's cook time while the fire burns, and then the prompt reads
## "Quitar del fuego: Pescado asado" and a press takes it off; eating it feeds and poisons no one.
## Raw fish a squall left on a dead fire do not roast until it is lit again. The body and the sticks
## are stepped by hand in 0.1 s steps, so the times are exact; the prompt is ticked by hand.

const ISLAND_SCENE: PackedScene = preload("res://scenes/levels/sandbar_island.tscn")
const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
const HUD_SCENE: PackedScene = preload("res://scenes/ui/run_hud.tscn")
const TILE: float = 16.0
const STEP_S: float = 0.1
## Open sand three tiles south of the hut's bench (the solo spawn), nothing within 7 tiles.
const OPEN_SAND: Vector2i = Vector2i(50, 18)
const FISH: StringName = &"fish_raw"
const COOKED: StringName = &"fish_cooked"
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


func _item(id: StringName) -> ItemData:
	return GameState.content.get_entry(&"items", id) as ItemData


# The head of the prompt now: its key, verb and target.
func _prompt() -> String:
	hud.prompt.tick(STEP_S)
	var lines := hud.prompt.lines()
	return " ".join(lines) if not lines.is_empty() else ""


func _hold_in_hand(id: StringName) -> int:
	body.held_slot = -1
	for index: int in body.inventory.slots.size():
		if body.inventory.slots[index].item_id == id:
			body.held_slot = index
	return body.held_slot


# One press of interact, the body standing still: down for a step, then up for a step.
func _press() -> void:
	body.intent = MoveIntent.create(Vector2.ZERO, false, false, true)
	body.advance(STEP_S)
	body.intent = MoveIntent.create()
	body.advance(STEP_S)


func _roast_for(fire: Fire, seconds: float) -> void:
	for i: int in roundi(seconds / STEP_S):
		fire.roast.advance(STEP_S)


func test_a_lone_player_roasts_a_fish_at_their_fire_and_eats_it_safely() -> void:
	var fire := _by_a_fire()
	assert_true(fire.lit, "a new fire burns")
	body.inventory.add(FISH, 1)
	_hold_in_hand(FISH)
	assert_eq(_prompt(), "[E] Asar: %s" % _item(FISH).get_display_name("es"), "the prompt offers to roast the fish")
	_press()
	assert_eq(body.inventory.count_id(FISH), 0, "the fish left the hand")
	assert_eq(fire.roast.count, 1, "it is on the sticks")
	_roast_for(fire, _item(FISH).cook_time_s - 1.0)
	assert_false(fire.roast.cooked, "not done a second short of its cook time")
	_roast_for(fire, 1.0)
	assert_true(fire.roast.cooked, "done in the fish's cook time")
	assert_eq(_prompt(), "[E] Quitar del fuego: %s" % _item(COOKED).get_display_name("es"), "the prompt offers the roasted fish")
	_press()
	assert_eq(fire.roast.count, 0, "the sticks are empty")
	assert_eq(body.inventory.count_id(COOKED), 1, "the player has a roasted fish")
	body.meters.set_value(DataEnums.Meter.HUNGER, 40.0)
	var slot: int = _hold_in_hand(COOKED)
	assert_true(session.use_for(1, slot, 0, 0), "eaten")
	assert_gt(body.meters.hunger, 40.0, "it fed them")
	assert_false(body.meters.has_status(DataEnums.Status.POISON), "roasted fish poisons no one")


func test_fish_on_a_dead_fire_wait_and_roast_once_it_burns_again() -> void:
	var fire := _by_a_fire()
	body.inventory.add(FISH, 2)
	_hold_in_hand(FISH)
	_press()
	assert_eq(fire.roast.count, 2, "both fish on the sticks")
	_roast_for(fire, 5.0)
	fire.put_out()
	_roast_for(fire, 60.0)
	assert_false(fire.roast.cooked, "a dead fire roasts nothing")
	assert_eq(fire.roast.count, 2, "the fish stay on the sticks of a fire that leaves its pit")
	fire.light()
	_roast_for(fire, _item(FISH).cook_time_s - 5.0)
	assert_true(fire.roast.cooked, "the rest of the roast once it burns again")
	_hold_in_hand(&"")
	_press()
	assert_eq(body.inventory.count_id(COOKED), 2, "both roasted fish taken with one press")
