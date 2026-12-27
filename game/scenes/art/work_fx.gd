class_name WorkFx
extends Node2D
## work-wobble: work visibly lands. One per peer, in the world under the day's tint, freed with it.
## Each frame it reads what this peer already holds:
## - every player's hold on a timed interactable (InteractionHold, which runs where the world is
##   authoritative: solo and on the host, for every player);
## - this peer's own timed hold as its prompt times it (InteractPrompt.held_target), so a client sees
##   its own work land without waiting for anything;
## - every build site and raft job whose shared, synced progress is rising, whoever works it.
## While one of them is being worked it lands a tick every `tick_every_s`: the worked thing's
## sprites shift a pixel and settle, two or three chips in the material's colour fly off, and the
## material's tick sound plays from its side, quieter with distance. The material is the row of
## WorkFxTuning that lists the work's prompt id; work no row lists shows nothing.
## With "Reducir destellos" on (HurtCues.reduce_flashes) nothing wobbles and no chip flies; the tick
## is still heard. The camera never moves.
## It writes nothing to the session, its bodies, sites or interactables, adds no synced property or
## RPC and draws its random numbers from its own generator, so it never changes the simulation. The
## only things it moves are the Sprite2D and AnimatedSprite2D children of a structure's or a
## pick-up's `Look`, which it puts back.
## faena-ajena: a client also lands a teammate's timed hold (a harvest, a dig, a take-down) from the
## host's synced row on that player (PlayerBody.work_shown, PlayerNet.net_work): the thing worked is
## this peer's own interactable standing where the row says (within SHOWN_MATCH_PX), the material the
## row's prompt id. So every peer sees every player's work land.

## A tick of work landed at `at` (world pixels) in `material` (a WorkFxRow id).
signal ticked(at: Vector2, material: StringName)
## las-manos-en-la-obra: the same of a material with no sound: told apart, so nothing that answers to heard work
## (the work radio) answers to it.
signal ticked_silent(at: Vector2, material: StringName)

const TILE_PX: float = 16.0
const NODE_NAME: StringName = &"WorkFx"
const LOOK_NAME: StringName = &"Look"
## Over the structures it chips.
const CHIPS_Z: int = 5
const PROGRESS_EPSILON: float = 0.000001
## los-rincones: a job left for less than this goes on with its phrase where it was, and does not saw the first plank again.
const PHRASE_KEPT_S: float = 6.0
## el-rebote: a player this near a thing that is worked and that nobody holds counts as working it.
const WORKER_REACH_PX: float = 24.0
## faena-ajena: this peer's interactable within this distance of a shown hold's place is the thing
## worked (a pick-up or a structure stands on the same pixel on every peer).
const SHOWN_MATCH_PX: float = 4.0


class Wobble extends RefCounted:
	# Untyped: a sprite may be freed under a wobble.
	var sprites: Array = []
	# las-manos-en-la-obra: a thing that draws itself, moved on the renderer alone (DrawnShift).
	var drawn: Variant = null
	var homes: Array[Vector2] = []
	var age_s: float = 0.0
	var side: float = 1.0


var session: CoopSession = null
## The peer whose player this is.
var local_peer: int = CoopSession.HOST_ID
var tuning: WorkFxTuning = null
## Where the ticks' sounds go: the AudioManager service unless a test hands each peer its own.
var audio: Node = null
## This peer's interact prompt, or null (a test, a peer with no HUD).
var prompt: InteractPrompt = null
## Ticks landed since bind, for checks.
var tick_count: int = 0

var _rng := RandomNumberGenerator.new()
var _bound: bool = false
var _now_s: float = 0.0
# Seconds each thing has been worked without a break, by instance id.
var _worked_s: Dictionary[int, float] = {}
# los-rincones: the ticks landed on each thing in this job, and when the last one did, by instance id.
var _beats: Dictionary[int, int] = {}
var _beat_s: Dictionary[int, float] = {}
# Each build's progress when last seen and when it last rose, by instance id.
var _site_progress: Dictionary[int, float] = {}
var _site_rose_s: Dictionary[int, float] = {}
## las-manos-en-la-obra: what the ticks throw off the things worked.
var chips := WorkChips.new()
var lids := LidGive.new()
var _wobbles: Dictionary[int, Wobble] = {}
# el-rebote: who holds each worked thing this frame, by its instance id (holds only; a build's
# workers are the bodies whose hands are on it).
var _holders: Dictionary[int, PlayerBody] = {}
# las-manos-en-la-obra: what each body's shown work was found on, by the body's instance id: [the place, the
# thing's instance id]. Looked for again only when the place changes or the thing goes.
var _shown_on: Dictionary[int, Array] = {}


