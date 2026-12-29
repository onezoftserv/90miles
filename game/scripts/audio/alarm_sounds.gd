class_name AlarmSounds
extends Node
## los-avisos: one per peer, under the run's HUD beside HandSounds. Each frame it reads what this peer already holds
## and plays what a player should not have to look at a bar to know:
## - Its own player going down, on their last stand (a loop), dead, up again; thirsty, hungry, hurt, worn out, dizzy with
##   the sun, out of breath in the water; a wound that starts and one that is cured; robbed.
## - un-no-tambien-se-oye: at sea, out of breath is the last seconds of strength in the water, and who is in it does not
##   yawn: tired is told once they are out, if they still are.
## - A teammate falling, wherever they are: that one is for running.
## - al-lado: a friend's signal lost and found again, wherever they are, and for a guest the host's (never solo).
##   con-el-oido-puesto: that one as the row on the screen has it, and back only once the line holds.
## - Night on its way, and what the guards kept.
## - What goes right: a skill, a recipe, a new animal, a way off, a page, a favour, a companion who joins (or is
##   lost), a feat and a boss; and, lo-callado, a plant the party can put a name to. que-la-musica-respire: a level that a
##   landing gives waits for the picture, and for the name of the act if there is a new one.
## - lo-callado: food in its own player's bag that has turned: a fly comes to have a look.
## - con-el-oido-puesto: a pencil now and then while its own player studies an animal for the libreta.
## - recien-llegao: the last seconds of a whole party on the ground, for each of them; and the record of a keepsake that
##   this run has completed for its own player.
## Two warnings of the body never fall on each other: the worse one waits for no one and the other is said after.
## What was so when a run was joined or gone on with makes no sound. It writes nothing to the session, adds no synced
## property and draws no random number, so it never changes the simulation, and it is the same solo and offline.

## How a player was last seen.
enum Standing { UP, DOWN, DEAD }

## A page of the libreta this soon after other news is that news written down; a player got up by a promise this soon
## after it was kept hears the promise.
const PAGE_AFTER_NEWS_S: float = 0.8
const PROMISE_S: float = 0.5

var session: CoopSession = null
## The peer whose player this is.
var local_peer: int = CoopSession.HOST_ID
var tuning: AlarmSoundTuning = null
## Plays what this notices, around this peer's player.
var out := CueOut.new()
var phase_source: Callable = func() -> DataEnums.DayPhase: return WeatherManager.phase()
## que-la-musica-respire: the HUD's miles, or null (a test, a peer with no HUD).
var miles: JourneyRow = null

# By peer: how each player was last seen.
var _standing := ChangeWatch.new()
# By peer: whether their signal is gone (this peer's own row: the host's, as a guest). con-el-oido-puesto: and when the
# line to the host was last seen cut.
var _signal := ChangeWatch.new()
var _cut_s: float = -INF
var _body: PlayerBody = null
var _practica: Practica = null
var _oficio: Oficio = null
var _thirst: ThresholdCue = null
var _hunger: ThresholdCue = null
var _health: ThresholdCue = null
var _energy: ThresholdCue = null
var _dizzy: bool = false
var _winded: bool = false
# un-no-tambien-se-oye: whether its player is in the water of a crossing, since when they are, or are not, and whether they
# were told that their strength runs out.
var _in_sea: bool = false
var _wet_s: float = -INF
var _gasped: bool = false
var _flags: int = 0
var _was_dusk: bool = false
# lo-callado: by item id, how many the own bag holds loose and how far the worst of them has turned (Spoilage.State),
# as last seen; and the seconds until a fly may come again.
var _food: Dictionary[StringName, Vector2i] = {}
var _fly_s: float = 0.0
# The warnings waiting their turn, and the seconds until the next may be said.
var _waiting: Array[StringName] = []
var _quiet_s: float = 0.0
var _npcs: NpcKeeper = null
var _companions: CompanionKeeper = null
# Each companion's fate as last seen, by NPC id.
var _fates: Dictionary[StringName, int] = {}
var _album: AlbumKeeper = null
var _plants: IdentifyKeeper = null
var _card: LibretaCard = null
# Seconds this has listened, when the last news was heard, and the words of the libreta's page that waits its turn.
var _now_s: float = 0.0
var _news_s: float = -INF
var _page: String = ""
var _promise_s: float = -INF
# con-el-oido-puesto: seconds until a new animal is told (below 0: none is), and until the pencil is heard again.
var _animal_s: float = -1.0
var _pencil_s: float = 0.0
# que-la-musica-respire: whether a level the player reached is still to be told.
var _leveled: bool = false
# recien-llegao: the keepsakes whose record this run had completed when last looked at, when they are looked at next, when
# one was completed that is still to be told (INF for none), since when nothing keeps it waiting, and when a deed was last
# celebrated by itself and somebody last died.
var _records: Array[StringName] = []
var _look_s: float = 0.0
var _deed_s: float = INF
var _clear_s: float = INF
var _cheered_s: float = -INF
var _mourned_s: float = -INF
var _bound: bool = false


