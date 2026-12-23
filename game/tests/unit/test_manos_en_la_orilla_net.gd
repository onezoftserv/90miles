extends GutTest
## manos-en-la-orilla (ui-shell "Free hands ashore are told a job"): four players on one island (NetHarness).
## Whoever has something to do reads nothing; whoever has not reads one job at a time, not the same one as
## the friend beside them, each once an island.

const SITE_SCENE: PackedScene = preload("res://scenes/structures/build_site.tscn")
const NOTICE_SCENE: PackedScene = preload("res://scenes/ui/hud_notice.tscn")
const SPAWNS: Array[Vector2] = [Vector2(32.0, 48.0), Vector2(48.0, 48.0), Vector2(64.0, 48.0), Vector2(80.0, 48.0)]

var net: NetHarness


func before_each() -> void:
	net = NetHarness.new(self)


func after_each() -> void:
	net.teardown()


func _setup(session: CoopSession) -> void:
	session.spawn_points = SPAWNS.duplicate()
	var site := SITE_SCENE.instantiate() as BuildSite
	site.name = &"RaftSite"
	site.recipe = GameState.content.get_entry(&"recipes", &"raft") as RecipeData
	site.synced = true
	site.structure_name = &"Raft"
	site.position = IslandLayout.cell_center(Vector2i(4, 4))
	session.add_child(site)


func _four() -> Array[CoopSession]:
	var all: Array[CoopSession] = [net.add_host(_setup)]
	for i: int in 3:
		all.append(await net.join(_setup))
	assert_true(await net.settle())
	net.silence_input()
	return all


func _jobs(session: CoopSession, peer: int) -> ShoreJobs:
	var notice := NOTICE_SCENE.instantiate() as HudNotice
	session.add_child(notice)
	var jobs := ShoreJobs.new()
	jobs.set_process(false)
	session.add_child(jobs)
	jobs.bind(session, peer, notice)
	return jobs


# Free for `seconds`, reading nothing meanwhile.
func _wait(jobs: ShoreJobs, seconds: float) -> void:
	for i: int in ceili(seconds / ShoreJobs.MAX_FRAME_S) + 1:
		jobs.notice.clear()
		jobs.step(ShoreJobs.MAX_FRAME_S)


func _complete(host: CoopSession, site_only: bool = true) -> void:
	var site := host.get_node(^"RaftSite") as BuildSite
	site.put_in(site.recipe.inputs)
	assert_true(site_only and site.inputs_complete())


func test_whoever_has_an_errand_reads_nothing() -> void:
	var all := await _four()
	var jobs := _jobs(all[0], 1)
	_wait(jobs, 60.0)
	assert_eq(jobs.told, [] as Array[ShoreJobs.Job], "there is wood to fetch")
	_complete(all[0])
	_wait(jobs, 60.0)
	assert_eq(jobs.told, [] as Array[ShoreJobs.Job], "and then a raft to work on")


func test_the_others_read_different_jobs_on_their_own_screens() -> void:
	var all := await _four()
	_complete(all[0])
	var peers: Array[int] = all[0].peer_ids()
	var first: Array[ShoreJobs.Job] = []
	for session: CoopSession in all.slice(1):
		var peer: int = net.peer_id(session)
		assert_true(await wait_until(func() -> bool: return (session.get_node(^"RaftSite") as BuildSite).inputs_complete(), 3.0))
		var jobs := _jobs(session, peer)
		_wait(jobs, jobs.tuning.quiet_s - 1.0)
		assert_eq(jobs.told.size(), 0, "not at once")
		_wait(jobs, 1.0)
		assert_eq(jobs.told.size(), 1, "one, once their hands have been free a while")
		if not jobs.told.is_empty():
			first.append(jobs.told[0])
		assert_gt(peers.find(peer), 0)
	first.sort()
	assert_eq(first, [ShoreJobs.Job.DRINK, ShoreJobs.Job.FOOD, ShoreJobs.Job.FOOD] as Array[ShoreJobs.Job],
			"nobody to look out for and no raft to mend yet: food and drink")


