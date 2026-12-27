class_name CrossingCalls
extends RefCounted
## lo-que-dice-la-mar (crossing "A call its reader can obey"): the words of the calls that depend on what
## the reader rides and where they are. A rope is only named where there is one and it helps: the shared
## deck of a vessel a squall throws riders from. On a board there is nothing to tie to, on a vessel whose
## route no squall dumps from (RouteData.dump_triggers) nobody goes in, and a swimmer ties, shoos and
## paddles nothing. The one place that picks them: the HUD's row and the cutter's lines both ask here, and
## no route is named by id. Pure: it reads the crossing and returns a pair, Spanish then English.

enum Footing {
	## On the shared vessel's deck.
	DECK,
	## On a board of their own.
	BOARD,
	## In the water, their vessel still afloat to climb back on.
	OVERBOARD,
	## In the water with nothing to climb on: a swum crossing, or a vessel that broke.
	ADRIFT,
}


## Where rider `peer` of `crossing` is.
static func footing(crossing: Crossing, peer: int) -> Footing:
	if crossing.rider_state(peer) == Crossing.Rider.IN_WATER:
		return Footing.OVERBOARD if crossing.vessel_of(peer).intact() else Footing.ADRIFT
	return Footing.BOARD if crossing.is_board_route() else Footing.DECK


static func in_water(crossing: Crossing, peer: int) -> bool:
	return crossing.rider_state(peer) == Crossing.Rider.IN_WATER


## al-caido-lo-suyo: whether `peer` lies on the deck with no strength, or died: they can warn the rest and nothing else.
static func is_down(crossing: Crossing, peer: int) -> bool:
	var body := crossing.body_of(peer)
	return body != null and (body.meters.downed or body.meters.last_stand or body.meters.dead)


## Whether a squall throws the untied riders of `route` in.
static func squall_throws(route: RouteData) -> bool:
	return route != null and route.dump_triggers.has(RouteData.DumpTrigger.SQUALL)


## The squall's near call as `peer` reads it.
static func squall(crossing: Crossing, peer: int, text: CrossingText) -> PackedStringArray:
	if in_water(crossing, peer):
		return text.squall_swim
	if not squall_throws(crossing.route):
		return text.squall_boat
	if crossing.is_board_route():
		return text.squall_board
	return text.squall_near_tied if crossing.rider_state(peer) == Crossing.Rider.TIED or is_down(crossing, peer) else text.squall_near


## Whether the squall's call still asks something of `peer`: to tie down, or to be ready to climb back
## on. One that asks nothing (more) is said once.
static func squall_asks(crossing: Crossing, peer: int) -> bool:
	return crossing.rider_state(peer) == Crossing.Rider.ABOARD and squall_throws(crossing.route) and crossing.vessel_of(peer).intact()


## Whether a shark takes `peer` when it finds them in the water: one who bleeds or is spent.
static func shark_wants(crossing: Crossing, peer: int) -> bool:
	var body := crossing.body_of(peer)
	return body != null and (body.meters.has_status(DataEnums.Status.BLEEDING) or body.meters.energy < crossing.tuning.shark_energy_threshold)


## A fin's call from the `east` or the west as `peer` reads it; `boss`, the tiger's. A swimmer shoos
## nothing: with a vessel beside them they climb; with none, the words are the shark's own rule (it takes
## a swimmer who bleeds or is spent, PatrolCircleStrike.qualifies, and passes the rest by). cada-tabla-su-aleta: on a
## board there is nowhere to go, and a step further is the water; one at somebody else's board (`mine` false) is theirs
## to shoo, and its side is not the reader's.
static func fin(crossing: Crossing, peer: int, east: bool, boss: bool, text: CrossingText, mine: bool = true) -> PackedStringArray:
	match footing(crossing, peer):
		Footing.OVERBOARD:
			if boss:
				return text.boss_swim_east if east else text.boss_swim_west
			return text.fin_swim_east if east else text.fin_swim_west
		Footing.ADRIFT:
			# lo-que-no-responde: "if you're not bleeding" is no news to one who is.
			if shark_wants(crossing, peer):
				if boss:
					return text.boss_wants_east if east else text.boss_wants_west
				return text.fin_wants_east if east else text.fin_wants_west
			if boss:
				return text.boss_adrift_east if east else text.boss_adrift_west
			return text.fin_adrift_east if east else text.fin_adrift_west
		Footing.BOARD:
			if not mine:
				return text.boss_board_other if boss else text.fin_board_other
			if boss:
				return text.boss_board_east if east else text.boss_board_west
			return text.fin_board_east if east else text.fin_board_west
	if boss:
		return text.boss_east if east else text.boss_west
	return text.fin_east if east else text.fin_west


## The cutter's warning as the crossing starts. A cutter whose warning says nothing of hiding has one for
## everybody. a-su-hora: in fog no light finds anybody, so there is nothing to hide from.
static func cutter_warning(crossing: Crossing, peer: int, tuning: CutterTuning) -> PackedStringArray:
	if CrossingCutter.fogged() and not tuning.warn_fog.is_empty():
		return tuning.warn_fog
	var words := PackedStringArray()
	if in_water(crossing, peer):
		words = tuning.warn_start_swim
	elif crossing.is_board_route():
		words = tuning.warn_start_board
	return words if not words.is_empty() else tuning.warn_start


## segunda-lectura: whether the cutter's warning now says how to hide: not in fog, nor one that has a single page for
## everybody.
static func cutter_warning_asks(tuning: CutterTuning) -> bool:
	return not (CrossingCutter.fogged() and not tuning.warn_fog.is_empty()) and not tuning.warn_start_board.is_empty()


## The riders' shout as the cutter shows from the `east` or the west.
static func cutter_called(crossing: Crossing, peer: int, tuning: CutterTuning, east: bool) -> PackedStringArray:
	if CrossingCutter.fogged() and not tuning.called_fog_east.is_empty():
		return tuning.called_fog_east if east else tuning.called_fog_west
	if in_water(crossing, peer):
		var text := CrossingText.standard()
		return text.cutter_swim_east if east else text.cutter_swim_west
	if crossing.is_board_route():
		return tuning.called_board_east if east else tuning.called_board_west
	return tuning.called_east if east else tuning.called_west


## The riders' shout once it has seen them. A swimmer has to be back aboard to paddle; one whose own
## board broke has nothing to paddle, and the light is on somebody else's.
static func cutter_spotted(crossing: Crossing, peer: int, tuning: CutterTuning) -> PackedStringArray:
	match footing(crossing, peer):
		Footing.OVERBOARD:
			return CrossingText.standard().cutter_swim_spotted
		Footing.ADRIFT:
			return CrossingText.standard().cutter_adrift_spotted
	return tuning.spotted


## What the riders of a vessel that broke for good read. A living carrier (the turtle) dives.
static func broke(crossing: Crossing, text: CrossingText) -> PackedStringArray:
	return text.dived_swim if carrier_lives(crossing) else text.broke_swim


## Whether what carries the riders is alive.
static func carrier_lives(crossing: Crossing) -> bool:
	return crossing.route != null and crossing.route.vessel == DataEnums.Vessel.TURTLE
