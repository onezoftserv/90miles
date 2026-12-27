extends "res://tests/manual/coop_full_run.gd"
## la-linea-mala: what each player sees while the line between two houses is bad. A host and one to three
## clients as separate programs, the real shell over tools/net/udp_relay.py; `python3 -I tools/net/bad_line.py`
## starts them, sets the line and reads what they wrote. Manual, never CI.
##
## Every program writes `trace_<who>.csv` in the shared folder, on the machine's one clock (ms):
##   F,<ms>,<who or what>,<x>,<y>,<note>   where a player or a creature is DRAWN here, every frame
##   E,<ms>,<what>,<json>                  something this player saw or did
## The host hands out the acts (`--acts=walk,chase,press,fight,dodge,cuts,stalls,sea,back,alive,moon`) and tells the relay
## (`--control=<port>`) when the line is cut. Nothing here is checked: it measures.

const LEG_S: float = 1.2
const WALK_S: float = 16.0
const CUTS_S: Array[float] = [0.5, 1.0, 2.0, 3.0, 5.0, 8.0]
const STALLS_S: Array[float] = [0.5, 1.0, 2.0, 3.0, 5.0]
const PRESSES: int = 6
const FIGHTS: int = 6
## Where a player swings at what runs past: a fist reaches 1.6 tiles.
const ARM_TILES: float = 1.3
## How long a person takes to answer what they see.
const REACT_S: float = 0.25
## The steps back of `dodge`, each a little later than the one before: some in time, some not.
const DODGES: int = 10
const DODGE_FROM_S: float = 0.05
const DODGE_LATER_S: float = 0.04
## The pace of the dog that chases, and how wide it goes round.
const DOG_TILES_S: float = 5.0
const DOG_ROUND_TILES: float = 2.0
const SEA_S: float = 70.0
## The island `alive` plays: the first one with a night raid and a patrol.
const ALIVE_ISLAND: int = 3
const CUTTER_AT_S: float = 25.0
## seguir-sin: how many seconds after the call shows on their screen the friend touches a key (-1: never), and what
## the line does meanwhile, from how many seconds after the host asked.
const MOON_CALLS: Array[Dictionary] = [
	{"answer_s": 2.0}, {"answer_s": 15.0}, {"answer_s": 29.0}, {"answer_s": 29.8},
	{"answer_s": 28.0, "line": "cut 4", "at_s": 27.0}, {"answer_s": 12.0, "line": "hold 6", "at_s": 0.0},
	{"answer_s": 25.0, "line": "cut 8", "at_s": 20.0}, {"answer_s": -1.0},
]

const MY_ACTS: Array[String] = ["walk", "take", "eat", "give", "say", "swing", "tempt", "strike", "row", "back", "moon"]

## Draws last, so the trace has what this frame showed.
class Tracer:
	extends Node
	var hook: Callable

	func _init() -> void:
		process_priority = 1000

	func _process(_delta: float) -> void:
		hook.call()


var acts: PackedStringArray = ["walk", "chase", "press", "fight", "dodge", "cuts", "stalls", "sea", "back"]
var control_port: int = 0
## telefono-humilde: who plays as a cheap phone does, with 30 pictures and 30 steps a second
## (`--phones=host,client1`).
var phones: PackedStringArray = []
var _relay: PacketPeerUDP = null
var _trace: FileAccess = null
var _seen: Dictionary[String, Variant] = {}
var _harm: float = 0.0
var _last_health: Dictionary[int, float] = {}


func _ready() -> void:
	for arg: String in OS.get_cmdline_user_args():
		if arg.begins_with("--acts="):
			acts = arg.trim_prefix("--acts=").split(",", false)
		elif arg.begins_with("--control="):
			control_port = int(arg.trim_prefix("--control="))
		elif arg.begins_with("--phones="):
			phones = arg.trim_prefix("--phones=").split(",", false)
	super()
	if phones.has(_who()):
		Engine.max_fps = PhonePace.EVEN
		Engine.physics_ticks_per_second = PhonePace.EVEN
	_trace = FileAccess.open(dir.path_join("trace_%s.csv" % _who()), FileAccess.WRITE)
	var tracer := Tracer.new()
	tracer.hook = _trace_frame
	add_child(tracer)


