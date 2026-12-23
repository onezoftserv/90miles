extends GutTest
## coop-networking "Host authority": the three roles of a player's net component, driven by
## hand (no network): the host steps queued intents, the owning client predicts and reconciles,
## other clients interpolate. `sent` holds the newest intent of each message the body hands the
## session, and `messages` the numbers each message carried (intent-delivery "Intent delivery").

const PLAYER_SCENE: PackedScene = preload("res://scenes/player/player.tscn")
const TILE: float = 16.0
const DT: float = 1.0 / 60.0
const EAST := Vector2.RIGHT
const Role := PlayerNet.Role

var sent: Array[Dictionary] = []
var messages: Array[Array] = []
var now_s: float = 0.0


func before_each() -> void:
	sent = []
	messages = []
	now_s = 0.0


func _record(intents: Array[PendingIntent]) -> void:
	var seqs: Array[int] = []
	for pending: PendingIntent in intents:
		seqs.append(pending.seq)
	messages.append(seqs)
	var newest: PendingIntent = intents.back()
	sent.append({"seq": newest.seq, "intent": newest.intent.copy(), "delta": newest.delta, "presses": newest.presses})


func _spawn(owner_peer: int, role: PlayerNet.Role, at: Vector2 = Vector2.ZERO) -> PlayerBody:
	var body := PLAYER_SCENE.instantiate() as PlayerBody
	body.position = at
	var net := body.get_node(^"PlayerNet") as PlayerNet
	net.attach(owner_peer, role, _record)
	net.clock = func() -> float: return now_s
	add_child_autofree(body)
	body.player_input.enabled = false
	return body


func _plain(at: Vector2) -> PlayerBody:
	var body := PLAYER_SCENE.instantiate() as PlayerBody
	body.position = at
	add_child_autofree(body)
	body.player_input.enabled = false
	return body


func _host_state(body: PlayerBody, position: Vector2, ack: int, energy: float = SurvivalMeters.MAX_ENERGY, downed: bool = false) -> void:
	var net := body.net
	net.net_position = position
	net.net_step = roundi(now_s * Engine.physics_ticks_per_second)
	net.net_ack_seq = ack
	net.net_energy = energy
	net.net_model_state = MovementModel.new().get_state()
	net.net_downed = downed
	net.apply_host_state()


func _frames(body: PlayerBody, count: int) -> void:
	for i: int in count:
		body.net._physics_process(DT)


# --- roles -------------------------------------------------------------------------------

func test_role_table() -> void:
	assert_eq(PlayerNet.role_for(true, 1, 1), Role.HOST)
	assert_eq(PlayerNet.role_for(true, 1, 7), Role.HOST)
	assert_eq(PlayerNet.role_for(false, 7, 7), Role.PREDICTED)
	assert_eq(PlayerNet.role_for(false, 7, 1), Role.REMOTE)
	assert_eq(PlayerNet.role_for(false, 7, 9), Role.REMOTE)


func test_an_unattached_body_runs_on_its_own() -> void:
	var body := _plain(Vector2.ZERO)
	assert_eq(body.net.role, Role.INACTIVE)
	assert_true(body.auto_advance)


func test_attaching_hands_the_stepping_to_the_net_component() -> void:
	var body := _spawn(7, Role.HOST)
	assert_false(body.auto_advance)
	assert_eq(body.net.owner_peer, 7)


# --- host --------------------------------------------------------------------------------

func test_host_steps_each_queued_intent_with_its_own_delta() -> void:
	var body := _spawn(7, Role.HOST)
	for seq: int in [1, 2, 3]:
		assert_true(body.net.enqueue(seq, MoveIntent.create(EAST), DT))
	body.net._physics_process(DT)
	assert_almost_eq(body.position.x / TILE, 3.0 * 4.0 * DT, 0.00001)
	assert_eq(body.net.net_ack_seq, 3)
	assert_eq(body.net.net_position, body.position)


func test_host_uses_the_intents_time_step_not_its_own() -> void:
	var body := _spawn(7, Role.HOST)
	body.net.enqueue(1, MoveIntent.create(EAST), 0.05)
	body.net._physics_process(DT)
	assert_almost_eq(body.position.x / TILE, 0.2, 0.00001)


