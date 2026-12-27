# phone-play Specification

## Purpose

TBD - created by archiving change con-los-dedos. Update Purpose after archive.

## Requirements

### Requirement: A phone gets a frame and a computer does not
On a phone the program SHALL start in a frame that holds the same shell a computer runs, in a picture of exactly 640×360, centred, with the touch controls drawn at the screen's own resolution. The picture SHALL have the largest whole-number scale that fits, or all of the screen where that is a tenth larger or more, with its dots kept even. On a computer the frame SHALL NOT be loaded, and nothing it brings SHALL change how the game looks, sounds or plays.

#### Scenario: A wide phone
- **GIVEN** a screen of 2400×1080
- **THEN** the picture is drawn three times as big in the middle and 80 of its pixels are free at each side for the controls

#### Scenario: A screen between two whole numbers
- **GIVEN** a screen of 2992×1344
- **THEN** the picture is as tall as the screen, about 80 of its pixels are free at each side, and a tap lands on what is under the finger

#### Scenario: Alone on such a phone
- **GIVEN** exactly 1 player on it, with no network
- **WHEN** they start a run, walk and pick a slot with fingers
- **THEN** each does what it does on any other phone

#### Scenario: A computer
- **WHEN** the game starts on Windows
- **THEN** the shell is the main scene, and prompts and keys are the ones they were

### Requirement: Two thumbs play a run
The controls SHALL be a stick and buttons that stand for the gamepad's inputs. The stick SHALL walk, and run when pushed well past its ring. Both SHALL be in reach of a thumb in every direction from where the stick rests. A tap on the crouch button SHALL last until the next, whatever opens and closes between them; walking into the water ends it too, as going down or being taken does, and in the water it lasts as long as the dive (player-movement "Crouch and run by one press"). A tap SHALL count however short it is.

#### Scenario: Alone
- **GIVEN** exactly 1 player on a phone, with no network
- **WHEN** they start a run, walk, pick a slot with the other hand, crouch, make something at the bench and look at the map, all with fingers
- **THEN** each does what the same input does on a gamepad, and the run can be finished and won

#### Scenario: A thumb on the stick
- **WHEN** one thumb walks and the other taps a slot
- **THEN** the slot is picked and the player goes on walking

#### Scenario: Hidden and looking at the map
- **GIVEN** a player who tapped crouch
- **WHEN** they open and close the map, a note or the menu
- **THEN** they are still crouched

#### Scenario: The phone turned round
- **WHEN** the phone is turned so that its camera hole is at the other side
- **THEN** within a second no button is under the hole

### Requirement: Only the buttons that mean something
The glass SHALL show the whole set in play; the hand, the arrows a window reads and back while one is open; back alone in a menu, and not where there is nothing to go back to. Whoever watches a friend SHALL have the arrows only with somebody else to watch, and the attack button only while it makes them a crab or ends it. A dead player's three hands SHALL always be bright, though the host may answer that there is nothing to do. The words on screen SHALL name a button by the picture on it.

#### Scenario: What a button would do
- **WHEN** a living player has nothing in reach of the hand
- **THEN** its button is dim, and pressing it does what the same button does on a gamepad

#### Scenario: Alone
- **GIVEN** exactly 1 player in a run on a phone
- **WHEN** they play
- **THEN** the attack button is on the glass and there are no arrows to change friends

#### Scenario: Dead, with one friend alive
- **GIVEN** two players, one of them dead and on a phone's glass
- **WHEN** the line says that a button makes them a crab
- **THEN** that button is on the glass, it makes the crab and ends it, and there are no arrows beside the friend's name

#### Scenario: Two friends to watch
- **GIVEN** a dead player on a phone's glass with two friends alive
- **WHEN** they read who they are watching
- **THEN** the line names the two arrows by their pictures, and both are on the glass

### Requirement: Fingers press the game's own screens
A finger that lands on no control SHALL act as a pointer on the picture, and a tap up to 14 of the picture's pixels beside a button SHALL press it, but on the cells of a volume, which take the finger that is on them. A button that cannot be pressed now SHALL take the taps on it and do nothing, and one that a window covers SHALL take none. A tap beside an open list SHALL only close it. Choosing an oficio or a recipe SHALL take two taps, the first of which shows it. The phone's keyboard SHALL come only when a text field is tapped.

#### Scenario: Reading before choosing
- **WHEN** a player taps an oficio that is not the one they have
- **THEN** its story shows and the heading says to tap again, and only the second tap starts the run

### Requirement: The phone's own habits
The phone's back SHALL close what is open, leave a lobby or a summary as its own button does and, in play, open the run's menu; it SHALL NOT end the program. Alone, that menu SHALL stop the run as on a computer. When the app is left, every held control SHALL be let go, a run played alone SHALL be paused, and the run SHALL be written so it can be gone on with if the phone ends the program.

#### Scenario: A call in the middle of a run
- **GIVEN** exactly 1 player in a run with a thumb on the stick
- **WHEN** another app comes to the front and the player returns
- **THEN** the run waits in its menu and nobody is walking

#### Scenario: The phone ended the game
- **WHEN** the program is started again
- **THEN** the title offers to go on with the run

### Requirement: A phone and a computer play together
A phone's copy and a computer's copy of the same commit SHALL be able to play one run, with the same messages.

#### Scenario: Joining a friend's computer
- **WHEN** a phone joins a run hosted on a computer
- **THEN** its walking, crouching and quick chat are seen there

### Requirement: A phone's first launch
On its first launch on a phone the game SHALL use large letters and "one press instead of holding". What the player changes later SHALL stay.

#### Scenario: Changed by the player
- **GIVEN** a player who turned "one press" off
- **WHEN** the game starts again
- **THEN** it is still off

### Requirement: Menus for a finger
On a phone a menu SHALL be read in the large letters, and whatever is pressed in it SHALL be at least 32 pixels of the picture high and wide, with none over another. Nothing in a menu SHALL be cut or off the picture, in Spanish or in English. On a computer with "Normal" the same windows SHALL stay as their scenes draw them; with "Grande" they have a layout of their own ("Menus in large letters on a computer", ui-shell).

