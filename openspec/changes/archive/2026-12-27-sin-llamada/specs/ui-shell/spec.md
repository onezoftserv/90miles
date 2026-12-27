## MODIFIED Requirements

### Requirement: A background's own spoken lines
A background whose data names a `voice_dialogue_id` SHALL speak from that dialogue in place of the common lines: its meter lines from the state named like the meter step ("thirst_25"), by the same timing and picking rules, and its quick-chat phrases from the state `quick_chat` in wheel order. A step or slot that dialogue lacks SHALL fall back to the common line. El Recomendado's dialogue SHALL hold two or more slogans per meter step and one per quick-chat slot that says the same thing as the common phrase there, each in formal Spanish with an English translation, each invented (no real slogan, quote, person or brand), with no spoken contraction. Every other background keeps the common lines. With exactly one player, offline, he reads his slogans over his own head.

#### Scenario: Solo, his thirst speaks a slogan
- **GIVEN** exactly one offline player playing El Recomendado
- **WHEN** his thirst falls below 25
- **THEN** the bubble over him is one of his `thirst_25` slogans, such as "¡La sed es un rezago del pasado que superaremos con disciplina!"

#### Scenario: His quick chat is a slogan
- **GIVEN** the same player
- **WHEN** he says quick-chat slot 2 ("¡Dame agua!" for anyone else)
- **THEN** the bubble reads "¡Se solicita agua por los canales correspondientes!"

#### Scenario: A Pescador keeps the common lines
- **GIVEN** one offline player playing a Pescador
- **WHEN** their thirst falls below 25
- **THEN** the bubble is one of the common handwritten lines

### Requirement: The quick press
In co-op the quick-chat button let go within 0.2 s SHALL point: at the spot under the mouse, or on a gamepad at the thing nearest where the walk stick leans. Held longer, it opens the wheel, whose phrases all fit inside its window with a line under them saying what the quick press does. Where a quick press points at nothing (at sea, for somebody dead, with no friend connected) that line SHALL not show. With "Un toque en vez de mantener la tecla" on a keyboard or a gamepad, two presses within 0.35 s point and one opens the wheel, and the line and the Controles row say so. The Controles card has a row for it.

#### Scenario: A quick press
- **WHEN** a player presses and lets go of Q within 0.1 s
- **THEN** the wheel never shows, no phrase is said and the spot under the mouse is pointed at

#### Scenario: The wheel at sea
- **WHEN** a player on a crossing holds Q
- **THEN** the eight phrases show and no line speaks of pointing

#### Scenario: The dead do not point
- **WHEN** a player who died ashore holds Q
- **THEN** the phrases show and no line speaks of pointing

#### Scenario: One press instead of a hold
- **GIVEN** "Un toque en vez de mantener la tecla" on, at the keyboard
- **WHEN** the wheel opens
- **THEN** the line under it reads "Dos toques: señalar"
