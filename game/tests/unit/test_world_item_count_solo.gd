extends GutTest
## crafting-inventory "Pick-up", with exactly 1 player, offline: a pick-up the session lays carries
## the synchronizer that sends its count to clients (test_world_item_count_net.gd), and a lone
## player's take that leaves some behind works as before: what fits goes in the bag, the rest stays.

const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
const PILE_AT: Vector2 = Vector2(160.0, 48.0)

var session: CoopSession


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	session = SESSION_SCENE.instantiate() as CoopSession
	add_child_autofree(session)
	session.start()
	var me := session.body(1)
	me.player_input.enabled = false
	me.auto_advance = false


func after_each() -> void:
	WeatherManager.stop()
	NetManager.leave()


func test_a_lone_players_take_leaves_the_rest() -> void:
	var me := session.body(1)
	var pile := session.spawn_pickup(&"driftwood", 3, PILE_AT)
	assert_not_null(pile, "a solo player is the host")
	assert_not_null(pile.get_node_or_null(NodePath(String(WorldItem.SYNC_NAME))), "the session's pick-ups carry their count")
	me.inventory.add(&"driftwood", 14)
	pile.interactable.use(me)
	assert_eq(me.inventory.count_id(&"driftwood"), 15, "weight limit 30")
	assert_eq(pile.count, 2, "the rest stays on the ground")
	assert_false(pile.is_queued_for_deletion())
	pile.interactable.use(me)
	assert_eq(pile.count, 2, "a full bag takes nothing more")


func test_the_last_piece_taken_clears_it() -> void:
	var me := session.body(1)
	var pile := session.spawn_pickup(&"coco", 2, PILE_AT)
	pile.interactable.use(me)
	assert_eq(me.inventory.count_id(&"coco"), 2)
	assert_true(pile.is_queued_for_deletion(), "nothing left on the ground")


func test_attaching_twice_adds_one_synchronizer() -> void:
	var pile := session.spawn_pickup(&"coco", 1, PILE_AT)
	pile.attach_sync()
	var syncs: int = 0
	for child: Node in pile.get_children():
		if child is MultiplayerSynchronizer:
			syncs += 1
	assert_eq(syncs, 1)