#### Scenario: Alone, from the name to the run
- **GIVEN** exactly 1 player on a phone, with no network
- **WHEN** they write their name, press "Jugar a solas", tap an oficio and tap it again
- **THEN** the run starts, and each tap was on something at least 32 pixels high

#### Scenario: A computer
- **GIVEN** "Normal" in "Tamaño de la letra"
- **WHEN** the oficio window opens on Windows
- **THEN** its place, its size, its letters and its buttons are the ones they were

### Requirement: More than fits scrolls under a finger
A window with more than fits SHALL scroll under a finger, wherever in it the finger starts, and SHALL show that there is more. Its way out SHALL be in sight without scrolling.

#### Scenario: A list longer than the picture
- **GIVEN** a player with every keepsake in Recuerdos
- **WHEN** a finger lands on one and moves up
- **THEN** the list follows it and nothing is chosen, and the points' boosts come into sight

#### Scenario: A row half in sight
- **WHEN** a finger taps the part that shows of a row cut by the list's edge
- **THEN** that row is chosen and the list has not moved

#### Scenario: Stopping the list
- **WHEN** a finger lands on a list that is still gliding
- **THEN** the list stops, and no keepsake is chosen and no point is spent

### Requirement: Back off the menus
On a phone with a bar at each side the glass's back button SHALL be off the picture while a menu is open. On one with no bars it SHALL NOT be shown over a menu, whose own way out and the phone's back gesture do the same.

#### Scenario: A phone with no bars
- **GIVEN** a screen of 1920×1080
- **WHEN** the lobby is open
- **THEN** no button of the glass covers any part of it, and the phone's back gesture leaves it

### Requirement: The phone shows the game's own face
The Android copy SHALL carry a layered icon drawn from the game's icon, whose sail, sun and balsero are whole in every shape a phone cuts, and the same shape in one colour. From the tap on it to the title, every phone SHALL show the game's own icon on the game's dark blue, never the phone's light ground nor the engine's logo, and the title SHALL come up out of that blue. The game's icon and start on Windows SHALL stay as they are.

#### Scenario: A round icon
- **WHEN** a phone cuts the icon into a circle
- **THEN** the sail, the sun and the balsero are inside it

#### Scenario: The start
- **GIVEN** exactly 1 player, no network and a phone in its light colours
- **WHEN** they tap the icon
- **THEN** they see the raft at sunset on the game's dark blue, then that blue alone for a moment at most
- **AND** the title comes up out of it in under half a second

### Requirement: A phone hosts
A phone that hosts SHALL offer only addresses that somebody near it can reach: its Wi-Fi's, or that of the Wi-Fi it shares, and never one of the mobile network. With none it SHALL say how to get one, and it SHALL offer the new address by itself when the phone joins or shares a Wi-Fi while the lobby is open. The lobby SHALL say that the run stops for everybody while its phone is in another app. A computer SHALL offer the addresses and the lines it did.

#### Scenario: On the mobile network only
- **GIVEN** a phone with no Wi-Fi
- **WHEN** its owner hosts a game
- **THEN** no address is offered, and the lobby says to join a Wi-Fi or to share one

#### Scenario: Sharing its own Wi-Fi
- **GIVEN** that lobby open
- **WHEN** the owner shares the phone's Wi-Fi and comes back
- **THEN** the lobby has the address that a friend on that Wi-Fi can write

#### Scenario: One player
- **GIVEN** exactly 1 player on a phone who hosts and waits for nobody
- **WHEN** they press start
- **THEN** the run starts, with no friend and no internet needed

### Requirement: An invitation is sent
On a phone the button for the invitation SHALL open the phone's own menu for sending, with the whole invitation in it, and SHALL leave it copied as well. It can be sent again to another friend. On a phone where that menu does not open the button SHALL copy and say so.

#### Scenario: By WhatsApp
- **WHEN** a host on a phone presses "Mandar invitación" and picks a chat
- **THEN** the friend gets the text that "Unirse" takes pasted whole

### Requirement: The phone shakes
On a phone played with fingers, each sound that shakes a gamepad SHALL shake the phone instead, for no longer than it would shake the gamepad, and a softer one for less time. With a gamepad in hand the gamepad SHALL shake and not the phone, and with keys nothing. The box in Comodidad SHALL turn it off and on for both. A computer SHALL shake only a gamepad in use.

#### Scenario: A blow
- **WHEN** a player on a phone is hit
- **THEN** the phone shakes once, for less than half a second

#### Scenario: Turned off
- **WHEN** the box is not ticked
- **THEN** nothing shakes

### Requirement: Words for a phone
On a phone played with fingers no menu line and no HUD line that can be shown SHALL name a key, a keyboard, a gamepad, a mouse or this computer, or a button that the glass has not, in Spanish or in English; nor SHALL the reason why a connection failed. With a gamepad or keys in hand the lines of play and "Controles" SHALL name theirs. A computer SHALL read the same lines as before.

#### Scenario: Asleep
- **WHEN** a player on a phone sleeps, alone
- **THEN** the line says to tap to get up, and a tap anywhere does it without pressing what is under the finger, also where the thumb rests; the menu and the map open with the player asleep

#### Scenario: A trade with a gamepad
- **GIVEN** exactly 1 player on a phone with a gamepad in hand
- **WHEN** a trade opens
- **THEN** the line on what is held out names the gamepad's buttons and nothing to tap

#### Scenario: Nobody answers
- **WHEN** a phone cannot join at an address of its own network, and nobody has answered
- **THEN** the join screen speaks of the same Wi-Fi first, and of Windows only for a host on a computer

#### Scenario: The first run, alone
- **GIVEN** exactly 1 player on a phone's glass, on their first run
- **WHEN** the page on how to play opens
- **THEN** it says that past the ring one runs, and that one tap works while "one press instead of holding" is on, and every button it names is on the glass

