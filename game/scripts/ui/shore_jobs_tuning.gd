class_name ShoreJobsTuning
extends Resource
## The numbers of the jobs told ashore (manos-en-la-orilla), in game/resources/shore_jobs_tuning.tres.
## They only decide when a line shows: nothing here changes the simulation.

const PATH: String = "res://resources/shore_jobs_tuning.tres"

## Seconds a player's hands are free, with nothing on the notice row, before a job is told; seconds from one
## job to the next; and seconds each one shows.
@export var quiet_s: float
@export var between_s: float
@export var show_s: float
## A teammate this thirsty (0 to 100) comes before any other job.
@export var thirsty_below: float
## Drinks and meals the party should carry for each player.
@export var drinks_each: int
@export var meals_each: int
## The thirst something must give, once it has taken back what it takes, to count as a drink.
@export var drink_gain: float
## The raft is ready: a teammate farther from it than this is still busy.
@export var by_the_raft_tiles: float
## Nobody is told to play with somebody farther than this.
@export var play_tiles: float

static var _standard: ShoreJobsTuning = null


static func standard() -> ShoreJobsTuning:
	if _standard == null:
		_standard = load(PATH) as ShoreJobsTuning
	return _standard