func _init() -> void:
	name = "AlarmSounds"


func _process(delta: float) -> void:
	step(EarClock.s(delta))


func _exit_tree() -> void:
	out.hush()


## Follows `run_session` from now on as `peer_id`'s player, with that peer's row of miles if it has one.
func bind(run_session: CoopSession, peer_id: int, hud_miles: JourneyRow = null) -> void:
	session = run_session
	local_peer = peer_id
	miles = hud_miles
	if tuning == null:
		tuning = AlarmSoundTuning.standard()
	out.bind(run_session, peer_id)
	_standing.settle_s = tuning.settle_s
	_signal.settle_s = tuning.settle_s
	_thirst = ThresholdCue.new(tuning.thirst_low_at, tuning.thirst_rearm_above)
	_hunger = ThresholdCue.new(tuning.low_at, tuning.rearm_above)
	_health = ThresholdCue.new(tuning.low_at, tuning.rearm_above)
	_energy = ThresholdCue.new(tuning.low_at, tuning.rearm_above)
	_was_dusk = phase_source.call() == DataEnums.DayPhase.DUSK
	session.route_found.connect(_on_news.bind(tuning.way_id).unbind(1))
	session.feat_heard.connect(_on_feat)
	session.player_rebound.connect(_on_rebound)
	if session.capture != null:
		session.capture.confiscation_shown.connect(_on_confiscated)
	_bound = true
	step(0.0)


## One frame of reading, `delta` seconds after the last.
func step(delta: float) -> void:
	if not _bound or not is_instance_valid(session):
		return
	_now_s += delta
	_follow_body()
	_step_party()
	_step_signals()
	_step_meters()
	_step_wounds()
	_step_food(delta)
	_step_dusk()
	_step_keepers()
	_step_companions()
	_step_animal(delta)
	_step_level()
	_step_notes(delta)
	_step_page()
	_step_record()
	_quiet_s = maxf(_quiet_s - delta, 0.0)
	if _quiet_s <= 0.0 and not _waiting.is_empty():
		_quiet_s = tuning.gap_s
		out.play(_waiting.pop_front())


# Whether a change seen now is news, and not what a joined or resumed run already had.
func _settled() -> bool:
	return _now_s > tuning.settle_s


# --- this player's body ---------------------------------------------------------------------------

func _follow_body() -> void:
	var body: PlayerBody = session.body(local_peer)
	if body == _body:
		return
	if is_instance_valid(_body):
		_body.robbed.disconnect(_on_robbed)
		_unhook(_body.meters, &"promise_kept", _on_promise_kept)
	_unhook(_practica, &"leveled", _on_leveled)
	_unhook(_oficio, &"learned", _on_learned)
	_body = body
	_practica = null
	_oficio = null
	_waiting.clear()
	_leveled = false
	_food.clear()
	for cue: ThresholdCue in [_thirst, _hunger, _health, _energy]:
		cue.reset()
	if not is_instance_valid(_body):
		out.ask(tuning.last_stand_id, 0.0)
		return
	_dizzy = _body.meters.sunstroke
	_winded = _body.winded
	_flags = _body.meters.status_flags
	_body.robbed.connect(_on_robbed)
	_body.meters.promise_kept.connect(_on_promise_kept)
	_practica = Practica.of(_body)
	_oficio = Oficio.of(_body)
	if _practica != null:
		_practica.leveled.connect(_on_leveled)
	if _oficio != null:
		_oficio.learned.connect(_on_learned)