#### Scenario: The bag under an open list, one player
- **GIVEN** exactly 1 player on a phone's glass with a coconut picked in the bag
- **WHEN** they open the crafting list
- **THEN** the line over the bag says "Coco" and names no button, and the buttons are back in it when the list closes

### Requirement: Time away is not played
The time a phone was away from the game SHALL NOT count in the length of a run it plays alone or hosts.

#### Scenario: A call of ten minutes
- **WHEN** a player alone is called one minute into the run and comes back after ten
- **THEN** the run is one minute long

### Requirement: Back from a call
A phone that was away from a friend's game for 8 s or more SHALL join it again by itself, once, into the same body if it still waits, and SHALL say how it goes. If it has heard that the host's phone is away too, it SHALL wait with the others and join once the host is back; if it has not, it tries once, and the join screen says that the host does not answer, with the address written. One that was away for less SHALL go on with the same connection. Pulling down the notices SHALL NOT count as leaving.

#### Scenario: A minute away
- **WHEN** a friend's phone comes back after a minute
- **THEN** it is in the run again with nothing pressed

#### Scenario: The host has closed the game meanwhile
- **WHEN** it cannot get in
- **THEN** the join screen says so, with the address written, and nothing is tried again by itself; when the phone has heard that the run is kept for another day, or given up, the window that says it stays and nothing is tried at all

#### Scenario: Two phones away at once
- **GIVEN** a host and a friend, both on phones: the host looks at a message, and then the friend at another
- **WHEN** the friend comes back first, after a minute
- **THEN** they are still in the run or the lobby, under the window that says who is awaited, and in it again once the host is back

### Requirement: The picture comes back with the player
When a phone comes back to the game and nothing has been drawn for two seconds, the game SHALL have Android make its surface again, without the player doing anything and with the run as it was. A phone that draws SHALL NOT be touched, nor one that is out of sight. On a computer nothing SHALL be asked.

#### Scenario: Black after coming back, alone
- **GIVEN** exactly 1 player in a run on a phone, with no network
- **WHEN** the phone leaves and comes back during one long picture and the engine stops drawing
- **THEN** the picture is back within three seconds and the run goes on

#### Scenario: A phone that is well
- **WHEN** the player leaves for a moment and comes back and the game draws
- **THEN** its surface is left alone

### Requirement: Rock, paper, scissors on the glass
While a player on a phone chooses a hand, the hand, use and give buttons SHALL be on the glass and lit, and each SHALL choose the hand the line on screen names beside its picture. Beside a friend ashore the give button SHALL be bright with an empty hand too.

#### Scenario: A phone and a computer
- **GIVEN** a player on a phone beside one on a computer, with an empty slot selected
- **WHEN** the phone's player taps give, the other takes the dare, and the phone's player taps use
- **THEN** the phone's player shows paper on both screens

#### Scenario: Alone
- **GIVEN** exactly 1 player, offline
- **WHEN** they play a run on a phone
- **THEN** the three buttons never light, and give is dim with an empty hand

### Requirement: A run's windows take the finger
On a phone, a tap on a choice of a window open in a run (a trade, an answer, a set piece, the locker, the domino lock, the night sky, the crafting list) SHALL light it, and a tap on the lit choice SHALL do what the interact button does with it. A finger that moves away before it lifts SHALL do nothing. On a computer these windows SHALL look and work as before.

#### Scenario: Taking from the locker
- **WHEN** a player alone taps the row of the ropes, and taps it again
- **THEN** the first tap lights the row and the second puts the ropes in the bag

### Requirement: Cards go on with a tap
On a phone, a tap on a talk's or the capture's card SHALL go on as interact does, and a tap on a note SHALL close it. A window SHALL take no tap in its first 0.4 seconds.

#### Scenario: Tapping through a talk
- **WHEN** the last line of a talk gives way to a question under a tapping finger
- **THEN** that tap answers nothing

#### Scenario: The capture's card, one player, either hand
- **GIVEN** exactly 1 player on a phone's glass whose capture is playing
- **WHEN** they tap the portrait, the arrow or the picture of the button
- **THEN** it goes on, with the stick at the left and with the stick at the right

### Requirement: Choices a finger can tell apart
On a phone, a choice of such a window SHALL be at least 17 of the picture's pixels high, and 28 where the window has the room. The names of the crafting list SHALL be 24 high and SHALL be pulled with the finger, keeping one lit on show.

#### Scenario: A long list
- **WHEN** a player pulls the crafting list up by two rows
- **THEN** the next two names come up from below, and nothing is made

### Requirement: No wait without a word
On a phone and on a computer, a run asked for from the title, or again from the summary, SHALL first cover the picture with a line and then load. While it covers, nothing pressed (a finger, the back gesture, a key, a button) SHALL do anything. It SHALL go once the run is drawn, and presses SHALL count from that moment. With no window a new run SHALL load in the same call, with nothing shown.

#### Scenario: A new run
- **WHEN** a player alone on a phone chooses an oficio
- **THEN** a line covers the picture, and the run is there when it goes

#### Scenario: Going on with a run
- **WHEN** a player alone on a phone goes on with a run whose island is made already
- **THEN** a line still covers the picture until the run is there

#### Scenario: A computer
- **WHEN** a player alone on a computer asks for a new run
- **THEN** the same line covers the picture until the run is there

### Requirement: The night does not stop the picture the first time
On a phone, the shaders that a run needs after its first picture (the night, the fog, the heat) SHALL be drawn once under the first line.

#### Scenario: The first night
- **WHEN** a player alone on a phone sees their first night
- **THEN** its shader was compiled already

### Requirement: The end of a run under a finger
On a phone the run summary SHALL take the whole picture, with its list scrolling under a finger and every button in sight without scrolling, at least 32 pixels high. "Otra vez" and "Volver al inicio" SHALL stand apart from the buttons that open a page. On a computer with "Normal" the summary SHALL stay as its scene draws it; with "Grande" it has a layout of its own ("Menus in large letters on a computer", ui-shell).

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

