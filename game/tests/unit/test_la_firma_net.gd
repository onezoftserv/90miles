extends GutTest
## la-firma over ENet on localhost (NetHarness): the host asks whoever says who they are to prove it, and only
## the answer lets them in as that player. What a host has seen and heard of a player is not enough to pass for
## them. A wrong answer comes in as a guest; none is let go after 10 s. One player alone is never asked.

const SPAWNS: Array[Vector2] = [Vector2(32.0, 48.0), Vector2(48.0, 48.0), Vector2(64.0, 48.0), Vector2(80.0, 48.0)]
const TIMEOUT_S: float = 5.0
const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")

var net: NetHarness
var papo: PlayerIdentity


func before_each() -> void:
	net = NetHarness.new(self)
	papo = PlayerIdentity.create()


func after_each() -> void:
	net.teardown()


func _host(lobby: bool = false) -> CoopSession:
	return net.add_host(func(session: CoopSession) -> void: session.spawn_points = SPAWNS.duplicate(), true, lobby)


func _as_papo(session: CoopSession) -> void:
	session.local_identity = papo
	session.local_name = "Papo"


## Somebody who knows Papo's id and the half of his key that any host sees, and says to be him. Their copy
## answers nothing by itself.
func _says_to_be_papo(host: CoopSession) -> CoopSession:
	var stranger := net.add_silent_client()
	assert_true(await net.wait_connected(stranger))
	stranger.request_join.rpc_id(CoopSession.HOST_ID, "Papo", papo.id, papo.public_key(), "")
	var id: int = net.peer_id(stranger)
	assert_true(await wait_until(func() -> bool: return host._asked.has(id), TIMEOUT_S), "the host asks")
	return stranger


func _in(host: CoopSession, session: CoopSession) -> bool:
	return await wait_until(func() -> bool: return host.roster.has(net.peer_id(session)), TIMEOUT_S)


func test_papo_proves_it_and_is_papo() -> void:
	var host := _host()
	var friend := await net.join(_as_papo)
	assert_not_null(friend)
	assert_eq(host.player_id_of(net.peer_id(friend)), papo.id)
	assert_eq(host.player_proof_of(papo.id), papo.proof(), "all the host keeps of his key")
	assert_true(host._asked.is_empty(), "a question is asked once")


func test_nobody_is_in_until_they_answer() -> void:
	var host := _host(true)
	var stranger := await _says_to_be_papo(host)
	var id: int = net.peer_id(stranger)
	var question: PackedByteArray = host._asked[id]["question"]
	stranger.request_join.rpc_id(CoopSession.HOST_ID, "Otro", papo.id, papo.public_key(), "")
	await wait_process_frames(10)
	assert_false(host.roster.has(id), "not in the party yet")
	assert_eq(host._asked[id]["question"], question, "asking to come in again changes nothing")
	host._physics_process(CoopSession.JOIN_TIMEOUT_S - 0.5)
	assert_true(host.multiplayer.get_peers().has(id))
	host._physics_process(1.0)
	assert_false(host.multiplayer.get_peers().has(id), "let go after 10 s")
	assert_true(host._asked.is_empty() and host._awaiting.is_empty(), "and nothing of them stays")


func test_what_a_host_has_heard_of_papo_does_not_take_his_body() -> void:
	var host := _host()
	var friend := await net.join(_as_papo)
	var old_id: int = net.peer_id(friend)
	var his := host.body(old_id)
	net.drop(friend)
	assert_true(await wait_until(func() -> bool: return host.is_dropped(old_id), TIMEOUT_S))
	var stranger := await _says_to_be_papo(host)
	stranger.answer_question.rpc_id(CoopSession.HOST_ID, papo.answer(PlayerIdentity.new_question()))
	assert_true(await _in(host, stranger), "in, as somebody new")
	assert_eq(host.player_id_of(net.peer_id(stranger)), "", "and not as Papo")
	assert_not_same(host.body(net.peer_id(stranger)), his)
	assert_true(host.is_dropped(old_id), "his body waits for him")
	var back := await net.join(_as_papo)
	assert_same(host.body(net.peer_id(back)), his)


func test_nobody_throws_papo_out_by_saying_to_be_him() -> void:
	var host := _host()
	var friend := await net.join(_as_papo)
	var stranger := await _says_to_be_papo(host)
	stranger.answer_question.rpc_id(CoopSession.HOST_ID, PlayerIdentity.create().answer(host._asked[net.peer_id(stranger)]["question"]))
	assert_true(await _in(host, stranger))
	assert_true(host.multiplayer.get_peers().has(net.peer_id(friend)), "Papo plays on")
	assert_eq(host.player_id_of(net.peer_id(friend)), papo.id)


