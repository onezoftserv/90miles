extends "res://tests/manual/coop_full_run.gd"
## sin-apretar between two computers: a host and a client as two programs (tools/net/coop_full_run.sh with
## COOP_SCENE=one_press_coop COOP_PARTY=2), both with "Un toque en vez de mantener la tecla" on and a
## gamepad's own events, never an intent written by hand. Each player in turn drags the other, carries a
## heavy find, works the raft and lands a fish with single presses; then the line between them stops for a
## few seconds in the middle of a hold, and once for good (--relay-pid=N, the relay COOP_LINK starts), and
## the client comes back through the lost-connection screen. Checks what both peers see. --only=land or
## --only=sea plays half of it, --only=lost what happens on land as the line stops. Manual, never CI.

const STICK_X: JoyAxis = JOY_AXIS_LEFT_X
const STICK_Y: JoyAxis = JOY_AXIS_LEFT_Y
const PRESS_FRAMES: int = 4
const WALK_S: float = 1.6
const SHORT_STOP_S: float = 5.0
const OPEN_GROUND: Array[DataEnums.Terrain] = [DataEnums.Terrain.BEACH, DataEnums.Terrain.DUNE, DataEnums.Terrain.SCRUB]
const HEAVY_ITEM: StringName = &"wreck_motor"
const FISH_SEA_S: float = 170.0

var relay_pid: int = 0
var only: String = ""
var _button_down: bool = false


func _ready() -> void:
	for arg: String in OS.get_cmdline_user_args():
		if arg.begins_with("--relay-pid="):
			relay_pid = int(arg.trim_prefix("--relay-pid="))
		elif arg.begins_with("--only="):
			only = arg.trim_prefix("--only=")
	super()
	# Read when a run starts, as from the settings file: the shell is up, so say it once more.
	shell.settings.one_press = true
	shell.settings.toggles_pace = true
	shell.apply_comfort()


# --- the gamepad --------------------------------------------------------------------------------

func _button(down: bool) -> void:
	if down == _button_down:
		return
	_button_down = down
	var event := InputEventJoypadButton.new()
	event.button_index = JOY_BUTTON_A
	event.pressed = down
	event.pressure = 1.0 if down else 0.0
	Input.parse_input_event(event)


func _stick(direction: Vector2) -> void:
	for axis: JoyAxis in [STICK_X, STICK_Y]:
		var event := InputEventJoypadMotion.new()
		event.axis = axis
		event.axis_value = direction.x if axis == STICK_X else direction.y
		Input.parse_input_event(event)


## The base run writes intents; here the same wishes go through the gamepad.
func _intent(direction: Vector2 = Vector2.ZERO, interact: bool = false) -> void:
	_quiet_input()
	_stick(direction)
	_button(interact)


## Here the player's own input stays on.
func _quiet_input() -> void:
	var player := _body(_me())
	if player != null:
		player.player_input.enabled = true


func _tap() -> void:
	_button(true)
	for frame: int in PRESS_FRAMES:
		await get_tree().physics_frame
	_button(false)
	for frame: int in PRESS_FRAMES:
		await get_tree().physics_frame


## The base run presses and lets go over and over until the work is done. One press stays on by itself, so
## here a press comes only when none is on, and a press still on at the end is let go of.
func _press_until(ready: Callable, timeout_s: float, _press_s: float = 2.5) -> bool:
	_pressing = true
	_quiet_input()
	var limit: Vector2 = _limit(timeout_s)
	while _pressing and not _is_past(limit) and not ready.call():
		if not _body(_me()).player_input.keeps_press():
			await _tap()
		await _seconds(0.5)
	if _body(_me()) != null and _body(_me()).player_input.keeps_press():
		await _tap()
	_pressing = false
	return ready.call()


# What this peer's own player holds, and what its prompt says.
func _hold_state() -> Dictionary:
	var player := _body(_me())
	if player == null:
		return {"body": false}
	return {
		"body": true,
		"keeps": player.player_input.keeps_press(),
		"held": player.intent.interact_held,
		"downed": player.downed,
		"prompt": " / ".join(shell.hud.prompt.lines()) if shell.hud != null else "",
		"on": String(shell.hud.prompt.target.get_parent().name) if shell.hud != null and is_instance_valid(shell.hud.prompt.target) else "",
		"x": player.global_position.x, "y": player.global_position.y,
	}


