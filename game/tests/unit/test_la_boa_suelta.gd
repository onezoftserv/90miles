extends GutTest
## la-boa-suelta, with exactly 1 player, offline: the majá never squeezes anyone to death. Its grab
## lets go in place of a squeeze that would leave the held player at or below its `spare_health`
## (15); above that, the hold is la-boa's (10 a second for up to 5 s).

var rig: CreatureRig
var data: CreatureData


func before_each() -> void:
	NetManager.start_solo()
	rig = CreatureRig.make(self)
	data = GameState.content.get_entry(&"creatures", &"boa") as CreatureData


func after_each() -> void:
	NetManager.leave()


func _grab(body: PlayerBody) -> HiddenAmbush:
	var boa := rig.creature(&"boa", Vector2i(3, 10))
	rig.run(data.windup_s + 0.25)
	var brain := boa.brain as HiddenAmbush
	assert_eq(brain.held(), body, "it grabbed them")
	return brain


func test_the_spare_is_data() -> void:
	assert_almost_eq(data.grab.spare_health, 15.0, 0.001)


func test_solo_held_low_it_lets_go_before_the_squeeze_that_would_pass_the_spare() -> void:
	var body := rig.player(Vector2i(4, 10))
	body.meters.health = 42.0
	var brain := _grab(body)
	rig.run(5.2)
	assert_almost_eq(body.meters.health, 22.0, 0.01, "two squeezes; a third would leave 12")
	assert_false(body.pinned, "let go")
	assert_false(body.meters.dead)
	assert_eq(brain.spared, 1)
	assert_eq(brain.state_name(), &"SINK", "it sinks as after any hold")


func test_solo_held_at_the_spare_it_lets_go_untouched() -> void:
	var body := rig.player(Vector2i(4, 10))
	body.meters.health = 12.0
	var brain := _grab(body)
	rig.run(1.2)
	assert_almost_eq(body.meters.health, 12.0, 0.01, "no squeeze at all")
	assert_false(body.pinned)
	assert_eq(brain.spared, 1)


func test_solo_held_twice_unmashed_from_full_health_lives() -> void:
	var body := rig.player(Vector2i(4, 10))
	var brain := _grab(body)
	rig.run(5.2)
	rig.run(data.retreat_time_s + data.windup_s + 0.5)
	assert_eq(brain.bites, 2, "it grabbed them again after its retreat")
	rig.run(5.2)
	rig.run(data.retreat_time_s + data.windup_s + 0.5)
	rig.run(5.2)
	assert_false(body.meters.dead, "the old hold took 100 in two grabs")
	assert_true(body.meters.health > data.grab.spare_health)
