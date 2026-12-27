class_name CornerSounds
extends Node
## los-rincones: one per peer, under the run's HUD beside CompanySounds. Each frame it reads the small things this
## peer already holds and plays what they do, from where they are:
## - A cup more in a still or a rain catcher, a fish trap with its catch, the patrol plane's box as it lands; and,
##   lo-callado, the catch dry on its rack, a sunken yacht opened, and what a set piece's place does as a choice is
##   taken there (ChoiceData.outcome_sound_id).
## - Somebody at the top of a lookout; the patrol's crew while they swim, now and then.
## - This peer's own player putting on and taking off what they wear.
## - The name of the next act, as the HUD shows it; and, lo-callado, the arrow post turned to another island, and
##   the old raft taken apart for the new one once the party has landed.
## The first sight of anything makes no sound, and whoever goes on with a kept run lands again in silence. Its dice
## (the pause between two splashes) are its own. It writes nothing to the session, adds no synced property and draws
## none of the game's random numbers, so it never changes the simulation, and it is the same solo and offline.

## lo-callado: the session's island keeper. By name, as RumboWords has it: its script preloads the island's scene.
const TRAVEL_NAME: StringName = &"Travel"
## And the site of its raft (SandbarIsland.RAFT_SITE_NAME), for the same reason.
const RAFT_SITE: NodePath = ^"RaftSite"

var session: CoopSession = null
## The peer whose player this is.
var local_peer: int = CoopSession.HOST_ID
var tuning: CornerSoundTuning = null
## Plays what this notices, around this peer's player.
var out := CueOut.new()
## The HUD's miles, or null (a test, a peer with no HUD).
var miles: JourneyRow = null

var _dice := RandomNumberGenerator.new()
# By node: the cups it held, or whether the trap was full or the rack's catch dry, as last seen.
var _cups: Dictionary[int, int] = {}
var _full: Dictionary[int, bool] = {}
var _dry: Dictionary[int, bool] = {}
var _lookouts: Dictionary[int, bool] = {}
# The plane's box in the air, and seconds to the next splash (below 0: nobody swims).
var _box_falls: bool = false
var _splash_s: float = -1.0
var _body: PlayerBody = null
var _worn: Dictionary[StringName, bool] = {}
# Seconds this body has been followed.
var _dressed_s: float = 0.0
var _act_shown: bool = false
# lo-callado: seconds until the old raft is heard coming apart (below 0: it is not), and seconds listened so far.
var _salvage_s: float = -1.0
var _now_s: float = 0.0
var _bound: bool = false


func _init() -> void:
	name = "CornerSounds"
	_dice.randomize()


func _process(delta: float) -> void:
	step(EarClock.s(delta))


## Follows `run_session` from now on as `peer_id`'s player, with that peer's row of miles if it has one.
func bind(run_session: CoopSession, peer_id: int, hud_miles: JourneyRow = null) -> void:
	session = run_session
	local_peer = peer_id
	miles = hud_miles
	if tuning == null:
		tuning = CornerSoundTuning.standard()
	out.bind(run_session, peer_id)
	session.raft_salvaged.connect(_on_raft_salvaged)
	session.child_entered_tree.connect(_follow)
	for node: Node in session.get_children():
		_follow(node)
	_bound = true
	step(0.0)


## One frame of reading, `delta` seconds after the last.
func step(delta: float) -> void:
	if not _bound or not is_instance_valid(session):
		return
	_now_s += delta
	_step_works()
	_step_lookouts()
	_step_box()
	_step_swim(delta)
	_step_worn(delta)
	_step_act()
	_step_salvage(delta)


# --- what works by itself -------------------------------------------------------------------------

func _step_works() -> void:
	var here: Dictionary[int, bool] = {}
	for node: Node in session.entities.get_children():
		if node.is_queued_for_deletion():
			continue
		var key: int = node.get_instance_id()
		if node is SolarStill or node is RainCatcher:
			here[key] = true
			var cups: int = (node as SolarStill).cups if node is SolarStill else (node as RainCatcher).cups
			if cups > _cups.get(key, cups):
				out.place(tuning.cup_id, (node as Node2D).global_position)
			_cups[key] = cups
		elif node is Nasa:
			here[key] = true
			var full: bool = (node as Nasa).state == Nasa.State.FULL
			if full and not _full.get(key, full):
				out.place(tuning.trap_id, (node as Node2D).global_position)
			_full[key] = full
		elif node is Tendedero:
			here[key] = true
			var dry: bool = (node as Tendedero).dried
			if dry and not _dry.get(key, dry):
				out.place(tuning.rack_id, (node as Node2D).global_position)
			_dry[key] = dry
	for marks: Dictionary in [_cups, _full, _dry]:
		for key: int in marks.keys():
			if not here.has(key):
				marks.erase(key)


func _step_box() -> void:
	var keeper := session.get_node_or_null(NodePath(AvionetaKeeper.NAME)) as AvionetaKeeper
	var falls: bool = keeper != null and keeper.view != null and keeper.view.box_height() >= 0.0
	if _box_falls and not falls and keeper != null and keeper.flight != null:
		out.place(tuning.box_id, session.to_global(keeper.flight.point))
	_box_falls = falls


