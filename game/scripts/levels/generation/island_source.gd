class_name IslandSource
extends RefCounted
## island-generator design §6: what an island id names. An id in `islands/` is a handmade layout;
## an id in `chains/` is generated from the run seed and the island index, the same on every peer.
## Generated islands are cached per run seed, chain and index, so a restart or a joiner's follow
## costs nothing.
## coop-full-run: a late reef takes 1.5 to 7 s to generate, and doing it in the frame of the travel
## froze every peer at once, long enough for the network to drop a client. `prepare` starts the
## next island on a worker thread while the party is still on this one; the travel then finds it
## in the cache (or waits only for what is left).

## The cache holds this many islands; older ones go first.
const CACHE_SIZE: int = 8
## The layout meta that holds a generated island's hash, also its art key.
const ART_KEY_META: StringName = &"island_hash"

static var _cache: Dictionary[String, GeneratedIsland] = {}
static var _order: Array[String] = []
# Islands under way on a worker thread: cache key -> WorkerThreadPool task id (main thread only).
static var _tasks: Dictionary[String, int] = {}
# What the threads made, by key, until the main thread takes it (under _made_lock).
static var _made: Dictionary[String, GeneratedIsland] = {}
static var _made_lock: Mutex = Mutex.new()


## {layout: IslandLayoutData, island_hash: String (empty for a handmade layout), chain: bool}, or
## {} when the id names neither. `chains`, for tests only, replaces a chain's template by id (a
## peer given a tampered copy builds another island).
static func resolve(island_id: StringName, index: int, run_seed: int, catalog: ContentCatalog = null, chains: Dictionary[StringName, ChainData] = {}) -> Dictionary:
	var content: ContentCatalog = catalog if catalog != null else GameState.content
	var handmade := content.get_entry(&"islands", island_id) as IslandLayoutData
	if handmade != null:
		return {"layout": handmade, "island_hash": "", "chain": false}
	var chain: ChainData = chains.get(island_id, content.get_entry(&"chains", island_id) as ChainData)
	if chain == null:
		return {}
	var generated: GeneratedIsland = generated_island(chain, index, run_seed, content)
	return {"layout": generated.layout, "island_hash": generated.island_hash, "chain": true}


## Whether `island_id` names a chain (a generated island).
static func is_chain(island_id: StringName, catalog: ContentCatalog = null) -> bool:
	var content: ContentCatalog = catalog if catalog != null else GameState.content
	return content.get_entry(&"islands", island_id) == null and content.get_entry(&"chains", island_id) is ChainData


## The id that names the island `layout` was built from: its chain for a generated island, its own
## id for a handmade one.
static func source_id(layout: IslandLayoutData) -> StringName:
	if layout == null:
		return &""
	return layout.get_meta(IslandLayoutWriter.CHAIN_META, layout.id)


## The island hash a layout carries; empty for a handmade one.
static func hash_of(layout: IslandLayoutData) -> String:
	if layout == null:
		return ""
	return String(layout.get_meta(ART_KEY_META, &""))


## The key cosmetic variants are drawn from (art-pass): a generated island's hash, so two seeds look
## different and every peer the same; a handmade layout's id.
static func art_key(layout: IslandLayoutData) -> StringName:
	if layout == null:
		return &""
	return layout.get_meta(ART_KEY_META, layout.id)



## The generated island for (`chain`, `index`, `run_seed`), from the cache when it is there.
static func generated_island(chain: ChainData, index: int, run_seed: int, catalog: ContentCatalog) -> GeneratedIsland:
	# reef-growth: the ramp stage is part of the key, so a test's other journey never reads an
	# island of another size.
	var key: String = _key(chain, index, run_seed)
	if _cache.has(key):
		return _cache[key]
	if _tasks.has(key):
		_finish(key)
		if _cache.has(key):
			return _cache[key]
	var generated: GeneratedIsland = IslandGenerator.generate(run_seed, index, chain, catalog)
	remember(key, generated)
	return generated


