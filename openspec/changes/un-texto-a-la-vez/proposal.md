## Why

Forty whole runs were played by the bot with every text of the screen written down in the order it came, and read as a player would read them. A good part of what jars is not in the words but in the moment: two texts at once, or a text at an hour when it is not true.

- A notice covered by another came back for the half second it had left.
- In the middle of a talk the player's own head went on talking over it: the norte, a pelican, thirst at 48.
- The guards' second call wiped the first before anybody could read its joke, and with two boats the same announcement came twice.
- "The guard is back in the launch" came three seconds after "they are searching", with the second boat still at it.
- The cutter's warning at the start of a crossing never showed in the Gulf Stream: the Stream's line had the row until the warning's time was over. A navigator was asked to hold the course they were holding already.
- At night the player missed the sun, in the king tide's morning the moon was full, and under a closed sky the sun was going to make water.
- The whole lesson about the arrow came at each fork, in each run.
- The castaway, the turtle and the dolphins were first named when they were lost: "He fell behind" of somebody nobody had seen.

## What Changes

- The notice row gives a covered line its whole time again, or drops it if it was read, and waits for the picture under a fade.
- What the player says of their own that is no danger waits for a talk or another bubble to end, and is dropped when it is old. A danger never waits.
- Of several boats one calls a level; the next says it is the same, once an island. A boat's last call is read first.
- The guard is back at sea 20 s after the last squad is aboard, once.
- The start of a crossing: the Stream's line, then the cutter's warning. Other openings with the course held; other words when a navigator who fell in holds it again. The practice level that holds the course gives its prize once.
- The norte, a burn, the king tide and the nailon have words that are true when they come.
- The arrow's lesson comes at the first fork of a run, to whoever has crossed in fewer than two runs.
- The castaway, the turtle and the dolphins are told as they come into sight, with what to do.
- The last tide has words for whoever the raft floats off with.
- Second texts that repeated the first (the hurricane, the jellyfish, the bull shark, the hints, the summary) say something else.

54 texts are new or reworded; `lines.md` has them all.

## Capabilities

### Modified Capabilities

- `ui-shell`: your own head waits its turn, a danger does not, each text at its hour, the visions' notice, the last tide.
- `inventory-hud`: the notice row.
- `crossing`: the start of a crossing in the Stream, the course held again, the encounters.
- `guardacostas-stealth`: the vigilance call, the end of the guard's window at a fire.
- `weather-daynight`: the forecast, the norte and the king tide.
- `survival-meters`, `libreta`, `journey`, `endings-progression`, `island-generation`, `audio`: a burn by night, first sights in a talk, the arrow post, the summary's companions and the practice notice, the patrol that stops, the sound of the sea watched again.

## Impact

- Code: the watches of `game/scenes/ui/`, `HudNotice`, `AlbumKeeper`, `MeterVoice`, `PatrolLook`, `CrossingHud`, `CrossingDrift`, `Humareda`, `GuardWord`, `Practica`; one new class with no state, `OwnVoice`.
- One rule changes: the way out while the guard is busy at somebody else's fire lasts 20 s longer.
- Nothing new is sent and nothing new is saved.
