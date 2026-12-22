# Spec delta: art-pass

## ADDED Requirements

### Requirement: The waterspout and the sargassum
A crossing's waterspout and its sargassum mats SHALL be drawn from pictures of their own, hand-made in the master palette with no pure white, which is the shark fin's. The waterspout is a twisting column that turns as it comes, its foot on the beat's point and the ring of spray round it as wide as the lane it hits; north of the deck's middle it is drawn behind the vessel, south of it before the vessel and its riders. A mat is as wide as its lane, lies on the sea under the vessel and rocks; two in a row in the plan have different shapes. Every peer draws the same from the plan, with nothing rolled or sent. Drawing only; with exactly 1 player, offline, it is the same.

#### Scenario: A spout goes by
- **GIVEN** one offline player on a raft and a waterspout in the next lane
- **WHEN** it comes from the north and passes
- **THEN** its foot is on its beat all the way, it stands behind the raft while it is ahead and before it once it is past

#### Scenario: Two mats
- **GIVEN** one offline player on a raft with two mats of sargassum coming, one after the other
- **WHEN** both are on the sea
- **THEN** each covers its five tiles and they do not have the same shape

### Requirement: A speech bubble as tall as its words
A speech bubble SHALL be as tall as the rows its words take at its width, plus the room over the first for the accent on a capital, from the first frame it shows; it SHALL have no empty rows. Its last row stays where a one-row line's is, and a longer line grows upwards. With exactly 1 player, offline, it is the same.

#### Scenario: A long line
- **GIVEN** one offline player whose line takes five rows
- **WHEN** the bubble opens
- **THEN** its plate holds five rows and no more, and its foot is over the speaker's head