### Requirement: A bag for a finger
On a phone played with fingers, the slots of the player's bag SHALL be drawn between the stick and the other thumb's buttons, each as wide as that room allows and at most 34 of the picture's pixels, clear of every button and of the stick, with 12, 14 or 16 slots. On a computer the bag SHALL look and work as before.

#### Scenario: Fourteen slots on a wide phone
- **WHEN** a player alone wears the belt on a 20:9 phone
- **THEN** the fourteen slots are 34 pixels wide, and the weight and the item's line stand beside them

### Requirement: The finger picks and reads
On a phone, a finger on the bag SHALL select the slot under it at once and as it slides along the row, SHALL never use, give or drop anything, and that slot SHALL be shown larger over the finger. Resting 0.4 s on a slot that holds something SHALL show its card until the finger lifts.

#### Scenario: Looking for the coco
- **WHEN** a player slides a finger from the rope to the coco and rests there
- **THEN** the coco is selected and its card is read, and it goes when the finger lifts

### Requirement: Buttons off what is read
On a phone with no bars beside the picture, no button SHALL cover the bag, its weight, the item's line, the rows of a run's window or an arrow that points off the screen.

#### Scenario: The raft is to the right
- **WHEN** the raft is off the right edge of a 16:9 phone
- **THEN** the arrow that points at it stands beside the buttons, not under them

#### Scenario: A long note on a recipe, one player
- **GIVEN** exactly 1 player at the bench on a 16:9 phone with large letters
- **WHEN** any recipe is highlighted, in Spanish or in English
- **THEN** its note ends before the back button

### Requirement: A phone keeps the game's log
On a phone the game SHALL keep its log and the trail of the run as on a computer, and the trail SHALL name the phone's model. A session SHALL count as a crash only when it ended with the game in sight. One that the phone ended out of sight SHALL NOT.

#### Scenario: Ended out of sight
- **GIVEN** exactly 1 player, offline, in a run on a phone
- **WHEN** they leave for another program, the phone ends the game, and they open it again
- **THEN** the title says nothing of a crash

#### Scenario: It dies in the middle of a run
- **GIVEN** a player alone who took a call, came back and went on playing
- **WHEN** the game dies in sight and is opened again
- **THEN** the title says once that it closed suddenly, and "Contar un fallo" holds that session's log

### Requirement: Telling of a fault from a phone
On a phone "Contar un fallo" SHALL take the whole picture, in the large letters, with its text moving under a finger and its buttons at least 32 pixels high. Its button SHALL open the phone's menu to send the text with, and copy it too. The window SHALL say that it is copied.

#### Scenario: By WhatsApp
- **GIVEN** 1 player on a phone, in a run that will not go on
- **WHEN** they open the run menu, Ajustes and "Contar un fallo", and tap "Mandar"
- **THEN** the phone asks what to send it with, and the whole text goes

#### Scenario: Nothing to send with
- **WHEN** the phone has no program that takes a text
- **THEN** the text is copied, and the window says where to paste it

### Requirement: Settings, joining and credits for a finger
On a phone Ajustes, Sonido, Comodidad, Unirse, the credits and the lost connection SHALL be read in the large letters, with whatever is pressed at least 32 pixels of the picture high and wide and nothing cut, whatever they say, in Spanish and in English, from the title and in a run. On a computer with "Normal" they SHALL stay as their scenes draw them; with "Grande" they have a layout of their own ("Menus in large letters on a computer", ui-shell).

#### Scenario: Alone in a run
- **GIVEN** exactly 1 player in a run on a phone, with no network
- **WHEN** they open Ajustes from the pause menu and tap "-" beside the volume
- **THEN** the volume goes down one step, its cells show it, and "Volver" is in sight

#### Scenario: The longest reason
- **WHEN** joining fails for any reason the game knows
- **THEN** all of its line is in the window, and "Conectar" and "Volver" are still in it

#### Scenario: A computer
- **GIVEN** "Normal" in "Tamaño de la letra"
- **WHEN** Ajustes opens on Windows
- **THEN** its place, its letters and its buttons are the ones they were

#### Scenario: The ends of a volume
- **WHEN** a finger lands on the last cell of a volume, or on the lowest pixels of the first
- **THEN** it is 100 % or 10 %, and neither "+", "-" nor the box under it is pressed

### Requirement: The title, the lobby and the pause menu for a finger
On a phone the title SHALL have what is played alone under the left thumb and with others under the right one, and the title, the lobby and the pause menu SHALL have whatever is pressed at least 32 pixels of the picture high and wide, with none over another and nothing cut, however much they hold, in Spanish and in English. On a computer with "Normal" they SHALL stay as their scenes draw them; with "Grande" they have a layout of their own ("Menus in large letters on a computer", ui-shell).

#### Scenario: Alone, out of a run and back
- **GIVEN** exactly 1 player in a run on a phone, with no network
- **WHEN** they tap "Guardar y salir" in the pause menu, answer yes, and tap "Seguir el viaje" on the title
- **THEN** the same run goes on

#### Scenario: Everything at once
- **GIVEN** a player with a run waiting whose game was closed suddenly the last time
- **WHEN** the title opens
- **THEN** the run's line, the goal and what went wrong are read whole, and none of them is over a button

#### Scenario: A computer
- **GIVEN** "Normal" in "Tamaño de la letra"
- **WHEN** the title opens on Windows
- **THEN** its menu is one column where it was, with its hint beside the focused button

### Requirement: The glass explained
On a phone played with fingers "Controles" SHALL show the glass of that phone in small, with every button that play has on it in its place and what it does in words, with no words over a button, and SHALL say how to walk, how to run and what is tapped where it is, in Spanish and in English. Opened with a gamepad or keys in hand, and on a computer, it SHALL be the list of keys and gamepad buttons.

#### Scenario: Alone in a run
- **GIVEN** exactly 1 player in a run on a phone, with no network
- **WHEN** they open "Controles" from the pause menu
- **THEN** each button they have on the glass is there with what it does, and the chat's, which they do not have, is not

