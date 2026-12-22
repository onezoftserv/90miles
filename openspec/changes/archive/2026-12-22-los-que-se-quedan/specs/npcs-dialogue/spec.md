## MODIFIED Requirements

### Requirement: Rosita and the bed
Once the hurricane has passed, one of Rosita's chat lines SHALL offer her bed: "Si 'tán molío', acuéstense en mi cama. Duerman un día entero, que aquí nadie los apura. Mañana salen como nuevos." ("If you're worn out, lie down in my bed. Sleep a whole day, nobody's rushing you here. Tomorrow you'll leave good as new."). Once any player of the run has slept a whole day in the family's bed (the run flag `cama_familia_dormida`, set by the host and told to every peer), her talk SHALL say "¿Ven? Un día en mi cama y parecen otros. Quédense, mijo. Aquí no hay cola, ni libreta, ni CDR. Na' más el ciclón, y ese avisa." ("See? A day in my bed and you look like other people. Stay, mijo. No lines here, no ration book, no CDR. Just the hurricane, and that one warns you first."). It SHALL then end on the chair: "Esa silla de afuera no es de nadie. El que se sienta, se queda: aquí se le acaba el viaje. Pero se sientan to's o no se sienta ninguno, que yo no parto familias." ("That chair outside is nobody's. Whoever sits, stays: the journey ends here. But everybody sits or nobody does. I don't split up families."). Her words SHALL change nothing in the run: only the chair does ("The chair on the family's porch"). Solo: the one player hears the offer and, after their day in the bed, the invitation.

#### Scenario: Solo, the offer and the invitation
- **GIVEN** one offline player on the storm key after the hurricane, who has met Rosita
- **WHEN** they talk to her until she has said each of her lines, then sleep a whole day in the bed and talk to her again
- **THEN** her lines before included the offer, and her talk after says the invitation and ends on the chair

#### Scenario: Before the storm passes
- **GIVEN** one offline player on the storm key while the hurricane is warned
- **WHEN** they talk to Rosita
- **THEN** none of her lines offers the bed