func test_host_does_not_move_a_body_without_intents() -> void:
	var body := _spawn(7, Role.HOST)
	body.intent = MoveIntent.create(EAST)
	_frames(body, 10)
	assert_eq(body.position, Vector2.ZERO)
	assert_eq(body.net.net_ack_seq, 0)


func test_host_steps_at_most_8_intents_per_frame() -> void:
	var body := _spawn(7, Role.HOST)
	for seq: int in range(1, 11):
		body.net.enqueue(seq, MoveIntent.create(EAST), DT)
	body.net._physics_process(DT)
	assert_eq(body.net.net_ack_seq, PlayerNet.MAX_STEPS_PER_FRAME)
	body.net._physics_process(DT)
	assert_eq(body.net.net_ack_seq, 10)


func test_host_holds_all_the_intents_a_client_keeps() -> void:
	assert_eq(PlayerNet.MAX_QUEUED, PredictionBuffer.MAX_PENDING)
	var body := _spawn(7, Role.HOST)
	for seq: int in range(1, 151):
		body.net.enqueue(seq, MoveIntent.create(EAST), DT)
	_frames(body, 19)
	assert_eq(body.net.net_ack_seq, 150)
	assert_almost_eq(body.position.x / TILE, 150.0 * 4.0 * DT, 0.0001, "a 2.5 s backlog is stepped whole, in a third of a second")


func test_host_refuses_stale_or_repeated_seq() -> void:
	var body := _spawn(7, Role.HOST)
	assert_true(body.net.enqueue(5, MoveIntent.create(EAST), DT))
	assert_false(body.net.enqueue(5, MoveIntent.create(EAST), DT))
	assert_false(body.net.enqueue(4, MoveIntent.create(EAST), DT))
	assert_true(body.net.enqueue(6, MoveIntent.create(EAST), DT))


func test_host_writes_the_shadow_fields() -> void:
	var body := _spawn(7, Role.HOST)
	for seq: int in range(1, 31):
		body.net.enqueue(seq, MoveIntent.create(EAST, true), DT)
	_frames(body, 4)
	var net := body.net
	assert_eq(net.net_position, body.position)
	assert_eq(net.net_energy, body.meters.energy)
	assert_lt(net.net_energy, SurvivalMeters.MAX_ENERGY, "running spent energy")
	assert_eq(net.net_movement, int(MovementStep.Move.RUN))
	assert_eq(net.net_stealth, int(MovementStep.Stealth.VISIBLE))
	assert_eq(net.net_model_state, body.model.get_state())
	assert_false(net.net_downed)


func test_host_acknowledges_but_ignores_intents_of_a_downed_body() -> void:
	var body := _spawn(7, Role.HOST)
	body.set_downed(true)
	body.net.enqueue(1, MoveIntent.create(EAST), DT)
	body.net.enqueue(2, MoveIntent.create(EAST), DT)
	body.net._physics_process(DT)
	assert_eq(body.position, Vector2.ZERO)
	assert_eq(body.net.net_ack_seq, 2)
	assert_true(body.net.net_downed)


func test_host_still_drags_a_downed_body_without_intents() -> void:
	var body := _spawn(7, Role.HOST)
	var dragger := Node2D.new()
	dragger.position = Vector2(4.0 * TILE, 0.0)
	add_child_autofree(dragger)
	body.set_downed(true)
	body.drag_handle.dragger = dragger
	_frames(body, 30)
	assert_almost_eq(body.position.x / TILE, 2.0 * 30.0 * DT, 0.001, "dragged at 2 tiles/s")


func test_hosts_own_body_sends_its_input_through_the_session() -> void:
	var body := _spawn(1, Role.HOST)
	body.intent = MoveIntent.create(EAST, true)
	_frames(body, 2)
	assert_eq(sent.size(), 2)
	assert_eq([sent[0].seq, sent[1].seq], [1, 2])
	assert_true((sent[0].intent as MoveIntent).run)
	assert_eq(sent[0].delta, DT)


func test_a_host_role_body_sends_one_intent_a_frame() -> void:
	var body := _spawn(1, Role.HOST)
	body.intent = MoveIntent.create(EAST)
	_frames(body, 12)
	assert_eq(messages.size(), 12)
	for i: int in 12:
		assert_eq(messages[i], [i + 1] as Array[int], "frame %d: its own intent and nothing else" % (i + 1))