# lo-callado: what stands in the session and tells every peer of a moment that nothing it holds would show later.
func _follow(node: Node) -> void:
	if node is SetPieceSite:
		_listen(node, &"outcome_seen", _on_outcome.bind(node))
	elif node is SunkenVaults:
		_listen(node, &"vault_opened", _on_vault_opened.bind(node))
	elif node.name == TRAVEL_NAME:
		_listen(node, &"heading_changed", _on_heading_changed)


func _listen(node: Node, signal_name: StringName, heard: Callable) -> void:
	if node.has_signal(signal_name) and not node.is_connected(signal_name, heard):
		node.connect(signal_name, heard)


func _on_outcome(picked: ChoiceData, site: SetPieceSite) -> void:
	out.place(picked.outcome_sound_id, site.global_position)


func _on_vault_opened(poi_id: StringName, _left: int, vaults: SunkenVaults) -> void:
	out.place(tuning.vault_id, vaults.to_global(vaults.spot(vaults.ids.find(poi_id))))


# --- people ---------------------------------------------------------------------------------------

func _step_lookouts() -> void:
	if not is_inside_tree():
		return
	for node: Node in get_tree().get_nodes_in_group(Lookout.LOOKOUT_GROUP):
		var lookout := node as Lookout
		if lookout == null or _lookouts.has(lookout.get_instance_id()) or CoopSession.of(lookout) != session:
			continue
		_lookouts[lookout.get_instance_id()] = true
		lookout.looked_out.connect(_on_looked_out)


func _on_looked_out(by_peer: int, _found: PackedStringArray) -> void:
	var body: PlayerBody = session.body(by_peer) if is_instance_valid(session) else null
	if is_instance_valid(body):
		out.place(tuning.look_id, body.global_position)


func _step_swim(delta: float) -> void:
	var swim: Chapuzon = Chapuzon.of(session)
	if swim == null or not swim.crew_in_water():
		_splash_s = -1.0
		return
	if _splash_s < 0.0:
		_splash_s = _dice.randf() * tuning.swim_gap_s.x
	_splash_s = maxf(_splash_s - delta, 0.0)
	if _splash_s > 0.0:
		return
	_splash_s = _dice.randf_range(tuning.swim_gap_s.x, tuning.swim_gap_s.y)
	out.place(tuning.swim_id, session.to_global(swim.anchor_px))


func _step_worn(delta: float) -> void:
	var body: PlayerBody = session.body(local_peer)
	if not is_instance_valid(body) or body.inventory == null:
		_body = null
		return
	# A kept bag, and a joiner's, comes a moment after the body: what is in it was worn already.
	_dressed_s = _dressed_s + delta if body == _body else 0.0
	var worn: Dictionary[StringName, bool] = {}
	var held: Dictionary[StringName, bool] = {}
	for slot: InventorySlot in body.inventory.slots:
		if slot.is_empty():
			continue
		held[slot.item_id] = true
		if slot.worn:
			worn[slot.item_id] = true
	if _dressed_s > tuning.settle_s:
		# One sound for a hat that takes another's place; what is worn no more because it is gone (the wind, a
		# tumble, a gift) is told by whoever took it.
		if worn.keys().any(func(id: StringName) -> bool: return not _worn.has(id)):
			out.play(tuning.wear_id)
		elif _worn.keys().any(func(id: StringName) -> bool: return not worn.has(id) and held.has(id)):
			out.play(tuning.wear_id, tuning.wear_off_db, 0.0, tuning.wear_off_pitch)
	_body = body
	_worn = worn


# --- the journey ----------------------------------------------------------------------------------

func _step_act() -> void:
	# A note may cover the row while the name is up: it comes back, and is not news twice.
	# que-la-musica-respire: under the screen of a landing nobody reads it yet, and the landing's own tune plays.
	if not is_instance_valid(miles) or not miles.announcing():
		_act_shown = false
	elif not _act_shown and miles.is_visible_in_tree() and not ScreenFade.hides(self):
		_act_shown = true
		out.play(tuning.act_id)


# A joiner told of the heading (turned by nobody) hears nothing: it was turned before they came.
func _on_heading_changed(_index: int, _island_id: StringName, by_peer: int) -> void:
	if by_peer == 0 or not is_instance_valid(session):
		return
	var post := session.get_node_or_null(NodePath(RumboPost.NODE_NAME)) as RumboPost
	var ear: Variant = EarSpot.at(session, local_peer)
	var heard: Variant = out.hearing.placement(post.global_position, ear as Vector2) if post != null and ear != null else null
	if heard != null:
		out.play(tuning.arrow_id, maxf((heard as Vector2).x, tuning.arrow_far_db), (heard as Vector2).y)
	else:
		out.play(tuning.arrow_id, tuning.arrow_far_db)


# The island is still being laid, under the screen of the arrival. A kept run is landed again as it is gone on with
# (IslandTravel.land_again), in its first moment: that raft came apart the first time.
func _on_raft_salvaged() -> void:
	if _now_s > tuning.settle_s:
		_salvage_s = tuning.salvage_after_s


func _step_salvage(delta: float) -> void:
	if _salvage_s < 0.0:
		return
	var fade: ScreenFade = ScreenFade.over(self)
	if fade != null and fade.is_busy():
		return
	_salvage_s -= delta
	if _salvage_s > 0.0:
		return
	_salvage_s = -1.0
	var site := session.get_node_or_null(RAFT_SITE) as Node2D
	if site != null:
		out.place(tuning.salvage_id, site.global_position)
