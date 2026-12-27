## MODIFIED Requirements

### Requirement: No protected emblem on an item
No item icon SHALL carry a red cross, and no picture of a thing in the world that holds medicines (the suitcase that spills on the sand). A cross that marks a medicine is green.

#### Scenario: The medicines
- **GIVEN** the prescription, the expired pills and the homemade serum
- **WHEN** their icons are read pixel by pixel
- **THEN** each has a green cross and none has a red one

#### Scenario: A new icon with a red cross
- **GIVEN** an icon with five red pixels in the shape of a cross
- **WHEN** the check reads it
- **THEN** it says where the cross is

#### Scenario: The suitcase
- **GIVEN** the four pictures of the suitcase
- **WHEN** they are read pixel by pixel
- **THEN** the first aid in it has a green cross and none has a red one