func _step_meters() -> void:
	if not is_instance_valid(_body):
		return
	var meters: SurvivalMeters = _body.meters
	var well: bool = not meters.dead and not meters.downed and not meters.last_stand
	out.ask(tuning.last_stand_id, _last_stand())
	# Each value is read every frame, so one that fell while they were down is not told as they get up.
	var thirsty: bool = _thirst.observe(meters.thirst)
	var hungry: bool = _hunger.observe(meters.hunger)
	var hurt: bool = _health.observe(meters.health)
	var drowning: bool = _step_sea()
	# In the sea their energy is their breath, and has its own word. Nobody yawns over a landing's tune either. But whoever
	# joins learns under the dark of the arrival how tired they already were, and that is no news.
	var arriving: bool = not _settled() or ScreenFade.opens_over(self)
	var dry: bool = not _in_sea and _now_s - _wet_s >= tuning.splash_s and (meters.energy > tuning.low_at or arriving or not ScreenFade.hides(self))
	var tired: bool = dry and _energy.observe(meters.energy) and not arriving
	var dizzy: bool = meters.sunstroke and not _dizzy
	var winded: bool = _body.winded and not _winded
	_dizzy = meters.sunstroke
	_winded = _body.winded
	if not well or not _settled():
		return
	# The worst first: they are said one at a time.
	for pair: Array in [[hurt, tuning.health_id], [winded, tuning.winded_id], [dizzy, tuning.sunstroke_id], [thirsty, tuning.thirst_id], [hungry, tuning.hunger_id], [tired, tuning.tired_id]]:
		if pair[0]:
			_warn(pair[1])
	# Of all of them this one alone has its seconds counted: it goes before whatever is waiting its turn.
	if drowning:
		_waiting.push_front(tuning.winded_id)


# un-no-tambien-se-oye: whether its player, in the water of a crossing, is to be told now that their strength runs out: when
# the row on the screen says it (Crossing.strength_left_s, INF for whoever floats without any), once for each time they are in.
func _step_sea() -> bool:
	var crossing: Crossing = Crossing.ridden_by(session, local_peer)
	var in_sea: bool = crossing != null and crossing.rider_state(local_peer) == Crossing.Rider.IN_WATER
	var runs_out: bool = in_sea and crossing.strength_left_s(local_peer) <= CrossingText.standard().drown_lead_s
	if in_sea != _in_sea:
		_in_sea = in_sea
		_wet_s = _now_s
		_gasped = false
		# What still waits its turn belongs to where they were. A yawn is kept for when they are out.
		_waiting.erase(tuning.winded_id)
		if _waiting.has(tuning.tired_id):
			_waiting.erase(tuning.tired_id)
			_energy.arm()
	elif _gasped and not runs_out and _waiting.has(tuning.winded_id):
		# Down, or afloat without strength, before it was said.
		_waiting.erase(tuning.winded_id)
		_gasped = false
	# Whoever comes back to a run in the water is told once they can hear it: they may still climb out.
	if not runs_out or _gasped or not _settled() or _now_s - _wet_s < tuning.splash_s:
		return false
	_gasped = true
	return true


# How loud the seconds this player has left to save themselves are: alone, or recien-llegao on the ground with nobody
# standing who could come (UsePlan.may_stand_self), where there are many of them. Nobody drinks at sea, in the
# guard's hands or while the scene of a party that was caught plays.
func _last_stand() -> float:
	var meters: SurvivalMeters = _body.meters
	if meters.dead or _body.captive or _body.taken:
		return 0.0
	if meters.last_stand:
		return 1.0
	if not meters.downed or session.off_island(local_peer) or not UsePlan.may_stand_self(_body, session):
		return 0.0
	return 1.0 if meters.downed_time_left_s <= tuning.last_stand_loud_s else tuning.last_stand_far


func _step_wounds() -> void:
	if not is_instance_valid(_body):
		return
	var now: int = _body.meters.status_flags
	var was: int = _flags
	_flags = now
	if now == was or not _settled() or _body.meters.dead:
		return
	for status: int in tuning.status_ids:
		if (now & (1 << status)) != 0 and (was & (1 << status)) == 0:
			_warn(tuning.status_ids[status])
	for status: int in tuning.cured:
		if (was & (1 << status)) != 0 and (now & (1 << status)) == 0:
			out.play(tuning.better_id)
			return


