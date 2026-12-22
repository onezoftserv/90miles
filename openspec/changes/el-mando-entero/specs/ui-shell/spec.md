## ADDED Requirements

### Requirement: Menus with a gamepad alone
Every menu SHALL work with a gamepad alone: the D-pad or the left stick moves the focus to every button that can be pressed, A presses the focused one and B goes back as Esc does. While a window is open over a screen, the focus SHALL stay inside that window.

#### Scenario: A solo run with the gamepad
- **GIVEN** exactly 1 player, offline, on the title with only a gamepad
- **WHEN** they press A on "Jugar solo" and choose an oficio with A
- **THEN** the run starts, Start opens the menu, and A on "Seguir" goes on

#### Scenario: A window on top
- **GIVEN** Ajustes with the oficio window open over it
- **WHEN** the player moves with the D-pad
- **THEN** the focus never reaches a button of Ajustes, and B closes the window and gives the focus back to the button that opened it

### Requirement: The window follows the settings
Ajustes SHALL show fullscreen as it is, also when F11 changes it while Ajustes is open. Only fullscreen and the scale SHALL size the window: a new pixel filter leaves it as the player sized it. The window SHALL never be smaller than 640×360.

#### Scenario: F11 in Ajustes
- **GIVEN** a solo player, offline, with Ajustes open and the game in a window
- **WHEN** they press F11
- **THEN** the game goes fullscreen and "Pantalla completa" reads ticked