# --- what either player does --------------------------------------------------------------------

## One act by the player of program `which` (0: the host's own).
func _by(which: int, act: String, data: Dictionary = {}, timeout_s: float = 60.0) -> Dictionary:
	if which == 0:
		return await _act(act, data)
	return await _ask(which, act, data, timeout_s)


func _run_task(serial: int, task: Dictionary) -> void:
	var act: String = str(task.get("act", ""))
	if not act in ["tap", "walk", "look", "quiet_sea", "fish", "cast", "comeback"]:
		await super(serial, task)
		return
	_flag("done_%d_%d" % [slot, serial], await _act(act, task))
	_busy = false


func _act(act: String, data: Dictionary) -> Dictionary:
	_quiet_input()
	match act:
		"tap":
			await _tap()
			await _seconds(float(data.get("after_s", 0.6)))
		"walk":
			_stick(Vector2(float(data.x), float(data.y)))
			await _seconds(float(data.get("s", WALK_S)))
			_stick(Vector2.ZERO)
			await _seconds(0.4)
		"quiet_sea":
			var crossing := _my_crossing()
			if crossing != null:
				crossing.plan = CrossingPlan.create(FISH_SEA_S)
		"cast", "fish":
			return await _fish(act == "cast")
		"comeback":
			return await _come_back()
	return _hold_state()


func _my_crossing() -> Crossing:
	for node: Node in shell.crossings:
		var each := node as Crossing
		if is_instance_valid(each) and each.peers().has(_me()):
			return each
	return null


## Casts the stern line, or fights the fish on it, with single presses: one to reel, one to ease as it
## runs, as this peer sees it. Answers when the line changes hands or state for good.
func _fish(casting: bool) -> Dictionary:
	var crossing := _my_crossing()
	if crossing == null:
		return {"why": "no crossing here"}
	var troll: CrossingTroll = crossing.troll
	if casting:
		await _tap()
		var out := func() -> bool: return troll.state != CrossingTroll.State.IN
		var ok: bool = await _wait_for("the line out here", out, 8.0, true)
		await _seconds(0.5)
		var after: Dictionary = _hold_state()
		after["ok"] = ok
		return after
	var fish_on := func() -> bool: return troll.state == CrossingTroll.State.BITE
	if not await _wait_for("the bite here", fish_on, 10.0, true):
		return {"ok": false, "why": "no bite seen", "state": troll.state}
	var presses: int = 0
	var limit: Vector2 = _limit(30.0)
	var over := func() -> bool: return troll.state in [CrossingTroll.State.OUT, CrossingTroll.State.IN, CrossingTroll.State.NONE]
	var held_as_seen: bool = true
	var seen := PackedStringArray()
	while not _is_past(limit) and not over.call():
		var wanted: bool = not troll.running
		if _body(_me()).player_input.keeps_press() != wanted:
			seen.append("%.2f %s %.2f %s" % [crossing.elapsed_s, "ease" if troll.running else "reel", troll.progress, CrossingTroll.State.keys()[troll.state]])
			await _tap()
			presses += 1
			held_as_seen = held_as_seen and (over.call() or _body(_me()).player_input.keeps_press() == wanted)
		await get_tree().physics_frame
	await _seconds(0.6)
	var after: Dictionary = _hold_state()
	after["ok"] = troll.outcome == CrossingTroll.Outcome.LANDED
	after["outcome"] = CrossingTroll.Outcome.keys()[troll.outcome]
	after["presses"] = presses
	after["as_seen"] = held_as_seen
	after["seen"] = "; ".join(seen)
	return after


## Client: the lost-connection screen comes up, and one press of A goes back into the run.
func _come_back() -> Dictionary:
	var old: int = _me()
	var lost := func() -> bool: return shell.host_lost_screen != null and is_instance_valid(shell.host_lost_screen)
	var at_ms: int = Time.get_ticks_msec()
	if not await _wait_for("the lost-connection screen", lost, 60.0, true):
		return {"ok": false, "why": "no screen", "flow": shell.flow}
	var after_s: float = (Time.get_ticks_msec() - at_ms) / 1000.0
	_flag("client_lost", {"after_s": after_s})
	session = null
	if await _wait_flag("line_is_back", 60.0) == null:
		return {"ok": false, "why": "the line never came back"}
	await get_tree().create_timer(0.5).timeout
	var focus: Control = get_viewport().gui_get_focus_owner()
	var on: String = (focus as Button).text if focus is Button else str(focus)
	await _tap()
	if not await _wait_run(60.0):
		return {"ok": false, "why": "not back", "focus": on, "flow": shell.flow}
	_quiet_input()
	_flag("peer_%d" % slot, {"peer": _me()})
	await _seconds(1.5)
	var after: Dictionary = _hold_state()
	after["ok"] = _me() != old
	after["lost_after_s"] = after_s
	after["focus"] = on
	return after


