# Spec Delta

## ADDED Requirements

### Requirement: The stranded launch lies at its haul-out
The reef's `wreck_repair` row SHALL name the haul-out (`varadero`) as its starter POI: where it fits, on beach sand beside the shallows, the launch SHALL lie on the water cell nearest it, the same on every peer, and Papo, who follows the launch, SHALL stand beside it. Where it fits nowhere the launch SHALL lie nearest the raft site, as before. Bailing, mending and sailing are unchanged. Solo alternative: none needed; one player does all of it alone.

#### Scenario: A lone player finds the launch and Papo at the haul-out and sails it
- **GIVEN** exactly one offline player on a generated reef that offers the wreck and holds its haul-out
- **WHEN** the player walks to the haul-out, bails the launch, gives it four nails, two resin and the fuel drum, and sails it
- **THEN** the launch was on the water beside the haul-out, the haul-out was drawn on the sand, Papo stood beside it, and the player leaves the island in the launch

#### Scenario: The haul-out and the ghost net on one island
- **GIVEN** a reef that offers both the wreck and the turtle
- **WHEN** it is generated
- **THEN** each starter POI is placed or skipped on its own, two that are placed lie at least 12 tiles apart, and each carrier waits beside its own

#### Scenario: No room, by the raft as before
- **GIVEN** a reef that offers the wreck where no beach cell fits the haul-out
- **WHEN** it is furnished
- **THEN** the wreck is still offered and its launch lies on the water nearest the raft site
