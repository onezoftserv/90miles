extends GutTest
## ni-la-flecha: the arrow to the raft and its little picture step off the name over a friend's head, along the edge they
## are on, and stay where they were when there is no place. With exactly 1 player, offline, there is no name to step off.

const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
const HUD_SCENE: PackedScene = preload("res://scenes/ui/run_hud.tscn")
const FRIEND: int = 7

var session: CoopSession
var hud: RunHud
var me: PlayerBody
var site: Node2D


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	session = SESSION_SCENE.instantiate() as CoopSession
	session.spawn_points = [Vector2(320.0, 180.0)] as Array[Vector2]
	add_child_autofree(session)
	session.start()
	me = session.body(CoopSession.HOST_ID)
	me.player_input.enabled = false
	site = Node2D.new()
	site.name = &"RaftSite"
	session.add_child(site)


func after_each() -> void:
	hud.free()
	Letra.size = Letra.Size.NORMAL
	WeatherManager.sky.weather.rolls_enabled = true
	WeatherManager.stop()
	NetManager.leave()


func test_solo_the_arrow_is_where_the_way_to_the_raft_leaves_the_picture() -> void:
	_watch(true)
	me.meters.health = 40.0
	for to: Vector2 in [Vector2(320.0, -900.0), Vector2(1900.0, 220.0), Vector2(-900.0, 150.0), Vector2(500.0, 1900.0)] as Array[Vector2]:
		await _point_at(to)
		assert_eq(hud.site_arrow._rect, SiteArrow.place(_on_hud(site)), "towards %s" % to)
		assert_true(hud.site_arrow.picture_rect().has_area(), "with its picture")


func test_the_arrow_and_its_picture_step_off_a_friends_name() -> void:
	_watch(false)
	for size: Letra.Size in [Letra.Size.NORMAL, Letra.Size.LARGE] as Array[Letra.Size]:
		Letra.size = size
		var friend: PlayerBody = await _friend("Balsera")
		for to: Vector2 in [Vector2(320.0, -900.0), Vector2(1900.0, 180.0), Vector2(-1300.0, 180.0)] as Array[Vector2]:
			await _point_at(to)
			var usual: Rect2 = SiteArrow.place(_on_hud(site))
			for on: Vector2 in [Vector2.ZERO, Vector2(0.0, 10.0), Vector2(12.0, 5.0), Vector2(-12.0, 5.0)] as Array[Vector2]:
				# Their name lies on the arrow, or on the picture beside it.
				await _name_at(friend, usual.get_center() + on)
				var words: Rect2 = hud.name_rects(true)[0]
				var arrow: Rect2 = hud.site_arrow._rect
				assert_true(hud.site_arrow.shown(), "the way to the raft is always told")
				assert_false(arrow.intersects(words), "the arrow, towards %s, the name at %s" % [to, words])
				assert_true(hud.site_arrow.picture_rect().has_area(), "with its picture")
				assert_false(hud.site_arrow.picture_rect().intersects(words), "its picture, towards %s" % to)
				assert_true(arrow.position.x == usual.position.x or arrow.position.y == usual.position.y, "along the same edge")
				assert_lt(arrow.position.distance_to(usual.position), 60.0, "near where the way leaves the picture")


func test_with_no_place_beside_the_name_the_arrow_stays() -> void:
	_watch(false)
	await _point_at(Vector2(320.0, -900.0))
	var usual: Rect2 = SiteArrow.place(_on_hud(site))
	hud.site_arrow.over_heads = func() -> Array[Rect2]: return [Rect2(100.0, 90.0, 440.0, 20.0)] as Array[Rect2]
	await wait_process_frames(2)
	assert_true(hud.site_arrow.shown())
	assert_eq(hud.site_arrow._rect, usual)
	assert_false(hud.site_arrow.picture_rect().has_area(), "and its picture, which would lie on the name too, goes")


func _watch(alone: bool) -> void:
	hud = HUD_SCENE.instantiate() as RunHud
	add_child(hud)
	hud.bind(session, CoopSession.HOST_ID, alone)
	hud.prompt.set_physics_process(false)


# The raft is at `to` in the picture, off it.
func _point_at(to: Vector2) -> void:
	site.global_position = me.global_position + to - _on_hud(me)
	await wait_process_frames(3)
	site.global_position += to - _on_hud(site)
	await wait_process_frames(2)


func _on_hud(thing: Node2D) -> Vector2:
	return hud.world_to_hud(thing.get_global_transform_with_canvas().origin)


# A hurt friend, so their name shows.
func _friend(called: String) -> PlayerBody:
	if session.body(FRIEND) == null:
		session._add_player(FRIEND)
	session.roster[FRIEND] = called
	var friend: PlayerBody = session.body(FRIEND)
	friend.player_input.enabled = false
	friend.set_physics_process(false)
	friend.meters.health = 40.0
	(friend.get_node(^"NameTag") as NameTag).player_name = called
	await wait_process_frames(2)
	return friend


# `friend` stands where the middle of their name is at `at`.
func _name_at(friend: PlayerBody, at: Vector2) -> void:
	friend.global_position = me.global_position + at - _on_hud(me)
	friend.reset_physics_interpolation()
	await wait_process_frames(3)
	friend.global_position.y += at.y - hud.name_rects()[0].get_center().y
	friend.reset_physics_interpolation()
	await wait_process_frames(3)
