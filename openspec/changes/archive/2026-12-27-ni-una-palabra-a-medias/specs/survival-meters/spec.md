## ADDED Requirements

### Requirement: What goes on beside a sleeper is in the offer
What the hint to lie down says ("What a night's sleep pays is said") SHALL count the tide that comes back into a cave's low-tide chamber as it counts the one that comes over the beach, less the energy that the chamber's flood takes from whoever it catches. It SHALL count the work that goes on by itself beside whoever lies down: a craft at a bench, and a build that asks for no holding, each for the seconds it still takes them alone, with the hunger of working and whatever its recipe costs. A build with stages stops as its builder lies down and is not counted. A fire that is not lit yet is not promised: the offer counts the ones that burn. A client counts the same from what it is sent. With exactly one player, offline, all of this is the same.

#### Scenario: Solo, on the chamber's dry rock
- **GIVEN** one offline player with no energy on the rock of a cave's low-tide chamber, by a fire that lasts the night, seventy seconds before the tide turns
- **WHEN** they read the hint and lie down
- **THEN** it reads "[R] Acostarte a dormir (Energía +37)" and not "(Energía +100)": seventy seconds of sleep give 49 and the flood takes 12
- **AND** that is what they get up with

#### Scenario: Solo, a Fogata goes on being built
- **GIVEN** one offline player whose hunger would just last until dawn, by a fire that lasts the night, with a second Fogata just begun in reach and everything in it
- **WHEN** they read the hint and lie down
- **THEN** it counts the hunger of building it, and what it says is what dawn finds