func test_each_job_is_said_once_an_island() -> void:
	var all := await _four()
	_complete(all[0])
	var last: int = all[0].peer_ids()[3]
	var jobs := _jobs(all[0], last)
	_wait(jobs, 300.0)
	var once: Array[ShoreJobs.Job] = []
	for job: ShoreJobs.Job in jobs.told:
		assert_does_not_have(once, job)
		once.append(job)
	assert_gt(once.size(), 1)
	var told: int = once.size()
	all[0].terrain = TerrainQuery.new()
	_wait(jobs, 60.0)
	assert_between(jobs.told.size(), 1, told, "on another island they are said again")


func test_a_thirsty_friend_comes_first_for_whoever_has_a_drink() -> void:
	var all := await _four()
	_complete(all[0])
	var ids: Array[int] = all[0].peer_ids()
	var jobs := _jobs(all[0], ids[1])
	all[0].body(ids[2]).meters.thirst = 20.0
	assert_ne(jobs.next_job(), ShoreJobs.Job.THIRSTY, "with nothing to give them, nothing is said")
	all[0].body(ids[1]).inventory.add(&"coco", 1)
	assert_eq(jobs.next_job(), ShoreJobs.Job.THIRSTY)
	assert_string_contains(jobs.line_of(ShoreJobs.Job.THIRSTY, "es"), all[0].player_name(ids[2]))
	all[0].body(ids[2]).inventory.add(&"coco", 1)
	assert_ne(jobs.next_job(), ShoreJobs.Job.THIRSTY, "they have their own")


# palabra-de-balsero: a drink is what still helps when it has done its work, and a coconut is thrown by whoever has one.
func test_sea_water_and_a_noni_send_nobody_to_a_friend() -> void:
	var all: Array[CoopSession] = [net.add_host(_setup), await net.join(_setup)]
	assert_true(await net.settle())
	net.silence_input()
	var host := all[0]
	var me := host.body(1)
	var friend := host.body(net.peer_id(all[1]))
	var jobs := _jobs(host, 1)
	friend.meters.thirst = 20.0
	for no_drink: StringName in [&"seawater_cup", &"rum", &"cerveza", &"oysters"] as Array[StringName]:
		me.inventory.add(no_drink, 1)
		assert_false(jobs._is_open(ShoreJobs.Job.THIRSTY), String(no_drink))
		assert_eq(jobs._carried(DataEnums.Meter.THIRST), 0, String(no_drink))
	assert_gt(jobs._carried(DataEnums.Meter.HUNGER), 0, "oysters are food")
	me.inventory.add(&"noni", 1)
	assert_eq(jobs._playmate(), 0, "a noni is no coconut")
	me.inventory.add(&"coco", 1)
	assert_true(jobs._is_open(ShoreJobs.Job.THIRSTY))
	assert_eq(jobs._playmate(), net.peer_id(all[1]))


func test_what_the_whole_party_carries_counts() -> void:
	var all := await _four()
	var ids: Array[int] = all[0].peer_ids()
	var jobs := _jobs(all[0], ids[1])
	all[0].body(ids[0]).inventory.add(&"coco", 3)
	assert_string_contains(jobs.line_of(ShoreJobs.Job.DRINK, "es"), "3/4")
	all[0].body(ids[3]).inventory.add(&"coco", 1)
	assert_ne(jobs.next_job(), ShoreJobs.Job.DRINK, "a drink for each of the four")
	assert_eq(jobs.line_of(ShoreJobs.Job.PLAY, "es").count("%"), 0)


func test_asleep_down_or_reading_nobody_is_told_anything() -> void:
	var all := await _four()
	_complete(all[0])
	var ids: Array[int] = all[0].peer_ids()
	var jobs := _jobs(all[0], ids[1])
	var body := all[0].body(ids[1])
	assert_true(jobs.is_free())
	body.rest_state = PlayerBody.REST_SIESTA
	assert_false(jobs.is_free())
	body.rest_state = 0
	jobs.notice.show_line("Algo", 2.0)
	assert_false(jobs.is_free(), "a line on the row goes first")
	jobs.notice.clear()
	body.meters.downed_time_left_s = 60.0
	body.meters.downed = true
	assert_false(jobs.is_free())
