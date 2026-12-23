extends GutTest
## el-manual over ENet on localhost (NetHarness): every peer lays the same stand and pages; pages
## are found on the host only and show found on every client; putting the manual together teaches
## the whole party, each player's own peer hearing it; a joiner finds the count as it stands; and a
## loan to a client's player reaches that client with its uses.

const COAST_CAY: IslandLayoutData = preload("res://resources/islands/coast_cay.tres")
const TIMEOUT_S: float = 6.0
const SPOT_SEED: int = 99
const RECIPE: StringName = &"raft_amarre"

var net: NetHarness
var tuning: ManualTuning


func before_each() -> void:
	net = NetHarness.new(self)
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	tuning = ManualTuning.standard()


func after_each() -> void:
	net.teardown()


func _setup(session: CoopSession) -> void:
	var keeper := ManualPuzzle.new()
	keeper.name = ManualPuzzle.NAME
	session.add_child(keeper)
	keeper.setup(session, IslandLayout.build(COAST_CAY), SPOT_SEED)


func _keeper(session: CoopSession) -> ManualPuzzle:
	return ManualPuzzle.of(session)


func _recipe() -> RecipeData:
	return GameState.content.get_entry(&"recipes", RECIPE) as RecipeData


func test_the_party_solves_it_together() -> void:
	var host := net.add_host(_setup)
	var client := await net.join(_setup)
	assert_not_null(client)
	if client == null:
		return
	assert_true(await net.settle())
	var id: int = net.peer_id(client)
	var mine: PlayerBody = host.body(CoopSession.HOST_ID)
	var theirs: PlayerBody = host.body(id)
	var own: PlayerBody = net.own_body(client)
	assert_eq(_keeper(host).stand.position, _keeper(client).stand.position, "the same stand on both")
	for index: int in tuning.pages:
		assert_eq(_keeper(host).pages[index].position, _keeper(client).pages[index].position)
	# A client cannot find a page by saying so.
	_keeper(client).pages[0].interacted.emit(own)
	await wait_process_frames(5)
	assert_false(_keeper(client).pages[0].found)
	assert_false(_keeper(host).pages[0].found)
	# The client's player finds one, the host's the rest.
	_keeper(host).pages[0].interacted.emit(theirs)
	assert_true(await wait_until(func() -> bool: return _keeper(client).pages[0].found, TIMEOUT_S), "found for the party")
	assert_eq(_keeper(client).stand.found, 1)
	# Not ready: the stand only says what it lacks, to whoever looked.
	var sent: int = _keeper(host).sent_count
	_keeper(host).stand.interacted.emit(mine)
	assert_false(_keeper(host).done)
	assert_eq(_keeper(host).sent_count, sent, "the host's own look is not sent")
	_keeper(host).stand.interacted.emit(theirs)
	assert_eq(_keeper(host).sent_count, sent + 1, "the client's is, to them alone")
	for index: int in range(1, tuning.pages):
		_keeper(host).pages[index].interacted.emit(mine)
	assert_true(await wait_until(func() -> bool: return _keeper(client).found_count() == tuning.pages, TIMEOUT_S))
	var late := await net.join(_setup)
	assert_not_null(late)
	if late == null:
		return
	assert_true(await wait_until(func() -> bool: return _keeper(late).found_count() == tuning.pages, TIMEOUT_S), "a joiner finds the count as it stands")
	# The client's player puts it together: the whole party learns.
	_keeper(host).stand.interacted.emit(theirs)
	assert_true(_keeper(host).done)
	assert_true(mine.crafter.knows(_recipe()), "the host's player")
	assert_true(theirs.crafter.knows(_recipe()), "the solver")
	assert_true(host.body(net.peer_id(late)).crafter.knows(_recipe()), "and the one who came late")
	assert_true(await wait_until(func() -> bool: return own.crafter.knows(_recipe()), TIMEOUT_S), "the client's own list has it")
	assert_true(await wait_until(func() -> bool: return _keeper(client).done and _keeper(late).done, TIMEOUT_S))
	assert_false(_keeper(client).stand.enabled)


func test_a_loan_reaches_the_clients_own_copy() -> void:
	var host := net.add_host()
	var client := await net.join()
	assert_not_null(client)
	if client == null:
		return
	assert_true(await net.settle())
	var id: int = net.peer_id(client)
	var theirs: PlayerBody = host.body(id)
	var own: PlayerBody = net.own_body(client)
	assert_false(own.crafter.oficio.lend(RECIPE, 2), "a client cannot lend itself a recipe")
	assert_true(theirs.crafter.oficio.lend(RECIPE, 2))
	assert_true(await wait_until(func() -> bool: return own.crafter.oficio.uses_left(RECIPE) == 2, TIMEOUT_S))
	assert_true(own.crafter.knows(_recipe()))
	assert_false(host.body(CoopSession.HOST_ID).crafter.knows(_recipe()), "the loan is the buyer's alone")
	assert_true(theirs.crafter.oficio.spend(RECIPE))
	assert_true(await wait_until(func() -> bool: return own.crafter.oficio.uses_left(RECIPE) == 1, TIMEOUT_S))
	assert_true(theirs.crafter.oficio.spend(RECIPE))
	assert_true(await wait_until(func() -> bool: return not own.crafter.knows(_recipe()), TIMEOUT_S), "and it ends on the client too")
