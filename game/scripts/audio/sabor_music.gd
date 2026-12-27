class_name SaborMusic
extends Node
## la-musica: this peer hears the Músico's song. While a Músico's song plays and this peer's own
## player hears it (Sabor.hears, the song's own radius, or riding his crossing), the song's loop
## (SaborSong.loop_id) plays at the bank's song_level; otherwise every song loop is silent. It
## reads what each peer already holds of the Sabor state, so nothing new is sent. Sound only.
## A child of the run HUD, freed with it.

var session: CoopSession = null
var local_peer: int = 0
## Where loops are asked for (AudioManager unless a test sets another).
var audio: Node = null


func _init() -> void:
	name = "SaborMusic"


func bind(run_session: CoopSession, peer_id: int) -> void:
	session = run_session
	local_peer = peer_id


func _process(_delta: float) -> void:
	step()


## The loop this peer's player hears now, or &"" for none: the first song (by peer id) whose
## Músico this player hears.
func heard_loop() -> StringName:
	if session == null or not is_instance_valid(session):
		return &""
	var listener := EarSpot.body(session, local_peer)
	if listener == null:
		return &""
	# la-orilla-del-cangrejo: a crab hears the song of the beach it walks on, whomever its player watched.
	var crab: bool = EarSpot.as_crab(session, local_peer)
	var ids: Array[int] = session.peer_ids()
	ids.sort()
	for peer_id: int in ids:
		var sabor := Sabor.of(session.body(peer_id))
		if sabor == null:
			continue
		var song := sabor.song()
		if song != null and not song.loop_id.is_empty() and (sabor.reaches(EarSpot.at(session, local_peer), song.radius_tiles) if crab else sabor.hears(listener, song.radius_tiles)):
			return song.loop_id
	return &""


## Sets every song loop: the heard one at the bank's level, the rest silent.
func step() -> void:
	var out: Node = audio if audio != null else AudioManager
	var bank: SoundBank = out.get(&"bank") as SoundBank
	var tuning := SaborTuning.standard()
	var heard: StringName = heard_loop()
	var level: float = bank.song_level if bank != null else 1.0
	for id: StringName in song_loops(tuning):
		out.set_loop_level(id, level if id == heard else 0.0)


## Every song's loop id in `tuning` (the standard tuning when null), once each.
static func song_loops(tuning: SaborTuning) -> Array[StringName]:
	var ids: Array[StringName] = []
	if tuning == null:
		return ids
	for song: SaborSong in tuning.songs:
		if song != null and not song.loop_id.is_empty() and not ids.has(song.loop_id):
			ids.append(song.loop_id)
	return ids