## coop-full-run: starts generating island `island_id` number `index` of the run `run_seed` on a
## worker thread, unless it is handmade, cached or already under way. The thread reads its own
## copy of the catalog; the growth and shape tables are loaded here first. Main thread only.
static func prepare(island_id: StringName, index: int, run_seed: int, catalog: ContentCatalog = null) -> void:
	_reap()
	var content: ContentCatalog = catalog if catalog != null else GameState.content
	if content == null or index < 1 or content.get_entry(&"islands", island_id) != null:
		return
	var chain := content.get_entry(&"chains", island_id) as ChainData
	if chain == null:
		return
	var key: String = _key(chain, index, run_seed)
	if _cache.has(key) or _tasks.has(key):
		return
	var own: ContentCatalog = content.thread_copy()
	for id: StringName in content.list_ids(&"pois"):
		own.get_entry(&"pois", id)
	_tasks[key] = WorkerThreadPool.add_task(_generate_on_thread.bind(key, run_seed, index, chain, own), false, "island %s %d" % [island_id, index])


## Whether island `island_id` number `index` of `run_seed` is being generated on a thread now.
static func is_preparing(island_id: StringName, index: int, run_seed: int, catalog: ContentCatalog = null) -> bool:
	var content: ContentCatalog = catalog if catalog != null else GameState.content
	var chain := content.get_entry(&"chains", island_id) as ChainData if content != null else null
	return chain != null and _tasks.has(_key(chain, index, run_seed))


## Waits for every island under way and keeps them (a run's end; tests).
static func settle() -> void:
	for key: String in _tasks.keys():
		_finish(key)


# The cache key: the run, the chain (by instance, so a test's tampered copy is another island), the
# index, its ramp stage (reef-growth) and the growth and shape tables in use (a test may swap them).
static func _key(chain: ChainData, index: int, run_seed: int) -> String:
	return "%d|%s|%d|%d|%d|%d|%d" % [run_seed, chain.id, index, chain.get_instance_id(), Journey.stage(index), IslandGrowth.data().get_instance_id() if IslandGrowth.data() != null else 0, IslandShapes.data().get_instance_id() if IslandShapes.data() != null else 0]


static func _generate_on_thread(key: String, run_seed: int, index: int, chain: ChainData, own: ContentCatalog) -> void:
	var generated: GeneratedIsland = IslandGenerator.generate(run_seed, index, chain, own)
	_made_lock.lock()
	_made[key] = generated
	_made_lock.unlock()


# Waits for the task of `key` (at once when it is done) and keeps what it made.
static func _finish(key: String) -> void:
	if not _tasks.has(key):
		return
	WorkerThreadPool.wait_for_task_completion(_tasks[key])
	_tasks.erase(key)
	_made_lock.lock()
	var generated: GeneratedIsland = _made.get(key)
	_made.erase(key)
	_made_lock.unlock()
	if generated != null:
		remember(key, generated)


# Keeps every island a thread has finished.
static func _reap() -> void:
	for key: String in _tasks.keys():
		if WorkerThreadPool.is_task_completed(_tasks[key]):
			_finish(key)


## Keeps `generated` under `key`, dropping the oldest island past CACHE_SIZE.
static func remember(key: String, generated: GeneratedIsland) -> void:
	if not _cache.has(key):
		_order.append(key)
	_cache[key] = generated
	while _order.size() > CACHE_SIZE:
		_cache.erase(_order.pop_front())


## Forgets every cached island (the dev playground's regenerate key), after any under way.
static func clear_cache() -> void:
	settle()
	_cache.clear()
	_order.clear()


## A well-formed island hash: 64 lowercase hex characters.
static func is_digest(text: String) -> bool:
	if text.length() != 64:
		return false
	for k: int in text.length():
		if not "0123456789abcdef".contains(text[k]):
			return false
	return true