# This run compares nothing between two seeds.
func _deal_many() -> int:
	return 0


# --- the trace ----------------------------------------------------------------------------------

func _now_ms() -> float:
	return Time.get_unix_time_from_system() * 1000.0


func _mark(what: String, data: Dictionary = {}) -> void:
	if _trace != null:
		_trace.store_line("E,%.1f,%s,%s" % [_now_ms(), what, JSON.stringify(data)])
		_trace.flush()


func _trace_frame() -> void:
	if _trace == null:
		return
	_watch("flow", shell.flow if shell != null else -1)
	if not _live() or not session.is_inside_tree():
		_watch("in_run", false)
		return
	var at: float = _now_ms()
	var mine := _body(_me()) if session.multiplayer.has_multiplayer_peer() else null
	_watch("in_run", mine != null)
	_watch("lobby", session.roster.size())
	_watch("island", _island_index())
	_watch("crossing", not shell.crossings.is_empty())
	if mine == null:
		return
	_watch("waits", mine.net.waits_for_host())
	_watch("left", mine.left_island)
	_watch("waits_ms", snappedi(roundi(session.host_clock.delay_s() * 1000.0), 5))
	for peer: int in session.peer_ids():
		var player := _body(peer)
		if player == null:
			continue
		var who: String = session.player_name(peer)
		_watch("silent_" + who, session.is_silent(peer))
		_watch("dropped_" + who, session.is_dropped(peer))
		var note: String = "%d" % int(peer == _me() and player.intent.direction != Vector2.ZERO)
		_trace.store_line("F,%.1f,%s,%.2f,%.2f,%s" % [at, who, player.global_position.x + player.drawn_off.x, player.global_position.y + player.drawn_off.y, note])
	for creature: Creature in _creatures():
		var drawn: Vector2 = creature.global_position
		_trace.store_line("F,%.1f,%s,%.2f,%.2f,%.2f" % [at, creature.name, drawn.x, drawn.y, creature.windup])
	for node: Node in shell.crossings:
		var crossing := node as Crossing
		if is_instance_valid(crossing) and crossing.plan != null:
			_watch("cutter", CrossingCutter.Phase.keys()[crossing.cutter.phase(crossing)])
			_trace.store_line("F,%.1f,raft,%.3f,%.3f,0" % [at, crossing.steer.position, crossing.elapsed_s])


# Marks a value when it changes.
func _watch(what: String, value: Variant) -> void:
	if _seen.get(what) != value:
		_seen[what] = value
		_mark("now_" + what, {"v": value})


# --- the line -----------------------------------------------------------------------------------

## Tells the relay one command and returns its answer ("" with no relay).
func _line(command: String) -> String:
	if control_port <= 0:
		return ""
	if _relay == null:
		_relay = PacketPeerUDP.new()
		_relay.connect_to_host("127.0.0.1", control_port)
	while _relay.get_available_packet_count() > 0:
		_relay.get_packet()
	_relay.put_packet(command.to_utf8_buffer())
	var until: int = Time.get_ticks_msec() + 500
	while Time.get_ticks_msec() < until:
		if _relay.get_available_packet_count() > 0:
			return _relay.get_packet().get_string_from_utf8()
		OS.delay_msec(1)
	return ""


func _act_begins(act: String) -> void:
	_mark("begin_" + act, {"line": _line("stats")})
	print("BADLINE %s begins" % act)


func _act_ends(act: String) -> void:
	_mark("end_" + act, {"line": _line("stats")})


# --- what any program's player does -------------------------------------------------------------

func _run_task(serial: int, task: Dictionary) -> void:
	if not str(task.get("act", "")) in MY_ACTS:
		await super(serial, task)
		return
	_flag("done_%d_%d" % [slot, serial], await _do(str(task.get("act", "")), task))
	_intent()
	_busy = false


