## ADDED Requirements

### Requirement: Tengo una clave
The window "¿Qué oficio llevas?" that "Jugar a solas" opens SHALL have a button «Tengo una clave» / "I have a code", and so SHALL the host's lobby, but not a lobby that waits to go on with a kept trip, nor a client's. It SHALL open a window headed «¿Cuál es la clave?» / "What's the code?" with a field, «Pegar» / "Paste", «Usar» / "Use it" and «Volver» / "Back", and always the line «Un viaje con clave no suma: se va por gusto.» / "A run with a code doesn't count. You go for the fun of it."

#### Scenario: Solo, from a chat
- **GIVEN** one offline player who copied a friend's whole message
- **WHEN** they press "Jugar a solas", "Tengo una clave", "Pegar" and "Usar"
- **THEN** the oficio window shows "Clave: guagua mango chancleta bolero", and picking Músico starts that trip as a Músico

### Requirement: The window says what was written
Under the field one line SHALL say, as the player writes, what the text is: "Usar" SHALL be off for a slip and for nothing. "Pegar" SHALL read what was copied only when pressed, and with nothing copied say «No hay nada copiado.» / "There's nothing copied." The window SHALL work with a keyboard, a mouse, a finger and a gamepad alone.

#### Scenario: Every line
- **GIVEN** exactly one offline player in the window
- **WHEN** the field holds what the first column says
- **THEN** the line under it reads as beside it

| The text | The line |
| --- | --- |
| nothing yet | «Cuatro palabras, el mensaje entero de un socio o la frase que se te ocurra.» / "Four words, a friend's whole message, or any phrase you like." |
| a clave | «Clave completa: guagua mango chancleta bolero.» / "That's a whole code: guagua mango chancleta bolero." |
| a clave of another series | «Esa clave es de la serie 3 y tu juego va por la 4: las palabras son las mismas, las islas no.» / "That code is from series 3 and your game is on 4. Same words, different islands." |
| a phrase | «De esa frase sale un viaje. Quien la escriba igual cae en el mismo.» / "That phrase makes a run. Whoever types it the same way gets the same one." |
| a slip, with a guess | `«chancleto» no está en la lista. ¿Será «chancleta»?` / "\"chancleto\" isn't on the list. Could it be \"chancleta\"?" |
| a slip, with none | `«pasaporte» no está en la lista. Pregunta otra vez, que por teléfono se oye cualquier cosa.` / "\"pasaporte\" isn't on the list. Ask again. Over the phone you can hear anything." |

#### Scenario: Nothing copied
- **GIVEN** one offline player with nothing copied
- **WHEN** they press "Pegar"
- **THEN** the window says «No hay nada copiado.» and the field stays as it was

#### Scenario: Solo, with a gamepad
- **GIVEN** one offline player holding a gamepad and no keyboard
- **WHEN** they write the four words with the letters on the screen and press Start
- **THEN** the clave is taken as if Enter had been pressed

### Requirement: The clave waits for the oficio
Back in the oficio window, the words SHALL stand there («Clave: guagua mango chancleta bolero» / "Code: guagua mango chancleta bolero"); in the lobby they stand only in the line everybody reads (coop-networking "The party's clave"). In both the button SHALL read «Quitar la clave» / "Drop the code". Alone, picking an oficio then starts that trip.

#### Scenario: Changing one's mind
- **GIVEN** the oficio window with a clave in it
- **WHEN** the player picks "Quitar la clave" and then an oficio
- **THEN** a normal run starts, with a number of its own

### Requirement: The words to give a friend
The run menu and the summary SHALL show the run's four words, «Clave: …» / "Code: …" in the menu and «La clave de este viaje: …» / "This run's code: …" on the summary, each with a button «Copiar la clave» / "Copy the code" that then reads «Copiada» / "Copied".

#### Scenario: A guest copies too
- **GIVEN** a client in a run
- **WHEN** they open the run menu
- **THEN** it shows the same four words as the host's

### Requirement: The message that is copied
It SHALL copy one line in the player's language: «90 MILLAS · Te paso la clave de mi viaje: guagua mango chancleta bolero · serie 3 · A ver hasta dónde llegas.» / "90 MILLAS · Here's the code for my run: guagua mango chancleta bolero · series 3 · Let's see how far you get." The series is this copy's. Every player of a party SHALL see the same words. Nothing SHALL say that a clave leaves the secret cay out. With exactly 1 player, offline, it is the same.

#### Scenario: Solo, after a good trip
- **GIVEN** one offline player on the summary of a normal run
- **WHEN** they pick "Copiar la clave"
- **THEN** the message is on the clipboard with that run's words, and the button reads "Copiada"