#### Scenario: A phone with no bars
- **GIVEN** a screen of 1920×1080
- **WHEN** "Controles" opens
- **THEN** the buttons in the picture stand where that phone has them, over the island and not at its sides

#### Scenario: A computer
- **WHEN** "Controles" opens on Windows
- **THEN** it is the list of keys and gamepad buttons that it was

### Requirement: The licences on a phone
A phone's copy SHALL show, from its credits and with no network, the whole text of every licence it carries of other people's work, with what each one is for and whose it is: the engine, its libraries, the fonts and what only a phone's program is built with. A computer's copy SHALL keep them as files beside the program.

#### Scenario: Alone with no network
- **GIVEN** exactly 1 player on a phone with no network
- **WHEN** they open the credits, tap "Licencias" and tap "Apache-2.0"
- **THEN** they read everything that is under it, whose it is, and its text to the end

#### Scenario: Back
- **WHEN** the phone's back gesture is made on that page
- **THEN** the credits are there again

#### Scenario: A computer
- **WHEN** the credits open on Windows
- **THEN** only "Volver" is at their foot

#### Scenario: Looking for another one
- **GIVEN** a long licence read halfway
- **WHEN** a finger drags the list at its side
- **THEN** the text stays where it was, and changes only when a name is tapped

### Requirement: What the game knows of a player
A phone's copy SHALL say, from its credits and with no network, what it keeps on the phone and that the phone's own backup may take it along, what leaves it when playing with others and to whom, what a report carries, which permissions it has, and where to ask, in Spanish and English. The same text SHALL stand in `docs/release/privacy.md`. The copy SHALL ask for no permission that the text does not name, and SHALL call no web address.

#### Scenario: Alone with no network
- **GIVEN** exactly 1 player on a phone with no network
- **WHEN** they open the credits and tap "Tus datos"
- **THEN** they read all of it, and the phone's back gesture leaves them in the credits

#### Scenario: A computer
- **WHEN** the credits open on Windows
- **THEN** only "Volver" is at their foot

### Requirement: An even pace on every phone
A phone SHALL be asked for 60 pictures a second, or for 30: until the game is closed once it has drawn fewer than 50 a second for 8 seconds in a row of play, while "Gastar menos batería" is ticked, and while nobody touches it (`telefono-humilde`). Menus and loads SHALL NOT count. The world SHALL move at the same speed at either. A computer SHALL draw as it did.

#### Scenario: A phone that cannot, alone
- **GIVEN** exactly 1 player in a run on a phone, with no network
- **WHEN** it draws 33 pictures a second for 10 seconds of play
- **THEN** it is asked for 30, and for no more in that launch

#### Scenario: One long picture
- **WHEN** a landing takes 0.7 seconds on a phone that holds 60
- **THEN** it goes on being asked for 60

### Requirement: A phone that spends less battery
On a phone Comodidad SHALL have a box, "Gastar menos batería", kept with the settings, that asks for 30 pictures a second at once and from every start. On a computer the box SHALL NOT be there.

#### Scenario: Turned on and off
- **WHEN** a player ticks the box and later clears it
- **THEN** the phone is asked for 30 at once, and then for 60 again

### Requirement: Every tap counts on a slow phone
However few pictures a phone draws, two taps on a button of the glass SHALL be two presses for the game: the second one waits until the game has had a whole picture with the button up. A press that is still waiting when its button leaves the glass SHALL do nothing.

#### Scenario: Two quick taps
- **GIVEN** exactly 1 player on a phone that draws 15 pictures a second
- **WHEN** they tap the card's button twice in a third of a second
- **THEN** the card opens and closes

### Requirement: A glass for the left hand
On a phone Comodidad SHALL have a box, "Modo zurdo", kept with the settings. While it is ticked the stick SHALL be under the right thumb and the buttons of play under the left one, on the glass at once, clear of the camera hole, of each other and of the bag's row. "Controles" SHALL show that glass. On a computer the box SHALL NOT be there.

#### Scenario: Walking alone with the right thumb
- **GIVEN** exactly 1 player in a run on a phone, with no network, and the box ticked
- **WHEN** they put the right thumb on the stick and push it to the left
- **THEN** the player walks to the left

#### Scenario: Ticked in the middle of a run
- **WHEN** a player ticks the box from the pause menu and goes back to the run
- **THEN** the buttons have changed sides, and clearing it puts them back

#### Scenario: A phone with no bars
- **GIVEN** a phone of 16:9 with the box ticked
- **WHEN** a window with rows opens at the left of the picture
- **THEN** none of its buttons stands on the rows

### Requirement: A real gamepad or keyboard puts the glass's buttons away
On a phone, a press of a real gamepad, or of a key bound to an action while no text field has the focus, SHALL hide the buttons on the glass, give the bag back to the game's own strip, and make every line name that device's buttons. The first finger SHALL bring the buttons back, pressing none of them. A gamepad that disconnects SHALL bring them back too. A drifting stick, a volume key and the phone's own keyboard SHALL change nothing.

#### Scenario: Alone with a gamepad
- **GIVEN** exactly 1 player on a phone, with no network, in a run
- **WHEN** they push the stick of a gamepad
- **THEN** they walk, no button is drawn on the glass, and the prompt names the gamepad's button

#### Scenario: Back to the fingers
- **GIVEN** that player
- **WHEN** a finger lands where the hand's button was
- **THEN** the buttons are there again and nothing was pressed, and the next tap presses it

#### Scenario: No battery left
- **WHEN** the gamepad in use disconnects
- **THEN** the buttons are on the glass again

#### Scenario: Writing a name
- **WHEN** a name is written on the phone's own keyboard
- **THEN** the glass stays as it was

#### Scenario: A menu without a finger
- **GIVEN** exactly 1 player on a phone with only a gamepad
- **WHEN** they open the credits
- **THEN** a button has the focus, "Licencias" is reached and opened, and up and down read its text to the end

