extends GutTest
## pod-a-nado: on a dolphin route's crossing the pod swims beside the riders, drawn from the
## sighting's pod frames out of step; on any other route the pod look draws nothing. Solo and offline:
## one player, no peer.

const DOLPHIN_ROUTE: String = "res://resources/routes/dolphins.tres"
const RAFT_ROUTE: String = "res://resources/routes/raft.tres"


func test_the_crossing_scene_has_the_pod_under_the_deck() -> void:
	var crossing := (load("res://scenes/crossing/crossing.tscn") as PackedScene).instantiate() as Crossing
	add_child_autofree(crossing)
	var pod := crossing.get_node_or_null(^"Pod") as CrossingPodLook
	assert_not_null(pod, "every crossing has its pod look")
	var deck := crossing.get_node(^"Deck") as Node2D
	assert_lt(pod.z_index, deck.z_index, "the pod swims under the deck and the riders")
	assert_false(pod.showing(), "no route yet, no pod")
	crossing.route = load(RAFT_ROUTE) as RouteData
	assert_false(pod.showing(), "a raft has no pod")
	crossing.route = load(DOLPHIN_ROUTE) as RouteData
	assert_true(pod.showing(), "the dolphins swim with their riders")


func test_the_pods_are_out_of_step_and_loop() -> void:
	var pod := CrossingPodLook.new()
	add_child_autofree(pod)
	var art := SightingArt.standard()
	assert_eq(art.crossing_pod_offsets.size(), 2, "a pod on each side")
	assert_not_null(pod.frame_at(0, 0.0))
	assert_ne(pod.frame_at(0, 0.0), pod.frame_at(1, 0.0), "out of step")
	var count: int = art.dolphin_pod.get_frame_count(SightingArt.POD_SWIM)
	var loop_s: float = count / art.dolphin_pod.get_animation_speed(SightingArt.POD_SWIM)
	assert_eq(pod.frame_at(0, loop_s + 0.01), pod.frame_at(0, 0.01), "the loop repeats")
