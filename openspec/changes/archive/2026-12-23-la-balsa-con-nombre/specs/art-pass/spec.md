## ADDED Requirements

### Requirement: What flies on the raft
A thing bought to fly SHALL wave from a pole on the raft, on the corner of its owner's look slot, ashore and at sea, moving with the raft and gone while the raft is wrecked. The pole and what waves SHALL be own work painted by `tools/art/raft_flags.py`, in the palette and with the dark outline of `docs/ART_RULES.md`, each told from the others by its shape and not only by its colour, and SHALL never be the flag of a country. It SHALL stand in front of the raft's fittings. Its foot SHALL stand on the deck, clear of the middle of the bow and of the helm. It is drawing only: nothing in the simulation reads it. With exactly 1 player there is one pole, or none.

#### Scenario: Solo at sea
- **GIVEN** exactly one player offline who flies a thing
- **WHEN** they launch the raft
- **THEN** it waves from the corner of the first look slot, on the beach and on the water

#### Scenario: Four of them
- **GIVEN** four players of whom two fly something
- **WHEN** any of them looks at the raft
- **THEN** there are two poles, each on its owner's corner, the same on all four screens
