extends GutTest
## el-golpe: what a swing shows and how a moray's bite sounds. The tool in hand is drawn sweeping
## with the swing's arc (a bare hand draws the arc alone), the moray's bite as it sinks plays its own
## snap and splash (`moray_bite`, in the alarm tier like the shark's lunge), and the art lines the
## task list still held open are already on main (the patrol boat's hull frames, the dolphin pod,
## the moray's frames, the swing sound). With exactly 1 player, offline.

func _arc(weapon: Texture2D, toward: Vector2) -> SwingArc:
	var arc := SwingArc.new()
	arc.direction = toward
	arc.weapon = weapon
	add_child_autofree(arc)
	return arc


func test_the_tool_sweeps_with_the_arc() -> void:
	var spear := GameState.content.get_entry(&"items", &"spear") as ItemData
	var arc := _arc(spear.sprite, Vector2.RIGHT)
	var start: Vector2 = arc.weapon_point()
	arc._process(arc.life_s * 0.9)
	var late: Vector2 = arc.weapon_point()
	assert_gt(start.distance_to(late), 6.0, "it moves through the swing")
	assert_gt(late.x, 0.0, "on the side swung at")
	assert_lt(start.y, late.y, "from above to below, swinging right")


func test_a_bare_hand_draws_the_arc_alone() -> void:
	var arc := _arc(null, Vector2.LEFT)
	assert_null(arc.weapon_point())


func test_the_moray_snaps_as_it_sinks() -> void:
	var morena := GameState.content.get_entry(&"creatures", &"morena") as CreatureData
	assert_eq(morena.state_sound_ids.get(&"SINK", &""), &"moray_bite")
	assert_eq(morena.state_sound_ids.get(&"RISE", &""), &"moray_rise", "its rise is unchanged")
	var bank := load("res://resources/sound_bank.tres") as SoundBank
	var found: bool = false
	for entry: Resource in bank.entries:
		if entry.get(&"id") == &"moray_bite":
			found = true
			assert_not_null(entry.get(&"stream"))
			assert_false(entry.get(&"loop"))
	assert_true(found, "in the bank")


func test_the_art_the_task_list_waited_for_is_there() -> void:
	var guards := load("res://assets/art/creatures/guardacostas_art.tres") as GuardacostasArt
	assert_not_null(guards.hull_frames, "the patrol boat's hull")
	var sightings := load("res://assets/art/creatures/sighting_art.tres") as SightingArt
	assert_not_null(sightings.dolphin_pod, "the dolphin pod")
	var morena := GameState.content.get_entry(&"creatures", &"morena") as CreatureData
	assert_not_null(morena.sprite_frames, "the moray's frames")
