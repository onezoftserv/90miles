# Spec Delta

## ADDED Requirements

### Requirement: Companions read as themselves
Each companion SHALL be composed with a head part of their own that no player, soldier or other NPC look wears, and with a clothing ramp of the master palette that reads apart from the four slots, the soldiers' uniform and the other companions. The head SHALL show in every frame drawn of them: standing on an island, as the talk panel's portrait, seated on a crossing's deck, swimming beside it, downed and dead. No head carries an ethnic marker. Drawing only: the looks change no rule.

#### Scenario: Papo by the wreck, solo
- **GIVEN** one offline player on the island where Papo stands by the wreck
- **WHEN** his figure is drawn and the player talks to him
- **THEN** the figure shows every pixel of his own head part, and the talk panel's portrait is the same frame

#### Scenario: Three companions on one crossing
- **GIVEN** Papo, Dayana and El Chino aboard a crossing
- **WHEN** they are drawn seated on the deck or swimming beside it
- **THEN** each frame shows that companion's own head, and at least half of the pixels each head part draws differ from the other two companions' frames and from every player slot's frame in that pose

#### Scenario: Apart from the slots
- **WHEN** a companion's clothing ramp is compared with the four slot ramps, the soldiers' uniform and the other companions' ramps
- **THEN** its highlight and base are no slot or uniform colour, and its base differs from every slot's mid tone and every other companion's base by at least 30° of hue or a contrast ratio of at least 1.3:1

### Requirement: Companion heads from a recipe
The companions' head parts SHALL be built from a text recipe of master palette colours by a tool that needs no pack. The pose rules SHALL make the walk, crouch, swim and lying cells, and every run SHALL write the same bytes.

#### Scenario: The recipe rebuilds the heads
- **WHEN** the tool runs twice from the recipe with no pack present
- **THEN** both runs write the tracked head parts byte for byte
