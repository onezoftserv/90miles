class_name IslandSource
extends RefCounted
## island-generator design §6: what an island id names. An id in `islands/` is a handmade layout;
## an id in `chains/` is generated from the run seed and the island index, the same on every peer.
## Generated islands are cached per run seed, chain and index, so a restart or a joiner's follow
## costs nothing.
## los-parajes: a handmade layout with parajes rules (the sandbar, the coast cay) is dressed from
## the run seed (ParajeDresser): its own places stay as drawn and its far, empty ground gets the run's
## parajes. Run seed 0 keeps every handmade layout exactly as drawn (tests, the dev scenes).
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
# el-desembarco-ligero: the reading (IslandLayout) of each island a thread made, by island hash, until
# the island that lands takes it (under _made_lock).
static var _built: Dictionary[String, IslandLayout] = {}


## {layout: IslandLayoutData, island_hash: String (empty for a handmade layout as drawn), chain:
## bool, dressed: bool}, or {} when the id names neither. A handmade layout with parajes rules is
## dressed for the run (los-parajes) unless `run_seed` is 0. `chains`, for tests only, replaces a
## chain's template by id (a peer given a tampered copy builds another island). el-caserio: a handmade
## island with variants first draws one (ChainVariants.drawn_layout); a variant drawn whole stands in
## the island's place and is dressed as the standard is.
static func resolve(island_id: StringName, index: int, run_seed: int, catalog: ContentCatalog = null, chains: Dictionary[StringName, ChainData] = {}) -> Dictionary:
	var content: ContentCatalog = catalog if catalog != null else GameState.content
	var handmade := content.get_entry(&"islands", island_id) as IslandLayoutData
	if handmade != null:
		# el-caserio: the variant the run draws for this visit, drawn whole in the island's place (the
		# standard itself for seed 0 unless a test pins one).
		var drawn: IslandLayoutData = ChainVariants.drawn_layout(handmade, index, run_seed)
		if run_seed == 0 or not is_dressable(drawn):
			return {"layout": drawn, "island_hash": "", "chain": false, "dressed": false}
		var dressed: GeneratedIsland = dressed_island(drawn, index, run_seed, content)
		if dressed.island_hash.is_empty():
			return {"layout": drawn, "island_hash": "", "chain": false, "dressed": false}
		return {"layout": dressed.layout, "island_hash": dressed.island_hash, "chain": false, "dressed": true}
	var chain: ChainData = chains.get(island_id, content.get_entry(&"chains", island_id) as ChainData)
	if chain == null:
		return {}
	var generated: GeneratedIsland = generated_island(chain, index, run_seed, content)
	return {"layout": generated.layout, "island_hash": generated.island_hash, "chain": true, "dressed": false}


## los-parajes: whether `layout` is a handmade layout dressed from the run seed (it has parajes rules).
static func is_dressable(layout: IslandLayoutData) -> bool:
	return layout != null and layout.parajes != null


## los-parajes: the canonical text of a resolved island, as the host sends it to a client whose own
## island hash differs: a chain's (IslandLayoutWriter) or a dressed layout's (ParajeText); empty for
## a layout as drawn, which every peer has.
static func text_of(resolved: Dictionary) -> String:
	if resolved.is_empty() or resolved.get("layout") == null:
		return ""
	if resolved.get("chain", false):
		return IslandLayoutWriter.write(resolved["layout"])
	if resolved.get("dressed", false):
		return ParajeText.write(resolved["layout"])
	return ""


## los-parajes: the layout a host's canonical text describes (a dressed layout's or a chain's), its
## art key set from its hash; null when it does not read.
static func layout_from_text(text: String, catalog: ContentCatalog = null) -> IslandLayoutData:
	var content: ContentCatalog = catalog if catalog != null else GameState.content
	var layout: IslandLayoutData = ParajeText.parse(text, content) if ParajeText.is_dressed_text(text) else IslandLayoutWriter.parse(text, content)
	if layout != null:
		layout.set_meta(ART_KEY_META, StringName(text.sha256_text()))
	return layout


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


## The island hash a layout carries; empty for a handmade one as drawn.
static func hash_of(layout: IslandLayoutData) -> String:
	if layout == null:
		return ""
	return String(layout.get_meta(ART_KEY_META, &""))


## The key cosmetic variants are drawn from (art-pass): a generated or dressed island's hash, so two
## seeds look different and every peer the same; a handmade layout's id as drawn.
static func art_key(layout: IslandLayoutData) -> StringName:
	if layout == null:
		return &""
	return layout.get_meta(ART_KEY_META, layout.id)



## The generated island for (`chain`, `index`, `run_seed`), from the cache when it is there.
## parajes-del-arrecife: dressed with the chain's parajes (`reef_island`) unless the seed is 0.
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
	var generated: GeneratedIsland = reef_island(chain, index, run_seed, catalog)
	remember(key, generated)
	return generated