# --- the host's checks --------------------------------------------------------------------------

func _name_of(which: int) -> String:
	return "the host" if which == 0 else "the client"


func _peer(which: int) -> int:
	return _me() if which == 0 else _peer_of(which)


func _host() -> void:
	shell.port = port
	shell.start_host()
	session = shell.session
	session.clock = _clock_s
	if not await _wait_for("2 players in the lobby", func() -> bool: return session.roster.size() >= 2, 120.0):
		return
	await _seconds(1.0)
	_check("begin_run", session.begin_run())
	if not await _wait_run(20.0) or not await _wait_for("the client's body", func() -> bool: return _body(_peer_of(1)) != null, 30.0):
		return
	_quiet_input()
	WeatherManager.sky.weather.rolls_enabled = false
	_keep_up = true
	_keep_meters_up()
	await _seconds(2.0)
	for creature: Creature in _creatures():
		creature.queue_free()
	_hooked("no creatures")
	if only == "lost":
		await _lost_on_land()
	elif only != "sea":
		await _on_land()
	if only == "land" or only == "lost":
		_flag("finished", {"summary": false})
		return
	if not await _host_build(1):
		return
	if not await _host_launch(1, _live_peers(), 0):
		return
	await _at_sea()
	_flag("finished", {"summary": false})


func _on_land() -> void:
	for which: int in [1, 0]:
		await _drag(which)
	for which: int in [1, 0]:
		await _carry(which)
	for which: int in [1, 0]:
		await _work(which)
	if relay_pid > 0:
		await _lost_on_land()


func _lost_on_land() -> void:
	await _short_stop()
	await _lost_while_dragging()
	await _lost_while_dragged()


# The ground with the most room to walk both ways, near the raft's site.
func _open_ground() -> Vector2:
	var terrain := _body(_me()).terrain
	var from: Vector2i = _body(_me()).cell()
	for reach: int in range(0, 24):
		for dy: int in range(-reach, reach + 1):
			for dx: int in range(-reach, reach + 1):
				if maxi(absi(dx), absi(dy)) != reach:
					continue
				var cell := from + Vector2i(dx, dy)
				var open: bool = true
				for step: int in range(-7, 8):
					for row: int in [-1, 0, 1]:
						open = open and terrain.terrain_at(cell + Vector2i(step, row)) in OPEN_GROUND
				var at: Vector2 = Vector2(cell) * TILE + Vector2.ONE * TILE * 0.5
				# Where a drag begins, and where it ends to the west of there: a find beside the downed
				# player would be the nearer press.
				if open and _free_of_things(at) and _free_of_things(at + Vector2.LEFT * TILE * 3.5):
					return at
	return Vector2.INF


func _free_of_things(at: Vector2) -> bool:
	for node: Node in get_tree().get_nodes_in_group(Interactable.GROUP):
		var thing := node as Interactable
		if thing != null and thing.enabled and thing.global_position.distance_to(at) < TILE * 3.0:
			return false
	return true


func _place(which: int, at: Vector2) -> void:
	_body(_peer(which)).global_position = at


func _down(which: int) -> void:
	_let_down = true
	_body(_peer(which)).meters.add(DataEnums.Meter.HEALTH, -1000.0)


func _stand(which: int) -> void:
	var player := _body(_peer(which))
	player.meters.revive()
	player.set_downed(false)
	player.meters.health = 80.0
	_let_down = false


