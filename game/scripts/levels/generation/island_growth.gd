class_name IslandGrowth
extends RefCounted
## reef-growth: reads the growth table. Pure lookups over data every peer ships, keyed by the
## journey's ramp stage, so the host and a client build the same island for the same index.
## Nothing here knows the party size.

const PATH: String = "res://resources/island_growth.tres"

static var _data: IslandGrowthData


## The table (loaded once). Tests may pass their own to `use`.
static func data() -> IslandGrowthData:
	if _data == null:
		_data = load(PATH) as IslandGrowthData
	return _data


## Tests only: reads `other` instead of the shipped file (null restores it).
static func use(other: IslandGrowthData) -> void:
	_data = other


## The row of `chain_id` that holds at `stage`: the one with the highest `from_stage` not above it,
## or null.
static func row(chain_id: StringName, stage: int) -> IslandGrowthRow:
	var found: IslandGrowthRow = null
	var table: IslandGrowthData = data()
	if table == null:
		return null
	for candidate: IslandGrowthRow in table.rows:
		if candidate == null or candidate.chain_id != chain_id or candidate.from_stage > stage:
			continue
		if found == null or candidate.from_stage > found.from_stage:
			found = candidate
	return found


## The rows of `chain_id`, lowest stage first.
static func rows_of(chain_id: StringName) -> Array[IslandGrowthRow]:
	var found: Array[IslandGrowthRow] = []
	var table: IslandGrowthData = data()
	if table != null:
		for candidate: IslandGrowthRow in table.rows:
			if candidate != null and candidate.chain_id == chain_id:
				found.append(candidate)
	found.sort_custom(func(a: IslandGrowthRow, b: IslandGrowthRow) -> bool: return a.from_stage < b.from_stage)
	return found


## `chain` as it is generated at ramp stage `stage`: a copy with the row's fields, or `chain`
## itself when no row holds. The copy keeps the chain's id, so seeds and names do not move.
static func at_stage(chain: ChainData, stage: int) -> ChainData:
	var found: IslandGrowthRow = row(chain.id, stage)
	if found == null:
		return chain
	var grown := chain.duplicate() as ChainData
	for field: StringName in IslandGrowthRow.FIELDS:
		var value: Variant = found.get(field)
		if value is Dictionary or value is Array:
			value = value.duplicate()
		grown.set(field, value)
	if not found.extra_ambient_resources.is_empty():
		var ambient: Array[SpawnEntryData] = chain.ambient_resources.duplicate()
		ambient.append_array(found.extra_ambient_resources)
		grown.ambient_resources = ambient
	return grown


## `chain` as island `index` of the journey is generated.
static func at_index(chain: ChainData, index: int) -> ChainData:
	return at_stage(chain, Journey.stage(index))
