# Spec Delta

## ADDED Requirements

### Requirement: No tint blend behind a fade
While the screen fade fully covers the screen, the `CanvasModulate` of the run SHALL take the current day phase's own colour (times the weather's tint) with no blend from the phase before, and SHALL keep it for the rest of that phase, so a phase that began or was still blending in the dark is not seen blending when the fade clears. From the next phase on the tint blends as before. This is drawing on this peer only: the clock, the phase and what the host sends are unchanged. Exactly 1 player, offline, sees the same.

#### Scenario: Covered at dawn
- **GIVEN** one offline player's run at the first second of dawn, the tint still blending from night
- **WHEN** the screen is covered by a fade and then cleared
- **THEN** the tint is dawn's own colour while covered and after, until the next phase begins

#### Scenario: No fade, no change
- **GIVEN** a run with no fade
- **WHEN** a phase begins
- **THEN** the tint blends from the previous phase's colour as before