func _by(which: int, act: String, data: Dictionary = {}, timeout_s: float = 60.0) -> Dictionary:
	if which == 0:
		var answer: Dictionary = await _do(act, data)
		_intent()
		return answer
	return await _ask(which, act, data, timeout_s)


## Every player does `act` at once; returns when all have.
func _all_do(act: String, data: Dictionary, timeout_s: float) -> void:
	var left: Array[int] = [1]
	var others := func() -> void:
		await _ask_all(_live_slots(), act, data, timeout_s)
		left[0] = 0
	others.call()
	await _by(0, act, data)
	await _wait_for("everybody's %s" % act, func() -> bool: return left[0] == 0, timeout_s)


func _do(act: String, data: Dictionary) -> Dictionary:
	_quiet_input()
	match act:
		"walk":
			await _walk(float(data.s), float(data.get("say_at", -1.0)))
		"take":
			return await _take(str(data.name), int(data.n))
		"eat":
			return await _eat(int(data.n), int(data.have))
		"give":
			return await _give(int(data.target), int(data.n), int(data.have))
		"say":
			return await _say(int(data.n))
		"swing":
			return await _swing(int(data.n))
		"tempt":
			return await _tempt(str(data.name), int(data.n), float(data.get("react_s", REACT_S)))
		"strike":
			return await _strike(str(data.name), int(data.n))
		"row":
			return await _row()
		"back":
			return await _come_back()
		"moon":
			return await _in_the_moon(float(data.answer_s))
	return {}


## Right and left without a stop, so any stop drawn is the line's.
func _walk(seconds: float, say_at: float) -> void:
	var until: float = _game_s() + seconds
	var began: float = _game_s()
	var leg: int = 0
	while _game_s() < until:
		var side: Vector2 = Vector2.RIGHT if leg % 2 == 0 else Vector2.LEFT
		var turn: float = _game_s() + LEG_S
		while _game_s() < turn:
			_intent(side)
			if say_at >= 0.0 and _game_s() - began >= say_at:
				say_at = -1.0
				_ask_word()
			await get_tree().physics_frame
		leg += 1


# One chat phrase, marked when it is asked for and when it shows here.
func _ask_word() -> void:
	if not session.quick_chat_shown.is_connected(_on_word):
		session.quick_chat_shown.connect(_on_word)
	_mark("say")
	session.say(1)


func _on_word(peer: int, _phrase: int) -> void:
	if peer == _me():
		_mark("said")


func _say(_n: int) -> Dictionary:
	_ask_word()
	await _seconds(0.1)
	return {}


# Presses until what lies at this player's feet is in hand here.
func _take(item_name: String, n: int) -> Dictionary:
	await _wait_for("the find here", func() -> bool: return session.pickups.get_node_or_null(NodePath(item_name)) != null, 10.0)
	await _seconds(0.3)
	var before: int = _body(_me()).inventory.count_id(&"rope")
	var pressed: float = _now_ms()
	_intent(Vector2.ZERO, true)
	var ok: bool = await _wait_for("the find in hand", func() -> bool: return _body(_me()).inventory.count_id(&"rope") > before, 10.0, true)
	_mark("took", {"n": n, "ms": _now_ms() - pressed, "ok": ok})
	_intent()
	await _seconds(0.4)
	return {}


func _mangos() -> int:
	return _body(_me()).inventory.count_id(&"mango")


func _eat(n: int, before: int) -> Dictionary:
	if not await _wait_for("the mangos in hand", func() -> bool: return _mangos() == before, 10.0, true):
		return {}
	var asked: float = _now_ms()
	session.use_item(_slot_of(&"mango"), 0)
	var ok: bool = await _wait_for("the mango eaten", func() -> bool: return _mangos() < before, 10.0, true)
	_mark("ate", {"n": n, "ms": _now_ms() - asked, "ok": ok})
	return {}