func test_host_sends_nothing_for_bodies_it_does_not_own() -> void:
	var body := _spawn(7, Role.HOST)
	body.intent = MoveIntent.create(EAST)
	_frames(body, 3)
	assert_eq(sent.size(), 0)


# --- predicted (the client's own player) -------------------------------------------------

func test_own_player_responds_at_once() -> void:
	var body := _spawn(7, Role.PREDICTED)
	body.intent = MoveIntent.create(EAST)
	body.net._physics_process(DT)
	assert_almost_eq(body.position.x / TILE, 4.0 * DT, 0.00001, "moved before any host answer")
	assert_eq(sent.size(), 1)
	assert_eq(sent[0].seq, 1)
	assert_eq((sent[0].intent as MoveIntent).direction, EAST)


func test_a_predicted_body_sends_every_unacknowledged_intent_while_it_walks_the_same_way() -> void:
	var body := _spawn(7, Role.PREDICTED)
	body.intent = MoveIntent.create(EAST)
	_frames(body, 40)
	assert_eq(messages.size(), 40)
	assert_eq(messages[0], [1] as Array[int])
	assert_eq(messages[2], [1, 2, 3] as Array[int])
	assert_eq(messages[39].size(), 40, "one run of 40")


# donde-ibas: a stick that turns makes an intent of its own each frame.
func _turning(body: PlayerBody, count: int) -> void:
	for i: int in count:
		body.intent = MoveIntent.create(Vector2.from_angle(float(body.net.buffer.last_seq) * 0.01))
		_frames(body, 1)


func test_a_stick_that_turns_sends_its_newest_runs() -> void:
	var body := _spawn(7, Role.PREDICTED)
	# A line of half a second there and back: the host acknowledges one more step each frame, 28 late.
	_turning(body, 28)
	for i: int in 30:
		_host_state(body, Vector2.ZERO, i + 1)
		_turning(body, 1)
	_host_state(body, Vector2.ZERO, 31)
	messages.clear()
	for i: int in 10:
		_host_state(body, Vector2.ZERO, 32 + i)
		_turning(body, 1)
	assert_eq(messages.size(), 10, "one a frame")
	assert_eq(messages[9].size(), PlayerNet.RUNS_A_MESSAGE)
	assert_eq(messages[9].back(), 68)


func test_once_the_host_is_quiet_messages_are_whole_and_never_a_part() -> void:
	var body := _spawn(7, Role.PREDICTED)
	_turning(body, 60)
	var whole: Array = messages.slice(PlayerNet.RUNS_A_MESSAGE)
	assert_eq(whole.size(), 15, "one in three of the frames past the usual message's room")
	for message: Array in whole:
		assert_eq(message[0], 1, "from the first the host has not got: a part would leave a hole")
	# The host is heard again, and has not got them yet.
	_host_state(body, Vector2.ZERO, 0)
	_turning(body, 3)
	assert_eq(messages.back()[0], 1, "still whole")
	assert_between(messages.back().size(), 61, 63)
	# Now it has all that was walked in the quiet.
	_host_state(body, Vector2.ZERO, 60)
	var sent_before: int = messages.size()
	_turning(body, 5)
	assert_eq(messages.size(), sent_before + 5, "one a frame again")
	assert_eq(messages.back()[0], 61)


func test_steps_that_do_not_get_there_are_told_whole_though_the_host_is_heard() -> void:
	var body := _spawn(7, Role.PREDICTED)
	for i: int in 60:
		if i % 3 == 0:
			_host_state(body, Vector2.ZERO, 0)
		_turning(body, 1)
	assert_eq(messages.back()[0], 1, "from the first the host has not got, whatever comes the other way")
	assert_gt(messages.back().size(), 57)


# The host's word comes all the time; nothing of this player's gets there after step `ack`.
func _heard_only(body: PlayerBody, frames: int, ack: int = 0) -> void:
	for i: int in frames:
		if i % 3 == 0:
			_host_state(body, Vector2.ZERO, ack)
		_frames(body, 1)


func test_a_press_made_while_standing_still_goes_with_the_next_step() -> void:
	var body := _spawn(7, Role.PREDICTED)
	body.intent = MoveIntent.create(EAST)
	_heard_only(body, PredictionBuffer.MAX_PENDING)
	assert_true(body.net.is_cut_off())
	body.intent = MoveIntent.create(EAST, false, false, true)
	_frames(body, 3)
	body.intent = MoveIntent.create(EAST)
	_frames(body, 3)
	_host_state(body, body.position, PredictionBuffer.MAX_PENDING)
	assert_false(body.net.is_cut_off())
	_frames(body, 1)
	assert_eq(sent.back().presses, 1)
	assert_false(sent.back().intent.interact_held)


