## ADDED Requirements

### Requirement: No protected emblem on an item
No item icon SHALL carry a red cross. A cross that marks a medicine is green.

#### Scenario: The medicines
- **GIVEN** the prescription, the expired pills and the homemade serum
- **WHEN** their icons are read pixel by pixel
- **THEN** each has a green cross and none has a red one

#### Scenario: A new icon with a red cross
- **GIVEN** an icon with five red pixels in the shape of a cross
- **WHEN** the check reads it
- **THEN** it says where the cross is