func _drag(which: int) -> void:
	var other: int = 1 - which
	var who: String = "%s drags" % _name_of(which)
	var at: Vector2 = _open_ground()
	if not _check("%s: open ground here" % who, at != Vector2.INF):
		return
	_place(other, at)
	_place(which, at + Vector2(TILE * 0.7, 0.0))
	await _seconds(0.5)
	_down(other)
	await _seconds(1.0)
	var down := _body(_peer(other))
	var up := _body(_peer(which))
	var was: Vector2 = down.global_position
	var after: Dictionary = await _by(which, "tap")
	_check("%s: one press takes hold" % who, down.drag_handle.dragger == up and bool(after.get("keeps", false)), str(after))
	after = await _by(which, "walk", {"x": -1.0, "y": 0.0, "s": WALK_S})
	var moved: float = down.global_position.distance_to(was) / TILE
	_check("%s: the other comes along with the button up" % who, down.drag_handle.dragger == up and moved > 1.0, "%.1f tiles, %s" % [moved, after])
	await _seconds(2.0)
	_check("%s: and stays held standing still" % who, down.drag_handle.dragger == up)
	after = await _by(which, "tap")
	_check("%s: the next press lets go" % who, down.drag_handle.dragger == null and not bool(after.get("keeps", true)), str(after))
	was = down.global_position
	after = await _by(which, "walk", {"x": 1.0, "y": 0.0, "s": 1.0})
	_check("%s: and the other stays there" % who, down.global_position.distance_to(was) < 1.0, str(after))
	# Standing the other up in the middle of a drag ends the press.
	_place(which, down.global_position + Vector2(TILE * 0.7, 0.0))
	await _seconds(0.5)
	after = await _by(which, "tap")
	_check("%s: takes hold again" % who, down.drag_handle.dragger == up, str(after))
	_stand(other)
	await _seconds(1.0)
	after = await _by(which, "look")
	_check("%s: the press ends when the other stands" % who, not bool(after.get("keeps", true)) and not up.intent.interact_held, str(after))


func _carry(which: int) -> void:
	var who: String = "%s carries" % _name_of(which)
	var keeper := HeavyLoads.of(session)
	var at: Vector2 = _open_ground()
	if not _check("%s: open ground and a keeper" % who, at != Vector2.INF and keeper != null):
		return
	var find: HeavyLoad = keeper.lay(HEAVY_ITEM, at)
	if not _check("%s: a motor to carry" % who, find != null):
		return
	_place(1 - which, at + Vector2(0.0, TILE * 5.0))
	_place(which, at + Vector2(TILE * 0.7, 0.0))
	await _seconds(0.8)
	var up := _body(_peer(which))
	var after: Dictionary = await _by(which, "tap", {"after_s": 1.2})
	_check("%s: one press lifts it" % who, keeper.carries(find, up) and bool(after.get("keeps", false)), str(after))
	after = await _by(which, "walk", {"x": -1.0, "y": 0.0, "s": WALK_S})
	_check("%s: it comes along with the button up" % who, keeper.carries(find, up) and find.global_position.distance_to(at) > TILE * 0.5, "%.1f tiles, %s" % [find.global_position.distance_to(at) / TILE, after])
	after = await _by(which, "tap")
	_check("%s: the next press sets it down" % who, not keeper.carries(find, up) and not bool(after.get("keeps", true)), str(after))
	keeper.consume(find)
	await _seconds(0.5)


# The raft's first stage by one press, with the button up; then the next press stops it.
func _work(which: int) -> void:
	var who: String = "%s builds" % _name_of(which)
	var site := _site()
	if not _check("%s: a site" % who, site != null):
		return
	var player := _body(_peer(which))
	for id: StringName in site.missing_items():
		player.inventory.add(id, site.missing_items()[id])
	for tag: int in site.missing_tags():
		player.inventory.add(_item_with_tag(tag), site.missing_tags()[tag])
	_place(1 - which, site.global_position + Vector2(0.0, TILE * 5.0))
	_place(which, site.global_position + Vector2(TILE * 0.6, 0.0))
	await _seconds(0.8)
	var before: float = site.progress()
	var after: Dictionary = await _by(which, "tap", {"after_s": 2.0})
	var half: float = site.progress()
	_check("%s: one press works on" % who, half > before and bool(after.get("keeps", false)), "%.3f to %.3f, %s" % [before, half, after])
	after = await _by(which, "tap")
	var stopped: float = site.progress()
	await _seconds(1.5)
	_check("%s: the next press stops" % who, is_equal_approx(site.progress(), stopped) and not bool(after.get("keeps", true)), "%.3f to %.3f, %s" % [stopped, site.progress(), after])


# --- the line between them stops -----------------------------------------------------------------

func _line(stopped: bool) -> void:
	OS.execute("kill", ["-STOP" if stopped else "-CONT", str(relay_pid)])
	_hooked("the line between them %s" % ("stops" if stopped else "is back"))