func _init() -> void:
	name = NODE_NAME
	z_index = CHIPS_Z
	add_to_group(&"art_view")
	add_child(chips)


func _process(delta: float) -> void:
	step(delta)


func _exit_tree() -> void:
	settle()


## Follows `run_session` from now on as `peer_id`'s player, with that peer's `hud_prompt` if any.
func bind(run_session: CoopSession, peer_id: int, hud_prompt: InteractPrompt = null) -> void:
	session = run_session
	local_peer = peer_id
	prompt = hud_prompt
	if tuning == null:
		tuning = load(WorkFxTuning.STANDARD_PATH) as WorkFxTuning
	_rng.randomize()
	_worked_s.clear()
	_beats.clear()
	_beat_s.clear()
	_site_progress.clear()
	_site_rose_s.clear()
	_shown_on.clear()
	_bound = true


## One frame: finds what is being worked, lands the ticks due and moves the wobbles and chips.
func step(delta: float) -> void:
	if not _bound or tuning == null or not is_instance_valid(session):
		return
	_now_s += delta
	var worked: Dictionary[int, Node2D] = {}
	var prompts: Dictionary[int, StringName] = {}
	_holders.clear()
	_read_holds(worked, prompts)
	_read_sites(worked, prompts)
	for key: int in _worked_s.keys():
		if not worked.has(key):
			_worked_s.erase(key)
	for key: int in worked:
		var before_s: float = _worked_s.get(key, 0.0)
		_worked_s[key] = before_s + delta
		if tuning.ticks_between(before_s, before_s + delta) > 0:
			_land(worked[key], prompts[key], _next_beat(key))
	_step_wobbles(delta)
	chips.step(delta, worked, tuning.chip_gravity_px_s2)
	lids.step(session)
	_show_meal()


## What is being worked on this peer now: the things, for checks.
func worked_now() -> Array[Node2D]:
	var things: Array[Node2D] = []
	for key: int in _worked_s:
		var thing: Object = instance_from_id(key)
		if is_instance_valid(thing) and thing is Node2D:
			things.append(thing as Node2D)
	return things


## Chips in the air or lying now.
func chip_count() -> int:
	return chips.chips.size()


## The colours of those chips.
func chip_colours() -> PackedColorArray:
	var colours: PackedColorArray = []
	for chip: WorkChips.Chip in chips.chips:
		colours.append(chip.colour)
	return colours


## Things wobbling now.
func wobble_count() -> int:
	return _wobbles.size()


## Puts every wobbling sprite back where it stood and drops the chips.
func settle() -> void:
	for key: int in _wobbles:
		_put_back(_wobbles[key])
	_wobbles.clear()
	chips.clear()


# las-manos-en-la-obra: what this peer's own player eats or drinks is in its hand while the use is held: the
# ring its selected slot shows (the hold runs in the HUD and is sent only when it is done).
func _show_meal() -> void:
	var own: PlayerBody = session.body(local_peer)
	if own == null or not is_instance_valid(prompt) or not prompt.owner is RunHud:
		return
	var strip: InventoryStrip = (prompt.owner as RunHud).strip
	var view: StripSlot = strip.slot_view(strip.selected) if is_instance_valid(strip) else null
	var look := own.get_node_or_null(NodePath(LOOK_NAME)) as PlayerLook
	if view == null or view.ring <= 0.0 or look == null:
		return
	if InputMap.has_action(InventoryStrip.GIVE_ACTION) and Input.is_action_pressed(InventoryStrip.GIVE_ACTION):
		return
	var item: ItemData = ItemUser.item_at(own, strip.selected)
	var plan := UsePlan.choose(own, strip.selected, session)
	if item == null or plan.target != null or plan.use_index < 0 or plan.use_index >= item.uses.size():
		return
	var action: ItemUseData.UseAction = item.uses[plan.use_index].action
	if action in [Mouthful.EAT, Mouthful.DRINK]:
		look.hands.mouthful.told(item, action, view.ring)


