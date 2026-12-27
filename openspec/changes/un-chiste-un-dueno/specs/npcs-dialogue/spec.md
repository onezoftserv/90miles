## MODIFIED Requirements

### Requirement: A joke has one owner
A line that a person says SHALL be theirs: two people SHALL NOT end a line on the same four words, in Spanish or in English, unless the words are everyday ones (an order, a request, a year, a place) or belong to two crews of one trade; each exception is listed with its reason. A person MAY come back to a joke of their own.

A joke that `docs/JOKES.md` gives to somebody SHALL be told by nobody else, in a talk, a notice, a sign, an item, a libreta line or the player's own thoughts: whoever told it second SHALL have a line of their own, which still tells the player what the old one told them (an order such as "into the water", what a place or a sky does). For the jokes that have words of their own, a check SHALL look for them in every text of the game and name whoever says them besides the owner.

What a line says SHALL be true under the conditions it is said: nobody SHALL offer shade at a place that has none, and what a second capture in the same run says of the first SHALL NOT put days or weeks between them. A word a person uses to address others SHALL keep to that person's voice as `docs/CHARACTERS.md` gives it. Solo: the same with exactly 1 player, offline.

#### Scenario: Solo, two people end on the same words
- **GIVEN** every line a lone player can hear in every talk
- **WHEN** a new line of one person ends on the same four words as a line of another
- **THEN** the check names both, unless the words are listed with a reason

#### Scenario: Solo, caught twice in one run
- **GIVEN** a lone player caught for the second time in the same run
- **WHEN** Rodríguez opens the scene, in any of its ways
- **THEN** he speaks of the first capture as something of today

#### Scenario: Solo, the lady of the cay in the heat
- **GIVEN** a lone player who talks with the lady of the cay beside her palm, on a day of heat
- **WHEN** she says what to do about the sun
- **THEN** every way sends them under a roof, and none to the shade beside her

#### Scenario: Solo, a joke with an owner
- **GIVEN** a lone player, offline, whom Rodríguez may greet with "I know that face" and the patrol boat with a sea that is closed for inventory
- **WHEN** they come back to Ramón, to Gary and to Tania, and stand under a grey sky with the heat on them and no roof on the cay
- **THEN** each says something of their own, the player's own voice still sends them into the water, and no other text of the game says the words of those two jokes

### Requirement: Rosita and the bed
Once the hurricane has passed, one of Rosita's chat lines SHALL offer her bed: "Si 'tás molío, acuéstate en mi cama. Duerme un día entero, que aquí nadie te apura. Mañana sales como nuevo." ("If you're worn out, lie down in my bed. Sleep a whole day, nobody's rushing you here. Tomorrow you'll leave good as new."). Once any player of the run has slept a whole day in the family's bed (the run flag `cama_familia_dormida`, set by the host and told to every peer), her talk SHALL say "¿Ves? Un día en mi cama y cualquiera sale como nuevo. Quédate, mijo. Aquí no hay cola, ni libreta, ni CDR. Na' más el ciclón, y ese siempre se va." ("See? A day in my bed and anybody's good as new. Stay, mijo. No lines here, no ration book, no block committee. Just the hurricane, and that one always leaves."). It SHALL then end on the chair: "Esa silla de afuera no es de nadie. El que se sienta, se queda: aquí se le acaba el viaje. Y si vienen varios, se sientan to's o ninguno, que yo no parto familias." ("That chair outside is nobody's. Whoever sits, stays: the journey ends here. And if there's more than one of you, everybody sits or nobody does: I don't split up families."). Any of the party may have slept there, so she speaks of the bed and not of the one who hears her. Her words SHALL change nothing in the run: only the chair does ("The chair on the family's porch"). Solo: the one player hears the offer and, after their day in the bed, the invitation.

#### Scenario: Solo, the offer and the invitation
- **GIVEN** one offline player on the storm key after the hurricane, who has met Rosita
- **WHEN** they talk to her until she has said each of her lines, then sleep a whole day in the bed and talk to her again
- **THEN** her lines before included the offer, and her talk after says the invitation and ends on the chair

#### Scenario: Before the storm passes
- **GIVEN** one offline player on the storm key while the hurricane is warned
- **WHEN** they talk to Rosita
- **THEN** none of her lines offers the bed
