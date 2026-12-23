extends GutTest
## la-cangrejera-no-tapa with exactly 1 player, offline (player-movement "A nest is a thing"): the crab
## nest took the interact button from everything within a tile and a half, so the lone player who stood on
## a rope beside one was offered three seconds of kicking it in, and could not have the rope until they
## did. The nearest wins now; an animal to shoo still comes before the thing under it.

const THERE: Vector2i = Vector2i(3, 10)
const BESIDE: Vector2i = Vector2i(4, 10)

var rig: CreatureRig
var lone: PlayerBody
var nest: Creature


func before_each() -> void:
	rig = CreatureRig.make(self)
	rig.world.phase = DataEnums.DayPhase.DAY
	nest = rig.creature(&"crab_nest", THERE)
	lone = rig.player(BESIDE)


func _picked() -> Interactable:
	var around: Array[Interactable] = []
	for node: Node in get_tree().get_nodes_in_group(Interactable.GROUP):
		if rig.root.is_ancestor_of(node):
			around.append(node as Interactable)
	return InteractionPicker.pick(lone.global_position, around, lone)


func test_solo_what_lies_by_the_nest_is_picked_up() -> void:
	var rope: WorldItem = rig.pickup(&"rope", 1, BESIDE)
	assert_eq(_picked(), rope.interactable, "standing on the rope, E is the rope's")
	rope.interactable.use(lone)
	assert_eq(lone.inventory.count_id(&"rope"), 1, "with one press")
	assert_eq((nest.brain as Nest).state, Nest.State.QUIET, "and the nest is as it was")


func test_solo_the_nest_is_kicked_at_the_nest() -> void:
	rig.pickup(&"rope", 1, BESIDE)
	lone.global_position = nest.global_position
	assert_eq(_picked(), nest.interactable, "standing at the nest, E is the nest's")
	assert_eq(nest.interactable.prompt_id, &"kick_nest")


func test_an_animal_still_comes_before_what_it_sits_on() -> void:
	nest.interactable.enabled = false
	var gull: Creature = rig.creature(&"seagull", THERE)
	rig.pickup(&"rope", 1, BESIDE)
	assert_eq(_picked(), gull.interactable, "the gull is shooed first")


# lo-que-no-responde: a kick that would be refused says so before three seconds of holding.
func test_solo_too_tired_to_kick_reads_why() -> void:
	var words := HudText.load_default()
	lone.global_position = nest.global_position
	lone.meters.energy = 14.0
	assert_eq(InteractPrompt.waiting_lines(nest.interactable, lone, words, "es"), PackedStringArray(["Sin fuerzas: come o descansa."]))
	assert_false(nest.shoo(lone), "and refused it is")
	lone.meters.energy = 15.0
	assert_eq(InteractPrompt.waiting_lines(nest.interactable, lone, words, "es").size(), 0)
	assert_true(nest.shoo(lone))
