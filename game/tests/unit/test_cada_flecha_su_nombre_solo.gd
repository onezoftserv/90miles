extends GutTest
## cada-flecha-su-nombre: the false arrow of whoever sees things stands where the true one would, off a friend's name too;
## in a corner the raft's arrow keeps its picture; an arrow lands on no strip of health; two friends who fall in one place
## have a name each, and so do three who walk together; the smoke inland steps off a friend's name; and a line written
## with no room for whoever was watched goes when somebody else is. With exactly 1 player, offline, there is no name to step
## off, and all of it stands where it always did.

const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
const HUD_SCENE: PackedScene = preload("res://scenes/ui/run_hud.tscn")
const FRAME: float = 1.0 / 60.0
const NEAR: int = 7

var session: CoopSession
var hud: RunHud
var me: PlayerBody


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
	hud = HUD_SCENE.instantiate() as RunHud
	add_child(hud)


func after_each() -> void:
	hud.free()
	Letra.size = Letra.Size.NORMAL
	WeatherManager.sky.weather.rolls_enabled = true
	WeatherManager.stop()
	NetManager.leave()


# --- the false arrow --------------------------------------------------------------------------------------

func test_solo_a_window_takes_the_false_arrow_away_as_it_does_the_true_one() -> void:
	_bind(true)
	await wait_process_frames(2)
	for octant: int in SiteArrow.DIRECTIONS.size():
		_see_arrow(octant)
		hud.site_arrow.avoid = func() -> Array[Rect2]: return []
		var usual: Rect2 = SiteArrow.place(SiteArrow.CENTRE + Vector2(SiteArrow.DIRECTIONS[octant]) * 1000.0)
		assert_eq(hud.aparecidos.arrow_rect(), usual, "alone there is nothing to step off")
		hud.site_arrow.avoid = func() -> Array[Rect2]: return [usual] as Array[Rect2]
		assert_eq(hud.aparecidos.arrow_rect(), Rect2())
		assert_eq(hud.aparecidos.arrow_picture_rect(), Rect2())


func test_the_false_arrow_steps_off_a_friends_name() -> void:
	_bind(false)
	var friend: PlayerBody = await _friend(NEAR, "Balsera")
	for octant: int in [0, 4, 6] as Array[int]:
		_see_arrow(octant)
		var usual: Rect2 = SiteArrow.place(SiteArrow.CENTRE + Vector2(SiteArrow.DIRECTIONS[octant]) * 1000.0)
		await _name_at(friend, usual.get_center())
		var words: Rect2 = hud.name_rects(true)[0]
		assert_true(words.intersects(usual), "their name is where the arrow would be")
		assert_true(hud.aparecidos.arrow_rect().has_area())
		assert_false(hud.aparecidos.arrow_rect().intersects(words), "octant %d" % octant)
		assert_true(hud.aparecidos.arrow_picture_rect().has_area())
		assert_false(hud.aparecidos.arrow_picture_rect().intersects(words), "its picture, octant %d" % octant)


# --- the raft's arrow -------------------------------------------------------------------------------------

func test_in_a_corner_the_arrow_keeps_its_picture() -> void:
	_bind(false)
	await wait_process_frames(2)
	var windows: Array[Rect2] = []
	hud.site_arrow.avoid = func() -> Array[Rect2]: return windows
	hud.site_arrow.strips = func() -> Array[Rect2]: return windows
	var frame: Rect2 = SiteArrow.frame
	for right: bool in [false, true] as Array[bool]:
		var usual := Rect2(Vector2(frame.end.x - 9.0 - 11.0 if right else frame.position.x + 11.0, frame.position.y), SiteArrow.ARROW_SIZE)
		# A name on the arrow and on the corner beside it: the way out is the other one.
		var words := Rect2(usual.position + Vector2(-2.0 if right else -31.0, -4.0), Vector2(42.0, 14.0))
		hud.site_arrow.over_heads = func() -> Array[Rect2]: return [words] as Array[Rect2]
		var octant: int = 7 if right else 5
		var places: Array[Rect2] = hud.site_arrow.places_of(usual, octant)
		assert_false(places[0].intersects(words), "%s off %s" % [places[0], words])
		assert_true(places[1].has_area(), "with its picture")
		assert_false(places[1].intersects(words))
		assert_eq(places[1], SiteArrow.picture_place(places[0], SiteArrow.DIRECTIONS[octant]))