## parajes-del-arrecife: the island `chain` generates for (`index`, `run_seed`), its empty ground then
## dressed with the chain's parajes rules (ParajeDresser.generated); as generated when the seed is 0
## or the chain has no rules. el-faro-apagado: then made the chain variant the run seed draws for it
## (ChainVariants.apply; seed 0 the standard), on dice of its own, so the ground is the same whichever
## comes. la-cantera: the draw comes first, so a variant with its own signature POI (the quarry) is
## generated with it; the draw reads nothing generated, so it is the same draw. cada-cayo-su-nombre: a
## standard island takes its shape family's name. Never cached here; safe
## on a worker thread with the thread's own catalog.
static func reef_island(chain: ChainData, index: int, run_seed: int, catalog: ContentCatalog) -> GeneratedIsland:
	var drawn: ChainVariantData = ChainVariants.pick(chain, index, run_seed)
	var generated: GeneratedIsland = IslandGenerator.generate(run_seed, index, chain, catalog, Callable(), drawn)
	if IslandGenerator.given_up:
		return generated
	var dressed: GeneratedIsland = ParajeDresser.generated(generated, chain.parajes, run_seed, index, catalog)
	var made: GeneratedIsland = ChainVariants.apply(dressed, chain, index, run_seed, catalog)
	if made != null:
		IslandShapes.name_island(made.layout, chain, run_seed, index)
	return made


## los-parajes: the handmade layout `layout` dressed as island `index` of `run_seed`, from the cache
## when it is there.
static func dressed_island(layout: IslandLayoutData, index: int, run_seed: int, catalog: ContentCatalog) -> GeneratedIsland:
	var key: String = _dress_key(layout, index, run_seed, catalog)
	if _cache.has(key):
		return _cache[key]
	if _tasks.has(key):
		_finish(key)
		if _cache.has(key):
			return _cache[key]
	var dressed: GeneratedIsland = ParajeDresser.island(layout, run_seed, index, catalog)
	remember(key, dressed)
	return dressed


## coop-full-run: starts generating island `island_id` number `index` of the run `run_seed` on a
## worker thread, unless it is handmade, cached or already under way. The thread reads its own
## copy of the catalog; the growth and shape tables are loaded here first. Main thread only.
## los-parajes: a dressable handmade layout is dressed on a thread the same way (not for seed 0).
## el-caserio: the variant drawn for the visit is what is dressed.
## en-un-dos-por-tres: the key of the island when it is under way now, for `settle_these`; else empty.
static func prepare(island_id: StringName, index: int, run_seed: int, catalog: ContentCatalog = null) -> String:
	_reap()
	var content: ContentCatalog = catalog if catalog != null else GameState.content
	if content == null or index < 1:
		return ""
	var handmade := content.get_entry(&"islands", island_id) as IslandLayoutData
	if handmade != null:
		var drawn: IslandLayoutData = ChainVariants.drawn_layout(handmade, index, run_seed)
		return _prepare_dressing(drawn, index, run_seed, content) if run_seed != 0 and is_dressable(drawn) else ""
	var chain := content.get_entry(&"chains", island_id) as ChainData
	if chain == null:
		return ""
	var key: String = _key(chain, index, run_seed)
	if _cache.has(key) or _tasks.has(key):
		return key if _tasks.has(key) else ""
	TerrainPaint.warm()
	var own: ContentCatalog = content.thread_copy()
	own.get_entry(&"chains", chain.id)
	for id: StringName in content.list_ids(&"pois"):
		own.get_entry(&"pois", id)
	# parajes-del-arrecife: the reef is dressed on the thread too.
	for id: StringName in content.list_ids(ParajeDresser.CATALOG_TYPE):
		own.get_entry(ParajeDresser.CATALOG_TYPE, id)
	_tasks[key] = WorkerThreadPool.add_task(_generate_on_thread.bind(key, run_seed, index, chain, own), false, "island %s %d" % [island_id, index])
	return key


## Whether island `island_id` number `index` of `run_seed` is being generated (or dressed) on a
## thread now.
static func is_preparing(island_id: StringName, index: int, run_seed: int, catalog: ContentCatalog = null) -> bool:
	var content: ContentCatalog = catalog if catalog != null else GameState.content
	if content == null:
		return false
	var handmade := content.get_entry(&"islands", island_id) as IslandLayoutData
	if handmade != null:
		return _tasks.has(_dress_key(ChainVariants.drawn_layout(handmade, index, run_seed), index, run_seed, content))
	var chain := content.get_entry(&"chains", island_id) as ChainData
	return chain != null and _tasks.has(_key(chain, index, run_seed))