func _give(target: int, n: int, before: int) -> Dictionary:
	if not await _wait_for("a mango to give", func() -> bool: return _mangos() == before, 10.0, true):
		return {}
	var asked: float = _now_ms()
	session.give_item(_slot_of(&"mango"), target)
	var ok: bool = await _wait_for("the mango gone", func() -> bool: return _mangos() < before, 10.0, true)
	_mark("gave", {"n": n, "ms": _now_ms() - asked, "ok": ok})
	return {}


# A swing at the air: from the press to the arc drawn on this player.
func _swing(n: int) -> Dictionary:
	var me := _body(_me())
	var before: int = _arcs(me)
	var asked: float = _now_ms()
	session.attack()
	var ok: bool = await _wait_for("the swing", func() -> bool: return _arcs(me) > before, 5.0, true)
	_mark("swung", {"n": n, "ms": _now_ms() - asked, "ok": ok})
	await _seconds(1.2)
	return {}


func _arcs(player: PlayerBody) -> int:
	return player.get_children().filter(func(node: Node) -> bool: return node is SwingArc).size()


## Walks up to a hidden moray and steps back the way it came, `react_s` after its head shows here.
func _tempt(creature_name: String, n: int, react_s: float) -> Dictionary:
	if not await _wait_for("the moray here", func() -> bool: return _creature(creature_name) != null, 10.0, true):
		return {}
	var moray := _creature(creature_name)
	var me := _body(_me())
	var toward: Vector2 = (moray.global_position - me.global_position).normalized()
	var limit: float = _game_s() + 6.0
	while _game_s() < limit and is_instance_valid(moray) and moray.windup <= 0.0:
		_intent(toward)
		await get_tree().physics_frame
	var saw: bool = is_instance_valid(moray) and moray.windup > 0.0
	var turn: float = _game_s() + react_s
	while _game_s() < turn:
		_intent(toward)
		await get_tree().physics_frame
	var away: float = _game_s() + 1.2
	while _game_s() < away:
		_intent(-toward)
		await get_tree().physics_frame
	_intent()
	_mark("tempted", {"n": n, "saw": saw})
	return {}


## Stands and swings once at an animal that runs past, when it is drawn within an arm's length.
func _strike(creature_name: String, n: int) -> Dictionary:
	if not await _wait_for("the dog here", func() -> bool: return _creature(creature_name) != null, 10.0, true):
		return {}
	var dog := _creature(creature_name)
	var me := _body(_me())
	var hits: Array[int] = [0]
	var count_arc := func(node: Node) -> void:
		if node is SwingArc:
			hits[0] += int((node as SwingArc).landed)
	me.child_entered_tree.connect(count_arc)
	var limit: float = _game_s() + 8.0
	while _game_s() < limit and is_instance_valid(dog) and dog.global_position.distance_to(me.global_position) > ARM_TILES * TILE:
		await get_tree().physics_frame
	session.attack()
	await _seconds(1.5)
	me.child_entered_tree.disconnect(count_arc)
	_mark("struck", {"n": n, "landed": hits[0] > 0})
	return {}


func _sea_plan() -> CrossingPlan:
	return CrossingPlan.create(SEA_S, [CrossingBeat.create(CUTTER_AT_S, CrossingBeat.Kind.CUTTER, 0, CrossingBeat.Side.EAST)])


## The same sea as the host's; the paddle under this player's hands is pulled from the moment the cutter's
## chase shows here until it is over.
func _row() -> Dictionary:
	if not await _wait_for("the crossing here", func() -> bool: return not shell.crossings.is_empty(), 20.0, true):
		return {}
	var crossing := shell.crossings[0] as Crossing
	crossing.plan = _sea_plan()
	var chased := func() -> bool: return not is_instance_valid(crossing) or crossing.cutter.phase(crossing) == CrossingCutter.Phase.CHASE
	if not await _wait_for("the chase here", chased, 60.0, true) or not is_instance_valid(crossing):
		return {}
	await _seconds(REACT_S)
	_mark("row")
	while is_instance_valid(crossing) and crossing.cutter.phase(crossing) == CrossingCutter.Phase.CHASE:
		_intent(Vector2.ZERO, true)
		await get_tree().physics_frame
	return {}


