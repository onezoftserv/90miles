extends GutTest
## lo-que-quedaba (art-pass "The sperm whale", "The rain pools"; weather-daynight "The fog's edge"): the
## last pieces of the 2026-12-22 art review. The whale is bigger than the raft, keeps clear of it, blows
## and goes down tail last; the fog is drawn as banks by its shader round the viewer; the pools are wide
## enough to be seen and lie flat. Exactly 1 player, offline.

const WHALE: CreatureData = preload("res://resources/creatures/cachalote.tres")
const TINT_SCENE: PackedScene = preload("res://scenes/world/day_night_tint.tscn")
const POOLS: Texture2D = preload("res://assets/art/structures/pocetas.png")


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()


func after_each() -> void:
	WeatherManager.stop()
	NetManager.leave()


static func _frame(animation: StringName, index: int) -> Image:
	var texture := WHALE.sprite_frames.get_frame_texture(animation, index) as AtlasTexture
	return texture.atlas.get_image().get_region(Rect2i(texture.region))


# The first drawn row of `picture` between columns `from` and `to`.
static func _top(picture: Image, from: int, to: int) -> int:
	for y: int in picture.get_height():
		for x: int in range(from, to):
			if picture.get_pixel(x, y).a > 0.0:
				return y
	return picture.get_height()


# --- the whale -----------------------------------------------------------------------------------

func test_the_whale_is_bigger_than_the_raft_and_blows_ahead() -> void:
	var idle: Image = _frame(&"idle", 0)
	var body: Rect2i = idle.get_used_rect()
	assert_gt(float(body.size.x), 3.0 * Crossing.TILE_PX, "longer than the raft is wide")
	var head: int = body.end.x - 10
	assert_lt(_top(idle, head, head + 6), _top(idle, body.position.x, body.position.x + 10), "its head stands higher than its tail")
	var breath: SpriteFrames = WHALE.sprite_frames
	assert_true(breath.get_animation_loop(&"breathe"))
	var blow: Image = _frame(&"breathe", 1)
	var width: int = idle.get_width()
	var front: int = width * 5 / 8
	assert_lt(_top(blow, front, width), _top(idle, front, width) - 8, "the blow goes well over its head")
	assert_almost_eq(_top(blow, 0, front), _top(idle, 0, front), 1, "and leaves from the front of it")


func test_the_whale_goes_down_tail_last_and_once() -> void:
	var frames: SpriteFrames = WHALE.sprite_frames
	assert_false(frames.get_animation_loop(&"dive"), "it dives once")
	var length_s: float = 0.0
	for index: int in frames.get_frame_count(&"dive"):
		length_s += frames.get_frame_duration(&"dive", index) / frames.get_animation_speed(&"dive")
	assert_lte(length_s, SurfaceDive.DIVE_S, "all of it before it is gone")
	assert_lt(_frame(&"dive", 1).get_used_rect().size.x, _frame(&"dive", 0).get_used_rect().size.x, "the head goes first")
	assert_lt(_frame(&"dive", 2).get_used_rect().position.y, _frame(&"dive", 1).get_used_rect().position.y, "then its flukes stand up")


func test_solo_the_whale_keeps_clear_of_the_raft() -> void:
	var crossing: Crossing = CrossingRig.make(self, &"raft", 1, 100.0, 60.0, [] as Array[RefCounted])
	var sure := WHALE.duplicate() as CreatureData
	var rule := WHALE.spawn_rules[0].duplicate() as CreatureSpawnRuleData
	rule.chance = 1.0
	sure.spawn_rules = [rule] as Array[CreatureSpawnRuleData]
	var riders := CrossingCreatures.attach(crossing, DataEnums.ChainFamily.COAST, DataEnums.DistanceBand.FAR, [sure] as Array[CreatureData])
	var deck: Rect2 = crossing.deck_rect()
	for index: int in 2:
		var at: Vector2 = riders.station(sure, index)
		var half: float = _frame(&"idle", 0).get_width() * 0.5
		assert_false(Rect2(at.x - half, at.y - 8.0, half * 2.0, 16.0).intersects(deck), "no part of it over the deck")
	var shark := load("res://resources/creatures/cornuda.tres") as CreatureData
	assert_almost_eq(absf(riders.station(shark, 0).x - crossing.deck_center().x), absf(riders.station(sure, 0).x - crossing.deck_center().x) - (WHALE.station_off_tiles - 2.0) * Crossing.TILE_PX, 0.01, "the others keep the two tiles they had")


# --- the fog -------------------------------------------------------------------------------------

func test_solo_the_fog_is_drawn_round_the_viewer_as_far_as_they_see() -> void:
	var tint := TINT_SCENE.instantiate()
	add_child_autofree(tint)
	WeatherManager.sky.start_at(200.0)
	WeatherManager.sky.weather.start_weather(&"neblina")
	WeatherManager.sky.advance(0.0)
	var overlay := tint.get_node(^"WeatherVfx/FogOverlay") as FogOverlay
	await wait_process_frames(2)
	var fog := overlay.material as ShaderMaterial
	assert_eq(fog.shader, FogOverlay.FOG_SHADER)
	var told: float = fog.get_shader_parameter(&"radius")
	assert_almost_eq(told, overlay.sight_tiles() * FogOverlay.TILE_PX, 0.01, "its edge is where sight ends")
	assert_eq(fog.get_shader_parameter(&"eye"), overlay.eye(overlay.visible_rect()).round())


# --- the pools -----------------------------------------------------------------------------------

func test_the_rain_pools_can_be_seen_and_lie_flat() -> void:
	var art := load("res://assets/art/structures/decor_art.tres") as DecorArtData
	var look: DecorLook = null
	for each: DecorLook in art.looks:
		if each.decor_id == &"pocetas":
			look = each
	assert_eq(look.texture, POOLS)
	assert_false(look.upright, "a player walks over their edges")
	assert_gte(POOLS.get_width(), 3 * int(Crossing.TILE_PX), "three tiles across")
