extends GutTest
## la-vuelta (coop-reconnect with what the islands thread built after it), offline in the shell with
## exactly 1 player: a companion at sea keeps its rider when that rider comes back under a new peer;
## Yunior's feeder no longer leads him once at sea; and only a companion still with the party speaks
## for it to the smugglers.

const PAPO: StringName = &"papo"
const YUNIOR: StringName = &"yunior"
const LANCHEROS: StringName = &"lancheros"
const OLD_PEER: int = 7

var rig: PeopleRig


func before_each() -> void:
	rig = PeopleRig.new(self, "test_la_vuelta")
	rig.before()


func after_each() -> void:
	rig.after()


# Companion `id` with the party, standing beside the lone player.
func _joined(shell: GameShell, id: StringName) -> CompanionKeeper.Member:
	var companions := CompanionKeeper.of(shell.session)
	companions._join(id, shell.session.body(1).global_position + Vector2(8.0, 0.0))
	return companions.members[id]


func test_a_companion_lands_with_a_rider_who_rejoined_at_sea() -> void:
	var shell := rig.shell()
	var companions := CompanionKeeper.of(shell.session)
	var member := _joined(shell, PAPO)
	var body := shell.session.body(1)
	member.where = CompanionKeeper.Where.ABOARD
	member.riders = [OLD_PEER] as Array[int]
	# The rider under OLD_PEER is back: here, as the lone player's own peer.
	shell.session.player_rebound.emit(OLD_PEER, 1, body)
	assert_eq(member.riders, [1] as Array[int], "the same rider")
	assert_eq(companions.aboard_with([1] as Array[int]), [PAPO] as Array[StringName], "drawn beside them")
	companions._land(member)
	assert_eq(member.where, CompanionKeeper.Where.ISLAND, "lands beside them")
	assert_eq(member.fate, EndingRoleData.NpcEndState.ANY, "not lost at sea")


func test_yunior_follows_who_is_left_while_his_feeder_is_at_sea() -> void:
	var shell := rig.shell()
	var companions := CompanionKeeper.of(shell.session)
	var member := _joined(shell, YUNIOR)
	var body := shell.session.body(1)
	member.feeder = body
	assert_eq(companions._feeder_of(member), body)
	(shell.session.get_node(^"Routes") as IslandRoutes).departed[1] = &"raft"
	assert_false(body.left_island, "not off the island by the travel's count yet")
	assert_null(companions._feeder_of(member), "at sea: the nearest player leads")


func test_only_a_companion_still_with_the_party_brings_the_deal() -> void:
	var shell := rig.shell()
	var smugglers := NpcKeeper.of(shell.session).smugglers
	var companions := CompanionKeeper.of(shell.session)
	var data := SmugglersData.of(LANCHEROS)
	shell.session.body(1).background_id = &"medico"
	assert_false(smugglers.party_deals(LANCHEROS))
	var id: StringName = data.deal_companions[0]
	var member := _joined(shell, id)
	assert_true(smugglers.party_deals(LANCHEROS), "%s is with the party" % id)
	companions._lost_at_sea(member)
	assert_true(companions.has_joined(id), "met this run")
	assert_false(companions.is_with_party(id))
	assert_false(smugglers.party_deals(LANCHEROS), "nobody speaks for them now")
