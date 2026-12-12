# Spec Delta

## ADDED Requirements

### Requirement: The ending scene
A run that lands or ends as `devuelto` SHALL get its ending by the design's order (devuelto, then solo for one survivor, then los que llegamos). Its handwritten scene, an ENDING dialogue file whose first line is the title, SHALL open the landing card before the libreta. For `devuelto` the scene SHALL be the whole card, under the heading "Devuelto". A player dead at a landing SHALL see no card.

#### Scenario: A lone balsero lands
- **GIVEN** one offline player whose final crossing ends with them alive
- **WHEN** the summary shows
- **THEN** the card opens on "Solo." before the libreta is read back

### Requirement: Devuelto at sea
When the cutter rams the whole party on the final crossing, the capture router SHALL end the run as `devuelto` on every peer through the session's CaptureScene. La captura SHALL not play, the run SHALL count as a loss, and it SHALL count as a capture toward the Pluma de galleguito. A capture on the last island SHALL still play La captura.

#### Scenario: A lone balsero in the last beam
- **GIVEN** one offline player standing aboard during the cutter's last pass
- **WHEN** the cutter rams the raft
- **THEN** the run ends as `devuelto`, with no scene of La captura, and the profile counts a capture
