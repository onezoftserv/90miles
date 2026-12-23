# phone-play Specification

## Purpose

TBD - created by archiving change con-los-dedos. Update Purpose after archive.

## Requirements

### Requirement: A phone gets a frame and a computer does not
On a phone the program SHALL start in a frame that holds the same shell a computer runs, in a picture of exactly 640×360 at a whole-number scale, centred, with the touch controls drawn at the screen's own resolution. On a computer the frame SHALL NOT be loaded, and nothing it brings SHALL change how the game looks, sounds or plays.

#### Scenario: A wide phone
- **GIVEN** a screen of 2400×1080
- **THEN** the picture is drawn three times as big in the middle and 80 of its pixels are free at each side for the controls

#### Scenario: A computer
- **WHEN** the game starts on Windows
- **THEN** the shell is the main scene, and prompts and keys are the ones they were

### Requirement: Two thumbs play a run
The controls SHALL be a stick and buttons that stand for the gamepad's inputs. The stick SHALL walk, and run when pushed well past its ring. Both SHALL be in reach of a thumb in every direction from where the stick rests. A tap on the crouch button SHALL last until the next, whatever opens and closes between them. A tap SHALL count however short it is.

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
The glass SHALL show the whole set in play; the hand, the arrows a window reads and back while one is open; back alone in a menu, and not where there is nothing to go back to. The words on screen SHALL name a button by the picture on it.

#### Scenario: What a button would do
- **WHEN** nothing is in reach of the hand
- **THEN** its button is dim, and pressing it does what the same button does on a gamepad

### Requirement: Fingers press the game's own screens
A finger that lands on no control SHALL act as a pointer on the picture, and a tap up to 14 of the picture's pixels beside a button SHALL press it. A button that cannot be pressed now SHALL take the taps on it and do nothing, and one that a window covers SHALL take none. A tap beside an open list SHALL only close it. Choosing an oficio or a recipe SHALL take two taps, the first of which shows it. The phone's keyboard SHALL come only when a text field is tapped.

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
On a phone a menu SHALL be read in the large letters, and whatever is pressed in it SHALL be at least 32 pixels of the picture high and wide, with none over another. Nothing in a menu SHALL be cut or off the picture, in Spanish or in English. On a computer the same windows SHALL stay as their scenes draw them.

#### Scenario: Alone, from the name to the run
- **GIVEN** exactly 1 player on a phone, with no network
- **WHEN** they write their name, press "Jugar a solas", tap an oficio and tap it again
- **THEN** the run starts, and each tap was on something at least 32 pixels high

#### Scenario: A computer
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
The Android copy SHALL carry a layered icon drawn from the game's icon, whose sail, sun and balsero are whole in every shape a phone cuts, and the same shape in one colour. From the tap on it to the title, the phone SHALL show the game's own picture and SHALL NOT show the engine's logo. The game's icon and start on Windows SHALL stay as they are.

#### Scenario: A round icon
- **WHEN** a phone cuts the icon into a circle
- **THEN** the sail, the sun and the balsero are inside it

#### Scenario: The start
- **WHEN** a player taps the icon
- **THEN** they see the raft at sunset, and next the title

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
On a phone, each sound that shakes a gamepad SHALL shake the phone instead, for no longer than it would shake the gamepad, and a softer one for less time. The box in Comodidad SHALL turn it off and on and SHALL name the phone. A computer SHALL shake only a gamepad in use.

#### Scenario: A blow
- **WHEN** a player on a phone is hit
- **THEN** the phone shakes once, for less than half a second

#### Scenario: Turned off
- **WHEN** the box is not ticked
- **THEN** nothing shakes

### Requirement: Words for a phone
On a phone no menu line and no HUD line that can be shown SHALL name a key, a keyboard, a gamepad, a mouse or this computer, in Spanish or in English. A computer SHALL read the same lines as before.

#### Scenario: Asleep
- **WHEN** a player on a phone sleeps, alone
- **THEN** the line says to tap to get up, and a tap anywhere does it without pressing what is under the finger

### Requirement: Time away is not played
The time a phone was away from the game SHALL NOT count in the length of a run it plays alone or hosts.

#### Scenario: A call of ten minutes
- **WHEN** a player alone is called one minute into the run and comes back after ten
- **THEN** the run is one minute long

### Requirement: Back from a call
A phone that was away from a friend's game for 8 s or more SHALL join it again by itself, once, into the same body if it still waits, and SHALL say how it goes. One that was away for less SHALL go on with the same connection. Pulling down the notices SHALL NOT count as leaving.

#### Scenario: A minute away
- **WHEN** a friend's phone comes back after a minute
- **THEN** it is in the run again with nothing pressed

#### Scenario: The host has closed the game meanwhile
- **WHEN** it cannot get in
- **THEN** the join screen says so, with the address written, and nothing is tried again by itself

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

### Requirement: A bag for a finger
On a phone, the slots of the player's bag SHALL be drawn between the stick and the right thumb's buttons, each as wide as that room allows and at most 34 of the picture's pixels, clear of every button and of the stick, with 12, 14 or 16 slots. On a computer the bag SHALL look and work as before.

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
