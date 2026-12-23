## ADDED Requirements

### Requirement: A bag for a finger
On a phone, the slots of the player's bag SHALL be drawn between the stick and the right thumb's buttons, each as wide as that room allows and at most 34 of the picture's pixels, clear of every button and of the stick, with 12, 14 or 16 slots. On a computer the bag SHALL look and work as before.

#### Scenario: Fourteen slots on a wide phone
- **WHEN** a player alone wears the belt on a 20:9 phone
- **THEN** the fourteen slots are 34 pixels wide, and the weight and the item's line stand beside them

### Requirement: The finger picks and reads
On a phone, a finger on the bag SHALL select the slot under it at once and as it slides along the row, SHALL never use, give or drop anything, and that slot SHALL be shown larger over the finger. Resting 0.4 s on a slot that holds something SHALL show its card until the finger lifts.

#### Scenario: Looking for the coco
- **WHEN** a player slides a finger from the rope to the coco and rests there
- **THEN** the coco is selected and its card is read, and it goes when the finger lifts

### Requirement: Buttons off what is read
On a phone with no bars beside the picture, no button SHALL cover the bag, its weight, the item's line, the rows of a run's window or an arrow that points off the screen.

#### Scenario: The raft is to the right
- **WHEN** the raft is off the right edge of a 16:9 phone
- **THEN** the arrow that points at it stands beside the buttons, not under them
