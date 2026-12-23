extends GutTest
## la-que-falta with exactly 1 player, offline (player-movement "What a site waits for comes first"): with a
## plank lying on the raft's building site and the site waiting for wood, the button went to the site, which had
## nothing to do with it, and the plank could only be taken from its very spot. Now it goes to the plank, and
## back to the site once the player has something to put in or there is work to do.

const ISLAND_SCENE: PackedScene = preload("res://scenes/levels/sandbar_island.tscn")
const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
const COAST_CAY: IslandLayoutData = preload("res://resources/islands/coast_cay.tres")

var session: CoopSession
var body: PlayerBody
var site: BuildSite


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	var island := ISLAND_SCENE.instantiate() as SandbarIsland
	island.layout = COAST_CAY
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
	for slot: InventorySlot in body.inventory.slots:
		slot.clear()
	site = session.get_node(^"RaftSite") as BuildSite
	body.global_position = site.global_position


func after_each() -> void:
	NetManager.leave()


# A find of `id` lying `px` to the side of the player.
func _lay(id: StringName, px: float) -> Interactable:
	var find := session.spawn_pickup(id, 1, body.global_position + Vector2(px, 0.0)) as WorldItem
	return find.get_node(^"Interactable") as Interactable


func _pick(find: Interactable) -> Interactable:
	return InteractionPicker.pick(body.global_position, [site.interactable, find] as Array[Interactable], body)


func test_solo_the_site_gives_way_to_what_it_waits_for() -> void:
	assert_true(site.waits_for_more(body))
	var rope := _lay(&"rope", 12.0)
	assert_same(_pick(rope), rope, "the raft lacks rope and the player has none")
	body.inventory.add(&"rope", 1)
	assert_same(_pick(rope), site.interactable, "with one in the bag the press puts it in")


func test_solo_what_the_site_does_not_ask_for_stays_behind_it() -> void:
	assert_same(_pick(_lay(&"salt", 12.0)), site.interactable)


func test_solo_with_work_to_do_the_site_keeps_the_press() -> void:
	for id: StringName in site.stage_missing_items():
		site.deposited[id] = site.recipe.inputs[id]
	assert_gt(site.work_room(), 0.0)
	assert_same(_pick(_lay(&"driftwood", 12.0)), site.interactable)