## The lost-connection screen comes up and its way back is pressed, over and over as a person would.
func _come_back() -> Dictionary:
	if not await _wait_for("the lost-connection screen", func() -> bool: return is_instance_valid(shell.host_lost_screen), 90.0, true):
		return {"ok": false}
	_mark("lost_screen")
	session = null
	if await _wait_flag("line_is_back", 120.0) == null:
		return {"ok": false}
	_mark("press_back")
	shell.host_lost_screen.return_requested.emit()
	if not await _wait_run(60.0):
		return {"ok": false}
	_mark("back_in")
	_quiet_input()
	_flag("peer_%d" % slot, {"peer": _me()})
	return {"ok": true}


func _join() -> bool:
	_mark("join")
	return await super()


# --- the host's acts ----------------------------------------------------------------------------

func _host() -> void:
	shell.port = port
	shell.start_host()
	session = shell.session
	session.clock = _clock_s
	if not await _wait_for("%d players in the lobby" % party, func() -> bool: return session.roster.size() >= party, 120.0):
		return
	await _seconds(1.0)
	_mark("begin_run")
	session.begin_run()
	if not await _wait_run(20.0) or not await _wait_for("every body", func() -> bool: return _live_slots().size() == party - 1, 40.0):
		return
	_quiet_input()
	WeatherManager.sky.weather.rolls_enabled = false
	_keep_up = true
	_keep_meters_up()
	await _seconds(3.0)
	_clear_creatures()
	for act: String in acts:
		_stand_apart()
		await _seconds(1.0)
		_act_begins(act)
		await call("_act_" + act)
		_act_ends(act)
	_flag("finished", {"summary": false})


# Client 3 joins with the others here.
func _client() -> void:
	resume = resume or slot == 3
	await super()


func _clear_creatures() -> void:
	for creature: Creature in _creatures():
		creature.queue_free()


# Everybody on open ground, a row apart.
func _stand_apart() -> void:
	if shell.flow != GameShell.Flow.RUN or _body(_me()) == null or _body(_me()).left_island:
		return
	var at: Vector2 = _open_ground()
	var row: int = 0
	for peer: int in _live_peers():
		_body(peer).global_position = at + Vector2(-TILE * 3.0, TILE * float(row))
		row += 1


# The middle of the widest stretch of open ground near the landing, some rows high.
func _open_ground() -> Vector2:
	var terrain := _body(_me()).terrain
	var from: Vector2i = _body(_me()).cell()
	for reach: int in range(0, 40):
		for dy: int in range(-reach, reach + 1):
			for dx: int in range(-reach, reach + 1):
				if maxi(absi(dx), absi(dy)) != reach:
					continue
				var cell := from + Vector2i(dx, dy)
				var open: bool = true
				for step: int in range(-5, 7):
					for row: int in range(0, 4):
						open = open and terrain.terrain_at(cell + Vector2i(step, row)) in [DataEnums.Terrain.BEACH, DataEnums.Terrain.DUNE]
				if open:
					return Vector2(cell) * TILE + Vector2.ONE * TILE * 0.5
	return _body(_me()).global_position


func _spawn(id: StringName, creature_name: String, at: Vector2) -> Creature:
	var creature := session.spawn_creature(GameState.content.get_entry(&"creatures", id) as CreatureData, at)
	var spawner := session.get_node_or_null(NodePath(SandbarIsland.CREATURES_NAME)) as CreatureSpawner
	if creature != null and spawner != null:
		creature.world = spawner.world
	_mark("spawned", {"name": creature.name, "as": creature_name})
	return creature


func _act_walk() -> void:
	await _all_do("walk", {"s": WALK_S}, 60.0)


