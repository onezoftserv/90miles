extends GutTest
## coop-networking "Host authority": each player's host state reaches clients 20 times per
## second through one synchronizer owned by the host, while the body belongs to its peer.

const PLAYER_SCENE: PackedScene = preload("res://scenes/player/player.tscn")
const SHADOW_FIELDS: Array[String] = [
	"PlayerNet:net_ack_seq",
	# me-estan-llamando: every peer knows a teammate who is out of the game for a moment.
	"PlayerNet:net_away",
	"PlayerNet:net_capture",
	"PlayerNet:net_downed",
	# coop-networking "Disconnect handling": every peer knows a dropped player (dropped-teammate-state).
	"PlayerNet:net_dropped",
	"PlayerNet:net_energy",
	"PlayerNet:net_inventory",
	"PlayerNet:net_model_state",
	"PlayerNet:net_movement",
	"PlayerNet:net_position",
	# amigo-sin-senal: every peer knows a teammate whose client has gone quiet.
	"PlayerNet:net_silent",
	# guardacostas-stealth: the spot meter as a fraction, every peer shows the open eye.
	"PlayerNet:net_spot",
	"PlayerNet:net_stealth",
	# faena-ajena (2026-12-14): the player's timed hold, so every peer sees a teammate's work.
	"PlayerNet:net_work",
	# survival-meters values the client only shows (energy travels as net_energy, because the
	# client's prediction spends it).
	# hud-clarity: the bleeding time, so a client's "Sangrando" bar drains with the host's.
	"SurvivalMeters:bleeding_left_s",
	# quemao (2026-12-13): the burn's time, so a client's "Quemao" bar empties with the host's.
	"SurvivalMeters:burn_left_s",
	# el-que-vuelve: whether they have come back once, so a client reads whether they will.
	"SurvivalMeters:came_back",
	"SurvivalMeters:dead",
	"SurvivalMeters:death_cause",
	"SurvivalMeters:downed",
	"SurvivalMeters:downed_time_left_s",
	# lo-que-dice-la-tarjeta (2026-12-22): the once-a-day gains already had, so a client's line leaves them out.
	"SurvivalMeters:gains_taken",
	"SurvivalMeters:hallucinating",
	"SurvivalMeters:health",
	# la-promesa (2026-12-10): the maximum Salud a promise lowers, so a client's bar shows the part given up.
	"SurvivalMeters:health_max",
	# aviso-a-tiempo (2026-12-22): what the drains still take, for the client's Salud bar.
	"SurvivalMeters:health_owed",
	"SurvivalMeters:heat",
	"SurvivalMeters:hunger",
	"SurvivalMeters:last_stand",
	"SurvivalMeters:morale",
	# cuenta-regresiva (2026-12-14): the poison's time and its bar's length, so a client's "Envenenao" bar empties.
	"SurvivalMeters:poison_left_s",
	"SurvivalMeters:poison_span_s",
	# la-promesa (2026-12-10): whether a promise is owed or kept, for the candle on the Salud row.
	"SurvivalMeters:promise",
	"SurvivalMeters:status_flags",
	# cuenta-regresiva (2026-12-14): the sting's time, so a client's "Picao" bar empties with the host's.
	"SurvivalMeters:stung_left_s",
	"SurvivalMeters:sunstroke",
	"SurvivalMeters:thirst",
	# empapao (2026-12-10): how wet the player is, so a client's "Mojao" bar drains with the host's.
	"SurvivalMeters:wetness",
]


func _sync_of(body: PlayerBody) -> MultiplayerSynchronizer:
	return body.get_node(^"StateSync") as MultiplayerSynchronizer


func test_state_sync_runs_at_20_hz() -> void:
	var body := PLAYER_SCENE.instantiate() as PlayerBody
	add_child_autofree(body)
	var sync := _sync_of(body)
	assert_not_null(sync)
	assert_eq(sync.replication_interval, 0.05)


func test_state_sync_replicates_the_shadow_fields_always_and_at_spawn() -> void:
	var body := PLAYER_SCENE.instantiate() as PlayerBody
	add_child_autofree(body)
	var config := _sync_of(body).replication_config
	var paths: Array[String] = []
	for path: NodePath in config.get_properties():
		paths.append(String(path))
	paths.sort()
	assert_eq(paths, SHADOW_FIELDS)
	for path: NodePath in config.get_properties():
		assert_true(config.property_get_spawn(path), "%s sent at spawn" % path)
		assert_eq(config.property_get_replication_mode(path), SceneReplicationConfig.REPLICATION_MODE_ALWAYS, "%s" % path)


func test_every_replicated_field_exists() -> void:
	var body := PLAYER_SCENE.instantiate() as PlayerBody
	add_child_autofree(body)
	for path: String in SHADOW_FIELDS:
		var node_path := NodePath(path)
		var node := body.get_node(NodePath(node_path.get_concatenated_names()))
		assert_true(node.get(node_path.get_concatenated_subnames()) != null, path)


func test_attach_gives_the_body_to_its_peer_and_the_state_to_the_host() -> void:
	var body := PLAYER_SCENE.instantiate() as PlayerBody
	(body.get_node(^"PlayerNet") as PlayerNet).attach(5, PlayerNet.Role.REMOTE, func(_intents: Array[PendingIntent]) -> void: pass)
	add_child_autofree(body)
	assert_eq(body.get_multiplayer_authority(), 5)
	assert_eq(body.net.get_multiplayer_authority(), 5)
	assert_eq(_sync_of(body).get_multiplayer_authority(), 1)


func test_a_body_owned_by_another_peer_has_no_camera_or_input() -> void:
	var body := PLAYER_SCENE.instantiate() as PlayerBody
	(body.get_node(^"PlayerNet") as PlayerNet).attach(5, PlayerNet.Role.REMOTE, func(_intents: Array[PendingIntent]) -> void: pass)
	add_child_autofree(body)
	assert_false(body.camera.enabled)
	assert_false(body.player_input.enabled)
