## ADDED Requirements

### Requirement: An NPC who waits for a run flag
A spawn rule MAY name a run flag (`while_flag`, as a found page does). The host SHALL stand its NPC only on islands that load while the run has that flag, by the rules of "A standing NPC on the journey" otherwise: an island that loads without it neither gets the NPC nor counts toward `max_per_run`, and an island they stood on keeps them when it loads again. The secret cay neither gets them nor counts. A rule with no `while_flag` SHALL work as before. What a run number brings SHALL leave such a rule out, because the number does not decide it. With exactly 1 player offline the same.

#### Scenario: Solo, no flag, nobody
- **GIVEN** one offline player whose run never set the flag of a rule for islands 2 and later
- **WHEN** they reach islands 2 to 6
- **THEN** its NPC stands on none of them

#### Scenario: Solo, one island only
- **GIVEN** one offline player whose run set the flag on the first crossing, and a rule for island 2 on with `max_per_run` 1
- **WHEN** they reach island 2, load it again after a capture, and go on to island 3
- **THEN** the NPC stands on island 2 both times, on the same cell, and not on island 3

### Requirement: The two from the rowboat ashore
While the run has `vecino:vuelve:bote`, *La del bote* and *El del bote* SHALL stand on the next island that loads from island 2 on, on the free cells nearest the landing and at least 2 tiles from each other, once a run. Their first talks SHALL follow the side the party took (`lines.md`). At the end of her first talk, and of every later talk with her while nobody has settled it, the talker SHALL be offered two choices ("Choices in a talk"): apologize, for one can of food (`canned_food`, laid at the talker's feet when it does not fit), or say they are both right, for 10 Ánimo to every player within 8 tiles. A later talk before that says the last line of her first talk again, and the choices with it. The first pick SHALL settle it for the run (flag `vecino:bote:paz`), and the choices are not offered again to anybody. They sell nothing, ask for nothing, join nobody and cannot be hurt. A solo player hears both of them and picks alone.

#### Scenario: Solo, both are right
- **GIVEN** one offline player who sided with him at sea and lands on island 2
- **WHEN** they talk to her to the last line and pick "Darles la razón a los dos"
- **THEN** she and he answer in turn, the player's Ánimo rises by 10, and her next talk is one of her later lines with no choice

#### Scenario: Solo, lunch
- **GIVEN** one offline player with a full bag at the same choice
- **WHEN** they pick "Pedirles disculpas"
- **THEN** a can of food lies at their feet and the run is marked `vecino:bote:paz`

#### Scenario: Solo closes the panel
- **GIVEN** one offline player who closed the choice without picking
- **WHEN** they talk to her again
- **THEN** she says the last line of her first talk for the side they took again, and the two choices come with it

#### Scenario: One settles it for all
- **GIVEN** a host and a client on island 2, and the host has apologized
- **WHEN** the client talks to her for the first time
- **THEN** the client hears her first talk with no choice at the end, and gets no can