#### Scenario: A stick that drifts
- **GIVEN** exactly 1 player who left the phone on the title with a gamepad paired
- **WHEN** its stick trembles at rest for three minutes
- **THEN** the phone may put its screen out, as with no gamepad

### Requirement: The screen's edges are the game's while it is played
On a phone whose "back" is a slide from the edge, the game SHALL ask for both side edges of the screen while a player plays on the glass, and SHALL give them back in a menu, in a window, on the title and with a gamepad or keyboard in hand.

#### Scenario: Alone, walking from the edge
- **GIVEN** exactly 1 player in a run on such a phone, with no network
- **WHEN** they slide a thumb in from the edge by the stick, twice in a row
- **THEN** they walk and no menu opens

#### Scenario: In the menu
- **GIVEN** the pause menu open
- **WHEN** they slide in from the edge until the phone takes it as "back"
- **THEN** the menu closes

### Requirement: A new phone brings the player's memories along
On Android the game SHALL let the phone's own backup keep its files, so that a copy installed on another phone of the same player, or again on the same one, starts with their name, settings, profile and the run they left. "Tus datos" SHALL say that the phone may do this.

#### Scenario: Alone, on a new phone
- **GIVEN** exactly 1 player who left a run halfway, on a phone with the backup turned on
- **WHEN** the game is installed on their next phone and opened, with no network
- **THEN** it knows their name and the title offers the run they left

#### Scenario: A phone with no backup
- **GIVEN** a phone whose backup is off
- **WHEN** the player plays
- **THEN** their files stay on that phone alone, as before

### Requirement: A phone left on a menu may put its screen out
On a phone the game SHALL keep the screen lit in play, with other players in the run, in a lobby and while a join is under way ("Knocking from a phone"). On any other menu, alone, it SHALL let the phone put the screen out after 3 minutes with no touch, key or gamepad, and SHALL ask for it lit again at the next one.

#### Scenario: Alone, the phone is put down
- **GIVEN** exactly 1 player with the pause menu open and no network
- **WHEN** 3 minutes pass with no touch
- **THEN** the phone may put its screen out, and the run is there when they come back

#### Scenario: Waiting behind a bush
- **GIVEN** a player in play who touches nothing
- **WHEN** 3 minutes pass
- **THEN** the screen stays lit

### Requirement: The map under fingers
On a phone, the map page SHALL open with all that is known of the island in sight, as near as that allows. One finger SHALL drag it, never past its edge. Two fingers SHALL bring it nearer or farther round what is between them, and "+" and "-" round the middle, from the whole island in sight to 12 pixels a cell. Each cell SHALL always take a whole number of pixels. On a computer with "Normal" the page SHALL be as before; with "Grande" it has a layout of its own ("Menus in large letters on a computer", ui-shell).

#### Scenario: Just landed, exactly 1 player, offline
- **GIVEN** a player alone on a phone who has just landed
- **WHEN** they open the map
- **THEN** the ground they have seen fills the middle of the chart, and "-" shows how much is left

#### Scenario: Two fingers
- **WHEN** two fingers land on the chart and move apart to twice as far
- **THEN** the cells are twice as large, and the place that was between the fingers still is

#### Scenario: A slow finger
- **WHEN** one finger drags the chart by less than a pixel at a time
- **THEN** the chart goes as far as the finger does

### Requirement: What the marks are
On a phone, the map's list SHALL name in large letters each kind of mark that is on the chart, and no other. A tap on a name or on a mark SHALL ring every mark of its kind and light its name, and the same tap again SHALL put them out. When none of that kind is in sight, the nearest to the middle SHALL come into sight.

#### Scenario: Where was the raft
- **GIVEN** a player alone with the map near and the raft out of sight
- **WHEN** they tap "Balsa"
- **THEN** the chart moves to the raft, with a ring round it

### Requirement: The libreta under a finger
On a phone, every word of the libreta SHALL be in large letters, the route's too, with no word over another whatever the run was dealt. Its writing SHALL move under a finger, and each note and the way out SHALL be at least 32 of the picture's pixels high. On a computer with "Normal" the page SHALL be as before; with "Grande" it has a layout of its own ("Menus in large letters on a computer", ui-shell).

#### Scenario: Four islands in, exactly 1 player, offline
- **GIVEN** a player alone on a phone, on the fourth island, who saw the way ahead from a lookout
- **WHEN** they open the libreta
- **THEN** the route shows all six stops and what every fork offers, in large letters and apart

#### Scenario: A note
- **WHEN** they drag the writing up to the notes and tap one
- **THEN** it is in use

### Requirement: A phone at 30 works half as often
While a phone is asked for 30 pictures a second, its world SHALL take 30 steps a second of twice the length, at the same speed and by the same rules, alone and with friends. While the night runs fast it SHALL take as many as the night needs. What only tells the player something and waits for no button SHALL be brought up to date at least every second picture, with no time lost. A computer SHALL step and look as it did.

#### Scenario: Alone on a slow phone
- **GIVEN** exactly 1 player in a run on a phone that draws 30, with no network
- **WHEN** they walk east for a second
- **THEN** they are as far as they would be at 60, and the world has taken 30 steps

#### Scenario: Joined to a friend's computer
- **WHEN** a player on a phone that draws 30 walks east for a second
- **THEN** the host is told 60 steps of a sixtieth of a second, as by a computer, and their figure walks as evenly

#### Scenario: A phone that hosts
- **WHEN** a phone that draws 30 hosts a friend on a computer
- **THEN** its animals and its player are drawn there at the pace they walked, by a time that counts 60 steps a second

#### Scenario: Asleep, alone
- **GIVEN** exactly 1 player who sleeps on a phone that draws 30
- **WHEN** the night runs at its fastest
- **THEN** no step of the world is longer than a tenth of a second of its own time

