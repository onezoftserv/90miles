## MODIFIED Requirements

### Requirement: Tu pinta
Ajustes (on the title) and the lobby SHALL offer "Tu pinta", a window where a player picks their body (man or woman), skin (light, olive or dark) and hair (one of eight), sees their figure as it changes, and can go back to their seat's usual look. Each change SHALL be saved at once and kept across launches. A fresh install uses the seat's usual look. Inside a run the row is hidden. It works the same with exactly 1 player, offline.

The figure SHALL be the player's own: in a lobby, their seat's look and colour, also when the seat changes while the window is open; elsewhere, the first seat's. It SHALL stay in its place through every change. A press of a key, a button or the mouse, and a push of a controller's stick however long, SHALL each be one change.

A change of body SHALL bring the hair that body usually has in the four seats' looks, unless the player's hair is another one, which was picked and stays. Changing the body and changing it back SHALL end in the same look, also when the window is closed and opened again in between.

#### Scenario: Picking a look for a solo run
- **GIVEN** one offline player in the title's Ajustes
- **WHEN** they open "Tu pinta", step the body and the hair, and start a solo run
- **THEN** their player is drawn with that body and hair

#### Scenario: Back to the usual look
- **GIVEN** a picked look
- **WHEN** the player presses "La de siempre"
- **THEN** the setting is empty and the seat's look is drawn

#### Scenario: Picking in the lobby
- **GIVEN** a client in a host's lobby
- **WHEN** it changes its look
- **THEN** the host keeps the new look for when the run starts

#### Scenario: Solo, back and forth
- **GIVEN** exactly one offline player with the usual look, a man, in "Tu pinta"
- **WHEN** they press the body's row ten times
- **THEN** the figure is a woman with her own hair and clothes after every odd press, the same man after every even one, and always in the same place

#### Scenario: A hair picked by hand
- **GIVEN** a player who picked hairstyle 6
- **WHEN** they change the body
- **THEN** the hair stays

#### Scenario: Solo, the window closed in between
- **GIVEN** exactly one offline player, a man who picked hairstyle 7, a woman's usual one
- **WHEN** they change the body, close the window, open it again and change the body back
- **THEN** he has hairstyle 7

#### Scenario: One push of the stick
- **GIVEN** a controller, with the focus on the body's row
- **WHEN** the player pushes the stick to one side and lets go
- **THEN** the body changes once

#### Scenario: A guest in the second seat
- **GIVEN** a client in a host's lobby whose usual look is the second seat's woman in red
- **WHEN** it opens "Tu pinta"
- **THEN** the window shows her, and changing the body twice shows her again