func test_an_arrow_that_steps_off_a_name_lands_on_no_strip_of_health() -> void:
	_bind(false)
	var site := Node2D.new()
	site.name = &"RaftSite"
	session.add_child(site)
	var friend: PlayerBody = await _friend(NEAR, "Balsera")
	for to: Vector2 in [Vector2(1900.0, 180.0), Vector2(-1300.0, 180.0)] as Array[Vector2]:
		site.global_position = me.global_position + to - _on_hud(me)
		for off: float in [-8.0, 0.0, 8.0] as Array[float]:
			await _name_at(friend, SiteArrow.place(to).get_center() + Vector2(0.0, off))
			assert_eq(hud.strip_rects().size(), 1)
			for read: Rect2 in hud.over_head_rects():
				assert_false(hud.site_arrow._rect.intersects(read), "the arrow, towards %s" % to)
				assert_false(hud.site_arrow.picture_rect().intersects(read), "its picture, towards %s" % to)


# --- the arrows to friends --------------------------------------------------------------------------------

func test_two_who_fall_in_one_place_have_a_name_each() -> void:
	_bind(false)
	for size: Letra.Size in [Letra.Size.NORMAL, Letra.Size.LARGE] as Array[Letra.Size]:
		Letra.size = size
		var names: PackedStringArray = ["Balsera", "Balsero"]
		for i: int in names.size():
			var friend: PlayerBody = await _friend(NEAR + i, names[i])
			friend.meters.downed = true
		for to: Vector2 in [Vector2(1900.0, 200.0), Vector2(-1300.0, 200.0), Vector2(330.0, -900.0), Vector2(330.0, 1900.0)] as Array[Vector2]:
			for i: int in names.size():
				await _stand(session.body(NEAR + i), to + Vector2(4.0 * i, 0.0))
			_each_says(names.size(), "down, towards %s" % to)
		for i: int in names.size():
			session.body(NEAR + i).meters.downed = false


func test_three_who_walk_together_have_a_name_each() -> void:
	_bind(false)
	for size: Letra.Size in [Letra.Size.NORMAL, Letra.Size.LARGE] as Array[Letra.Size]:
		Letra.size = size
		for names: PackedStringArray in [PackedStringArray(["Yuni", "Papo", "Wendy"]), PackedStringArray(["María", "Mirta", "Moncho"])] as Array[PackedStringArray]:
			for i: int in names.size():
				await _friend(NEAR + i, names[i])
			for to: Vector2 in [Vector2(1900.0, 200.0), Vector2(-1300.0, 200.0), Vector2(330.0, -900.0), Vector2(330.0, 1900.0)] as Array[Vector2]:
				for i: int in names.size():
					await _stand(session.body(NEAR + i), to + Vector2(4.0 * i, 0.0))
				_each_says(names.size(), "%s, towards %s" % [names, to])


func test_with_no_place_off_the_names_the_arrow_to_a_friend_stays() -> void:
	_bind(false)
	var friend: PlayerBody = await _friend(NEAR, "Balsera")
	await _stand(friend, Vector2(1900.0, 200.0))
	var usual: Rect2 = hud.teammate_pointers.pointer_of(NEAR).rect
	hud.teammate_pointers.over_heads = func() -> Array[Rect2]: return [ChangeFloats.VIEW]
	for down: bool in [false, true] as Array[bool]:
		friend.meters.downed = down
		await wait_process_frames(2)
		var mark: TeammatePointers.Mark = hud.teammate_pointers.pointer_of(NEAR)
		assert_not_null(mark, "the way to a friend is always told")
		# Twice as large for the moment after they fell.
		assert_almost_eq(mark.rect.get_center().y, usual.get_center().y, 1.0)
		assert_false(mark.name_rect.has_area(), "and nothing is written on what is there")


# --- the smoke, the rag and the lines over a body --------------------------------------------------------