### Requirement: What has not changed is not drawn again
A bar, the clock, a palm in still air, a creature with no mood to show and the buttons and the bag on a phone's glass SHALL NOT be drawn again while they look the same, and SHALL be drawn in the first picture in which they do not. On a computer nothing SHALL look different.

#### Scenario: Standing still, alone
- **GIVEN** exactly 1 player in a run on a phone, with no finger on the glass
- **WHEN** ten pictures go by
- **THEN** the buttons and the bag are not drawn again, and a thumb on the stick is seen in the next one

### Requirement: Nobody's hand, half the pictures
A phone that nobody has touched for 6 seconds SHALL be asked for 30 pictures a second, in play and in menus, and for its own pace again at the next touch, key or button of a gamepad. A finger that stays on the glass SHALL count as a touch.

#### Scenario: Waiting for the night, alone
- **GIVEN** exactly 1 player on a phone that holds 60
- **WHEN** they stand still for 10 seconds and then push the stick
- **THEN** the phone is asked for 30 after 6 seconds and for 60 at the push

### Requirement: A copy to try measures its phone
On the title of a copy made to be tried, a press on its numbers SHALL measure the phone in the title, on the first island, on the last reef at night alone and with four players, and at sea in a squall, and then show each one's pictures a second, work for a picture, and memory, and write them to the phone's log. The player's own profile, settings and kept run SHALL stay as they were. A player's copy SHALL have no such measure.

#### Scenario: One phone, one person
- **GIVEN** a copy made to be tried, with a kept run of exactly 1 player
- **WHEN** they press the numbers on the title and wait
- **THEN** a page says what each place cost, and a second press brings back the title with the kept run

### Requirement: A phone shows that the game is opening
On a phone the first picture SHALL come before the game is made ready, and something in it SHALL move until the title comes: the game's raft where the phone's own start had it, a small raft that sails nine marks under it, and a line in the player's language. The services that are always there SHALL NOT bring the island, the session or the HUD with them. On Windows the start SHALL stay as it is.

#### Scenario: Opening alone on a slow phone
- **GIVEN** exactly 1 player and no network
- **WHEN** they tap the icon on a phone that takes half a minute to make the game ready
- **THEN** within a few seconds the small raft moves under the big one
- **AND** the title comes when the game is ready, with nothing to press

#### Scenario: The second time
- **WHEN** the same phone opens the game again
- **THEN** the small raft arrives about when the title does

#### Scenario: Every scene is whole, on a phone and on a computer
- **WHEN** the game has been made ready, in the order of either
- **THEN** no scene that a script holds is empty

#### Scenario: Somebody names the island in a service
- **WHEN** a script that an autoload brings with it names the session, a player's body or the HUD
- **THEN** a test fails and says by which scripts it got there

### Requirement: A phone with its sound off writes what is heard
While a phone's media volume is at zero, a run SHALL write what is heard as "Escribir en pantalla lo que suena" does, with a first row that says why, in Spanish and in English, and SHALL stop when the volume is up. Once a player has ticked or unticked that box, the box alone SHALL decide. In "Sonido" the box SHALL be ticked while sounds are being written, also when the volume changes with that window open. On a computer they SHALL be written only with the box ticked.

#### Scenario: On the bus
- **GIVEN** exactly 1 player on a phone whose volume is at zero, on its first launch
- **WHEN** a dog barks to their left
- **THEN** the screen has "Teléfono callao" and, under it, "Ladrido" with an arrow to the left

#### Scenario: Not wanted
- **GIVEN** that player
- **WHEN** they untick the box in Sonido
- **THEN** no sound is written again until they tick it, whatever the phone's volume

#### Scenario: Volume up
- **WHEN** the phone's volume goes up in a run
- **THEN** within three seconds nothing is written

### Requirement: Written sounds clear of the thumbs
On a phone's glass, what is heard SHALL be written at the edge of the picture on the walking thumb's side, clear of the stick at rest, of every button and of the bag's row, for right and left hands, at any text size. While a list or a talk is open over the run, it SHALL be written at the left under that window, clear of the buttons that are on the glass then. With a gamepad or keys in hand, and on a computer, it SHALL be in the lower left corner.

#### Scenario: No bars, one player
- **GIVEN** exactly 1 player on a 16:9 phone with large letters
- **WHEN** two sounds are written
- **THEN** both can be read with the thumb on the stick

#### Scenario: A patrol while crafting
- **GIVEN** exactly 1 player on a silent 16:9 phone with the crafting list open
- **WHEN** a patrol's motor and a dog are heard
- **THEN** both are written between the list and the bag, for either hand

### Requirement: The bag on the glass answers
On a phone's glass the picture in a slot SHALL move as the strip's own does: a shake when the item is refused and a dip when one is used. The bag SHALL come up with a run's first picture and not over the dark before it.

#### Scenario: Something that cannot be used
- **GIVEN** exactly 1 player on a phone with an item in hand that cannot be used now
- **WHEN** they press "usar"
- **THEN** that item shakes in its slot on the glass, and the line that says why is on show

#### Scenario: A run begins
- **GIVEN** 1 player who starts a run from the title of a phone
- **WHEN** the title goes dark
- **THEN** the bag is not on show until the island is

### Requirement: The arrow to the raft makes room
On a phone's glass the arrow to the raft site SHALL step along the picture's edge when written sounds, a window or speech stand in its place, and SHALL hide only where no place is free. Over a roof the goal leads to it SHALL hide instead. With a gamepad or keys in hand it hides as on a computer.

#### Scenario: A patrol's motor is written
- **GIVEN** exactly 1 player on a silent phone, with the raft off the screen to the west
- **WHEN** the motor of a patrol is written over the stick, where the arrow would stand
- **THEN** the arrow is on show beside the words and covers none of them

### Requirement: What large letters cover
On a phone with large letters a launch's prompt SHALL have at most seven rows as far as leaving out the raft's fittings, the advice to sail by night and the sail's line can do it; its warnings stay. Why nobody can lie down now, with what helps meanwhile, SHALL end clear of the rest button on a screen with no bars, in both languages.

