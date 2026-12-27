## ADDED Requirements

### Requirement: Friends who are playing
In a copy whose platform knows the player's friends, "Unirse" SHALL list above the field the parties those friends are in, one row for each party, under a small heading. With nobody to list there is no heading and no gap: the plain copy, the phone, Steam closed and an evening with nobody about all have the screen of before.

A row SHALL carry the name of whoever hosts if they are on the player's list, and otherwise the friend's who is in it, with "Con" before it; then where the party is and how many are aboard. A name is cleaned as in "The name a platform gives" and never translated. When the screen opens, the parties that can be entered come first and the others after, each lot by name. Four rows are in view, and from there on there is a bar.

The focus SHALL be on the first party that can be entered. With none, it is where it was before ("The last address").

Pressing a row SHALL join that party as "Conectar" does with a friend it remembers ("Join screen"). Nothing is asked of the player in between, save what a trip of the day asks by its own rules, and a failure is said on the same screen. A party that is full, has ended or is of another version SHALL look closed, take the focus all the same and say why in the line under the field, with the lines of "A look before asking" (net-platform); pressing it makes the "no" sound and connects nothing. A full party in which the player's own body may still be waiting is open to them. What only the host knows, such as having put this player out, is said when they try.

| When | Español | English |
| --- | --- | --- |
| Heading | Jugando ahora | Playing now |
| In the lobby, two aboard | Yuni · Por salir, 2/4 | Yuni · About to set sail, 2/4 |
| In a run | Yuni · Isla 3, día 4, 2/4 | Yuni · Island 3, day 4, 2/4 |
| Whoever hosts is not on the list | Con Robertico · Isla 3, día 4, 3/4 | With Robertico · Island 3, day 4, 3/4 |
| A name with nothing left to show | Alguien de tu lista | Someone on your list |
| The same, after "Con" | Con alguien de tu lista | With someone on your list |
| It ended with the screen open | Yuni · Se acabó | Yuni · It's over |
| The line under the field, on a row that can be entered | Dale pa' entrar. No hace falta invitación. | Press it to join. No invitation needed. |
| The same, on a row with "Con" | Quien hospeda no está en tu lista. Si no te deja entrar, pídele una invitación a Robertico. | The host isn't on your list. If you can't get in, ask Robertico for an invitation. |
| The same, on a party that ended because no friend is in it any more | En esa partida ya no queda nadie de tu lista. | Nobody on your list is in that game anymore. |

#### Scenario: Exactly 1 player, one press
- **GIVEN** exactly 1 player on the title, with nobody's invitation, and Yuni on their list with a party of two on her third island
- **WHEN** they open "Unirse" and press accept once, by keyboard or by gamepad
- **THEN** the row "Yuni · Isla 3, día 4, 2/4" had the focus, and the game is joining her party through the platform with no address read

#### Scenario: Exactly 1 player, nobody playing
- **GIVEN** exactly 1 player with Steam open and no friend in a party, or with Steam closed, or in the plain copy
- **WHEN** they open "Unirse"
- **THEN** there is no heading and no row, and the focus and the size of the window are those of before

#### Scenario: A full party
- **GIVEN** the only party on the list, Yuni's, with four aboard
- **WHEN** the player opens "Unirse", goes up to her row and presses it
- **THEN** the focus began on the field, the row looks closed, the line reads "La partida de Yuni está llena: ya van cuatro.", the "no" sounds, and nothing connects

#### Scenario: One's own place in a full party
- **GIVEN** a player whose line dropped 20 seconds ago in Yuni's run, and her party reading 4/4 all the same, because somebody took the place
- **WHEN** they open "Unirse"
- **THEN** her row can be pressed, and the join goes to the host

#### Scenario: Two friends in one party
- **GIVEN** Robertico and Dayana in the party of somebody who is not on the player's list
- **WHEN** the player opens "Unirse"
- **THEN** there is one row, it begins with "Con", and its line does not promise that no invitation is needed

#### Scenario: Two friends with one name
- **GIVEN** two friends called Papo, each hosting
- **WHEN** the player presses the second row
- **THEN** the join goes to the party of that one

#### Scenario: A friend called "Volver"
- **GIVEN** the game in English and a friend whose name is "Volver"
- **WHEN** their row shows
- **THEN** it begins with "Volver"