func test_solo_the_smoke_stands_where_it_did_and_with_a_name_there_beside_it() -> void:
	_bind(true)
	await wait_process_frames(2)
	var nothing: Array[Rect2] = []
	for sign: EdgeSign in [hud.smoke, hud.rag] as Array[EdgeSign]:
		assert_eq(sign.over_heads.call(), nothing, "alone nobody has a name over them")
		sign.avoid = func() -> Array[Rect2]: return []
		var usual: Rect2 = sign._edge_rect(Vector2(1900.0, 180.0), hud.smoke.tuning.size_px)
		assert_true(usual.has_area())
		var words := Rect2(usual.get_center() - Vector2(20.0, 5.0), Vector2(40.0, 10.0))
		sign.over_heads = func() -> Array[Rect2]: return [words] as Array[Rect2]
		var aside: Rect2 = sign._edge_rect(Vector2(1900.0, 180.0), hud.smoke.tuning.size_px)
		assert_true(aside.has_area())
		assert_false(aside.intersects(words))
		assert_eq(aside.position.x, usual.position.x, "along its edge")
		sign.over_heads = func() -> Array[Rect2]: return [EdgeSign.FRAME] as Array[Rect2]
		assert_eq(sign._edge_rect(Vector2(1900.0, 180.0), hud.smoke.tuning.size_px), usual, "with no place it stays")


func test_a_line_with_no_room_goes_when_somebody_else_is_watched() -> void:
	_bind(false)
	var first: PlayerBody = await _friend(NEAR, "Balsera")
	var second: PlayerBody = await _friend(NEAR + 1, "Balsero")
	me.meters.health = 0.0
	me.meters.dead = true
	hud.spectate.update()
	hud.spectate._watched = first
	await wait_process_frames(2)
	var floats: ChangeFloats = hud.floats
	floats.set_process(false)
	floats.step(FRAME)
	floats.avoid = func() -> Array[Rect2]: return [ChangeFloats.VIEW]
	first.global_position = me.global_position
	floats.float_over(first, "+9 Sed", Color.WHITE)
	for _step: int in 10:
		floats.step(FRAME)
	assert_eq(floats.texts_over(first), PackedStringArray(["+9 Sed"]), "their meters are the ones on show")
	hud.spectate._watched = second
	assert_eq(hud.metered_body(), second)
	for _step: int in 12:
		floats.step(FRAME)
	assert_eq(floats.texts_over(first), PackedStringArray(), "it would be read as the other's thirst")


func _bind(alone: bool) -> void:
	hud.bind(session, CoopSession.HOST_ID, alone)
	hud.prompt.set_physics_process(false)


func _see_arrow(octant: int) -> void:
	var seen := Aparecidos.Phantom.new()
	seen.kind = Aparecidos.Kind.FALSE_ARROW
	seen.octant = octant
	hud.aparecidos.set_process(false)
	hud.aparecidos._shown = seen


# Every one of the `count` friends off the picture has an arrow with words of its own, and none touches another.
func _each_says(count: int, what: String) -> void:
	var marks: Array[TeammatePointers.Mark] = hud.teammate_pointers.pointers()
	assert_eq(marks.size(), count, what)
	var said: PackedStringArray = []
	for mark: TeammatePointers.Mark in marks:
		assert_true(mark.name_rect.has_area(), "one is nobody's: %s" % what)
		assert_does_not_have(said, mark.player_name, what)
		said.append(mark.player_name)
		for other: TeammatePointers.Mark in marks:
			if other != mark:
				assert_false(mark.name_rect.intersects(other.name_rect), what)
				assert_false(mark.name_rect.intersects(other.rect), what)
				assert_false(mark.rect.intersects(other.rect), what)


func _on_hud(thing: Node2D) -> Vector2:
	return hud.world_to_hud(thing.get_global_transform_with_canvas().origin)


# A hurt friend, so their name shows.
func _friend(peer: int, called: String) -> PlayerBody:
	if session.body(peer) == null:
		session._add_player(peer)
	session.roster[peer] = called
	var friend: PlayerBody = session.body(peer)
	friend.player_input.enabled = false
	friend.set_physics_process(false)
	friend.meters.health = 40.0
	(friend.get_node(^"NameTag") as NameTag).player_name = called
	await wait_process_frames(2)
	return friend


# The camera is on this player: where their friend stands on the picture is where they stand on the island.
func _stand(friend: PlayerBody, at: Vector2) -> void:
	friend.global_position = me.global_position + at - _on_hud(me)
	friend.reset_physics_interpolation()
	await wait_process_frames(3)


# `friend` stands where the middle of their name is at `at`.
func _name_at(friend: PlayerBody, at: Vector2) -> void:
	await _stand(friend, at)
	friend.global_position.y += at.y - hud.name_rects()[0].get_center().y
	friend.reset_physics_interpolation()
	await wait_process_frames(3)