func test_nothing_from_before_a_landing_is_walked_on_the_island() -> void:
	var client := _spawn(7, Role.PREDICTED)
	client.intent = MoveIntent.create(EAST)
	_frames(client, 100)
	var on_the_way: Array[PendingIntent] = client.net.buffer.pending()
	var host := _spawn(7, Role.HOST)
	assert_true(host.net.enqueue(20, MoveIntent.create(EAST), 1.0 / 60.0))
	host.net.landed(Vector2(400.0, 80.0))
	host.position = Vector2(400.0, 80.0)
	for pending: PendingIntent in on_the_way:
		assert_false(host.net.enqueue(pending.seq, pending.intent, pending.delta, pending.presses + 1), "a step for the raft's deck")
	_frames(host, 5)
	assert_eq(host.position, Vector2(400.0, 80.0))
	client.net.landed(Vector2(400.0, 80.0))
	client.position = Vector2(400.0, 80.0)
	assert_eq(client.net.buffer.size(), 0)
	_frames(client, 1)
	var first: PendingIntent = client.net.buffer.pending()[0]
	assert_true(host.net.enqueue(first.seq, first.intent, first.delta, 1), "the first of the island's own")
	_frames(host, 1)
	assert_eq(host.position, client.position)
	assert_false(host.intent.interact_held, "nor is a press for the raft made here")


func test_no_step_from_before_a_landing_is_taken_however_many_there_are() -> void:
	var client := _spawn(7, Role.PREDICTED)
	client.intent = MoveIntent.create(EAST)
	_frames(client, 1)
	var host := _spawn(7, Role.HOST)
	host.net.enqueue(1, client.intent, 1.0 / 60.0)
	host.net.landed(Vector2.ZERO)
	_heard_only(client, PredictionBuffer.MAX_PENDING, 1)
	assert_true(client.net.buffer.is_full(), "all that a client can have untold")
	assert_false(host.net.enqueue(client.net.buffer.last_seq, client.intent, 1.0 / 60.0))
	client.net.landed(Vector2.ZERO)
	_heard_only(client, 1, 1)
	assert_true(host.net.enqueue(client.net.buffer.last_seq, client.intent, 1.0 / 60.0), "the first of the new ground")


# Whatever goes wrong, nobody stands still for good while the host is heard.
func test_a_client_whose_steps_are_never_taken_starts_afresh() -> void:
	var client := _spawn(7, Role.PREDICTED)
	client.intent = MoveIntent.create(EAST)
	_frames(client, 1)
	var host := _spawn(7, Role.HOST)
	host.net.enqueue(1, client.intent, 1.0 / 60.0)
	host.net.landed(Vector2.ZERO)
	_heard_only(client, PredictionBuffer.MAX_PENDING, 1)
	var frames: int = int(PlayerNet.GIVE_UP_S * 60.0)
	_heard_only(client, frames - 60, 1)
	assert_true(client.net.is_cut_off(), "not at once: the landing may still be on its way")
	_heard_only(client, 120, 1)
	assert_true(host.net.enqueue(client.net.buffer.last_seq, client.intent, 1.0 / 60.0))


# The host is heard and hears nothing: it says so (net_silent). However long that lasts the player stands where
# they were, and the host takes every step when the way is back.
func test_a_player_whose_way_to_the_host_is_dead_for_long_is_not_thrown_back() -> void:
	var body := _spawn(7, Role.PREDICTED)
	body.intent = MoveIntent.create(EAST)
	_heard_only(body, PredictionBuffer.MAX_PENDING)
	var stood: Vector2 = body.position
	body.net.net_silent = true
	_heard_only(body, int(PlayerNet.GIVE_UP_S * 120.0))
	assert_true(body.net.is_cut_off(), "and is told so all the while")
	assert_eq(body.position, stood)
	assert_eq(body.net.buffer.pending()[0].seq, 1, "the first step is still there to be told")
	body.net.net_silent = false
	_host_state(body, stood, PredictionBuffer.MAX_PENDING)
	assert_false(body.net.is_cut_off())
	assert_eq(body.position, stood)


