## Why

A player who dies in a party watches a teammate, sees their meters and follows them everywhere. What they hear is another place: the sounds of a peer are placed around its own player's body, so the dead hear the beach where they fell. A squad runs after the friend on the screen in silence. The tunes and the surf stop as well, because the listener is dead. The last part of a run, watched by whoever did not make it, is its quietest.

## What Changes

- **Whoever watches hears**: the dead, and those who wait on the shore, hear what is around the teammate they watch: the animals, the soldiers, the work, the raft and the sea, the place's own air, the tune, the danger, the calls. The keys that change whom they watch change whom they hear.
- **A crab hears from where it stands.**
- What is only one's own stays so: a player's thirst, bag, hands and prizes are still told to them alone.
- Alone nothing changes: there is nobody to watch.

## Impact

- Specs: `audio`.
- Code: `game/scripts/audio/ear_spot.gd` (new, a dozen lines that say whose ears), `CoopSession.watched` (this peer's view, set by `SpectateView`, never sent) and the listeners in `game/scripts/audio/`, `work_fx.gd` and the views of the plane, the drone and the radio contest, which ask `EarSpot` in place of the own body. Nothing in the simulation changes.
