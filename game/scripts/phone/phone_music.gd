class_name PhoneMusic
extends RefCounted
## la-musica-cuando-toca: on a phone a score is read as it is asked for, and leaves the memory a while after nobody plays
## it. All the music together takes more of it than all the drawings, a run hears one tune at a time, and the first game a
## phone closes behind the messages is the one that holds the most. What comes with no warning (a danger, the patrol's
## march, the boss) is in memory from the start, as every sound that is not music. A computer keeps them all, as before.

## How long a score that nobody plays any more stays, in seconds: two friends who work at two camps take turns at the radio,
## and one may walk in and out of a song, and neither has it read over and over.
const KEPT_S: float = 30.0
## Scores whose turn (SoundData.turn) is this high come with no warning.
const SUDDEN_TURN: int = 5


## Whether this is a phone. The sounds are begun before PhoneFrame says so.
static func here() -> bool:
	return TouchNames.on or OS.has_feature("mobile")


## Whether `sound` is only in memory while somebody plays it.
static func comes_and_goes(sound: SoundData) -> bool:
	return sound != null and sound.loop and sound.bus == SoundData.Bus.MUSIC and sound.turn < SUDDEN_TURN and here()