# A few seconds with nothing either way, while the client drags the host by one press.
func _short_stop() -> void:
	var at: Vector2 = _open_ground()
	_place(0, at)
	_place(1, at + Vector2(TILE * 0.7, 0.0))
	await _seconds(0.5)
	_down(0)
	await _seconds(1.0)
	var mine := _body(_me())
	var theirs := _body(_peer_of(1))
	var after: Dictionary = await _by(1, "tap")
	_check("a short stop: the client has hold of the host", mine.drag_handle.dragger == theirs, str(after))
	_line(true)
	await _seconds(SHORT_STOP_S)
	_note("in the stop: dragger %s, silent %s" % [mine.drag_handle.dragger, session.is_silent(_peer_of(1))])
	_line(false)
	await _seconds(2.0)
	after = await _by(1, "look")
	_check("a short stop: both agree on who holds whom after it", (mine.drag_handle.dragger == theirs) == bool(after.get("keeps", false)), "dragger %s, %s" % [mine.drag_handle.dragger, after])
	var was: Vector2 = mine.global_position
	after = await _by(1, "walk", {"x": -1.0, "y": 0.0, "s": WALK_S})
	_check("a short stop: the drag goes on", mine.global_position.distance_to(was) > TILE, "%.1f tiles, %s" % [mine.global_position.distance_to(was) / TILE, after])
	after = await _by(1, "tap")
	_check("a short stop: and the next press lets go", mine.drag_handle.dragger == null and not bool(after.get("keeps", true)), str(after))
	_stand(0)
	await _seconds(0.5)


# The line goes for good while the client drags the host; the client comes back by the screen's button.
func _lost_while_dragging() -> void:
	var at: Vector2 = _open_ground()
	_place(0, at)
	_place(1, at + Vector2(TILE * 0.7, 0.0))
	await _seconds(0.5)
	_down(0)
	await _seconds(1.0)
	var mine := _body(_me())
	var old: int = _peer_of(1)
	var after: Dictionary = await _by(1, "tap")
	_check("a lost line: the client has hold of the host", mine.drag_handle.dragger == _body(old), str(after))
	await _lose_and_return("a lost line", old)
	_check("a lost line: nobody holds the host", mine.drag_handle.dragger == null, str(mine.drag_handle.dragger))
	_stand(0)
	await _seconds(0.5)
	# The first press after it is a press like any other.
	await _drag(1)


# The line goes for good while the host drags the client: the drag goes on, and the client comes back to it.
func _lost_while_dragged() -> void:
	var at: Vector2 = _open_ground()
	_place(1, at)
	_place(0, at + Vector2(TILE * 0.7, 0.0))
	await _seconds(0.5)
	_down(1)
	await _seconds(1.0)
	var old: int = _peer_of(1)
	var mine := _body(_me())
	var after: Dictionary = await _by(0, "tap")
	_check("lost while dragged: the host has hold of the client", _body(old).drag_handle.dragger == mine, str(after))
	await _lose_and_return("lost while dragged", old)
	var theirs := _body(_peer_of(1))
	var state: Dictionary = _hold_state()
	_check("lost while dragged: the press and the hold agree", (theirs.drag_handle.dragger == mine) == bool(state.keeps), "dragger %s, %s" % [theirs.drag_handle.dragger, state])
	if bool(state.keeps):
		after = await _by(0, "tap")
		_check("lost while dragged: and the next press lets go", theirs.drag_handle.dragger == null and not bool(after.keeps), str(after))
	_stand(1)
	await _seconds(0.5)
	await _drag(0)


func _lose_and_return(what: String, old: int) -> Dictionary:
	_ask_serial += 1
	var serial: int = _ask_serial
	_flag("ask_1_%d" % serial, {"act": "comeback", "serial": serial})
	await _seconds(0.5)
	_line(true)
	var at_ms: int = Time.get_ticks_msec()
	var ok: bool = await _wait_for("the host notices", func() -> bool: return session.is_dropped(old), 60.0, true)
	_check("%s: the host gives the client up" % what, ok, "after %.1f s" % ((Time.get_ticks_msec() - at_ms) / 1000.0))
	if _body(old) != null:
		_check("%s: and its press with it" % what, not is_instance_valid(_body(old).interaction_hold.target) or not _body(old).interaction_hold.completed, str(_body(old).interaction_hold.target))
	await _wait_flag("client_lost", 60.0)
	_line(false)
	_flag("line_is_back")
	var answer: Variant = await _wait_flag("done_1_%d" % serial, 90.0)
	var after: Dictionary = answer if answer is Dictionary else {}
	_check("%s: one press of A on the screen brings the client back" % what, bool(after.get("ok", false)), str(after))
	_check("%s: with no press left on" % what, not bool(after.get("keeps", true)) and not bool(after.get("held", true)), str(after))
	return after


