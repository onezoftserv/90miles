## ADDED Requirements

### Requirement: The end of a run under a finger
On a phone the run summary SHALL take the whole picture, with its list scrolling under a finger and every button in sight without scrolling, at least 32 pixels high. "Otra vez" and "Volver al inicio" SHALL stand apart from the buttons that open a page. On a computer the summary SHALL stay as its scene draws it.

#### Scenario: Alone, after a long run
- **GIVEN** exactly 1 player on a phone, with no network, whose run won three prizes and wrote five pages of libreta
- **WHEN** the summary shows
- **THEN** its five buttons are in sight, a finger drags the list to its last line, and a tap on "Tu oficio" opens that window and starts no run

#### Scenario: A guest
- **WHEN** a co-op guest's summary shows on a phone
- **THEN** the list has the whole width, and the way home is under it

### Requirement: The libreta read back in large letters
On a phone the ending's scene and the libreta SHALL be read in the large letters, inside the picture and clear of the line that says to press. The line written last SHALL always be in sight.

#### Scenario: The longest libreta
- **WHEN** a player alone lands with a page for every island
- **THEN** each line is in sight as it is written, to the last one
