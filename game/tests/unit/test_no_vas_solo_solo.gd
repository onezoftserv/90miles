extends GutTest
## no-vas-solo (survival-meters "Company aboard") with exactly 1 player, offline (no hosting, no port, no second
## peer), through the real shell: the companion who sits beside the lone player on the raft is company there as they are
## ashore, once however many ride, and only for whoever rides with them.

const PAPO: StringName = &"papo"
const CHINO: StringName = &"el_chino"
const RAFT: StringName = &"raft"

var rig: PeopleRig
var shell: GameShell
var body: PlayerBody
var rows: AnimoAuraTable = AnimoAuraTable.standard()


func before_each() -> void:
	rig = PeopleRig.new(self, "test_no_vas_solo_solo")
	rig.before()
	shell = rig.shell()
	body = shell.session.body(1)
	assert_eq(shell.session.peer_ids().size(), 1, "exactly one player")
	assert_true(shell.session.multiplayer.get_peers().is_empty(), "no second peer")


func after_each() -> void:
	rig.after()


# `ids` ride the raft with the peers `riders`.
func _aboard(ids: Array[StringName], riders: Array[int] = [1]) -> void:
	var companions := NpcKeeper.of(shell.session).companions
	for id: StringName in ids:
		NpcKeeper.of(shell.session).talk_of(id)
		companions._join(id, body.global_position)
		var member: CompanionKeeper.Member = companions.members[id]
		member.where = CompanionKeeper.Where.ABOARD
		member.route_id = RAFT
		member.riders = riders
		member.body.free()


func test_solo_nobody_aboard_is_nobody() -> void:
	var sum := AnimoAuras.around(body)
	assert_false(sum.has(rows.company_id))
	assert_false(sum.keeps_company)


func test_solo_whoever_rides_with_papo_does_not_ride_alone() -> void:
	_aboard([PAPO])
	var sum := AnimoAuras.around(body)
	assert_true(sum.has(rows.company_id))
	assert_true(sum.keeps_company, "the night does not weigh as on somebody alone")
	assert_almost_eq(sum.morale_per_s, rows.aura(rows.company_id).morale_per_s, 0.0001, "what company gives ashore")
	var context := MeterContext.new()
	context.aura_keeps_company = sum.keeps_company
	context.phase = DataEnums.DayPhase.NIGHT
	context.teammate_nearby = false
	context.near_fire = false
	assert_false(context.alone_in_the_dark())


func test_solo_two_mates_are_one_company() -> void:
	_aboard([PAPO, CHINO])
	var sum := AnimoAuras.around(body)
	assert_eq(sum.ids.count(rows.company_id), 1)
	assert_almost_eq(sum.morale_per_s, rows.aura(rows.company_id).morale_per_s, 0.0001)


func test_solo_papo_with_a_dry_flask_is_no_company_at_sea_either() -> void:
	_aboard([PAPO])
	var member: CompanionKeeper.Member = NpcKeeper.of(shell.session).companions.members[PAPO]
	member.state.flask = 0.0
	var sum := AnimoAuras.around(body)
	assert_false(sum.has(rows.company_id))
	assert_almost_eq(sum.morale_per_s, 0.0, 0.0001, "nor does he sink anybody where nothing can be done for him")
	_aboard([CHINO])
	assert_true(AnimoAuras.around(body).has(rows.company_id), "El Chino is, beside him")


func test_solo_a_mate_who_sails_with_others_keeps_nobody_company_here() -> void:
	_aboard([PAPO], [2])
	assert_false(AnimoAuras.around(body).has(rows.company_id))