#### Scenario: A worn raft by day
- **GIVEN** exactly 1 player on a phone, tired and thirsty, beside a raft at 42 with a sail and an awning, by day with a patrol about
- **WHEN** they stand where she sails from
- **THEN** the prompt says how to mend her, how worn she is, that the patrol sees her and that they are weak and should drink, and leaves their face alone

### Requirement: Nothing on the glass that does nothing
While a window of a run is open, the arrows up and down SHALL be on the glass only when it has rows to go along; a talk and a paper have none. On a phone a talk's box SHALL stand clear of a notice of two rows, at either size of letters.

#### Scenario: A talk that ends in a question
- **GIVEN** exactly 1 player on a phone who talks to somebody
- **WHEN** the talk goes on line by line
- **THEN** the hand and back are on the glass and the arrows are not
- **AND** once there is an answer to choose, the arrows are there

### Requirement: Knocking from a phone
On a phone "Toc, toc" SHALL open the phone's own menu for sending, as the invitation does, and its steps SHALL say to come back to the game, which answers nobody while it is out of sight. With no Wi-Fi it SHALL say that by the phone's data one seldom gets in, and offer no router to ask. While the host is waited for, the first back after each trip out of the game SHALL say that leaving makes the message useless, and the second SHALL leave. From a join's start until it ends or is given up the phone SHALL keep its screen lit. A phone that comes back from a call to a game it got in by "Toc, toc" SHALL go out by the same port, with no new message, for as long as the body waits.

#### Scenario: Ten minutes at the door
- **GIVEN** exactly 1 player on a phone who has sent the host a "Toc, toc"
- **WHEN** 3 minutes pass with no touch
- **THEN** the screen stays lit, and once they press "Volver" it may go dark again

#### Scenario: One back too many
- **GIVEN** exactly 1 player on a phone who has sent a "Toc, toc" and comes back from the chat
- **WHEN** they make the back gesture once
- **THEN** the window stays, still waiting, and says what leaving would cost
- **AND** a second back closes it, or, after another trip to the chat, warns once more

#### Scenario: By the phone's own data
- **GIVEN** exactly 1 player on a phone with no Wi-Fi, in the window of "Toc, toc"
- **WHEN** they read it
- **THEN** it says to find a Wi-Fi first and has no button to ask a router
- **AND** once the phone is on a Wi-Fi the button is there

#### Scenario: A call after getting in
- **GIVEN** a friend on a phone who came in by "Toc, toc"
- **WHEN** they come back after a minute and the first try gets no answer
- **THEN** the join screen says to press "Conectar" again, and that goes by the same way

### Requirement: The thumb looks for the spot
On a phone played with fingers, while a player helps a friend from where they are (as an ánima, or alive from the next shore), the stick on the glass SHALL lean as far as the thumb is from its middle, so that any spot between the friend and seven and a half tiles from them can be looked at. The farthest spot SHALL be one that the host takes with the friend walking, on a steady line of up to 200 ms there and back. On their own feet and as a crab the stick SHALL walk as ever.

#### Scenario: A coconut four tiles away
- **GIVEN** two players, one of them out of the run and on a phone, and a coconut four tiles from the friend they watch
- **WHEN** they push the stick part of the way towards it and press the button that pushes
- **THEN** the coconut comes closer to the friend

#### Scenario: The thumb as far as it goes
- **WHEN** they push the stick to the edge of the glass, any way, and press the button that points
- **THEN** the mark is shown there

#### Scenario: The friend walks the other way
- **GIVEN** a guest on a phone, with a line of 200 ms there and back, and the friend they watch walking away from the spot
- **WHEN** they push the stick to the edge of the glass and press the button that points
- **THEN** the mark is shown there

#### Scenario: Turning into a crab with the thumb down
- **WHEN** they become a crab with the thumb on the stick
- **THEN** the crab walks that way

#### Scenario: Alone
- **GIVEN** exactly 1 player on a phone
- **WHEN** they push the stick a little
- **THEN** they walk at their usual pace, and run when they push it well past its ring

### Requirement: A called player's phone shakes
While a phone shows the window that asks whether its player is still there (ui-shell "Called back to the game"), the phone SHALL shake for half a second with each stroke of the bell, unless "Vibración" is off. It is the phone that shakes also when it is played with a gamepad or with keys, which nobody holds then: the one exception to "The phone shakes". A computer only rings.

#### Scenario: On a table
- **GIVEN** a phone nobody holds, and friends who ask to go on
- **WHEN** the bell rings
- **THEN** the phone shakes for half a second, and again with each stroke

#### Scenario: Played with a gamepad
- **GIVEN** a phone played with a gamepad, both left on the table
- **WHEN** the bell rings
- **THEN** the phone shakes

#### Scenario: No shaking, please
- **GIVEN** "Vibración" off
- **WHEN** the bell rings
- **THEN** the phone lies still

#### Scenario: Alone
- **GIVEN** exactly 1 player on a phone
- **WHEN** they leave it alone for an hour
- **THEN** nobody calls them and nothing shakes

### Requirement: The friends and the buttons under them
On a phone whose glass the picture fills, the menu, map, rest and chat buttons SHALL stand under the window of three friends in large letters, clear of it and of every other button. For a left-handed player the stick, which is at that side, begins under them. With exactly 1 player there is no such window and the buttons stand in the same place.

#### Scenario: Three friends on a 16:9 phone
- **GIVEN** a 16:9 phone with large letters and three friends in the party
- **WHEN** the run shows
- **THEN** none of the four buttons touches the friends' window

#### Scenario: Solo
- **GIVEN** exactly 1 player, offline, on a 16:9 phone
- **WHEN** the run shows
- **THEN** the menu, map and rest buttons are where they are with friends, and there is no chat button

#### Scenario: Solo, a left-handed player
- **GIVEN** exactly 1 player, offline, on a 16:9 phone with "Modo zurdo"
- **WHEN** a thumb lands on the map's button
- **THEN** the map opens, and one that lands anywhere under it walks
