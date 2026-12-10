# Spec Delta

## ADDED Requirements

### Requirement: A tube on the body
An item listed in `game/resources/floats.tres` (the inner tube) SHALL float a player while it is the item in their hand, and only then. A rider who falls in with it in hand keeps it. While they are in the sea the energy they pay to keep up with the vessel and the health they lose with no energy are multiplied by the row's factors (0.5 each), and the hold that brings them aboard, their own climb or a teammate's pull, by its hold factor (0.5: 1.5 s alone, 1 s pulled). In any water the wearer's own speed is multiplied by the row's swim factor (0.75). Carried but not in hand, or lashed to the raft, it does none of this. The host applies the factors; the HUD's hold ring reads the same hold. Solo: a lone swimmer has nobody to pull them, and the tube halves the climb they must do alone.

#### Scenario: Solo climbs back with the tube
- **GIVEN** one offline rider with an inner tube in hand who was thrown into the sea beside the raft
- **WHEN** they hold interact at the deck's edge
- **THEN** they are still in the water at 1.3 s and aboard at 1.5 s, and the tube is still theirs

#### Scenario: The water takes half
- **GIVEN** a solo swimmer who lost E energy in 5 s with no tube
- **WHEN** they swim 5 s more with the tube in hand
- **THEN** they lose E / 2

#### Scenario: A tube in the pack floats nobody
- **GIVEN** a swimmer carrying an inner tube that is not the item in hand
- **THEN** the drain and the climb are the ordinary ones
