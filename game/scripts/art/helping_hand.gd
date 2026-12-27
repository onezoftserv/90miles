class_name HelpingHand
extends RefCounted
## la-gente-tambien (art-pass "Companions work beside you"): whether a companion's skill is helping a build
## under way beside it now (CompanionSkill: Papo's two hands on a raft), read from what every peer has: the
## build sites, how far each has come, and the companion's own block. It is asked a few times a second. A
## companion whose skill does nothing for the work under way is never drawn at it.

const ASK_EVERY_S: float = 0.2
## A build has been worked if it came on within this long (a client hears of it in steps).
const WORKED_S: float = 0.9
const NEAR_TILES: float = 3.5
const NOWHERE: Vector2 = Vector2.INF

## Where the work it helps with stands (absolute px), or NOWHERE.
var at: Vector2 = NOWHERE
var _faces: Vector2 = NOWHERE
var _ask_in_s: float = 0.0
var _site: BuildSite = null
var _progress: float = 0.0
var _since_s: float = INF


func step(delta: float, body: CompanionBody) -> void:
	_since_s += delta
	_ask_in_s -= delta
	if _ask_in_s > 0.0:
		return
	_ask_in_s = ASK_EVERY_S
	var near: BuildSite = _near(body)
	if near != _site:
		_site = near
		_since_s = INF
		_progress = near.progress() if near != null else 0.0
	if _site == null:
		at = NOWHERE
		return
	if _site.progress() > _progress:
		_since_s = 0.0
	_progress = _site.progress()
	at = _site.global_position if _since_s < WORKED_S else NOWHERE
	_faces = at


## de-la-mano-al-sitio: what a companion drawn at `from` (absolute px) looks at while it helps there: the raft where it
## lies drawn, and not the site's bare corner. A site that is done is gone from under its hands: it goes on looking there
## for the moment that is left.
func looks_at(from: Vector2) -> Vector2:
	if is_instance_valid(_site) and _site.is_inside_tree():
		_faces = _site.aim_from(from)
	return _faces


## quien-cae-suelta: the way it steps up from `from`, to within `reach_px` of what it helps with: up to the near side of the
## raft as it is drawn, and no farther onto it. A fitting's frame may be at the raft's other end: it is turned to it from
## there.
func way_to(from: Vector2, reach_px: float) -> Vector2:
	if not is_instance_valid(_site) or not _site.is_inside_tree():
		return looks_at(from) - from
	return (_site.near_side(from) - from).limit_length(_site.interactable.distance_from(from) + reach_px)


func _near(body: CompanionBody) -> BuildSite:
	var block: CompanionData = body.data.companion if body.data != null else null
	if block == null or not body.alive or not CompanionVitals.skills_on(CompanionState.of_node(body), block):
		return null
	var best: BuildSite = null
	var best_px: float = minf(NEAR_TILES, block.skill_range_tiles) * IslandLayout.TILE
	for node: Node in body.get_tree().get_nodes_in_group(BuildSite.GROUP):
		var site := node as BuildSite
		if site == null or site.multiplayer != body.multiplayer or site.recipe == null or site.progress() >= 1.0:
			continue
		# quien-cae-suelta: as a player's hand finds it: the raft's site and its jobs from anywhere along the raft.
		var gap: float = site.interactable.distance_from(body.global_position)
		if gap <= best_px and CompanionVitals.work_factor(block, site.recipe) > 1.0 and _helps_somebody(body, site):
			best = site
			best_px = gap
	return best


# quien-cae-suelta: a skill counts for whoever works within its reach (CompanionSkill), and the raft is long: beside its
# far end with the work going on at the other, the companion helps nobody. A mend goes on alone while whoever began it
# does something else beside it, so where the work runs it is asked of their Crafter. A guest has each player's row, which
# says that other thing meanwhile: with nobody's row at the site, it is whoever is in reach of it and busy.
func _helps_somebody(body: CompanionBody, site: BuildSite) -> bool:
	var runs_here: bool = site.multiplayer.is_server()
	var is_shown: bool = false
	var maybe: bool = false
	for node: Node in body.get_tree().get_nodes_in_group(PlayerBody.GROUP):
		var player := node as PlayerBody
		if player == null or player.multiplayer != body.multiplayer:
			continue
		var is_near: bool = CompanionSkill.is_near(body, player)
		if runs_here:
			if is_near and player.crafter != null and player.crafter.builds(site):
				return true
			continue
		var task: BodyTask = BodyTask.of(player)
		if task == null:
			continue
		if task.is_on(site):
			if is_near:
				return true
			is_shown = true
		elif is_near and task.prompt_id != BodyTask.BENCH and site.interactable.distance_from(player.global_position) <= PlayerBody.HOLD_REACH_PX:
			maybe = true
	return maybe and not is_shown
