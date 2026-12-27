extends Node
## Hand checks with two real windows (tools/net/two_windows.py): the game as it ships, played by key
## presses from outside it. This node only sets a scene up: it reads one command at a time from the file
## `--stage=<path>` names and writes `ok <command>` or `no <command>` back. Every sound this window plays
## is printed as `SFX <id>`. Players are numbered in join order, 0 the host. On the host:
##   palm <n>                     stands player n a step south of a palm with coconuts
##   by <n> <class>               stands player n a step south of the first thing of that class (Raft)
##   at <n> <x> <y>               stands player n on that cell
##   give <n> <item> [count]
##   meter <n> <name> <value>
##   down <n>                     lays player n down, to be revived
##   die <n>                      player n dies at once
##   row <n>                      the coast guard catches player n and rows them away at once
##   near <n> <creature> [px]    stands player n beside the first creature of that kind
##   who                          prints the island and what lives on it
##   where                        prints where the players, the raft and what lives here are, and the players' meters
##   things [id]                  prints where the pick-ups lie, or those of that id
##   bat <n>                      player n gets a stick five tiles from the host's player, who gets coconuts
##   live                         everybody is alive with full meters (ask both sides)
##   launch [route]               everybody leaves at once, on a raft or by that route of the island's
##   sea <share>                  at sea, that share of the way gone, with nothing more ahead (ask both sides)
##   ropes <a> <b> <c> <d>        at sea, how tight each rope is, 0 to 1
##   lay <n> <item>               one of it on the ground a step from player n
##   deed <n> <deed> <times>      counts one of Fechorias.Deed (its number) for player n
##   end                          every player dies at once
##   clock <seconds>              calm weather, and the day's clock held at that second (ask both sides, or the
##                                client's runs on between the host's words and its night comes and goes)
##   creatures                    frees every creature
##   island <id>                  takes the party there at once, as its next stop
##   mate <id> [thirst] [hunger]  that companion joins, a step from the host's player (with an empty flask,
##                                when told how thirsty and hungry)
##   mates                        prints how each companion is
## On either side:
##   raft                         a whole raft on the beach (ask both sides: it is not sent)
##   tell <n> <words>             player n says the words, in this window only
##   say                          prints every player's cell, energy, health and bag
##   pad <button> [seconds]       a gamepad's button in this window: a b x y up down left right start back lb rb ls
##   stick <x> <y> <seconds>      its left stick held there, -1 to 1, and let go

const PAD: Dictionary[String, JoyButton] = {
	"a": JOY_BUTTON_A, "b": JOY_BUTTON_B, "x": JOY_BUTTON_X, "y": JOY_BUTTON_Y, "up": JOY_BUTTON_DPAD_UP,
	"down": JOY_BUTTON_DPAD_DOWN, "left": JOY_BUTTON_DPAD_LEFT, "right": JOY_BUTTON_DPAD_RIGHT, "start": JOY_BUTTON_START,
	"back": JOY_BUTTON_BACK, "lb": JOY_BUTTON_LEFT_SHOULDER, "rb": JOY_BUTTON_RIGHT_SHOULDER, "ls": JOY_BUTTON_LEFT_STICK,
}
const PAD_TAP_S: float = 0.12
const SHELL: PackedScene = preload("res://scenes/shell/game_shell.tscn")

var shell: GameShell = null
var stage_path: String = ""


func _ready() -> void:
	for arg: String in OS.get_cmdline_user_args():
		if arg.begins_with("--stage="):
			stage_path = arg.trim_prefix("--stage=")
		if arg.begins_with("--version="):
			ProjectSettings.set_setting(NetVersion.VERSION_SETTING, arg.trim_prefix("--version="))
	RunSave.enabled = true
	shell = SHELL.instantiate() as GameShell
	add_child(shell)
	AudioManager.sfx_played.connect(func(id: StringName) -> void: print("SFX %s" % id))


func _process(_delta: float) -> void:
	if stage_path.is_empty() or not FileAccess.file_exists(stage_path):
		return
	var text: String = FileAccess.get_file_as_string(stage_path).strip_edges()
	if text.is_empty() or text.begins_with("ok ") or text.begins_with("no "):
		return
	var done: bool = _run(text.split(" ", false))
	var file := FileAccess.open(stage_path, FileAccess.WRITE)
	file.store_string("%s %s" % ["ok" if done else "no", text])
	file.close()


# A gamepad there is not: its events, as the engine would send them. True for a command it knows.
func _pad(words: PackedStringArray) -> bool:
	if words[0] == "pad" and words.size() > 1 and PAD.has(words[1]):
		var press := func(down: bool) -> void:
			var button := InputEventJoypadButton.new()
			button.button_index = PAD[words[1]]
			button.pressed = down
			button.pressure = 1.0 if down else 0.0
			Input.parse_input_event(button)
		press.call(true)
		get_tree().create_timer(words[2].to_float() if words.size() > 2 else PAD_TAP_S).timeout.connect(press.bind(false))
		return true
	if words[0] == "stick" and words.size() > 3:
		var lean := func(to: Vector2) -> void:
			for axis: JoyAxis in [JOY_AXIS_LEFT_X, JOY_AXIS_LEFT_Y]:
				var motion := InputEventJoypadMotion.new()
				motion.axis = axis
				motion.axis_value = to.x if axis == JOY_AXIS_LEFT_X else to.y
				Input.parse_input_event(motion)
		lean.call(Vector2(words[1].to_float(), words[2].to_float()))
		get_tree().create_timer(words[3].to_float()).timeout.connect(lean.bind(Vector2.ZERO))
		return true
	return false