# lo-callado: what turns is told by kind and not by slot, because stacks move; and only while no more of it came in,
# because old food picked up or handed over was old already. What is tied up in a bundle no fly can get at.
func _step_food(delta: float) -> void:
	_fly_s = maxf(_fly_s - delta, 0.0)
	if not is_instance_valid(_body) or _body.inventory == null:
		return
	var bag: Inventory = _body.inventory
	var now: Dictionary[StringName, Vector2i] = {}
	for slot: InventorySlot in bag.slots:
		if not slot.is_empty() and bag.spoils(slot.item_id):
			var had: Vector2i = now.get(slot.item_id, Vector2i.ZERO)
			now[slot.item_id] = Vector2i(had.x + slot.count, maxi(had.y, Spoilage.state(bag.item_for(slot.item_id), slot)))
	var turned: int = Spoilage.State.FRESH
	for id: StringName in now:
		if _food.has(id) and now[id].y > _food[id].y and now[id].x <= _food[id].x:
			turned = maxi(turned, now[id].y)
	_food = now
	if turned == Spoilage.State.FRESH or _fly_s > 0.0 or not _settled() or _somebody_lies():
		return
	_fly_s = tuning.turned_gap_s
	out.play(tuning.turned_id, 0.0, 0.0, tuning.rotten_pitch if turned == Spoilage.State.PODRIDO else 1.0)


# Whether anybody is down or, with `or_dead`, dead: no fly makes a joke of that.
func _somebody_lies(or_dead: bool = true) -> bool:
	for peer: int in session.peer_ids():
		var body: PlayerBody = session.body(peer)
		if not is_instance_valid(body):
			continue
		var meters: SurvivalMeters = body.meters
		if or_dead if meters.dead else (meters.downed or meters.last_stand):
			return true
	return false


# One warning at a time, each once.
func _warn(id: StringName) -> void:
	if not id.is_empty() and not _waiting.has(id):
		_waiting.append(id)


func _on_robbed(_item_id: StringName, thief: StringName) -> void:
	out.play(tuning.robbers.get(thief, tuning.robbed_id))


func _on_promise_kept() -> void:
	_promise_s = _now_s


# que-la-musica-respire: told on the next look, when a landing that gave it has drawn its screen.
func _on_leveled(_skill: DataEnums.Skill, _level: int) -> void:
	if _settled():
		_leveled = true


# A landing's own tune plays under the dark, then comes the name of a new act, and then this. The landing that ends the
# run takes the HUD with it: its tune says it all, and the summary has the skills.
func _step_level() -> void:
	if not _leveled or ScreenFade.hides(self):
		return
	if is_instance_valid(miles) and miles.announcing() and miles.announced_s() < tuning.skill_after_act_s:
		return
	_leveled = false
	if _is_up() and not session.run_over:
		_on_news(tuning.skill_id)


# Whether its player stands: whoever it has got the better of has other things to hear.
func _is_up() -> bool:
	return is_instance_valid(_body) and not (_body.meters.dead or _body.meters.downed or _body.meters.last_stand)


func _on_learned(_recipe_id: StringName) -> void:
	_on_news(tuning.recipe_id)


# --- the party ------------------------------------------------------------------------------------

func _step_party() -> void:
	var here: Array[int] = []
	for peer: int in session.peer_ids():
		var body: PlayerBody = session.body(peer)
		if not is_instance_valid(body):
			continue
		here.append(peer)
		var meters: SurvivalMeters = body.meters
		if not meters.died.is_connected(_on_died):
			meters.died.connect(_on_died.bind(peer))
		var now: int = Standing.DEAD if meters.dead else (Standing.DOWN if meters.downed or meters.last_stand else Standing.UP)
		_tell_standing(peer, body, now)
	_standing.keep_only(here)


# What `peer`'s player is `now`, told if it is news: a run gone on with, or a friend whose first news comes a moment
# after them, only says how things stand.
func _tell_standing(peer: int, body: PlayerBody, now: int) -> void:
	var change: int = roundi(_standing.observe(peer, now, _now_s))
	if change == 0:
		return
	var own: bool = peer == local_peer
	var side: float = 0.0 if own else out.bearing(body.global_position)
	match now:
		Standing.DOWN:
			if change > 0:
				out.play(tuning.self_down_id if own else tuning.mate_down_id, 0.0, side)
		Standing.DEAD:
			_mourned_s = _now_s
			out.play(tuning.died_id, 0.0 if own else tuning.mate_db, side)
		Standing.UP:
			if not own or _now_s - _promise_s > PROMISE_S:
				out.play(tuning.up_id, 0.0 if own else tuning.mate_db, side)


# At once, and not on the next look: the death that ends a run takes the HUD with it, and this listener too.
func _on_died(peer: int) -> void:
	var body: PlayerBody = session.body(peer) if is_instance_valid(session) else null
	if is_instance_valid(body):
		_tell_standing(peer, body, Standing.DEAD)


