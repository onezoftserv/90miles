extends GutTest
## body-tells over ENet on localhost (NetHarness): the tells are drawn by each peer from the states
## the host already replicates. A client reads the host player's worst need from their body, and
## when the host player goes down the client's HUD starts the moment: the mix ducks, the "go get
## them" cue runs and the pointer is emphasised. Nothing is sent for any of it.

const HUD_SCENE: PackedScene = preload("res://scenes/ui/run_hud.tscn")
const SPAWNS: Array[Vector2] = [Vector2(320.0, 180.0), Vector2(336.0, 180.0), Vector2(352.0, 180.0), Vector2(368.0, 180.0)]
const TIMEOUT_S: float = 5.0

var net: NetHarness
var huds: Array[Node] = []


func before_each() -> void:
	net = NetHarness.new(self)
	HurtCues.reduce_flashes = false


func after_each() -> void:
	for hud: Node in huds:
		if is_instance_valid(hud):
			hud.free()
	huds.clear()
	net.teardown()
	MixDuck.apply(0.0)


func _named(player_name: String) -> Callable:
	return func(session: CoopSession) -> void:
		session.spawn_points = SPAWNS.duplicate()
		session.local_identity = PlayerIdentity.create()
		session.local_name = player_name


func _hud(session: CoopSession) -> RunHud:
	var hud := HUD_SCENE.instantiate() as RunHud
	add_child(hud)
	huds.append(hud)
	hud.bind(session, net.peer_id(session), false)
	return hud


func test_a_client_reads_the_hosts_need_and_is_sent_to_them_when_they_go_down() -> void:
	var host := net.add_host(_named("Yuni"))
	var client := await net.join(_named("Papo"))
	assert_not_null(client)
	if client == null:
		return
	assert_true(await net.settle())
	net.silence_input()
	var hud := _hud(client)
	var yuni_on_host := host.body(CoopSession.HOST_ID)
	var yuni_on_client := client.body(CoopSession.HOST_ID)
	var look := yuni_on_client.get_node(^"Look") as PlayerLook
	await wait_process_frames(3)
	assert_eq(look.need, NeedTell.Need.NONE)
	# Thirsty on the host: the client sees the hand at the throat on Yuni's body.
	yuni_on_host.meters.thirst = 3.0
	var parched := func() -> bool: return look.need == NeedTell.Need.PARCHED
	assert_true(await wait_until(parched, TIMEOUT_S), "Yuni's thirst reaches Papo's screen as a pose")
	assert_true(String(look.sprite.animation).begins_with("thirst_"), "with a hand at her throat")
	# Down on the host: the client's HUD starts the moment and sends Papo to her.
	var moments: Array = []
	hud.body_tells.moment_started.connect(func(peer_id: int, dead: bool) -> void: moments.append([peer_id, dead]))
	yuni_on_host.meters.downed_time_left_s = 60.0
	yuni_on_host.meters.downed = true
	var cued := func() -> bool: return hud.body_tells.cue_on(CoopSession.HOST_ID)
	assert_true(await wait_until(cued, TIMEOUT_S), "go get them")
	assert_eq(moments, [[CoopSession.HOST_ID, false]])
	assert_true(hud.teammate_pointers.emphasised(CoopSession.HOST_ID))
	assert_eq(look.need, NeedTell.Need.NONE, "a downed body shows no need")
	assert_true(look.held_still(), "she fell and lies still")
	assert_lt(MixDuck.bus_db(), 0.0, "the mix ducks on the client")
	assert_false(hud.body_tells.holds_view(), "Papo's own view is not held")
	# Dead: a second moment, and the cue ends (there is nobody to go to).
	yuni_on_host.meters.dead = true
	var over := func() -> bool: return moments.size() == 2
	assert_true(await wait_until(over, TIMEOUT_S))
	assert_eq(moments[1], [CoopSession.HOST_ID, true])
