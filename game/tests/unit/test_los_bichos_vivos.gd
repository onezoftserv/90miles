extends GutTest
## los-bichos-vivos (art-pass "Feet push the ground", "Each animal in its own time", "Bodies glide on a client's
## screen", "Birds take off, land and dive"): the pure parts, stepped by hand, and the data every animal's
## motion comes from.

const FRAME: float = 1.0 / 60.0
const ART: CreatureArt = preload("res://assets/art/creatures/creature_art.tres")


func _creatures() -> Array[CreatureData]:
	var out: Array[CreatureData] = []
	for id: StringName in GameState.content.list_ids(&"creatures"):
		var data := GameState.content.get_entry(&"creatures", id) as CreatureData
		if data.sprite_frames != null:
			out.append(data)
	return out


func _sprite(id: StringName, animation: StringName) -> AnimatedSprite2D:
	var sprite := AnimatedSprite2D.new()
	sprite.sprite_frames = (GameState.content.get_entry(&"creatures", id) as CreatureData).sprite_frames
	add_child_autofree(sprite)
	sprite.play(animation)
	return sprite


# --- a client's glide -----------------------------------------------------------------------------

func test_a_place_fed_ten_times_a_second_is_drawn_without_a_hop_or_a_stop() -> void:
	var glide := DrawnGlide.new()
	var raw := Vector2(100.0, 50.0)
	assert_eq(glide.follow(raw, FRAME), Vector2.ZERO, "the first place seen is taken as it is")
	var least: float = INF
	var most: float = 0.0
	for i: int in 120:
		if i % 6 == 0:
			raw.x += 8.0
		var off: Vector2 = glide.follow(raw, FRAME)
		assert_lte(off.length(), 10.0, "never far behind")
		if i >= 12:
			least = minf(least, glide.travel_px)
			most = maxf(most, glide.travel_px)
	assert_gt(least, 0.5, "80 px a second, and it never stands still between two places")
	assert_lte(most, 2.0, "nor hops")
	for i: int in 12:
		glide.follow(raw, FRAME)
	assert_eq(glide.at, raw, "it comes to where the body stopped")


func test_a_long_jump_and_a_strikes_leap_are_taken_at_once() -> void:
	var glide := DrawnGlide.new()
	glide.follow(Vector2.ZERO, FRAME)
	assert_eq(glide.follow(Vector2(60.0, 0.0), FRAME), Vector2.ZERO, "no walk is 60 px long")
	assert_eq(glide.follow(Vector2(90.0, 0.0), FRAME, true), Vector2.ZERO, "asked to")
	assert_ne(glide.follow(Vector2(120.0, 0.0), FRAME), Vector2.ZERO)


# --- the pace of its pictures ---------------------------------------------------------------------

func test_the_same_ground_gives_the_same_step_at_any_speed() -> void:
	var entry := ART.entry(&"land_crab")
	var seen: Array[int] = []
	for px_a_frame: float in [0.25, 0.5, 1.0]:
		var sprite := _sprite(&"land_crab", &"move")
		var pace := CreaturePace.new(&"Crab7")
		pace.show(sprite, entry, &"move", 0.0, 0.0, FRAME, true)
		for i: int in roundi(40.0 / px_a_frame):
			pace.show(sprite, entry, &"move", 0.0, px_a_frame, FRAME, false)
		seen.append(sprite.frame)
		assert_true(sprite.is_playing())
		assert_eq(sprite.speed_scale, 0.0, "no clock turns its legs")
	assert_eq(seen[1], seen[0], "40 px on, the same foot is down")
	assert_eq(seen[2], seen[0])