# --- what is worked --------------------------------------------------------------------------------

# Timed holds: every body's own (live where the world is authoritative) and this peer's prompt's.
func _read_holds(worked: Dictionary[int, Node2D], prompts: Dictionary[int, StringName]) -> void:
	for node: Node in session.players.get_children():
		var body := node as PlayerBody
		if body == null or body.is_queued_for_deletion() or body.interaction_hold == null:
			continue
		var hold: InteractionHold = body.interaction_hold
		if hold.completed or hold.progress_s <= 0.0 or not is_instance_valid(hold.target):
			# faena-ajena: on a client, a teammate's hold as the host sent it.
			# las-manos-en-la-obra: and a craft at the bench, everyone's own too (no prompt times it): the
			# crafter's where it runs, else the host's row.
			if body.crafter != null and body.crafter.recipe_at_bench() != null:
				_add_shown(body, BodyTask.BENCH, body.crafter.work_at(), worked, prompts)
			elif body.work_shown.active() and (session.peer_of(body) != local_peer or body.work_shown.prompt_id == BodyTask.BENCH):
				_add_shown(body, body.work_shown.prompt_id, body.work_shown.at, worked, prompts)
			continue
		_add_hold(hold.target, body, worked, prompts)
	var own: PlayerBody = session.body(local_peer)
	if is_instance_valid(prompt) and own != null:
		var held: Interactable = prompt.held_target()
		if held != null:
			_add_hold(held, own, worked, prompts)


func _add_hold(target: Interactable, by: PlayerBody, worked: Dictionary[int, Node2D], prompts: Dictionary[int, StringName]) -> void:
	if not target.enabled or target.is_queued_for_deletion() or target.hold_time_for(by) <= 0.0:
		return
	var prompt_id: StringName = target.prompt_id_for(by)
	if tuning.row_for(prompt_id) == null:
		return
	worked[target.get_instance_id()] = target
	prompts[target.get_instance_id()] = prompt_id
	_holders[target.get_instance_id()] = by


# faena-ajena: a teammate's hold the host sent: this peer's interactable nearest `at`, within SHOWN_MATCH_PX,
# in `prompt_id`'s material.
func _add_shown(by: PlayerBody, prompt_id: StringName, at: Vector2, worked: Dictionary[int, Node2D], prompts: Dictionary[int, StringName]) -> void:
	if tuning.row_for(prompt_id) == null or not is_inside_tree():
		return
	var thing: Interactable = _thing_at(by, at)
	if thing == null:
		return
	worked[thing.get_instance_id()] = thing
	prompts[thing.get_instance_id()] = prompt_id
	_holders[thing.get_instance_id()] = by


# The interactable `by`'s work is shown on, nearest `at`: the one found before while it stands there.
func _thing_at(by: PlayerBody, at: Vector2) -> Interactable:
	var known: Array = _shown_on.get(by.get_instance_id(), [])
	if not known.is_empty() and known[0] == at and is_instance_id_valid(known[1] as int):
		var same := instance_from_id(known[1] as int) as Interactable
		if same != null and not same.is_queued_for_deletion() and same.global_position.distance_to(at) <= SHOWN_MATCH_PX:
			return same
	var thing: Interactable = null
	var nearest: float = SHOWN_MATCH_PX
	for node: Node in get_tree().get_nodes_in_group(Interactable.GROUP):
		var candidate := node as Interactable
		if candidate == null or candidate.is_queued_for_deletion() or candidate.multiplayer != session.multiplayer:
			continue
		var distance: float = candidate.global_position.distance_to(at)
		if distance <= nearest:
			nearest = distance
			thing = candidate
	if thing != null:
		_shown_on[by.get_instance_id()] = [at, thing.get_instance_id()]
	return thing