# --- the stern line ------------------------------------------------------------------------------

func _at_sea() -> void:
	if not await _wait_for("the crossing", func() -> bool: return not shell.crossings.is_empty(), 20.0):
		return
	var crossing := shell.crossings[0] as Crossing
	for which: int in [0, 1]:
		await _by(which, "quiet_sea")
	crossing.troll.bites.clear()
	_hooked("a quiet %d s sea, bites when told" % int(FISH_SEA_S))
	await _seconds(2.0)
	for which: int in [0, 1]:
		var rod: int = _body(_peer(which)).inventory.add(_line_item(), 1)
		_check("%s has a line" % _name_of(which), rod == 1 or _body(_peer(which)).inventory.capability_slot(CrossingTroll.LINE_CAPABILITY) >= 0)
	for which: int in [1, 0]:
		await _land_one(crossing, which)
	if relay_pid > 0:
		await _lose_at_sea(crossing)


func _line_item() -> StringName:
	for id: StringName in GameState.content.list_ids(&"items"):
		var item := GameState.content.get_entry(&"items", id) as ItemData
		if item.capabilities.has(CrossingTroll.LINE_CAPABILITY):
			return id
	return &""


func _to_the_stern(crossing: Crossing, which: int) -> void:
	_place(1 - which, crossing.deck_center() + Vector2(0.0, -TILE))
	_place(which, crossing.troll.point.global_position)


func _bite(crossing: Crossing) -> void:
	crossing.troll.bites.assign([crossing.elapsed_s + 0.5])


func _land_one(crossing: Crossing, which: int) -> void:
	var who: String = "%s fishes" % _name_of(which)
	var troll: CrossingTroll = crossing.troll
	_to_the_stern(crossing, which)
	await _seconds(1.0)
	if troll.state == CrossingTroll.State.IN:
		var cast: Dictionary = await _by(which, "cast")
		_check("%s: one press casts" % who, troll.state == CrossingTroll.State.OUT and not bool(cast.get("keeps", true)), str(cast))
	var before: int = _body(_peer(which)).inventory.count_id(troll.tuning.landed_item)
	if which == 0:
		_bite(crossing)
	else:
		get_tree().create_timer(1.0).timeout.connect(_bite.bind(crossing))
	var after: Dictionary = await _by(which, "fish")
	_check("%s: landed with single presses" % who, bool(after.get("ok", false)), str(after))
	_check("%s: the fish is in hand" % who, _body(_peer(which)).inventory.count_id(troll.tuning.landed_item) > before, str(_body(_peer(which)).inventory.to_net()))
	_check("%s: no press left on" % who, not bool(after.get("keeps", true)), str(after))


# The line goes for good while the client reels.
func _lose_at_sea(crossing: Crossing) -> void:
	var troll: CrossingTroll = crossing.troll
	_to_the_stern(crossing, 1)
	await _seconds(0.8)
	if troll.state == CrossingTroll.State.IN:
		await _by(1, "cast")
	troll.bites.assign([crossing.elapsed_s + 0.1])
	await _seconds(1.0)
	var old: int = _peer_of(1)
	var after: Dictionary = await _by(1, "tap", {"after_s": 0.4})
	_check("lost at sea: the client reels", troll.state == CrossingTroll.State.FIGHT and troll.reeler == old, "%s, reeler %d, %s" % [CrossingTroll.State.keys()[troll.state], troll.reeler, after])
	await _lose_and_return("lost at sea", old)
	_check("lost at sea: nobody reels", troll.reeler == 0, str(troll.reeler))
	_note("the line after it: %s, %s" % [CrossingTroll.State.keys()[troll.state], CrossingTroll.Outcome.keys()[troll.outcome]])
	await _by(1, "quiet_sea")
	if _my_crossing() == crossing and crossing.peers().has(_peer_of(1)):
		await _land_one(crossing, 1)
