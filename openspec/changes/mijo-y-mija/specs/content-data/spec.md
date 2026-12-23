## ADDED Requirements

### Requirement: Words for a woman and for a man
A text of the content, a menu or a script MAY hold a word in a man's form and a woman's in one mark, `{his|hers}`, in either language. Every text SHALL be shown with its marks read: in the form of the player it is said by or is about when it is about one, else in the form of the player of the screen it is on. A mark SHALL hold no `%` value. What is saved and what is sent between players SHALL keep its marks. A mark without a bar (`{rumbo}`) is no mark of these.

What people call the player (mijo, socio, compadre, hermano, brother, compañero, ciudadano, campeón, compay, chico) SHALL be read in a woman's form for her without a mark, when it stands as a call between signs or at an edge. A call to somebody who is not the player SHALL be written with both forms the same. "Asere", "mi amor" and "caballero" are for anybody.

Where one wording fits both and is as good, a text SHALL have one wording and no mark.

#### Scenario: Solo, a wet woman
- **GIVEN** exactly one offline player, a woman, soaked by the rain
- **WHEN** her HUD shows it
- **THEN** it reads "Mojá", and "Mojao" for a man

#### Scenario: A call
- **GIVEN** the line "Agua, socio."
- **WHEN** a companion says it on a woman's screen and on a man's
- **THEN** she reads "Agua, socia." and he reads "Agua, socio."

#### Scenario: Talk of somebody else
- **GIVEN** the line "Mi socio duerme."
- **WHEN** a woman reads it
- **THEN** it stays as it is

#### Scenario: No bar on the screen
- **GIVEN** every text of the content and the menus, in Spanish and in English
- **WHEN** it is read for a man and for a woman
- **THEN** none shows a bar or an empty mark