# Builds and raft jobs of this peer's world whose shared progress rose a moment ago. A site's first
# sight only seeds, so a joiner sees no old work land; a synced client's copy is not seen until the
# host's first state has reached it (obra-vieja), so its spawn's progress is never the seed.
func _read_sites(worked: Dictionary[int, Node2D], prompts: Dictionary[int, StringName]) -> void:
	if not is_inside_tree():
		return
	var seen: Dictionary[int, bool] = {}
	for node: Node in get_tree().get_nodes_in_group(BuildSite.GROUP):
		var site := node as BuildSite
		if site == null or site.is_queued_for_deletion() or site.built or site.multiplayer != session.multiplayer:
			continue
		if not site.holds_state():
			continue
		var key: int = site.get_instance_id()
		seen[key] = true
		var progress: float = site.progress()
		if _site_progress.has(key) and progress > _site_progress[key] + PROGRESS_EPSILON:
			_site_rose_s[key] = _now_s
		_site_progress[key] = progress
		if not _site_rose_s.has(key) or _now_s - _site_rose_s[key] > tuning.site_linger_s:
			continue
		var prompt_id: StringName = site.interactable.prompt_id if is_instance_valid(site.interactable) else &""
		if tuning.row_for(prompt_id) == null:
			continue
		worked[key] = site
		prompts[key] = prompt_id
	for key: int in _site_progress.keys():
		if not seen.has(key):
			_site_progress.erase(key)
			_site_rose_s.erase(key)


# --- a tick ----------------------------------------------------------------------------------------

# How many ticks this job has landed on the thing `key` before this one. What was left for good is forgotten.
func _next_beat(key: int) -> int:
	for other: int in _beats.keys():
		if _now_s - _beat_s[other] > PHRASE_KEPT_S:
			_beats.erase(other)
			_beat_s.erase(other)
	var beat: int = _beats.get(key, 0)
	_beats[key] = beat + 1
	_beat_s[key] = _now_s
	return beat


# `beat`: how many ticks this job has landed before this one.
func _land(thing: Node2D, prompt_id: StringName, beat: int) -> void:
	var row: WorkFxRow = tuning.row_for(prompt_id)
	if row == null or not is_instance_valid(thing):
		return
	var at: Vector2 = thing.global_position
	tick_count += 1
	_sound(row.sound_at(beat), at)
	if not HurtCues.reduce_flashes:
		_wobble(thing)
		chips.throw(thing, row.colours, tuning)
	_beat_workers(thing)
	if row.sound_id.is_empty():
		ticked_silent.emit(at, row.id)
	else:
		ticked.emit(at, row.id)


## el-rebote: the bodies working `thing` now: its holder, or every player within WORKER_REACH_PX of it.
## de-la-mano-al-sitio: of a build, those whose hands are on it (BodyTask), however far off they work it from: a raft
## job's frame is tiles from the work point, and a friend beside it may be doing nothing.
func workers_of(thing: Node2D) -> Array[PlayerBody]:
	var found: Array[PlayerBody] = []
	var holder: PlayerBody = _holders.get(thing.get_instance_id())
	if is_instance_valid(holder):
		found.append(holder)
		return found
	var site := thing as BuildSite
	for node: Node in session.players.get_children():
		var body := node as PlayerBody
		if body == null or body.is_queued_for_deletion():
			continue
		var works: bool = body.global_position.distance_to(thing.global_position) <= WORKER_REACH_PX
		if site != null:
			var task: BodyTask = BodyTask.of(body)
			works = task != null and task.is_on(site)
		if works:
			found.append(body)
	return found


# el-rebote: each tick of work is a beat of the worker's body (DST's chop and dig loops), drawn on
# its look; drawing only, and kept with "Reducir destellos" (nothing flashes).
func _beat_workers(thing: Node2D) -> void:
	for body: PlayerBody in workers_of(thing):
		var look := body.get_node_or_null(^"Look")
		if look != null and look.has_method(&"bounce_work"):
			look.call(&"bounce_work")


