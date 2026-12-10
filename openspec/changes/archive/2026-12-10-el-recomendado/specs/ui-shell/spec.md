# Spec Delta

## ADDED Requirements

### Requirement: A background opened by landing
A background whose data sets `needs_win` SHALL be offered only on an install whose profile holds a landed run. The profile (`perfil.cfg`, beside the settings file) SHALL keep `won` from the first run that ends with the party on land, for good, and never a count. Until then the oficio window SHALL list such a background after the others as "<name>  (cerrado)", show one line saying how it opens in place of its description, skill, recipes and manía, and a press on it SHALL pick nothing and leave the window open. Once `won` is kept it is listed (still last) and picked like any other. The host does not check it. Exactly one player, offline, unlocks it by landing alone. Tests use a scratch profile and remove it.

#### Scenario: Closed on a fresh install
- **GIVEN** a fresh install's oficio window
- **WHEN** the player focuses and presses "El Recomendado  (cerrado)", the last row
- **THEN** the window reads "Cerrado. Se abre cuando una travesía tuya llegue al otro lado.", stays open, and the saved background is unchanged

#### Scenario: A solo landing opens it
- **GIVEN** exactly one offline player whose run ends with the party on land
- **WHEN** the run closes and the oficio window is opened again
- **THEN** the profile holds `won`, the row reads "El Recomendado", and pressing it saves him as the install's background

#### Scenario: A run lost at sea opens nothing
- **GIVEN** a run that ends without a landing
- **WHEN** it closes
- **THEN** the profile does not hold `won`

### Requirement: A background's own spoken lines
A background whose data names a `voice_dialogue_id` SHALL speak from that dialogue in place of the common lines: its meter lines from the state named like the meter step ("thirst_25"), by the same timing and picking rules, and its quick-chat phrases from the state `quick_chat` in wheel order. A step or slot that dialogue lacks SHALL fall back to the common line. El Recomendado's dialogue SHALL hold two or more slogans per meter step and one per quick-chat slot, each in formal Spanish with an English translation, each invented (no real slogan, quote, person or brand), with no spoken contraction. Every other background keeps the common lines. With exactly one player, offline, he reads his slogans over his own head.

#### Scenario: Solo, his thirst speaks a slogan
- **GIVEN** exactly one offline player playing El Recomendado
- **WHEN** his thirst falls below 25
- **THEN** the bubble over him is one of his `thirst_25` slogans, such as "¡La sed es un rezago del pasado que superaremos con disciplina!"

#### Scenario: His quick chat is a slogan
- **GIVEN** the same player
- **WHEN** he says quick-chat slot 2 ("¡Agua!" for anyone else)
- **THEN** the bubble reads "¡Se solicita agua por los canales correspondientes!"

#### Scenario: A Pescador keeps the common lines
- **GIVEN** one offline player playing a Pescador
- **WHEN** their thirst falls below 25
- **THEN** the bubble is one of the common handwritten lines
