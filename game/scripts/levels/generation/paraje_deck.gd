class_name ParajeDeck
extends RefCounted
## una-vez-por-viaje (island-generation "A scene once a run"): deals the parajes a chain's islands may
## roll once a run (`ParajeData.once_per_run`) to the journey's stops that may hold the chain, so two
## reefs of one run never stand the same bus stop. A pure lookup over the run seed and data every peer
## ships: no peer sends anything, and no reef needs to know what another one laid.

## The dice stage of the deal (IslandSeeds.rng_for, island index 0: the run's own).
const STAGE: StringName = &"parajes_deck"
const CATALOG_TYPE: StringName = &"parajes"


## The once-a-run parajes of `chain_id` in `content`, sorted by id.
static func cards(chain_id: StringName, content: ContentCatalog) -> Array[StringName]:
	var found: Array[StringName] = []
	for id: StringName in content.list_ids(CATALOG_TYPE):
		var paraje := content.get_entry(CATALOG_TYPE, id) as ParajeData
		if paraje != null and paraje.once_per_run and paraje.chain_ids.has(chain_id):
			found.append(id)
	return found


## The stops of the journey whose pool holds `chain_id`, nearest Cuba first.
static func stops(chain_id: StringName) -> Array[int]:
	var found: Array[int] = []
	for at: int in range(1, Journey.island_count() + 1):
		if Journey.holds(at, chain_id):
			found.append(at)
	return found


## The cards island `index` of the run `run_seed` may lay: the chain's cards shuffled once a run (an
## integer Fisher-Yates shuffle) and dealt round the chain's stops, the last one first (the later islands
## are bigger). An island that is none of the chain's stops (a fixture, a test) may lay them all.
static func dealt(chain_id: StringName, run_seed: int, index: int, content: ContentCatalog) -> Array[StringName]:
	var deck: Array[StringName] = cards(chain_id, content)
	var seats: Array[int] = stops(chain_id)
	if not seats.has(index):
		return deck
	var rng: RandomNumberGenerator = IslandSeeds.rng_for(run_seed, 0, chain_id, 0, STAGE)
	for i: int in range(deck.size() - 1, 0, -1):
		var j: int = rng.randi_range(0, i)
		var held: StringName = deck[i]
		deck[i] = deck[j]
		deck[j] = held
	var hand: Array[StringName] = []
	for k: int in deck.size():
		if seats[seats.size() - 1 - k % seats.size()] == index:
			hand.append(deck[k])
	return hand
