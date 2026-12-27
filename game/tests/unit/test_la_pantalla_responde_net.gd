extends GutTest
## la-pantalla-responde over ENet on localhost (NetHarness): a client's screen answers from what it
## holds itself (ui-shell "A boss's bar arrives", "An arrow that comes up nudges"): the boss's bar takes
## the blow the host dealt and says goodbye when the host's boss is slain, and a teammate's pointer
## nudges once as they leave the view.

const HUD_SCENE: PackedScene = preload("res://scenes/ui/run_hud.tscn")
const SPAWNS: Array[Vector2] = [Vector2(320.0, 180.0), Vector2(336.0, 180.0), Vector2(352.0, 180.0), Vector2(368.0, 180.0)]
const TIMEOUT_S: float = 5.0

var net: NetHarness
var hud: RunHud = null


func before_each() -> void:
	net = NetHarness.new(self)


func after_each() -> void:
	if is_instance_valid(hud):
		hud.free()
	net.teardown()


func _at_spawns(session: CoopSession) -> void:
	session.spawn_points = SPAWNS.duplicate()
	session.local_identity = PlayerIdentity.create()


func _last_bar(session: CoopSession) -> BossBar:
	for child: Node in session.entities.get_children(true):
		if child is BossBar and not child.is_queued_for_deletion():
			return child as BossBar
	return null


func test_a_client_sees_the_blow_and_the_last_of_a_bosss_bar() -> void:
	var host := net.add_host(_at_spawns)
	var client := await net.join(_at_spawns)
	assert_true(await net.settle())
	net.silence_input()
	# BossBar looks for the player with input through the tree both sessions share here.
	net.own_body(client).player_input.enabled = true
	var data := GameState.content.get_entry(&"creatures", &"el_tigre") as CreatureData
	var tiger := host.spawn_creature(data, Vector2(340.0, 240.0))
	assert_true(await wait_until(func() -> bool: return client.entities.get_child_count() == 1, TIMEOUT_S))
	var theirs := client.entities.get_child(0) as Creature
	var bar := theirs.get_node(NodePath(BossBar.NODE_NAME)) as BossBar
	assert_true(await wait_until(func() -> bool: return bar.shown and bar.plate.cue.words(), TIMEOUT_S), "a player is near it")
	watch_signals(bar)
	tiger.health_left = data.health * 0.2
	assert_true(await wait_until(func() -> bool: return bar.share < 0.25, TIMEOUT_S), "the host's blow")
	assert_true(bar.plate.cue._trail.is_running(), "its lost part shows")
	assert_signal_emit_count(bar, "raged", 1)
	assert_true(tiger.struck(data.health, null))
	assert_true(await wait_until(func() -> bool: return _last_bar(client) != null, TIMEOUT_S), "the client's bar has its last moment too")
	var last := _last_bar(client)
	assert_eq([last.share, last.plate.mood, last.plate.line], [0.0, BossPlate.Mood.OUT, ""], "empty, its eyes shut")
	# 2026-12-27, change cuando-toca-el-agua: one that dies in a session without a world leaves its body too, as in a run.
	assert_eq(client.entities.get_children().filter(func(node: Node) -> bool: return node is Creature), [], "and is no creature of the island")
	assert_true(await wait_until(func() -> bool: return _last_bar(client) == null, TIMEOUT_S), "and leaves nothing")


func test_a_pointer_nudges_once_when_the_teammate_leaves_the_view() -> void:
	var host := net.add_host(_at_spawns)
	var client := await net.join(_at_spawns)
	assert_true(await net.settle())
	net.silence_input()
	hud = HUD_SCENE.instantiate() as RunHud
	add_child(hud)
	hud.bind(client, net.peer_id(client), false)
	await wait_process_frames(2)
	var host_id: int = net.peer_id(host)
	assert_null(hud.teammate_pointers.pointer_of(host_id), "in view")
	host.body(host_id).global_position = Vector2(2000.0, 180.0)
	assert_true(await wait_until(func() -> bool: return hud.teammate_pointers.pointer_of(host_id) != null, TIMEOUT_S))
	hud.set_process(false)
	var rect: Rect2 = hud.teammate_pointers.pointer_of(host_id).rect
	var farthest: float = 0.0
	for i: int in 60:
		hud.teammate_pointers.tick(1.0 / 60.0)
		farthest = maxf(farthest, hud.teammate_pointers.pointer_of(host_id).nudge_px)
	assert_eq(farthest, 2.0, "2 px the way it points")
	assert_eq(hud.teammate_pointers.pointer_of(host_id).nudge_px, 0.0, "and still")
	assert_eq(hud.teammate_pointers.pointer_of(host_id).rect, rect, "its rect never moved")
