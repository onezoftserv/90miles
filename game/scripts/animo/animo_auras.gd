class_name AnimoAuras
extends RefCounted
## animo-auras (survival-meters "Ánimo auras"): what stands round a player and what it does to
## their Ánimo. Host side: PlayerBody asks once per meter tick. The sources are read where they
## already are, so nothing registers itself twice:
## - every other living player in play carries the table's company aura;
## - a lit fire (the lit fires group) carries its recipe's aura, or the table's fire aura;
## - a finished structure carries its recipe's aura (one that can be lit, only while lit);
## - a creature carries its CreatureData's aura;
## - anything in the `animo_auras` group carries the aura its `animo_aura_id` names (set pieces,
##   crosses);
## - at sea, whoever rides the player's own crossing and is no player (nadie-va-solo: a companion has no body aboard,
##   and neither has a man pulled out of the water) carries the table's company aura, from the middle of the deck.
## Auras of the same id count once however many stand in range (three teammates are one company),
## and different ids add up. Pure reading: it changes nothing and draws no random numbers.

## Nodes that carry an aura of their own join this group and hold its id in `animo_aura_id`.
const GROUP: StringName = &"animo_auras"
const AURA_FIELD: StringName = &"animo_aura_id"
const LIT_FIELD: StringName = &"lit"
const TILE_PX: float = 16.0


## What the auras in range come to.
class Sum extends RefCounted:
	var morale_per_s: float = 0.0
	var keeps_company: bool = false
	## The ids in range, in the order found.
	var ids: Array[StringName] = []

	func has(aura_id: StringName) -> bool:
		return ids.has(aura_id)


## The auras `body` stands in now. `with_fires` false: those it would stand in once no fire burned.
static func around(body: PlayerBody, table: AnimoAuraTable = null, with_fires: bool = true) -> Sum:
	var sum := Sum.new()
	if body == null or not body.is_inside_tree():
		return sum
	var rows: AnimoAuraTable = table if table != null else AnimoAuraTable.standard()
	if rows == null:
		return sum
	var tree: SceneTree = body.get_tree()
	var at: Vector2 = body.global_position
	for node: Node in tree.get_nodes_in_group(PlayerBody.GROUP):
		var other := node as PlayerBody
		# A rider waiting out of play on the next island is no company.
		if other == null or other == body or other.meters.dead or other.left_island:
			continue
		_take(sum, rows.aura(rows.company_id), at, other.global_position)
	for node: Node in tree.get_nodes_in_group(PlayerBody.FIRE_GROUP) if with_fires else ([] as Array[Node]):
		var fire := node as Node2D
		if fire == null:
			continue
		var own: AnimoAura = rows.aura(_recipe_aura_id(fire))
		_take(sum, own if own != null else rows.aura(rows.fire_id), at, fire.global_position)
	for node: Node in tree.get_nodes_in_group(PlayerBody.STRUCTURE_GROUP):
		var structure := node as Node2D
		if structure == null or structure.is_in_group(PlayerBody.FIRE_GROUP):
			continue
		# Something that can be lit gives its aura only while lit (the embers of a fire give none).
		if LIT_FIELD in structure and not structure.get(LIT_FIELD):
			continue
		_take(sum, rows.aura(_recipe_aura_id(structure)), at, structure.global_position)
	for node: Node in tree.get_nodes_in_group(Creature.GROUP):
		var creature := node as Creature
		if creature != null and creature.data != null:
			_take(sum, rows.aura(creature.data.animo_aura_id), at, creature.global_position)
	for node: Node in tree.get_nodes_in_group(GROUP):
		var place := node as Node2D
		if place == null:
			continue
		var named: Variant = place.get(AURA_FIELD)
		if named is StringName:
			_take(sum, rows.aura(named), at, place.global_position)
	var ride: Crossing = _ride_of(body)
	if ride != null and not ride.passengers().is_empty():
		_take(sum, rows.aura(rows.company_id), at, ride.deck_center())
	return sum


## Writes what `body` stands in into `context` (the two aura fields; the flags a test sets by hand
## are left alone).
static func fill(context: MeterContext, body: PlayerBody, table: AnimoAuraTable = null) -> void:
	var sum: Sum = around(body, table)
	context.aura_morale_per_s = sum.morale_per_s
	context.aura_keeps_company = sum.keeps_company


static func _take(sum: Sum, aura: AnimoAura, at: Vector2, source: Vector2) -> void:
	if aura == null or sum.ids.has(aura.id):
		return
	if at.distance_to(source) > aura.radius_tiles * TILE_PX:
		return
	sum.ids.append(aura.id)
	sum.morale_per_s += aura.morale_per_s
	sum.keeps_company = sum.keeps_company or aura.keeps_company


# The crossing `body` rides now, or null.
static func _ride_of(body: PlayerBody) -> Crossing:
	var session: CoopSession = CoopSession.of(body) if Crossing.is_any() else null
	return Crossing.ridden_by(session, session.peer_of(body)) if session != null else null


# The aura id of the recipe `structure` was built from (its `recipe_id` meta), or empty.
static func _recipe_aura_id(structure: Node) -> StringName:
	if not structure.has_meta(SitePlacer.RECIPE_META):
		return &""
	var recipe_id: Variant = structure.get_meta(SitePlacer.RECIPE_META)
	if not (recipe_id is StringName or recipe_id is String):
		return &""
	var recipe := GameState.content.get_entry(&"recipes", StringName(recipe_id)) as RecipeData
	return recipe.animo_aura_id if recipe != null else &""