# A friend who says nothing and is then given up is one signal lost, and a kept place taken again is one signal back.
# Whoever is taken out of the run while away makes no sound: nobody came back.
func _step_signals() -> void:
	var here: Array[int] = []
	for peer: int in session.peer_ids():
		var body: PlayerBody = session.body(peer)
		if not is_instance_valid(body):
			continue
		here.append(peer)
		var own: bool = peer == local_peer
		var away: bool = _is_cut(body) if own else session.is_dropped(peer) or session.is_silent(peer)
		var change: float = _signal.observe(peer, 1.0 if away else 0.0, _now_s)
		if change != 0.0:
			out.play(tuning.signal_gone_id if change > 0.0 else tuning.signal_back_id, 0.0, 0.0 if own else out.bearing(body.global_position))
	_signal.keep_only(here)


# con-el-oido-puesto: whether a guest's own line is cut, one way or both, as the row on the screen asks (HostWatch). A
# line that comes and goes is one cut line until it has been good for a while.
func _is_cut(body: PlayerBody) -> bool:
	if body.net.is_cut_off():
		_cut_s = _now_s
	return _now_s - _cut_s < tuning.signal_good_s


# They come back under a new peer id, and are still the friend who was gone.
func _on_rebound(old_peer: int, new_peer: int, _of: PlayerBody) -> void:
	_signal.move(old_peer, new_peer)


func _step_companions() -> void:
	var keeper: CompanionKeeper = CompanionKeeper.of(session)
	if keeper != _companions:
		_companions = keeper
		_fates.clear()
		if keeper != null:
			for id: StringName in keeper.members:
				_fates[id] = keeper.members[id].fate
	if _companions == null:
		return
	for id: StringName in _companions.members:
		var fate: int = _companions.members[id].fate
		if not _fates.has(id):
			_on_news(tuning.joined_id)
		elif fate != _fates[id] and fate == EndingRoleData.NpcEndState.DIED:
			_on_news(tuning.lost_id)
		_fates[id] = fate


# --- the run --------------------------------------------------------------------------------------

func _step_dusk() -> void:
	var dusk: bool = phase_source.call() == DataEnums.DayPhase.DUSK
	if dusk and not _was_dusk and is_instance_valid(_body) and not _body.meters.dead:
		_on_news(tuning.night_near_id)
	_was_dusk = dusk


# The keepers of a run stand in its travel, which comes after the HUD in some tests and never in others.
func _step_keepers() -> void:
	var npcs: NpcKeeper = NpcKeeper.of(session)
	if npcs != _npcs:
		_npcs = npcs
		if npcs != null:
			npcs.quest_changed.connect(_on_favour)
			npcs.favour_changed.connect(_on_later_favour)
	var album: AlbumKeeper = AlbumKeeper.of(session)
	if album != _album:
		_album = album
		if album != null:
			album.first_seen.connect(_on_animal)
	var plants: IdentifyKeeper = IdentifyKeeper.find(session)
	if plants != _plants:
		_plants = plants
		if plants != null:
			plants.identified.connect(_on_identified)
	var libreta: LibretaKeeper = LibretaKeeper.of(session)
	var card: LibretaCard = libreta.card if libreta != null and is_instance_valid(libreta.card) else null
	if card != _card:
		_card = card
		if card != null:
			card.page_shown.connect(_on_page)


# con-el-oido-puesto: the album waits for what the player says of the animal, which is heard at once. It is news from
# now on all the same: the libreta's page of it stays quiet. Two kinds in that time are one chime, after the last
# remark: one that can hurt cuts in on a harmless one (AlbumKeeper.GAP_S), and nothing falls on that warning.
func _on_animal(_creature_id: StringName, line: String) -> void:
	if not _settled():
		return
	_news_s = _now_s
	if not line.is_empty():
		_animal_s = tuning.animal_after_s
	elif _animal_s < 0.0:
		_on_news(tuning.animal_id)


func _step_animal(delta: float) -> void:
	if _animal_s < 0.0:
		return
	_animal_s -= delta
	if _animal_s <= 0.0:
		_animal_s = -1.0
		if _is_up():
			_on_news(tuning.animal_id)


