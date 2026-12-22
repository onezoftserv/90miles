# ui-shell delta

## ADDED Requirements

### Requirement: A window over the settings dims them
"Comodidad" and "Sonido" SHALL dim the settings behind them while they are open, as every other window over a page does.

#### Scenario: Solo, the sound window
- **GIVEN** one player on the settings, on the title or in a run
- **WHEN** they open "Sonido"
- **THEN** the settings behind it are darker than the window, and are bright again when it closes
