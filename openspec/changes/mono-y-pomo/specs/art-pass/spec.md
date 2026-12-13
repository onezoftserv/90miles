# Spec Delta

## ADDED Requirements

### Requirement: A companion's own clothes and signature item
A companion MAY wear an outfit part and carry an item part of their own, which no player or other NPC SHALL wear. El Chino SHALL wear his tracksuit in his own shades, and Papo SHALL carry his flask at his hip, in every pose they are drawn in. Drawing only: no rule changes. Solo alternative: none needed.

#### Scenario: Solo, Papo has his flask from the first meeting
- **GIVEN** exactly one offline player on a reef where Papo stands by the wreck
- **WHEN** the player meets him, talks to him, and he joins
- **THEN** his standing figure, the talk panel's figure and his companion figure all show his flask at his hip

#### Scenario: Solo, El Chino joins in his tracksuit
- **GIVEN** exactly one offline player on a coast cay where El Chino stands
- **WHEN** the player meets him and he joins
- **THEN** his standing figure and his companion figure show his tracksuit with its white trim and sneakers

#### Scenario: The tracksuit is not the uniform
- **WHEN** El Chino is drawn in any pose
- **THEN** none of the uniform's olive greens appears, his white trim and sneakers show, and almost every coloured pixel of the tracksuit differs from a soldier's figure at the same place

#### Scenario: Every pose
- **WHEN** Papo or El Chino is drawn standing (also the portrait), seated on the deck, swimming, downed or dead
- **THEN** the frame shows every pixel of his flask, or his tracksuit in his own shades wherever his cap leaves it

### Requirement: Item parts and recoloured parts from a recipe
The companions' art tool SHALL build an item part from rows of palette keys, as it builds a head, and a recoloured part from a tracked outfit sheet and a colour map that keeps every unmapped colour. It SHALL refuse a map it cannot apply, write nothing when any entry is refused, and write the same bytes on every run.

#### Scenario: The recipe rebuilds the tracksuit and the flask
- **WHEN** the tool runs twice from the recipe
- **THEN** both runs write the tracked tracksuit and flask byte for byte

#### Scenario: The recolour keeps the cut
- **WHEN** the tracksuit is compared with the uniform it is made from
- **THEN** every texel has the same alpha, and only the mapped colours differ

#### Scenario: A map it cannot apply writes nothing
- **WHEN** a recolour maps a colour the source lacks, maps to a colour off the master palette, maps a colour to itself, or maps the black rim to white
- **THEN** the tool refuses it, naming the part, and no file is written