# los-parajes: dresses `layout` on a worker thread, unless it is cached or under way. The thread
# reads its own copy of the catalog with every paraje and POI loaded here first.
static func _prepare_dressing(layout: IslandLayoutData, index: int, run_seed: int, content: ContentCatalog) -> String:
	var key: String = _dress_key(layout, index, run_seed, content)
	if _cache.has(key) or _tasks.has(key):
		return key if _tasks.has(key) else ""
	TerrainPaint.warm()
	var own: ContentCatalog = content.thread_copy()
	for id: StringName in content.list_ids(&"pois"):
		own.get_entry(&"pois", id)
	for id: StringName in content.list_ids(ParajeDresser.CATALOG_TYPE):
		own.get_entry(ParajeDresser.CATALOG_TYPE, id)
	_tasks[key] = WorkerThreadPool.add_task(_dress_on_thread.bind(key, run_seed, index, layout, own), false, "parajes %s %d" % [layout.id, index])
	return key


## el-desembarco-ligero: `layout` read as an IslandLayout: the reading its preparation made, given once
## and to one island (an island may write on its own), or a new one.
static func take_built(layout: IslandLayoutData) -> IslandLayout:
	var island_hash: String = hash_of(layout)
	if not island_hash.is_empty():
		_made_lock.lock()
		var ahead: IslandLayout = _built.get(island_hash)
		if ahead != null and ahead.is_of(layout):
			_built.erase(island_hash)
		else:
			ahead = null
		_made_lock.unlock()
		if ahead != null:
			return ahead
	return IslandLayout.build(layout)


## Waits for every island under way and keeps them (tests).
static func settle() -> void:
	for key: String in _tasks.keys():
		_finish(key)


## en-un-dos-por-tres: the same for the islands of `keys` (as `prepare` gave them) alone. sin-esperar-al-salir: a run
## outside the shell ends with it; low-priority threads can share one slot, so it may wait for others' islands too.
static func settle_these(keys: Array[String]) -> void:
	for key: String in keys:
		_finish(key)


## en-un-dos-por-tres: the game closes. A thread that still makes an island then would keep the game from ever closing,
## so it is waited for, but it stops at the end of its try, and nothing of it is kept.
static func give_up() -> void:
	IslandGenerator.given_up = true
	for key: String in _tasks:
		WorkerThreadPool.wait_for_task_completion(_tasks[key])
	IslandGenerator.given_up = false
	_tasks.clear()
	_made_lock.lock()
	_made.clear()
	_made_lock.unlock()


# The cache key: the run, the chain (by instance, so a test's tampered copy is another island), the
# index, the journey (which stops may hold the chain says what shape and which parajes are left for this
# one), its ramp stage (reef-growth) and the growth and shape tables in use (a test may swap them).
static func _key(chain: ChainData, index: int, run_seed: int) -> String:
	return "%d|%s|%d|%d|%d|%d|%d|%d" % [run_seed, chain.id, index, chain.get_instance_id(), Journey.data().get_instance_id(), Journey.stage(index), IslandGrowth.data().get_instance_id() if IslandGrowth.data() != null else 0, IslandShapes.data().get_instance_id() if IslandShapes.data() != null else 0]


# los-parajes: the dressing key: the run, the layout (by instance, so a test's own copy is another
# island), the journey, the index and the catalog (a test may lay other parajes).
static func _dress_key(layout: IslandLayoutData, index: int, run_seed: int, catalog: ContentCatalog) -> String:
	return "parajes|%d|%s|%d|%d|%d|%d" % [run_seed, layout.id, index, layout.get_instance_id(), Journey.data().get_instance_id(), catalog.get_instance_id() if catalog != null else 0]


static func _dress_on_thread(key: String, run_seed: int, index: int, layout: IslandLayoutData, own: ContentCatalog) -> void:
	var dressed: GeneratedIsland = ParajeDresser.island(layout, run_seed, index, own)
	_paint_ahead(dressed, own)
	_made_lock.lock()
	_made[key] = dressed
	_made_lock.unlock()


static func _generate_on_thread(key: String, run_seed: int, index: int, chain: ChainData, own: ContentCatalog) -> void:
	var generated: GeneratedIsland = reef_island(chain, index, run_seed, own)
	_paint_ahead(generated, own)
	_made_lock.lock()
	_made[key] = generated
	_made_lock.unlock()


# el-suelo-sin-tirones: the ground's drawing is worked out on the island's thread too, so the landing
# only sets the tiles (TerrainPaint.kept_for) and reads no layout (take_built).
static func _paint_ahead(made: GeneratedIsland, own: ContentCatalog) -> void:
	if IslandGenerator.given_up or made == null or made.layout == null or made.island_hash.is_empty():
		return
	var built: IslandLayout = IslandLayout.build(made.layout, own)
	_made_lock.lock()
	_built[made.island_hash] = built
	while _built.size() > CACHE_SIZE:
		_built.erase(_built.keys()[0])
	_made_lock.unlock()
	var paint := TerrainPaint.of(built.terrain, made.layout, built, &"", null, own)
	paint.work()
	TerrainPaint.keep(paint)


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
	_built.clear()
	_order.clear()


## A well-formed island hash: 64 lowercase hex characters.
static func is_digest(text: String) -> bool:
	if text.length() != 64:
		return false
	for k: int in text.length():
		if not "0123456789abcdef".contains(text[k]):
			return false
	return true