func _sound(sound_id: StringName, at: Vector2) -> void:
	var out: Node = audio if audio != null else AudioManager
	if sound_id == &"" or not is_instance_valid(out) or not out.has_method(&"play_sfx_at"):
		return
	# A sound the bank does not list is left out here, so a missing file never warns.
	var bank: SoundBank = out.get(&"bank") as SoundBank
	if bank == null or bank.entry(sound_id) == null:
		return
	var ear: Variant = EarSpot.at(session, local_peer)
	var gap: Vector2 = at - (ear as Vector2) if ear != null else Vector2.ZERO
	var level: float = tuning.level_db(gap, TILE_PX)
	if is_finite(level):
		out.call(&"play_sfx_at", sound_id, level, tuning.pan(gap, TILE_PX))


# --- the wobble ------------------------------------------------------------------------------------

# The sprites of `thing`'s look: its own `Look` child's, or its owner's when `thing` is an
# interactable under a structure or a pick-up. A player's or a creature's look is never wobbled.
func _sprites_of(thing: Node2D) -> Array[Node2D]:
	var sprites: Array[Node2D] = []
	var holder: Node = thing
	if thing is Interactable and thing.get_node_or_null(NodePath(LOOK_NAME)) == null:
		holder = thing.get_parent()
	if holder == null or holder is PlayerBody or holder is Creature:
		return sprites
	var look: Node = holder.get_node_or_null(NodePath(LOOK_NAME))
	if look == null:
		return sprites
	for child: Node in look.get_children():
		if child is Sprite2D or child is AnimatedSprite2D or child is RaftPieces:
			sprites.append(child as Node2D)
	return sprites


# las-manos-en-la-obra: what draws itself with no sprite of a look (a mound, a chest, a palm): the
# interactable, or what it stands in. Never a body, which moves, nor the session or a level.
func _drawn_of(thing: Node2D) -> Node2D:
	if thing.has_method(&"look"):
		return thing
	var holder := thing.get_parent() as Node2D
	if holder == null or holder is PlayerBody or holder is Creature or holder is CoopSession or not thing is Interactable:
		return null
	return holder if holder.has_method(&"look") else null


func _wobble(thing: Node2D) -> void:
	var key: int = thing.get_instance_id()
	if _wobbles.has(key):
		# Already wobbling: it starts again from where it stood, never from a shifted place.
		_wobbles[key].age_s = 0.0
		_wobbles[key].side = -_wobbles[key].side
		return
	var sprites: Array[Node2D] = _sprites_of(thing)
	var wobble := Wobble.new()
	if sprites.is_empty():
		wobble.drawn = _drawn_of(thing)
		if wobble.drawn == null:
			return
	wobble.side = 1.0 if _rng.randf() < 0.5 else -1.0
	for sprite: Node2D in sprites:
		wobble.sprites.append(sprite)
		wobble.homes.append(sprite.position)
	_wobbles[key] = wobble


func _step_wobbles(delta: float) -> void:
	for key: int in _wobbles.keys():
		var wobble: Wobble = _wobbles[key]
		wobble.age_s += delta
		if wobble.age_s >= tuning.wobble_s or HurtCues.reduce_flashes:
			_put_back(wobble)
			_wobbles.erase(key)
			continue
		var t: float = wobble.age_s / tuning.wobble_s
		# Whole pixels, three beats: over and down, back past home, home.
		var shift := Vector2.ZERO
		if t < 1.0 / 3.0:
			shift = Vector2(roundf(wobble.side * tuning.wobble_px), roundf(tuning.squash_px))
		elif t < 2.0 / 3.0:
			shift = Vector2(roundf(-wobble.side * tuning.wobble_px), 0.0)
		for i: int in wobble.sprites.size():
			var sprite: Variant = wobble.sprites[i]
			if is_instance_valid(sprite):
				(sprite as Node2D).position = wobble.homes[i] + shift
		if is_instance_valid(wobble.drawn):
			DrawnShift.shift(wobble.drawn as Node2D, shift)


func _put_back(wobble: Wobble) -> void:
	for i: int in wobble.sprites.size():
		var sprite: Variant = wobble.sprites[i]
		if is_instance_valid(sprite):
			(sprite as Node2D).position = wobble.homes[i]
	if is_instance_valid(wobble.drawn):
		DrawnShift.shift(wobble.drawn as Node2D, Vector2.ZERO)
