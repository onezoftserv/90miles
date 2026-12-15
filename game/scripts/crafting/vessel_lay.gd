class_name VesselLay
extends RefCounted
## la-balsa-en-la-sala (escape-routes "A vessel laid whole by a set piece"): a set piece's LAY_VESSEL,
## on the host. The vessel of recipe `ref_id` comes whole to the island's build site for it when that
## site is there and unbuilt: the deposits in it lie back on the sand beside it, it completes as at the end of
## its work (BuildSite.finish_whole: every peer and every joiner sees the vessel as at any build's
## end), and the vessel gets the fitting `param` with its integrity at its new maximum
## (Raft.fit_whole). When the island already has its vessel (beached after a crossing, or built), or
## has no such site, the recipe's own inputs and the fitting's are laid where the caller lays them
## (the set piece, through `lay_parts`): the whole raft stripped for parts.

enum Result { NONE, WHOLE, PARTS }

## Where the deposits a whole vessel replaced lie: this many work-point steps from the vessel, on its
## land side.
const DEPOSITS_OFF: float = 1.5


## Host: lays `effect`'s vessel on `session`'s island, or its parts through `lay_parts`
## (item id, count). Returns what it did.
static func lay(session: CoopSession, effect: EffectData, lay_parts: Callable) -> int:
	if session == null or effect == null or not session.multiplayer.is_server():
		return Result.NONE
	var recipe := GameState.content.get_entry(&"recipes", effect.ref_id) as RecipeData
	if recipe == null:
		return Result.NONE
	var site := session.get_node_or_null(NodePath(SandbarIsland.RAFT_SITE_NAME)) as BuildSite
	if site != null and not site.built and site.recipe != null and site.recipe.id == recipe.id:
		var back: Dictionary[StringName, int] = site.take_back_deposits()
		var at: Vector2 = site.position
		site.finish_whole()
		var raft := session.get_node_or_null(NodePath(SandbarIsland.RAFT_NAME)) as Raft
		if raft != null:
			var fitted: Array[StringName] = []
			if not effect.param.is_empty():
				fitted.append(effect.param)
			raft.fit_whole(fitted)
			# The deposits lie on the sand past the raft's work point, where nobody launches by mistake.
			at = raft.position + raft.work_offset() * DEPOSITS_OFF
		for id: StringName in back:
			session.spawn_pickup(id, back[id], at)
		return Result.WHOLE
	if lay_parts.is_valid():
		var parts: Dictionary[StringName, int] = parts_of(recipe, effect.param)
		for id: StringName in parts:
			lay_parts.call(id, parts[id])
	return Result.PARTS


## The whole vessel's parts: `recipe`'s own inputs and those of the fitting `fitting_id` (none for an
## empty id or no such recipe), summed by item, in the recipe's order then the fitting's.
static func parts_of(recipe: RecipeData, fitting_id: StringName) -> Dictionary[StringName, int]:
	var parts: Dictionary[StringName, int] = {}
	if recipe == null:
		return parts
	for id: StringName in recipe.inputs:
		parts[id] = parts.get(id, 0) + recipe.inputs[id]
	var fitting := GameState.content.get_entry(&"recipes", fitting_id) as RecipeData if not fitting_id.is_empty() else null
	if fitting != null:
		for id: StringName in fitting.inputs:
			parts[id] = parts.get(id, 0) + fitting.inputs[id]
	return parts
