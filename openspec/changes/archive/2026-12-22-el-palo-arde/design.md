# Design

## Decisions

- **D1 The fire is a picture over the mast, not a fire.** It warms nobody, cooks nothing, lights nothing for a patrol and hurts nobody. A real fire on the deck would be a new danger, and the spec prices this mistake already: the sail, 10 of the raft and 20 health at the mast.
- **D2 Every peer works it out from the bolt it is already told of.** `SeaLightning.fell` reaches every peer with its point; a bolt on the mast is the only thing the picture needs. Nothing new is sent. A player who joins in the middle sees torn rags, which is true too.
- **D3 Only a sail that came down in time is spared.** A client may hear of the bolt before the sail's new state, so it asks "was it furled?" and not "is it torn?".
- **D4 It burns on the crossing's clock**, so a paused solo run pauses the fire.
- **D5 The struck water goes with the sea**, drifting down the screen as the crests do, or it would look tied to the raft.
- **D6 The flames are the campfire's**: the same white, yellow, orange and red, so fire is one thing everywhere.
- **D7 The sound is placed at the mast** and at the spot the bolt fell, as the world's other cues are. Tearing is written on screen for who plays without sound ("Vela rajada"); working the sail is not, like the other sounds of a hand at work.

## Rejected

- Keeping the fire lit in the dark: at sea a player sees six tiles at night and the mast is always inside them.
- A flame that spreads to the raft: a rule, not a look.

## Reference games

The clones in `reference/` are not on the machine this was built on, so no file is named here. No rule moves; `el-rayo-en-el-palo` holds what the reference games gave to the lightning. From **Don't Starve Together** (`docs/REFERENCE_DST.md`, "Lightning") that change took the storm that goes for the tall thing; that what is struck is seen to burn is ours to draw, in our own pictures.