# con-el-oido-puesto: the pencil that is drawn over an animal being watched (ApuntesKeeper), heard every so often as the
# note gets on, and not at its end, where the page has its own sound. It stops with the watching. Whoever lies down or
# sits at the dominoes writes nothing, though the note goes on: a friend still up keeps the night at its own pace.
func _step_notes(delta: float) -> void:
	var left: Vector2 = _studied()
	if left.x <= 0.0 or _body.rest_state != RestKeeper.State.AWAKE:
		_pencil_s = tuning.note_after_s
		return
	_pencil_s -= delta
	if left.y < tuning.note_end_s:
		# The next note, if two are on their way, does not begin under the page of this one.
		_pencil_s = tuning.note_after_s
	if _pencil_s > 0.0:
		return
	_pencil_s = tuning.note_every_s
	# Whoever has their hands at something writes nothing: at the button, or at a bench, whose work runs by itself.
	if (_body.intent == null or not _body.intent.interact_held) and BodyTask.of(_body) == null:
		out.play(tuning.note_id, tuning.note_db)


# How the note that is furthest on goes, in seconds: x watched, y still to go; nothing with none.
func _studied() -> Vector2:
	var best := Vector2.ZERO
	var keeper: ApuntesKeeper = ApuntesKeeper.of(session) if is_instance_valid(_body) else null
	if keeper == null or keeper.apuntes == null or keeper.table == null:
		return best
	for row: Apunte in keeper.table.rows:
		if row == null or keeper.apuntes.has(row.creature_id):
			continue
		# lo-mismo-con-menos: nearly all of them nobody has watched.
		var share: float = keeper.apuntes.progress(row.creature_id)
		if share <= 0.0:
			continue
		var takes_s: float = keeper.apuntes.watch_s_for(row.creature_id)
		var watched_s: float = share * takes_s
		if watched_s > best.x:
			best = Vector2(watched_s, takes_s - watched_s)
	return best


func _on_page(_header: String, text: String) -> void:
	_page = text


# The libreta writes down most news as it happens: the page is heard only when it is the news. que-la-musica-respire: one
# that comes under a landing's screen waits for the picture, and is no news then if its words were read on that screen.
func _step_page() -> void:
	if _page.is_empty():
		return
	var fade: ScreenFade = ScreenFade.over(self)
	if fade != null and fade.is_busy():
		if fade.line_shown() == _page:
			_page = ""
		return
	if _now_s - _news_s > PAGE_AFTER_NEWS_S:
		_on_news(tuning.page_id)
	_page = ""


# recien-llegao: the libreta says from now on that a keepsake is won ("Ya está"), and nothing else tells. It waits for the
# deed's own sound, for whoever is on the ground and for the guards' scene, and then for the sound that ends those.
# Nobody cheers over a death: a record that falls on one is left to the libreta.
func _step_record() -> void:
	if _now_s >= _look_s:
		_look_s = _now_s + tuning.record_every_s
		var keeper: RecuerdosKeeper = RecuerdosKeeper.of(session)
		var now: Array[StringName] = keeper.completed() if keeper != null else ([] as Array[StringName])
		if _settled() and now.any(func(id: StringName) -> bool: return not _records.has(id)):
			_deed_s = _now_s
			_clear_s = _now_s
		_records = now
	if _deed_s == INF:
		return
	if _cheered_s >= _deed_s - tuning.record_after_s or _mourned_s >= _deed_s - tuning.mourn_s:
		_deed_s = INF
	elif _somebody_lies(false) or _in_scene():
		_clear_s = _now_s
	elif _now_s - _clear_s >= tuning.record_after_s:
		_deed_s = INF
		out.play(tuning.record_id, tuning.record_db)


# Whether the scene of a party that was caught plays.
func _in_scene() -> bool:
	var scene: CaptureScene = CaptureScene.of(session)
	return scene != null and scene.playing


# lo-callado: `said`: named just now, and not known from before (a profile's plants, what a joiner is told).
func _on_identified(_item_id: StringName, said: bool) -> void:
	if said:
		_on_news(tuning.plant_id)


func _on_favour(_npc_id: StringName, done: bool) -> void:
	if done:
		_cheered_s = _now_s
		_on_news(tuning.favour_id)


func _on_later_favour(_npc_id: StringName, _quest_id: StringName, done: bool) -> void:
	_on_favour(_npc_id, done)


func _on_feat(key: StringName) -> void:
	_cheered_s = _now_s
	_on_news(tuning.boss_id if tuning.boss_feats.has(key) else tuning.feat_id)


func _on_confiscated(ids: PackedStringArray) -> void:
	if not ids.is_empty():
		out.play(tuning.taken_away_id)


func _on_news(id: StringName) -> void:
	if _settled():
		_news_s = _now_s
		out.play(id)


func _unhook(node: Node, signal_name: StringName, heard: Callable) -> void:
	if is_instance_valid(node) and node.is_connected(signal_name, heard):
		node.disconnect(signal_name, heard)