# One offline player: the host's own steps are its own from the first frame ashore.
func test_the_hosts_own_player_walks_on_from_where_they_were_set_down() -> void:
	var body := _spawn(1, Role.HOST)
	body.net.landed(Vector2(40.0, 40.0))
	assert_eq(body.net.last_queued_seq(), 0)
	assert_true(body.net.enqueue(1, MoveIntent.create(EAST), 1.0 / 60.0))


func test_a_player_whose_steps_never_arrive_stands_still_before_one_is_lost() -> void:
	var body := _spawn(7, Role.PREDICTED)
	for i: int in PredictionBuffer.MAX_PENDING + 30:
		# The host's word comes all the time; nothing of this player's gets there.
		if i % 3 == 0:
			_host_state(body, Vector2.ZERO, 0)
		body.intent = MoveIntent.create(Vector2.from_angle(float(i) * 0.01))
		_frames(body, 1)
	var stood: Vector2 = body.position
	assert_eq(body.net.buffer.size(), PredictionBuffer.MAX_PENDING)
	assert_eq(body.net.buffer.pending()[0].seq, 1, "the first is still there to be told")
	var sent_before: int = messages.size()
	_turning(body, PlayerNet.WHOLE_EVERY)
	assert_eq(body.position, stood)
	assert_eq(messages.size(), sent_before + 1, "it goes on telling")
	assert_eq(messages.back().size(), PredictionBuffer.MAX_PENDING)
	_host_state(body, stood, PredictionBuffer.MAX_PENDING)
	assert_eq(body.position, stood, "not thrown")
	_turning(body, 1)
	assert_ne(body.position, stood, "and it walks again")


func test_an_acknowledgement_shrinks_the_next_message() -> void:
	var body := _spawn(7, Role.PREDICTED)
	body.intent = MoveIntent.create(EAST)
	_frames(body, 5)
	_host_state(body, Vector2.ZERO, 4)
	_frames(body, 1)
	assert_eq(messages.back(), [5, 6] as Array[int], "only what the host has not acknowledged")


func test_nothing_from_before_a_rebind_is_sent_again() -> void:
	var body := _spawn(7, Role.PREDICTED)
	body.intent = MoveIntent.create(EAST)
	_frames(body, 5)
	body.rebind(8, Role.PREDICTED, _record)
	_frames(body, 1)
	assert_eq(messages.back().size(), 1, "only the intent made after the rebind")


func test_prediction_never_runs_interactions() -> void:
	var body := _spawn(7, Role.PREDICTED)
	var coconut := Interactable.new()
	coconut.hold_time_s = 0.0
	coconut.position = Vector2(0.5 * TILE, 0.0)
	add_child_autofree(coconut)
	watch_signals(coconut)
	body.intent = MoveIntent.create(Vector2.ZERO, false, false, true)
	_frames(body, 3)
	assert_signal_not_emitted(coconut, "interacted")


func test_correction_from_the_host_replays_unacknowledged_intents() -> void:
	var body := _spawn(7, Role.PREDICTED)
	body.intent = MoveIntent.create(EAST)
	_frames(body, 9)
	var host_position := Vector2(100.0, 40.0)
	var reference := _plain(host_position)
	reference.intent = MoveIntent.create(EAST)
	for i: int in 6:
		reference.advance(DT, false)
	_host_state(body, host_position, 3)
	assert_eq(body.position, reference.position, "host state plus the 6 unacknowledged intents")
	assert_eq(body.net.buffer.size(), 6)
	_host_state(body, Vector2(120.0, 40.0), 9)
	assert_eq(body.position, Vector2(120.0, 40.0), "exactly the host's position once all are processed")
	assert_eq(body.net.buffer.size(), 0)


func test_correction_takes_the_hosts_energy_and_replays_its_cost() -> void:
	var body := _spawn(7, Role.PREDICTED)
	body.intent = MoveIntent.create(EAST, true)
	_frames(body, 9)
	_host_state(body, Vector2.ZERO, 3, 60.0)
	assert_almost_eq(body.meters.energy, 60.0 - 6.0 * 0.5 * DT, 0.000000001)


func test_a_correction_keeps_the_current_intent() -> void:
	var body := _spawn(7, Role.PREDICTED)
	body.intent = MoveIntent.create(EAST)
	_frames(body, 3)
	var latest := MoveIntent.create(Vector2.UP, true)
	body.intent = latest
	_host_state(body, Vector2.ZERO, 1)
	assert_eq(body.intent, latest)


