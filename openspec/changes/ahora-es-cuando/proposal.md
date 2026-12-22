## Why

A squall is the best moment to leave a watched island: for two minutes the patrol stays in port. The game never says so when it happens. It rains, the fire dies, and a player with a finished raft sits under a palm waiting for it to stop. The breeze that follows is the only wind a sail works in, and it comes and goes without a word. Every weather's hint in the data ("With a sail, leave now") is shown nowhere.

## What Changes

- As a squall starts, the player says what it means on this island: no fire will last; the patrol is in port; or, with a raft on the beach, that now is the time to leave and the sea will shake it.
- As the breeze starts, a player with a sail on the raft says it is now, unless a patrol would see the launch.

## Impact

- Specs: `weather-daynight`.
- Code: `weather_watch.gd`, `weather_data.gd` (four optional lines), `squall.tres`, `brisa.tres`. No weather's effect, chance or length changes.