### Requirement: The list of friends stays still
While the join screen is open no row of friends SHALL change its place, and nothing that comes in SHALL take the focus or move the list. Rows change where they are: who is aboard, the island, the day, whether they are closed. A party that ends turns closed, says so, and is gone the next time the screen opens. One that appears goes last. If the list was empty until then, the heading comes with it and the focus stays where it was. The window grows downwards; it goes up only when it would not fit in the view.

The party in focus SHALL be looked at again every 5 seconds, and another when the platform says that something changed with its friend. While there is no answer the row stays as it was, and so do they all if Steam closes meanwhile: the join says why. While a join is under way no row takes the focus or a press; when it fails, the focus goes where "Join screen" puts it, as ever, and the rows can be pressed again.

The line under the field says what the row in focus has to say, and gets back what it said before when the focus leaves the list. While there is a list it keeps room for two rows of text, or for the whole of a failure's line that waits to come back, so going up and down moves nothing. A row takes the focus from the mouse when the mouse moves over it, and never by appearing under it.

#### Scenario: Exactly 1 player, the party ends under the finger
- **GIVEN** exactly 1 player with the focus on Yuni's row
- **WHEN** her party closes, and then they press
- **THEN** the row still has the focus and reads "Yuni · Se acabó", the others are where they were, the "no" sounds and nothing connects; with "Unirse" opened again, she is not in the list

#### Scenario: Somebody starts while the player writes
- **GIVEN** a player with "192.168" written in the field and two rows on the list
- **WHEN** Papo opens a party
- **THEN** his row is the third, the first two have not moved, and the field keeps its text, its focus and its caret

#### Scenario: The last place is taken
- **GIVEN** the focus on a row that reads 3/4
- **WHEN** somebody else gets in
- **THEN** within a few seconds the row reads 4/4 and looks closed, with the focus on it and the line saying why

#### Scenario: Everything at once
- **GIVEN** six parties, one with the longest name and text a row can have, the longest line of a failed join, and "Volver a entrar" on the screen
- **WHEN** it is looked at in both languages
- **THEN** the window is whole inside the 640×360 view, four rows show with the bar beside them, and no row is cut

### Requirement: The name a platform gives
While the player has chosen no name, a copy with Steam open SHALL call them by the name of their Steam account wherever their name goes: alone, hosting and in somebody else's party. A name chosen in the game always wins. Steam's counts as a name given ("The game speaks to who the player is"). It SHALL never be written to the settings: whoever changes it there has the new one at the next launch.

It is cleaned first, and so is every friend's in "Unirse": what "Player name" takes out; each letter that the game's two fonts do not draw ("Letters of the game's own"); and what is past 16 characters. With fewer than two letters or numbers left there is no name: the player is "Balsero", in the form that fits them, and a friend is "Alguien de tu lista".

In "Ajustes", with no name chosen, the field SHALL be empty with Steam's name in it as the hint, and leaving the screen SHALL store nothing. Emptying a chosen name goes back to Steam's. The plain copy and the phone are as before.

#### Scenario: Exactly 1 player, alone
- **GIVEN** exactly 1 player, offline, with no name chosen and "Dayana" as their Steam name
- **WHEN** they play a run alone, and then host one
- **THEN** both runs call them "Dayana", and the settings file still holds "Balsero"

#### Scenario: Letters the game cannot draw
- **WHEN** Steam's name is "🔥Papo🔥 el Loco", "Маша" or "★ X ★"
- **THEN** the game calls them "Papo el Loco", and in the other two cases "Balsero" or "Balsera"

#### Scenario: In and out of Ajustes
- **GIVEN** the player of the first scenario
- **WHEN** they open "Ajustes" and leave it, and then change their name on Steam and open the game again
- **THEN** the field was empty with "Dayana" as its hint, and the game calls them by the new name

#### Scenario: Steam closed tonight
- **GIVEN** the same player, with Steam closed
- **WHEN** they host by address
- **THEN** their name is "Balsero" or "Balsera", and nothing is asked

## MODIFIED Requirements

### Requirement: The last address
The join screen SHALL open from the title with the address this install tried last, kept with its settings and never sent anywhere. At a keyboard the field has the focus with the address selected; with a gamepad "Conectar" has it. When it opens with a friend's party that can be entered, that row has the focus instead ("Friends who are playing"), and the address waits in the field. A stored value that is not a well-formed address is dropped. The name of a friend tried through a platform SHALL never be stored there. Solo never opens that screen.