func test_an_answer_nobody_asked_for_is_not_heard() -> void:
	var host := _host(true)
	var friend := net.add_client(_as_papo)
	assert_true(await _in(host, friend))
	friend.answer_question.rpc_id(CoopSession.HOST_ID, PlayerIdentity.create().answer(PlayerIdentity.new_question()))
	await wait_process_frames(10)
	assert_eq(host.player_id_of(net.peer_id(friend)), papo.id)
	assert_eq(host.roster.size(), 2)


func test_the_party_leaves_while_one_is_being_asked() -> void:
	var host := _host(true)
	var stranger := await _says_to_be_papo(host)
	watch_signals(stranger)
	assert_true(host.begin_run())
	await wait_process_frames(10)
	assert_signal_not_emitted(stranger, "run_started", "not in it, and may never be")
	stranger.answer_question.rpc_id(CoopSession.HOST_ID, papo.answer(host._asked[net.peer_id(stranger)]["question"]))
	assert_true(await wait_until(func() -> bool: return net.own_body(stranger) != null, TIMEOUT_S), "and in, once they are")
	assert_eq(stranger.phase, CoopSession.Phase.RUN)
	assert_eq(host.player_id_of(net.peer_id(stranger)), papo.id)


func test_a_look_picked_while_being_asked_is_kept() -> void:
	var host := _host(true)
	var stranger := await _says_to_be_papo(host)
	var id: int = net.peer_id(stranger)
	var look := Pinta.make(&"body_woman", 1, &"hair_6")
	assert_ne(host.pinta_of(id), look)
	stranger.request_pinta.rpc_id(CoopSession.HOST_ID, look)
	await wait_process_frames(10)
	stranger.answer_question.rpc_id(CoopSession.HOST_ID, papo.answer(host._asked[id]["question"]))
	assert_true(await _in(host, stranger))
	assert_eq(host.pinta_of(id), look)


func test_a_full_party_says_so_at_once() -> void:
	var host := _host(true)
	for i: int in CoopSession.MAX_PLAYERS - 2:
		assert_true(await _in(host, net.add_client(func(session: CoopSession) -> void: session.local_identity = PlayerIdentity.create())))
	var friend := net.add_client(_as_papo)
	assert_true(await _in(host, friend))
	assert_true(host.party_full())
	watch_signals(NetManager)
	var fifth := net.add_silent_client()
	assert_true(await net.wait_connected(fifth))
	var other := PlayerIdentity.create()
	fifth.request_join.rpc_id(CoopSession.HOST_ID, "Quinto", other.id, other.public_key(), "")
	assert_true(await wait_until(func() -> bool: return get_signal_emit_count(NetManager, "turned_away") == 1, TIMEOUT_S))
	assert_true(host._asked.is_empty(), "nothing was asked")
	host._close_peer(net.peer_id(fifth))
	# Papo's other copy, after a crash the host has not seen, is asked all the same.
	var again := await _says_to_be_papo(host)
	again.answer_question.rpc_id(CoopSession.HOST_ID, papo.answer(host._asked[net.peer_id(again)]["question"]))
	assert_true(await _in(host, again))
	assert_eq(host.player_id_of(net.peer_id(again)), papo.id)


## A host who asks again later may be passing on what another host asks: there is one answer, at the door.
func test_one_answer_for_each_time_at_the_door() -> void:
	var host := _host()
	var friend := await net.join(_as_papo)
	assert_not_null(friend)
	var id: int = net.peer_id(friend)
	host._asked[id] = {"question": PlayerIdentity.new_question(), "name": "Papo", "id": papo.id, "public": papo.public_key()}
	host.receive_question.rpc_id(id, host._asked[id]["question"])
	await wait_process_frames(15)
	assert_true(host._asked.has(id), "nothing came back")
	host._asked.erase(id)


func test_who_leaves_without_answering_leaves_nothing() -> void:
	var host := _host(true)
	var stranger := await _says_to_be_papo(host)
	net.drop(stranger)
	assert_true(await wait_until(func() -> bool: return host._asked.is_empty(), TIMEOUT_S))
	assert_true(await _in(host, net.add_client(_as_papo)), "and Papo comes in")


func test_who_brings_no_key_comes_in_as_a_guest_without_a_question() -> void:
	var host := _host(true)
	for wrong: PackedByteArray in [PackedByteArray(), papo.public_key().slice(1)]:
		var stranger := net.add_silent_client()
		assert_true(await net.wait_connected(stranger))
		stranger.request_join.rpc_id(CoopSession.HOST_ID, "Papo", papo.id, wrong, "")
		assert_true(await _in(host, stranger))
		assert_eq(host.player_id_of(net.peer_id(stranger)), "")


## One player, offline.
func test_alone_nobody_is_asked() -> void:
	NetManager.start_solo()
	var session := SESSION_SCENE.instantiate() as CoopSession
	session.local_identity = papo
	add_child_autofree(session)
	session.start()
	assert_not_null(session.body(CoopSession.HOST_ID))
	assert_true(session._asked.is_empty())
	assert_eq(session.player_id_of(CoopSession.HOST_ID), papo.id)
	NetManager.leave()
