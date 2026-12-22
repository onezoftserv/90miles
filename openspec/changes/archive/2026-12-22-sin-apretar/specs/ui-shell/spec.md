## MODIFIED Requirements

### Requirement: Comfort window
Ajustes SHALL open a "Comodidad" window, from the title and inside a run, with the text size (Normal, Grande), the screen shake (Completo, Leve, Nada), "Reducir destellos", "Zafarse manteniendo la tecla", "Un toque en vez de mantener la tecla" and "Agacharse y correr con un toque". The last two are off on a fresh install. Each change is saved with the install's settings and applied at once, on this screen only. Esc and "Volver" return to Ajustes. With 1 player everything works offline.

#### Scenario: Kept
- **GIVEN** a player who picks "Grande" and closes the game
- **WHEN** the game starts again
- **THEN** the text is still large

#### Scenario: Inside a run
- **GIVEN** exactly 1 player in a run
- **WHEN** they open Ajustes, "Comodidad" and tick "Reducir destellos"
- **THEN** it applies at once and Esc closes only the window on top

#### Scenario: One press, kept
- **GIVEN** a player who ticks "Un toque en vez de mantener la tecla" and closes the game
- **WHEN** the game starts again
- **THEN** it is still ticked
