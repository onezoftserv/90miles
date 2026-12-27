## ADDED Requirements

### Requirement: The speaker's picture talks
On the talk panel of a standing NPC, the speaker's portrait SHALL bob one whole pixel, six times a second, while the line is being written, rest for its next 6 letters after a comma or a full stop, and be still once the line is whole. The panel SHALL slide up 4 px into its place when a talk opens and leave downwards as a copy when it closes, both within 0.15 s; the talk opens, takes presses and closes in the frame it always did. The picture's place never moves. Solo and co-op are the same.

#### Scenario: Solo, a line is written and skipped
- **GIVEN** a solo player talking to an NPC with a portrait, a line half written
- **WHEN** they press to show it whole
- **THEN** the portrait was bobbing and is still in that frame
