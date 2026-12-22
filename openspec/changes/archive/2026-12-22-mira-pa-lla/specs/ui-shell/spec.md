## ADDED Requirements

### Requirement: The quick press
In co-op the quick-chat button let go within 0.2 s SHALL point: at the spot under the mouse, or on a gamepad at the thing nearest where the walk stick leans. Held longer, it opens the wheel, whose phrases all fit inside its window with a line under them saying what the quick press does. The Controles card has a row for it.

#### Scenario: A quick press
- **WHEN** a player presses and lets go of Q within 0.1 s
- **THEN** the wheel never shows, no phrase is said and the spot under the mouse is pointed at

### Requirement: Marks from the party
A pointed spot SHALL show for 6 s on every peer ashore as four corners in the pointer's clothing colour, with a plate giving their name and what this peer sees there, in its own language. It follows a creature that moves. A concealed item or a creature in hiding is never named. When the spot is out of view the plate stands at the edge of the view with an arrow, clear of the HUD's windows and the other arrows.

#### Scenario: A coconut in view
- **WHEN** Papo points at a coconut in Yuni's view
- **THEN** Yuni reads "Papo: ¡Mira! Coco" over it

#### Scenario: Something hidden
- **WHEN** Papo points where a concealed item lies
- **THEN** Yuni reads "Papo: ¡Mira!" and no name

### Requirement: Words from out of view
A quick-chat phrase said by a teammate ashore who is out of view SHALL show at the edge of the view for 4 s, with an arrow toward them. While they are in view their bubble is enough. Solo has no teammate and shows none.

#### Scenario: Help from far away
- **GIVEN** Papo is out of Yuni's view to the east
- **WHEN** he says "¡Ayuda!"
- **THEN** Yuni reads "Papo: ¡Ayuda!" at the east edge
