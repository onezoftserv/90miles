## Why

Some things happen on an island with nothing but a line of text, or not even that. Somebody turns the arrow post and the next island changes for everybody. The fish in the bag goes off. The catch on the rack is dry. The boatman leaves for good, and his boat goes without a motor or an oar. A flare dies, a lamp runs dry in the hand, the old raft is taken apart for the new one, and the box that was opened at a set piece opens in silence. Whoever looks elsewhere at that moment misses it.

## What Changes

- **The arrow post** squeaks round on its nail and knocks into place, for the whole party.
- **Food that turns**: a fly comes to have a look, at most once a minute, and only for the bag it is in.
- **Things put in or on something** (the rack, the buried pit, an open bundle, the cooler, the fish trap, the cauldron) are heard as they go in. A tool put away there on its last use no longer sounds as if it broke.
- **The rack** is heard when its catch is dry.
- **A no to lying down** sounds like every other no.
- **A plant that gets its name** is an idea, as a new recipe is.
- **The boatman's going**, once the bell of the dusk has rung out: the motor somebody mended coughs away, or four pulls at the oars, each farther.
- **The old raft** is heard coming apart once the party has landed.
- **What does not fit in the bag** is heard at the feet it lands at, and **a light that dies** gives a short hiss: a flare, the lamp in the hand, or the one that was set down.
- **A set piece answers**: a choice may name the sound of its place.
- **Small finds**: a sunken yacht's hatch, each dive for the motor in the blue hole, a manual's page.
- Four new sounds, all synthesised here. The rest is said with sounds the game had.

## Impact

- Specs: `audio`.
- Code: `CornerSounds`, `HandSounds`, `AlarmSounds`, `WorldSounds` and their numbers; `RunSounds` and `InventoryGain` leave out the pick-up blip for the empty lamp that stays in the hand; `ChoiceData.outcome_sound_id` and its check in `ContentValidator`; two local signals, `SetPieceSite.outcome_seen` and `RestKeeper.noted`, at places that already run on every peer that is told. Data in five set pieces and in `hoyo_azul.tres`. Nothing in the simulation changes and nothing new is sent.