func test_no_walk_changes_its_pictures_faster_than_twelve_a_second() -> void:
	var entry := ART.entry(&"land_crab")
	var sprite := _sprite(&"land_crab", &"move")
	var pace := CreaturePace.new(&"Crab7")
	pace.show(sprite, entry, &"move", 0.0, 0.0, FRAME, true)
	var changes: int = 0
	var last: int = sprite.frame
	for i: int in 60:
		pace.show(sprite, entry, &"move", 0.0, 6.0, FRAME, false)
		changes += 1 if sprite.frame != last else 0
		last = sprite.frame
	assert_between(changes, 11, 12, "360 px in a second: still twelve pictures")
	pace.show(sprite, entry, &"move", 0.0, 0.0, FRAME, false)
	assert_eq(sprite.frame, last, "and none while it goes nowhere")


func test_a_pack_is_never_in_step_and_a_name_is_the_same_on_every_peer() -> void:
	var phases: Array[float] = []
	for index: int in 8:
		var name := StringName("Creature%d" % (index + 1))
		phases.append(CreaturePace.new(name).phase)
		assert_eq(CreaturePace.new(name).phase, phases[index])
		assert_eq(CreaturePace.new(name).rate, CreaturePace.new(name).rate)
		assert_between(CreaturePace.new(name).rate, 0.9, 1.1)
	phases.sort()
	for index: int in 7:
		assert_gt(phases[index + 1] - phases[index], 0.03, "two of eight neighbours never start together")


func test_a_rest_is_uneven() -> void:
	var entry := ART.entry(&"land_crab")
	var sprite := _sprite(&"land_crab", &"idle")
	var pace := CreaturePace.new(&"Crab3")
	pace.show(sprite, entry, &"idle", 0.0, 0.0, FRAME, true)
	var frames: SpriteFrames = sprite.sprite_frames
	var holds: Array[float] = []
	for i: int in 8:
		sprite.frame = (sprite.frame + 1) % 4
		pace.show(sprite, entry, &"idle", 0.0, 0.0, FRAME, false)
		var hold_s: float = 1.0 / frames.get_animation_speed(&"idle") / sprite.speed_scale
		if sprite.frame % 2 == 0:
			holds.append(hold_s)
			assert_between(hold_s, entry.idle_rest_s.x / 1.1, entry.idle_rest_s.y / 0.9)
		else:
			assert_between(hold_s, 0.22, 0.3, "a look round is a quarter of a second")
	assert_gt(holds.max() - holds.min(), 0.1, "no two rests alike")


func test_a_windups_picture_follows_the_windup() -> void:
	var entry := ART.entry(&"land_crab")
	var sprite := _sprite(&"land_crab", &"windup")
	var pace := CreaturePace.new(&"Crab3")
	var seen: Array[int] = []
	for windup: float in [0.05, 0.4, 0.7, 1.0]:
		pace.show(sprite, entry, &"windup", windup, 0.0, FRAME, windup == 0.05)
		seen.append(sprite.frame)
	assert_eq(seen, [0, 1, 2, 2] as Array[int], "low, claws up, claws wide and held")


# --- a bird's height ------------------------------------------------------------------------------

func _fly(flight: BirdFlight, seconds: float, target: float, diving: bool = false) -> Array[float]:
	var heights: Array[float] = []
	for i: int in roundi(seconds / FRAME):
		flight.step(FRAME, target, diving, true, 0.0)
		heights.append(flight.height_px)
	return heights


func test_a_bird_crouches_climbs_and_comes_down() -> void:
	var flight := BirdFlight.new(CreaturePace.new(&"Gull1"))
	flight.step(FRAME, 15.0, false, true, 0.0)
	assert_eq(flight.height_px, 15.0, "first seen in the air, it is in the air")
	var down: Array[float] = _fly(flight, 0.5, 0.0)
	assert_eq(down[down.size() - 1], 0.0)
	for index: int in range(1, down.size()):
		assert_lte(down[index], down[index - 1], "straight down")
		assert_lte(down[index - 1] - down[index], 2.0, "never a drop in one frame")
	flight.step(FRAME, 15.0, false, true, 0.0)
	assert_true(flight.crouching())
	assert_eq(flight.low_px, 2.0, "it crouches first")
	var up: Array[float] = _fly(flight, 0.5, 15.0)
	assert_eq(up[up.size() - 1], 15.0)
	for index: int in range(1, up.size()):
		assert_gte(up[index], up[index - 1])
		assert_eq(up[index], roundf(up[index]), "whole pixels")


