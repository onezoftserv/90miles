# Spec Delta

## ADDED Requirements

### Requirement: Every companion reads as themselves
Each of the nine companions SHALL wear a head part of their own, worn by no other look and not offered in the lobby, shown in every frame drawn of them (standing, portrait, seated, swimming, downed, dead). Each companion's clothing SHALL read apart from the four player slots, the soldiers' uniform and every other companion. No head carries an ethnic marker or an emblem. Drawing only: no rule changes.

#### Scenario: Yunior on his cay, solo
- **GIVEN** one offline player on the coast cay where Yunior hides
- **WHEN** his figure is drawn and the player talks to him
- **THEN** the figure shows every pixel of his own head part, and the talk panel's portrait is the same frame

#### Scenario: No companion wears the soldiers' cap
- **WHEN** Yusnavy and Tomás are drawn in any pose
- **THEN** each shows his own head part, and at least half of the pixels it draws differ from every soldier's and every player slot's frame in that pose

#### Scenario: Six heads apart from the other companions
- **WHEN** any of Yusnavy, Tania, Marisol, Alfredo, Tomás or Yunior is drawn in a pose
- **THEN** at least half of the pixels of their head part differ from each other companion's frame in that pose

#### Scenario: Nine companions apart from the slots
- **WHEN** a companion's clothing ramp is compared with the four slot ramps, the soldiers' uniform and the other eight companions' ramps
- **THEN** its highlight and base are no slot or uniform colour, and its base differs from every slot's mid tone and every other companion's base by at least 30° of hue or a contrast ratio of at least 1.3:1

#### Scenario: The recipe rebuilds the six heads
- **WHEN** the companions tool runs from its recipe with no pack present
- **THEN** it writes the six tracked head parts byte for byte