#### Scenario: The same friend tomorrow
- **GIVEN** a player who joined "192.168.1.20" yesterday
- **WHEN** they open "Unirse" and press Enter or A
- **THEN** the game connects to "192.168.1.20"

#### Scenario: After an invitation
- **GIVEN** a player whose last address is "192.168.1.20" and who then joins Yuni through a platform, twice
- **WHEN** they open "Unirse" from the title
- **THEN** the field holds "192.168.1.20"

#### Scenario: Exactly 1 player, an address with a friend about
- **GIVEN** exactly 1 player on the title, whose last address is "192.168.1.20", and Yuni hosting on their list
- **WHEN** they open "Unirse", go down to "Conectar" and press it
- **THEN** the game connects to "192.168.1.20" and not to Yuni

### Requirement: Words of the Steam copy
The Steam copy SHALL give its own hints on the title and its own note in the lobby ("Words for each way in"). An invitation that brings no name SHALL show on the join screen as "Alguien", and "Conectar" goes on trying the same party.

| Where | Español | English |
| --- | --- | --- |
| Title, on "Hospedar partida" | Abre una partida para hasta 4 jugadores. Tu gente de Steam entra con una invitación, desde cualquier casa. | Open a game for up to 4 players. Your Steam friends come in by invitation, from any house. |
| Title, on "Unirse" | Con Steam abierto, aquí sale tu gente que esté en una partida. También se entra con una dirección. | With Steam open, your friends who are in a game show up here. You can also join with an address. |
| Lobby's note, Steam's way open | Dale a «Invitar amigos». Pueden entrar desde cualquier casa. | Press "Invite friends." They can join from any house. |
| Join screen, an invitation with no name | Alguien | Somebody |

The plain copy and the phone SHALL keep their sentences letter for letter. To exactly 1 player the hints are only words: nothing about Steam comes between them and "Jugar a solas".

#### Scenario: Exactly 1 player on the title
- **GIVEN** exactly 1 player on the title of the Steam copy, with Steam open or closed
- **WHEN** the focus goes over "Jugar a solas", "Hospedar partida" and "Unirse", in Spanish and in English
- **THEN** the first has the hint of every copy, the other two have the table's, and "Jugar a solas" starts the run offline

#### Scenario: Opened by Steam, and nobody answers
- **GIVEN** the game started by an invitation of which only the lobby is known
- **WHEN** the join fails and the player presses "Conectar"
- **THEN** the field read "Alguien", and the same lobby is tried again

### Requirement: First-launch name
While the player name is "Balsero" and this install has never been asked, the title SHALL open a name window over the menu: "¿Cómo te llamas?", a text field with the focus, "Listo" and, on a computer, "Letra grande", which is written in letters of 16 px with either size. The window is made again when the size changes and keeps what the field had, a platform's name too. With a name from a platform ("The name a platform gives") the field SHALL open with it, selected, so that writing takes its place; a gamepad's letters open with the name in them, as with the last address, where Start keeps it and X takes it out. "Listo" or Enter saves the cleaned name; a blank, or the platform's name left as it came, saves none, and the game goes on calling the player by the platform's name, or "Balsero" without one. Esc skips, with the same result. Either way the install is marked as asked and never asked again, and whatever waits for the player's name goes on once this window closes, whether or not a name was saved; "Ajustes" still changes the name. A join from outside the game goes ahead, and the window waits for a later title.

#### Scenario: A first launch, solo
- **GIVEN** a fresh install, offline, with exactly 1 player
- **WHEN** the title shows
- **THEN** the name window is open with the text field focused, and no title button has the focus

#### Scenario: Large letters before anything else
- **GIVEN** the name window on a first launch on a computer, offline, with exactly 1 player, and "Yuni" written in it
- **WHEN** the player goes down to "Letra grande" with the arrows or the stick and presses it
- **THEN** "Grande" is saved, the window and the title are in the large letters, "Yuni" is still written, and the same button, now "Letra normal", has the focus and takes it all back

#### Scenario: A name given
- **GIVEN** the name window on a first launch
- **WHEN** the player types "Dayana" and presses Enter
- **THEN** the name is "Dayana" and saved, the window closes, "Jugar a solas" has the focus, and the next launch opens no window

