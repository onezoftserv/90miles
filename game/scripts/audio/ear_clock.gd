class_name EarClock
extends RefCounted
## el-sueno-no-corre-la-musica: the clock of the ear. A party that rests runs the world several times faster
## (`RestKeeper` turns up `Engine.time_scale`), and with it every `delta`; a tune, a fade or the pause between two
## calls still lasts what it lasts. Whoever times what is heard asks here how long the frame was for the player.
## What follows something seen (a line's letters, a hold's bar) keeps the world's own `delta`.


## The seconds a listener lived in a frame of `delta` seconds of the world, as the world runs now.
static func s(delta: float) -> float:
	return at_rate(delta, Engine.time_scale)


## The same with the world running `rate` times as fast; a stopped world gives `delta` back.
static func at_rate(delta: float, rate: float) -> float:
	return delta / rate if rate > 0.0 else delta


## que-la-musica-respire: the other way round: the seconds of the world that go by in `seconds` of the listener's.
static func world_s(seconds: float) -> float:
	return seconds / maxf(s(1.0), 0.001)
