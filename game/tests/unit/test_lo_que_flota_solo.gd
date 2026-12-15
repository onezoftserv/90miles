extends GutTest
## lo-que-flota with exactly 1 player, offline: a rider at the deck edge takes a passing fuel drum, a
## dry blackout lamp and a flare into the inventory (crossing "Flotsam"), and the take prompt names
## each by the item's own name.

const K := CrossingBeat.Kind

var tuning: CrossingTuning


func before_each() -> void:
	tuning = CrossingTuning.standard()


func _east_edge(crossing: Crossing, body: PlayerBody) -> void:
	var deck := crossing.deck_rect()
	body.global_position = Vector2(deck.end.x - 1.0, deck.get_center().y)


func _take(item: StringName) -> void:
	var piece: int = tuning.flotsam_items.find(item)
	assert_gt(piece, -1, "%s is a flotsam piece" % item)
	var crossing := CrossingRig.make(self, &"raft", 1, 100.0, 60.0, [CrossingBeat.create(40.0, K.FLOTSAM, 3, piece)])
	var body := crossing.body_of(1)
	var data := GameState.content.get_entry(&"items", item) as ItemData
	assert_eq(crossing.flotsam_name(0, "es"), data.get_display_name("es"), "the prompt names the %s" % item)
	var before: int = body.inventory.count_id(item)
	_east_edge(crossing, body)
	CrossingRig.run(crossing, 39.8 - crossing.elapsed_s)
	CrossingRig.hold(crossing, body, 0.5)
	CrossingRig.release(crossing, body)
	assert_eq(body.inventory.count_id(item), before + 1, "one more %s" % item)
	assert_true(crossing.taken.has(0), "the %s is taken" % item)


func test_solo_takes_a_drifting_fuel_drum() -> void:
	_take(&"bidon")


func test_solo_takes_a_drifting_dry_lamp() -> void:
	_take(&"chismosa_seca")


func test_solo_takes_a_drifting_flare() -> void:
	_take(&"flare")