#### Scenario: Skipped
- **GIVEN** the name window on a first launch
- **WHEN** the player presses Esc
- **THEN** the name stays "Balsero", the window closes, and the next launch opens no window

#### Scenario: A name already chosen
- **GIVEN** an install whose saved name is "Yuni" from before this change
- **WHEN** the title shows
- **THEN** no name window opens

#### Scenario: Exactly 1 player, with a name on Steam
- **GIVEN** a fresh install of the Steam copy, and exactly 1 player called "Robertico" on Steam
- **WHEN** the title shows and they press Enter
- **THEN** the field read "Robertico", selected; the run they start calls them "Robertico"; the settings hold no such name; and the next launch opens no window

#### Scenario: The same, with a gamepad
- **GIVEN** the same install and the same player, with a gamepad
- **WHEN** the title shows and they press A and then Start
- **THEN** the letters opened with "Robertico" written, both windows close, and the run they start calls them "Robertico" with no such name in the settings

#### Scenario: Invited before the first question
- **GIVEN** the same install, opened for the first time by an invitation
- **WHEN** Robertico comes into Yuni's lobby
- **THEN** his seat reads "Robertico", and the question waits for a later title

### Requirement: Player name
The player name SHALL be at most 16 characters, default "Balsero". While it is the default, a name from a platform is used in its place ("The name a platform gives"). Cleaning removes control characters and the marks that change text direction or draw nothing (zero-width characters, bidi overrides and isolates), and SHALL put together a letter and an accent that come as two characters. A player's name SHALL be shown as it is in every language, also where it is a word of the menus. A blank or unprintable name falls back to "Balsero".

#### Scenario: Name cleaned
- **WHEN** the player enters a 30-character name with control characters
- **THEN** the control characters are removed and the name is cut to 16 characters

#### Scenario: A name with a right-to-left override
- **GIVEN** a name that wraps "Yuni" in a right-to-left override
- **WHEN** it is cleaned
- **THEN** it reads "Yuni", with no direction marks left

#### Scenario: An accent in a piece of its own
- **GIVEN** a name whose ñ was copied as an n and a tilde
- **WHEN** it is cleaned
- **THEN** it has one ñ, which the game's letters can draw

#### Scenario: Somebody called Salir
- **GIVEN** a game in English and a friend called "Salir"
- **WHEN** the lobby, the crew list and the map show their name
- **THEN** it reads "Salir"


#### Scenario: Exactly 1 player, with no platform
- **GIVEN** exactly 1 player, offline, in a copy without a platform, who chose no name
- **WHEN** they start a run
- **THEN** the run calls them "Balsero" or "Balsera", as before

### Requirement: No name and no address in the report
The text SHALL hold no player's name, no internet address, no player id, nothing this install proves who it is with (its key) and no user name of the computer, whoever wrote the line they were in. In a copy with Steam it SHALL hold neither the name of the player's Steam account, nor the name of any friend listed in "Unirse" since the game opened, nor the number of any Steam account or lobby, also in the lines the add-on wrote. The log of an earlier session goes through the same.

#### Scenario: An error that names a file
- **GIVEN** a player called Yunisleidy, with 2 friends in the party, on a computer whose user is "maria"
- **WHEN** the log holds `C:/Users/maria/AppData/...`, `192.168.1.20:7777` and a friend's name
- **THEN** none of the three is in the text, and the rest of each line is

#### Scenario: A name that is also one of our words
- **GIVEN** a player called Caridad on the lighthouse key, whose id is `lighthouse_caridad_5`
- **WHEN** they open "Contar un fallo"
- **THEN** the lines the game wrote about the run keep their ids whole, and the run in the file opens again

#### Scenario: Solo, a line with the key in it
- **GIVEN** exactly 1 player, offline, whose log has a line with the 64 letters of the install's key
- **WHEN** they open "Contar un fallo"
- **THEN** the line is in the text and the key is not

#### Scenario: Exactly 1 player, after a look at "Unirse"
- **GIVEN** exactly 1 player who saw Yuni in the list and joined nobody, and a log in which the add-on wrote "Yuni", `76561197960265728` and `109775241234567890`
- **WHEN** they open "Contar un fallo"
- **THEN** the lines are in the text without the name and without the two numbers, and the run's own numbers are whole