func _player(which: String) -> PlayerBody:
	if shell.session == null:
		return null
	var peers: Array = shell.session.peer_ids()
	peers.sort()
	var index: int = which.to_int()
	return shell.session.body(peers[index]) if index < peers.size() else null


func _run(words: PackedStringArray) -> bool:
	if words[0] == "close":
		# What the engine does when a player presses the window's X, once the answer is written.
		(func() -> void:
			await get_tree().create_timer(0.3).timeout
			get_tree().root.propagate_notification(NOTIFICATION_WM_CLOSE_REQUEST)
			get_tree().quit()).call()
		return true
	if _pad(words):
		return true
	var session: CoopSession = shell.session
	if session == null:
		return false
	var who: PlayerBody = _player(words[1]) if words.size() > 1 else null
	match words[0]:
		"palm":
			for node: Node in shell.find_children("*", "Palm", true, false):
				var palm := node as Palm
				if who == null or palm.coconuts <= 0:
					continue
				who.global_position = palm.global_position + Vector2(0.0, 10.0)
				return true
			return false
		"give":
			return who != null and who.inventory.add(StringName(words[2]), words[3].to_int() if words.size() > 3 else 1) > 0
		"meter":
			who.meters.set(words[2], words[3].to_float())
		"down":
			who.meters.health = 0.0
		"die":
			who.meters._die(DeathCause.OTHER)
		"row":
			CaptureRules.capture(who, who, (GameState.content.get_entry(&"creatures", &"patrol_boat") as CreatureData).patrol)
			CaptureScene.of(session).on_rowed_out([who] as Array[PlayerBody], who.global_position)
			return who.taken
		"bat":
			# The named player takes a stick in hand five tiles from the host's, who has coconuts.
			var pitcher := session.body(CoopSession.HOST_ID)
			who.position = pitcher.position + Vector2(-80.0, 0.0)
			who.inventory.add(&"driftwood", 1)
			pitcher.inventory.add(&"coco", 3)
		"near":
			# The player goes to stand by the nearest creature of the kind named, or the first one laid.
			for node: Node in session.entities.get_children():
				var found := node as Creature
				if found != null and found.data.id == StringName(words[2]):
					who.global_position = found.global_position + Vector2(words[3].to_float() if words.size() > 3 else 48.0, 0.0)
					print("NEAR %s at %s" % [words[2], CreatureNav.cell_of(found.global_position)])
					return true
			return false
		"where":
			# where: the players, the raft and what lives here, by cell. It changes nothing.
			for peer: int in session.peer_ids():
				var one := session.body(peer)
				print("WHERE %s at %s health %d thirst %d hunger %d energy %d down %s dead %s" % [session.player_name(peer), (one.global_position / 16.0).snappedf(0.1), one.meters.health, one.meters.thirst, one.meters.hunger, one.meters.energy, one.meters.downed, one.meters.dead])
			for name: StringName in [&"RaftSite", &"Raft"]:
				var lying := session.get_node_or_null(NodePath(name)) as Node2D
				if lying != null:
					print("WHERE %s at %s" % [name, (lying.global_position / 16.0).snappedf(0.1)])
			for node: Node in session.entities.get_children():
				if node is Creature:
					print("WHERE %s at %s" % [(node as Creature).data.id, ((node as Creature).global_position / 16.0).snappedf(0.1)])
			return true
		"who":
			var kinds: Dictionary[StringName, int] = {}
			for node: Node in session.entities.get_children():
				if node is Creature:
					kinds[(node as Creature).data.id] = kinds.get((node as Creature).data.id, 0) + 1
			print("WHO %s" % kinds)
			return true
		"live":
			for peer: int in session.peer_ids():
				var meters: SurvivalMeters = session.body(peer).meters
				meters.dead = false
				if meters.downed:
					meters.revive()
				for meter: StringName in [&"health", &"energy", &"hunger", &"thirst", &"morale"]:
					meters.set(meter, 100.0)
		"launch":
			var crew: Array[PlayerBody] = []
			# launch [route] [players]: those players, or everybody.
			for rider: String in words.slice(2):
				crew.append(_player(rider))
			for peer: int in session.peer_ids() if crew.is_empty() else []:
				crew.append(session.body(peer))
			var routes := session.get_node(^"Routes") as IslandRoutes
			var route: RouteData = routes._route(StringName(words[1]) if words.size() > 1 else &"raft")
			if route == null:
				return false
			routes._send_off(route, crew[0].global_position, crew)
		"ashore":
			# The crossing ends about a second from now.
			var last := shell.crossings[0] as Crossing
			last._fired_to_s = last.plan.length_s
			last.elapsed_s = last.plan.length_s - 1.0
			last.touch()
		"fire":
			session.spawn_structure(load("res://resources/recipes/small_fire.tres") as RecipeData, who.global_position + Vector2(24.0, 0.0))
		"cost":
			print("COST fps %.0f physics %.2f ms, steps a second %d, clock %.0f, now %d" % [Engine.get_frames_per_second(), Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS) * 1000.0, Engine.physics_ticks_per_second, WeatherManager.sky.clock.time_of_day_s, Time.get_ticks_msec()])
		"press":
			for down: bool in [true, false]:
				var press := InputEventAction.new()
				press.action = StringName(words[1])
				press.pressed = down
				Input.parse_input_event(press)
		"sea":
			var sailing := shell.crossings[0] as Crossing
			var kept: Array[RefCounted] = []
			sailing.plan = CrossingPlan.create(sailing.plan.length_s, kept)
			sailing.elapsed_s = sailing.plan.length_s * words[1].to_float()
			sailing.touch()
		"ropes":
			var crossing := shell.crossings[0] as Crossing
			for index: int in crossing.ropes.pulled.size():
				crossing.ropes.pulled[index] = words[1 + index].to_float()
			crossing.touch()
		"lay":
			return session.spawn_pickup(StringName(words[2]), 1, who.position + Vector2(40.0, 0.0)) != null
		"deed":
			for _i: int in words[3].to_int():
				Fechorias.tally(who, words[2].to_int() as Fechorias.Deed)
		"end":
			for peer: int in session.peer_ids():
				session.body(peer).meters.dead = true
		"clock":
			WeatherManager.stop()
			WeatherManager.sky.start_at(words[1].to_float())
		"run":
			WeatherManager.running = true
		"warn":
			WeatherManager.sky.weather.warn_weather(StringName(words[1]))
		"soon":
			# soon <s>: the warned weather comes in that many seconds from now.
			WeatherManager.sky.weather.pending_in_s = words[1].to_float()
			session.send_sky()
		"weather":
			WeatherManager.sky.weather.start_weather(StringName(words[1]))
		"creatures":
			for node: Node in session.entities.get_children():
				if node is Creature:
					node.queue_free()
		"island":
			# island <chain> [n]: the next island of that chain, or its nth of the journey.
			if words.size() < 3:
				shell.travel.travel(StringName(words[1]))
				return true
			var arrivals: Dictionary = {}
			for peer: int in session.peer_ids():
				arrivals[peer] = {"health": 100.0, "energy": 100.0}
			var there: Dictionary = shell.travel.resolve(StringName(words[1]), words[2].to_int())
			session.travel_to.rpc(words[1], words[2].to_int(), there.get("island_hash", ""), arrivals, 0.0)
		"raft":
			shell.island.beach_raft(100.0)
		"at":
			who.global_position = IslandLayout.cell_center(Vector2i(words[2].to_int(), words[3].to_int()))
		"by":
			for node: Node in shell.find_children("*", words[2], true, false):
				if node is Node2D and who != null:
					who.global_position = (node as Node2D).global_position + Vector2(0.0, 16.0)
					return true
			return false
		"things":
			# things [id]: every thing on the ground, and its cell.
			for node: Node in shell.find_children("*", "", true, false):
				if node is WorldItem and (words.size() < 2 or String((node as WorldItem).item_id).contains(words[1])):
					print("THING %s x%d at %s" % [(node as WorldItem).item_id, (node as WorldItem).count, Vector2i(((node as Node2D).position / 16.0).floor())])
			return true
		"mate":
			var beside: Vector2 = session.body(CoopSession.HOST_ID).global_position + Vector2(24.0, 0.0)
			CompanionKeeper.of(session)._join(StringName(words[1]), beside)
			var mate: CompanionKeeper.Member = CompanionKeeper.of(session).members.get(StringName(words[1]))
			if mate == null or words.size() < 4:
				return mate != null
			mate.state.thirst = words[2].to_float()
			mate.state.hunger = words[3].to_float()
			mate.flask = 0.0
		"mates":
			for member: CompanionKeeper.Member in CompanionKeeper.of(session).members.values():
				var state: CompanionState = member.state
				print("MATE %s where %d health %.0f thirst %.0f hunger %.0f flask %.1f alive %s has %s" % [state.npc_id, member.where, state.health, state.thirst, state.hunger, member.flask, state.alive, ", ".join(state.statuses)])
			return true
		"tell":
			if who == null:
				return false
			session.show_bubble(who, " ".join(words.slice(2)))
			return true
		"say":
			for peer: int in session.peer_ids():
				var body: PlayerBody = session.body(peer)
				var bag: PackedStringArray = []
				for slot: InventorySlot in body.inventory.slots:
					if slot.count > 0:
						bag.append("%s x%d" % [slot.item_id, slot.count])
				print("SAY %d cell %s energy %.0f health %.0f bag %s" % [peer, CreatureNav.cell_of(body.global_position), body.meters.energy, body.meters.health, ", ".join(bag)])
		_:
			return false
	return true