func test_a_dive_meets_the_water_once_and_comes_out_of_it() -> void:
	var flight := BirdFlight.new(CreaturePace.new(&"Pelican1"))
	_fly(flight, 0.1, 15.0)
	var splashes: int = 0
	var parts: Array[int] = []
	for i: int in 36:
		flight.step(FRAME, 15.0, true, true, 0.0)
		splashes += 1 if flight.splashed else 0
		if not parts.has(flight.dive_part()):
			parts.append(flight.dive_part())
		if flight.dive_part() == BirdFlight.Dive.SPLASH:
			assert_eq(flight.height_px, 0.0, "the splash is on the water, not in the air")
	assert_eq(splashes, 1)
	assert_eq(parts, [0, 1, 2, 3] as Array[int], "folded, down, the splash, out")
	var after: Array[float] = _fly(flight, 0.5, 15.0)
	assert_eq(after[after.size() - 1], 15.0)


func test_a_bird_that_holds_its_place_goes_round_it() -> void:
	var flight := BirdFlight.new(CreaturePace.new(&"Gull1"))
	flight.step(FRAME, 15.0, false, true, 0.0)
	var places: Dictionary[Vector2, bool] = {}
	var ways: Dictionary[Vector2, bool] = {}
	for i: int in 360:
		flight.step(FRAME, 15.0, false, false, 0.0)
		places[flight.drift] = true
		ways[flight.heading] = true
		assert_lte(absf(flight.drift.x), 5.0)
		assert_lte(absf(flight.drift.y), 4.0)
	assert_gt(places.size(), 12)
	assert_true(ways.has(Vector2.LEFT) and ways.has(Vector2.RIGHT), "it looks where it flies")
	for i: int in 30:
		flight.step(FRAME, 15.0, false, true, 0.0)
	assert_eq(flight.drift, Vector2.ZERO, "and is on its own place again as it goes on")


# --- the data -------------------------------------------------------------------------------------

func test_every_animals_motion_names_pictures_its_sheet_has() -> void:
	for data: CreatureData in _creatures():
		var entry := ART.entry(data.id)
		var names: PackedStringArray = data.sprite_frames.get_animation_names()
		var bases: PackedStringArray = []
		for name: String in names:
			bases.append(CreaturePace.base_name(name))
		if entry.stride_px > 0.0:
			var walks: bool = false
			for gait: String in entry.gait:
				walks = walks or bases.has(gait)
			assert_true(walks or data.id == &"fisherman_dog", "%s has a stride and a walk" % data.id)
		for state: StringName in entry.after:
			assert_true(names.has(String(state)) and names.has(String(entry.after[state])), "%s: %s, then %s" % [data.id, state, entry.after[state]])
		if entry.glide_frame >= 0:
			assert_true(bases.has("move"), "%s flies" % data.id)
		if not entry.dive_state.is_empty():
			assert_true(names.has(String(entry.dive_state)), "%s dives" % data.id)


func test_every_animal_that_warns_warns_with_its_body() -> void:
	for data: CreatureData in _creatures():
		if data.windup_s <= 0.0 or data.id == &"stray_dog":
			continue
		assert_eq(ART.entry(data.id).tell, CreatureArtEntry.Tell.BODY, "%s: no icon floats over an animal with a body" % data.id)


func test_the_small_pieces_are_tracked_effects_with_four_pictures_at_no_more_than_twelve_a_second() -> void:
	for kind: StringName in BeastFx.NAMES:
		assert_eq(BeastFx.FRAMES.get_frame_count(kind), 4)
		assert_lte(BeastFx.FRAMES.get_animation_speed(kind), 12.0)
		assert_false(BeastFx.FRAMES.get_animation_loop(kind))