## A dog after client 1, who walks up and down: the host moves it itself, straight at the player at the
## pace a dog runs, so every line has the same chase.
func _act_chase() -> void:
	var prey := _body(_peer_of(1))
	var dog := _spawn(&"perro_jibaro", "dog", prey.global_position + Vector2(-TILE * 4.0, 0.0))
	dog.brain = null
	var on: Array[bool] = [true]
	var run := func() -> void:
		var angle: float = 0.0
		while on[0] and is_instance_valid(dog) and is_instance_valid(prey):
			# It circles its prey, two tiles off, so it never stands still.
			angle += DOG_TILES_S / DOG_ROUND_TILES / FRAMES_PER_S
			var to: Vector2 = prey.global_position + Vector2.from_angle(angle) * DOG_ROUND_TILES * TILE
			dog.facing = (to - dog.global_position).normalized()
			dog.global_position = dog.global_position.move_toward(to, DOG_TILES_S * TILE / FRAMES_PER_S)
			await get_tree().physics_frame
	run.call()
	await _by(1, "walk", {"s": WALK_S})
	on[0] = false
	dog.queue_free()


## The last act, on a later island with everything that lives on it, at night: every player walks up and
## down where they landed. What it says is how much the line carries and how the animals are drawn.
func _act_alive() -> void:
	var travel := _travel()
	for hop: int in ALIVE_ISLAND - 1:
		travel.travel(travel.next_id())
		var there := func() -> bool: return _island_index() == hop + 2 and _live_slots().size() == party - 1
		if not await _wait_for("everybody on island %d" % (hop + 2), there, 60.0):
			return
		await _seconds(4.0)
	WeatherManager.sky.start_at(DayClock.NIGHT_START_S + 10.0)
	await _seconds(1.0)
	_line("stats")
	_mark("alive", {"creatures": _creatures().size(), "island": String(_island_id())})
	await _act_walk()
	_mark("alive_end", {"line": _line("stats")})


func _act_press() -> void:
	for which: int in [0, 1]:
		var peer: int = _me() if which == 0 else _peer_of(which)
		var other: int = _peer_of(1) if which == 0 else _me()
		var player := _body(peer)
		_body(other).global_position = player.global_position + Vector2(TILE, 0.0)
		for n: int in PRESSES:
			_clear_reach(player)
			await _seconds(0.2)
			var item := session.spawn_pickup(&"rope", 1, player.global_position)
			await _by(which, "take", {"name": String(item.name), "n": n})
			player.inventory.remove_id(&"rope", 1)
		for n: int in PRESSES:
			player.meters.hunger = 40.0
			player.inventory.add(&"mango", 1)
			await _by(which, "eat", {"n": n, "have": player.inventory.count_id(&"mango")})
			await _seconds(0.5)
		for n: int in PRESSES:
			player.inventory.add(&"mango", 1)
			await _by(which, "give", {"target": other, "n": n, "have": player.inventory.count_id(&"mango")})
			_body(other).inventory.remove_id(&"mango", 1)
			await _seconds(0.5)
		for n: int in PRESSES:
			await _by(which, "swing", {"n": n})
		for n: int in PRESSES:
			await _by(which, "say", {"n": n})
			await _seconds(2.2)


