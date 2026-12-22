## ADDED Requirements

### Requirement: Comfort window
Ajustes SHALL open a "Comodidad" window, from the title and inside a run, with the text size (Normal, Grande), the screen shake (Completo, Leve, Nada), "Reducir destellos" and "Zafarse manteniendo la tecla". Each change is saved with the install's settings and applied at once, on this screen only. Esc and "Volver" return to Ajustes. With 1 player everything works offline.

#### Scenario: Kept
- **GIVEN** a player who picks "Grande" and closes the game
- **WHEN** the game starts again
- **THEN** the text is still large

#### Scenario: Inside a run
- **GIVEN** exactly 1 player in a run
- **WHEN** they open Ajustes, "Comodidad" and tick "Reducir destellos"
- **THEN** it applies at once and Esc closes only the window on top

### Requirement: Large text
With "Grande" the words read in a run SHALL be drawn with 16 px letters in rows 16 px apart: talk and scene cards, signs and found texts, the libreta's card, notes, notices, prompts and speech bubbles. Each window grows to hold its text, and no word is lost. The meters, the inventory, the crafting list and the menus keep their size.

#### Scenario: A long line of talk
- **GIVEN** "Grande" and 1 player talking to Ramón
- **WHEN** he says his longest line
- **THEN** all of it shows inside the card

#### Scenario: Back to normal
- **WHEN** the player picks "Normal" again
- **THEN** every window reads as before