func test_downed_player_is_not_predicted() -> void:
	var body := _spawn(7, Role.PREDICTED)
	now_s = 0.0
	_host_state(body, Vector2(0.0, 0.0), 0, SurvivalMeters.MAX_ENERGY, true)
	assert_true(body.downed)
	now_s = 0.05
	_host_state(body, Vector2(16.0, 0.0), 0, SurvivalMeters.MAX_ENERGY, true)
	body.intent = MoveIntent.create(EAST, true)
	body.net._physics_process(DT)
	assert_eq(sent.size(), 0, "no movement intents while downed")
	body.net.update_drawn_position(0.025 + HostClock.DELAY_MIN_S)
	assert_almost_eq(body.position.x, 8.0, 0.0001, "drawn where the host's states put it")


func test_a_revived_player_is_predicted_again() -> void:
	var body := _spawn(7, Role.PREDICTED)
	_host_state(body, Vector2(32.0, 0.0), 0, SurvivalMeters.MAX_ENERGY, true)
	_host_state(body, Vector2(32.0, 0.0), 0, SurvivalMeters.MAX_ENERGY, false)
	assert_false(body.downed)
	body.intent = MoveIntent.create(EAST)
	body.net._physics_process(DT)
	assert_eq(sent.size(), 1)
	assert_almost_eq(body.position.x, 32.0 + 4.0 * DT * TILE, 0.00001)


func test_going_down_forgets_unacknowledged_intents() -> void:
	var body := _spawn(7, Role.PREDICTED)
	body.intent = MoveIntent.create(EAST)
	_frames(body, 3)
	_host_state(body, Vector2(16.0, 0.0), 0, SurvivalMeters.MAX_ENERGY, true)
	assert_eq(body.net.buffer.size(), 0, "nothing is left to replay on revive")
	_host_state(body, Vector2(64.0, 0.0), 0, SurvivalMeters.MAX_ENERGY, false)
	assert_eq(body.position, Vector2(64.0, 0.0), "revived exactly where the host has it")


func test_a_non_finite_host_state_is_ignored_by_the_owner() -> void:
	var body := _spawn(7, Role.PREDICTED, Vector2(10.0, 20.0))
	_host_state(body, Vector2(NAN, 0.0), 0)
	assert_eq(body.position, Vector2(10.0, 20.0))
	_host_state(body, Vector2(30.0, 20.0), 0, INF)
	assert_eq(body.position, Vector2(10.0, 20.0))
	assert_eq(body.meters.energy, SurvivalMeters.MAX_ENERGY)


func test_a_non_finite_host_state_is_ignored_for_teammates() -> void:
	var body := _spawn(1, Role.REMOTE)
	_host_state(body, Vector2(INF, 0.0), 0)
	assert_eq(body.net.motion.states.size(), 0)


# --- remote (other clients' view) --------------------------------------------------------

func test_remote_player_is_drawn_between_host_states() -> void:
	var body := _spawn(1, Role.REMOTE)
	now_s = 0.0
	_host_state(body, Vector2(0.0, 0.0), 0)
	now_s = 0.05
	_host_state(body, Vector2(1.0 * TILE, 0.0), 0)
	body.net.update_drawn_position(0.025 + HostClock.DELAY_MIN_S)
	assert_almost_eq(body.position.x / TILE, 0.5, 0.0001)


func test_remote_player_never_simulates_or_sends() -> void:
	var body := _spawn(1, Role.REMOTE)
	body.intent = MoveIntent.create(EAST, true)
	_frames(body, 5)
	assert_eq(body.position, Vector2.ZERO)
	assert_eq(sent.size(), 0)


func test_remote_player_takes_states_from_the_host() -> void:
	var body := _spawn(1, Role.REMOTE)
	body.net.net_movement = int(MovementStep.Move.SWIM)
	body.net.net_stealth = int(MovementStep.Stealth.SUBMERGED)
	_host_state(body, Vector2.ZERO, 0, 42.0, true)
	assert_eq(body.movement_state, MovementStep.Move.SWIM)
	assert_eq(body.stealth_state, MovementStep.Stealth.SUBMERGED)
	assert_eq(body.meters.energy, 42.0)
	assert_true(body.downed)