## The same two moments of a fight by the host's player and by client 1's: getting out of the way of a bite
## that shows before it lands, and hitting an animal that runs past.
func _act_fight() -> void:
	for which: int in [0, 1]:
		var peer: int = _me() if which == 0 else _peer_of(which)
		for n: int in FIGHTS:
			_stand_apart()
			await _seconds(0.8)
			var player := _body(peer)
			for other: int in _live_peers():
				if other != peer:
					_body(other).global_position = player.global_position + Vector2(0.0, TILE * 10.0)
			var moray := _spawn(&"morena", "moray", player.global_position + Vector2(TILE * 4.0, 0.0))
			await _by(which, "tempt", {"name": String(moray.name), "n": n})
			var bites: int = (moray.brain as HiddenAmbush).bites
			_mark("bitten", {"by": which, "n": n, "yes": bites > 0})
			player.meters.health = 90.0
			_clear_creatures()
			_stand_apart()
			await _seconds(0.8)
			player.global_position = _open_ground()
			var dog := _spawn(&"perro_jibaro", "dog", player.global_position + Vector2(-TILE * 7.0, TILE * 0.5))
			dog.brain = null
			dog.health_left = 1000.0
			var pass_by := func() -> void:
				await _seconds(1.5)
				while is_instance_valid(dog) and dog.global_position.x < player.global_position.x + TILE * 9.0:
					dog.global_position.x += DOG_TILES_S * TILE / FRAMES_PER_S
					await get_tree().physics_frame
			pass_by.call()
			await _by(which, "strike", {"name": String(dog.name), "n": n})
			_mark("swung_at_dog", {"by": which, "n": n, "yes": dog.health_left < 1000.0})
			_clear_creatures()
			await _seconds(0.5)


## Stepping back from a moray later and later, by the host's player and by client 1's. What counts is who
## was bitten though they were out of its reach when they saw it strike (the reader works that out).
func _act_dodge() -> void:
	for which: int in [0, 1]:
		var peer: int = _me() if which == 0 else _peer_of(which)
		for n: int in DODGES:
			_stand_apart()
			await _seconds(0.8)
			var player := _body(peer)
			for other: int in _live_peers():
				if other != peer:
					_body(other).global_position = player.global_position + Vector2(0.0, TILE * 10.0)
			var moray := _spawn(&"morena", "moray", player.global_position + Vector2(TILE * 4.0, 0.0))
			await _by(which, "tempt", {"name": String(moray.name), "n": n, "react_s": DODGE_FROM_S + DODGE_LATER_S * n})
			_mark("dodged", {"by": which, "n": n, "name": String(moray.name), "reach": moray.data.attack_range_tiles * TILE,
				"at": [moray.global_position.x, moray.global_position.y], "bitten": (moray.brain as HiddenAmbush).bites > 0})
			player.meters.health = 90.0
			_clear_creatures()
			await _seconds(0.5)


func _act_cuts() -> void:
	for cut_s: float in CUTS_S:
		_stand_apart()
		await _seconds(1.0)
		var walk_s: float = cut_s + 9.0
		var began := func() -> void:
			await _seconds(3.0)
			_line("cut %.2f" % cut_s)
			_mark("cut", {"s": cut_s})
		began.call()
		await _all_do("walk", {"s": walk_s, "say_at": 3.0 + cut_s * 0.3}, walk_s + 30.0)
		await _seconds(1.0)


## This program stops dead for some seconds, as a computer that is busy with something else does.
func _act_stalls() -> void:
	for stall_s: float in STALLS_S:
		_stand_apart()
		await _seconds(1.0)
		var walk_s: float = stall_s + 9.0
		var began := func() -> void:
			await _seconds(3.0)
			_mark("stall", {"s": stall_s})
			OS.delay_msec(int(stall_s * 1000.0))
			_mark("stall_over", {"s": stall_s})
		began.call()
		await _all_do("walk", {"s": walk_s, "say_at": 3.0 + stall_s * 0.3}, walk_s + 30.0)
		await _seconds(1.0)


## The raft goes to sea with a cutter that sees it; client 1 rows as soon as it sees the chase; then the
## landing.
func _act_sea() -> void:
	if not await _host_build(1):
		return
	_mark("launch")
	if not await _host_launch(1, _live_peers(), 0):
		return
	await _wait_for("the crossing", func() -> bool: return not shell.crossings.is_empty(), 20.0)
	var crossing := shell.crossings[0] as Crossing
	crossing.plan = _sea_plan()
	var deck: Rect2 = crossing.deck_rect()
	for peer: int in _live_peers():
		_body(peer).global_position = Vector2(deck.end.x - TILE * 0.5, deck.get_center().y)
	_body(_peer_of(1)).global_position = Vector2(deck.position.x + TILE * 0.4, deck.get_center().y)
	var rowed := func() -> void: await _ask(1, "row", {}, 90.0)
	rowed.call()
	await _wait_for("the landing", func() -> bool: return _island_index() > 1 and _ashore(_me()) and _live_peers().all(_ashore), 200.0)
	await _seconds(8.0)


