class_name SecretRun
extends RefCounted
## el-cayo-real: the secret cay in real runs. On a run SecretPlan says holds the secret, the map lies
## on the lower of its two journey indices and the compass on the higher, each concealed on a hiding
## spot of that island (the compass by a spot of the tuning's `compass_spot_kind`, which the map's
## hint names, when the island has one). Once the party carries both, the crossing out of any journey
## island but the last lands on the cay (`cay_layout_id`), once a run; the cay leads back to the
## journey. Pure helpers: the island and IslandTravel call them. Seed 0 (an island as drawn) never
## holds the secret.

const SPOT_SALT: int = 0x5ec2e7


## The piece the journey island at `index` holds on the run of `run_seed`, or &"" for none.
static func piece_at(run_seed: int, index: int, tuning: SecretTuning) -> StringName:
	if run_seed == 0:
		return &""
	var plan: Dictionary = SecretPlan.roll(run_seed, tuning)
	if not plan["held"]:
		return &""
	var pieces: Dictionary = plan["pieces"]
	var low: int = mini(pieces[tuning.map_item_id], pieces[tuning.compass_item_id])
	var high: int = maxi(pieces[tuning.map_item_id], pieces[tuning.compass_item_id])
	if index == low:
		return tuning.map_item_id
	if index == high:
		return tuning.compass_item_id
	return &""


## The cell `item_id` is hidden on, on `built`, for `spot_seed`: a hiding spot (for the compass, one of
## `compass_spot_kind` when there is one); (-1, -1) when the island has none.
static func spot_for(built: IslandLayout, item_id: StringName, tuning: SecretTuning, spot_seed: int) -> Vector2i:
	var spots: Array[Vector2i] = built.hiding_spots(tuning)
	if spots.is_empty():
		return Vector2i(-1, -1)
	if item_id == tuning.compass_item_id:
		var kind_spots: Array[Vector2i] = []
		for cell: Vector2i in spots:
			if built.spot_kind(cell, tuning) == tuning.compass_spot_kind:
				kind_spots.append(cell)
		if not kind_spots.is_empty():
			spots = kind_spots
	var dice := RandomNumberGenerator.new()
	dice.seed = spot_seed ^ SPOT_SALT
	return spots[dice.randi_range(0, spots.size() - 1)]


## lo-que-dice-la-regla: the run flag set once somebody takes `item_id`: an island built again after a capture lays no
## second one, and one that nobody had found lies there still.
static func taken_flag(item_id: StringName) -> StringName:
	return StringName("secreto_%s" % item_id)


static func was_taken(session: CoopSession, item_id: StringName) -> bool:
	return session != null and session.run_record != null and session.run_record.has_flag(taken_flag(item_id))


## Whether the party in `session` carries both pieces between them.
static func party_carries_both(session: CoopSession, tuning: SecretTuning) -> bool:
	if session == null:
		return false
	var map: bool = false
	var compass: bool = false
	for peer_id: int in session.peer_ids():
		var body := session.body(peer_id)
		if body == null or body.inventory == null:
			continue
		map = map or body.inventory.count_id(tuning.map_item_id) > 0
		compass = compass or body.inventory.count_id(tuning.compass_item_id) > 0
	return map and compass


## Whether `history` has stood on the cay already this run.
static func cay_visited(history: IslandHistory, tuning: SecretTuning) -> bool:
	for entry: IslandHistory.Entry in history.entries:
		if entry.layout_id == tuning.cay_layout_id:
			return true
	return false