## The line goes for long enough to lose the run, comes back, and client 1 comes back in.
func _act_back() -> void:
	_line("cut 45")
	_mark("cut", {"s": 45.0})
	var here := func() -> void:
		await _seconds(46.0)
		_mark("line_is_back")
		_flag("line_is_back")
	here.call()
	await _ask(1, "back", {}, 200.0)
	await _seconds(4.0)


## seguir-sin: the host waits on the next shore, client 1 is taken for away and is called again and again; they
## answer sooner or later, with the line cut or held meanwhile, and at last not at all.
func _act_moon() -> void:
	var routes := session.get_node(^"Routes") as IslandRoutes
	var raft: RouteData = routes._route(&"raft")
	routes._send_off(raft, _body(_me()).global_position, [_body(_me())] as Array[PlayerBody])
	if not await _wait_for("the crossing", func() -> bool: return not shell.crossings.is_empty(), 20.0):
		return
	await _seconds(2.0)
	var crossing := shell.crossings[0] as Crossing
	crossing._fired_to_s = crossing.plan.length_s
	crossing.elapsed_s = crossing.plan.length_s - 1.0
	crossing.touch()
	if not await _wait_for("the host ashore", func() -> bool: return Anima.waits_ashore(_body(_me())), 40.0):
		return
	var keeper: SeguirSin = SeguirSin.of(session)
	var ended: Array[String] = [""]
	keeper.called_off.connect(func(back: int) -> void: ended[0] = "back" if back != 0 else "off")
	keeper.brought.connect(func(_who: Array[int]) -> void: ended[0] = "taken along")
	for n: int in MOON_CALLS.size():
		var call: Dictionary = MOON_CALLS[n]
		ended[0] = ""
		session._idle._still_s[_peer_of(1)] = 500.0
		if not await _wait_for("call %d" % n, func() -> bool: return keeper.may_ask(_me()), 30.0):
			return
		var began_ms: float = _now_ms()
		var trouble := func() -> void:
			await _seconds(float(call.at_s))
			_line(str(call.line))
		if call.has("line"):
			trouble.call()
		keeper.ask()
		var friend := func() -> void: await _ask(1, "moon", {"answer_s": call.answer_s}, 90.0)
		friend.call()
		await _wait_for("the end of call %d" % n, func() -> bool: return ended[0] != "", 80.0)
		_mark("moon", {"n": n, "answer_s": call.answer_s, "line": call.get("line", ""), "end": ended[0], "after_s": snappedf((_now_ms() - began_ms) / 1000.0, 0.1)})
		await _seconds(14.0 if call.has("line") else 3.0)
	await _wait_for("both on the next island", func() -> bool: return _island_index() > 1 and _live_peers().all(_ashore), 60.0)
	_mark("moon_landed", {"island": _island_index(), "alive": not _body(_peer_of(1)).meters.dead})


# Client 1: sits still until the call shows, and touches a key `answer_s` after.
func _in_the_moon(answer_s: float) -> Dictionary:
	var moon := shell.hud.get_node(NodePath(LunaCall.NODE_NAME)) as LunaCall
	if not await _wait_for("the call", func() -> bool: return moon.shows == LunaCall.Shows.CALL, 30.0):
		return {}
	_mark("moon_called")
	if answer_s < 0.0:
		return {}
	await _seconds(answer_s)
	var key := InputEventKey.new()
	key.physical_keycode = KEY_H
	key.pressed = true
	Input.parse_input_event(key)
	_mark("moon_key", {"still_called": moon.shows == LunaCall.Shows.CALL})
	return {}
