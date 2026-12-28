# ui-shell Specification

## Purpose
The player-facing shell of 90 Millas: how the game fills the screen, the shared look of every screen, the flow from the title through a run and back, the HUD layout at 640×360, and the settings each install keeps.

## Requirements

### Requirement: Display scaling
The game SHALL draw its 640×360 view at the largest whole-number scale that fits the window, with black bars for the rest and nearest filtering unless the pixel filter is Suave. It opens in the largest window that fits the usable screen with its title bar (never under 2× for the bar's sake), or fullscreen if the player or the first launch chose it, unless a fixed scale (1× to 4×) is set. F11 or Alt+Enter toggles fullscreen at any time, also while the menu of a run alone has stopped the game. Solo and co-op behave the same.

#### Scenario: Launch on a 1080p desktop
- **GIVEN** a 1920×1080 screen whose usable area is 1920×1040
- **WHEN** the game launches windowed with the automatic scale
- **THEN** the window is 1280×720 and the view is drawn at 2×

#### Scenario: A taskbar that hides itself
- **GIVEN** 1 player with a 1920×1080 screen whose usable area is all of it
- **WHEN** the game launches windowed with the automatic scale
- **THEN** the window is 1280×720 and its title bar can be seen

#### Scenario: Fullscreen on a 1080p screen
- **WHEN** the player presses F11
- **THEN** the game goes fullscreen and the view is drawn at 3×, and pressing F11 again returns to the window

#### Scenario: Fixed scale
- **GIVEN** the scale setting is 1×
- **WHEN** the game launches windowed
- **THEN** the window is 640×360

#### Scenario: Solo, with the run stopped
- **GIVEN** exactly 1 player, offline, in a run with its menu open
- **WHEN** they press F11
- **THEN** the game goes fullscreen, once for the press, and the menu stays open

### Requirement: Pixel filter
The settings screen SHALL offer "Filtro de píxeles" with two modes: Nítido (the default) draws the enlarged world with nearest filtering; Suave smooths it with a Scale2x-family pixel-art filter. Both keep the 640×360 base and the whole-number scale with black bars; only the enlarged world picture changes. The HUD and menus stay sharp in both modes. The setting is per install, kept with the other settings and never synced; each player picks their own, in solo and in co-op.

#### Scenario: Sharp by default
- **GIVEN** a fresh install
- **WHEN** a run starts
- **THEN** the pixel filter is Nítido and the world looks as it did before the setting existed

#### Scenario: Smooth chosen and kept
- **GIVEN** a solo player, offline, who picks Suave and restarts the game
- **WHEN** a run starts at 2×
- **THEN** the world's diagonal edges are smoothed, the window is still 1280×720 and the HUD's text is still sharp

#### Scenario: Each player's own choice
- **GIVEN** a host with Suave and a client with Nítido
- **WHEN** they play together
- **THEN** each sees their own choice and neither changes the other's

### Requirement: Shared theme
Every screen SHALL use one theme. The big font (Noventa Grande), at 16 px for headings and window tabs only, has a word space of at least 5 px at 16 px. The small font (Noventa Chica) at 8 px is used for every other text: body lines, buttons, check boxes, dropdowns and their lists, text fields and error lines. Both are drawn without smoothing. One window kit is drawn only in master palette colours, each piece with a 1 px dark outline and corners rounded by a stepped pixel: dark windows 94% opaque over the world and whole where they lie over another window (a run's menus), cream paper windows for notes, paper panels in menus, and sea-blue buttons with a sun-yellow focus ring. Player-facing text is Spanish first. Keyboard and gamepad move the focus on every screen.

#### Scenario: A new screen
- **WHEN** a screen is added without styling of its own
- **THEN** it shows the game's fonts, panels and buttons

#### Scenario: Crisp text
- **WHEN** any text is drawn
- **THEN** its pixels are whole (no smoothing between font pixels)

#### Scenario: Windows in the game palette
- **WHEN** the window kit's images are checked
- **THEN** every pixel is a master palette colour, fully opaque or fully transparent, and every window piece's outer corner pixel is transparent

#### Scenario: HUD windows over the world
- **GIVEN** a solo run, offline, with exactly 1 player standing on sand
- **WHEN** the HUD is drawn
- **THEN** the meters, the day phase and the strip each sit on a dark window drawn at 94% opacity, with no window square-cornered and no window in a colour outside the master palette

#### Scenario: Word gaps in menus
- **GIVEN** a solo player whose run has ended in a death
- **WHEN** the run summary shows its heading "Fin del viaje"
- **THEN** each space between two words of the heading is at least 5 px wide at 16 px

#### Scenario: Focus keeps the corner
- **GIVEN** the title screen with "Jugar a solas" focused
- **WHEN** the button is drawn
- **THEN** its sun-yellow focus ring follows the button's stepped corner and no backdrop pixel shows between the ring and the button

#### Scenario: Digits in a text field
- **GIVEN** a solo player, offline, on the join screen
- **WHEN** they type "192.168.1.70"
- **THEN** the field draws it in the small font at 8 px, every digit as wide, and the buttons below it are in the small font too

#### Scenario: A run's menu over the pause
- **GIVEN** exactly 1 player, offline, with the run paused
- **WHEN** they open the settings
- **THEN** nothing of the window behind shows through the settings' window

### Requirement: Screen flow
The game SHALL open on the title screen. Solo goes straight to a run, with no lobby and nothing waiting for another player. Hosting opens the lobby; while a slower backend opens the session the lobby says "Abriendo la partida…" and only "Salir" works, which cancels, and asking to host again while it opens does nothing; if hosting fails the title says why. Joining opens the join screen, then the lobby, or the run if one is under way; a join requested from outside the game opens the join screen already connecting, and a join failure always shows on the join screen. When every player still in the run is dead the run summary shows, then the title or a new run; in co-op the host's "Otra vez" opens a new lobby for the host and every connected client, with nobody joining again; a client sees it when they pick "Al bote" on their summary. A disconnected player keeps the run open until they are removed. Losing the host shows the host-lost screen, then the title; from the second island on, or with their own player dead, the client sees the run summary in between, for the run as it stood (endings-progression "A run that goes on without its player").

#### Scenario: Solo from the title
- **GIVEN** the title screen
- **WHEN** the player picks "Jugar a solas"
- **THEN** a run starts with their player on the beach, no network port is open and no lobby is shown

#### Scenario: Host and start
- **GIVEN** the title screen
- **WHEN** the player picks "Hospedar partida" and then "Empezar viaje" in the lobby
- **THEN** a co-op run starts with every player in the lobby spawned on the beach

#### Scenario: Join a run under way
- **GIVEN** a host whose run has started
- **WHEN** a player joins from the join screen
- **THEN** the joiner goes straight to the run and spawns on the beach

#### Scenario: End of a solo run
- **GIVEN** a solo run
- **WHEN** the player dies
- **THEN** the run summary shows, and "Volver al inicio" returns to the title

#### Scenario: Host lost
- **GIVEN** a client in a run, alive on the first island
- **WHEN** the host disconnects
- **THEN** the host-lost screen shows, and "Volver" returns to the title

#### Scenario: Host lost far into a run
- **GIVEN** a client in a run on its second island
- **WHEN** the host disconnects and the client picks "Volver"
- **THEN** the run summary shows under "Se cayó la conexión", says that they can go on if the host opens the run again, has no "Otra vez", and "Volver al inicio" returns to the title

#### Scenario: Hosting on a slower backend
- **GIVEN** exactly 1 player and a backend that opens hosting a few frames after the request
- **WHEN** the player picks "Hospedar partida"
- **THEN** the lobby shows "Abriendo la partida…" with only "Salir" until hosting is ready, then lists the host alone with "Empezar viaje", which starts a run with one player

#### Scenario: Salir while the session opens
- **GIVEN** a lobby still showing "Abriendo la partida…"
- **WHEN** the player picks "Salir"
- **THEN** the title shows, the game is offline, and the backend has left its session

#### Scenario: The party again
- **GIVEN** a host and a client on their run summaries
- **WHEN** the host picks "Otra vez"
- **THEN** the host's lobby shows at once; the client's summary stays and offers "Al bote", which shows their lobby, listing both players

### Requirement: Title screen
The title screen SHALL show the logo over an animated sea, the buttons "Jugar a solas", "Hospedar partida", "Unirse", "Recuerdos", "Ajustes", "Controles", "Créditos" and "Salir", a panel describing the focused button, and the game version. The first button has focus on arrival, unless the first-launch name window is open over the menu. While a solo run waits (core-services "The solo run kept in a file") "Seguir el viaje" SHALL stand first, its line naming the island and the day.

#### Scenario: Focus describes the option
- **GIVEN** the title screen
- **WHEN** the focus moves to "Hospedar partida"
- **THEN** the description panel explains hosting and that others join by IP on UDP port 7777

#### Scenario: Credits offered offline
- **GIVEN** a solo player on the title screen, offline, with no session
- **WHEN** the focus moves to "Créditos"
- **THEN** it sits between "Controles" and "Salir", the description panel says it lists who made the game's art and fonts and under which licences, and no network port is opened

#### Scenario: Controls offered offline
- **GIVEN** a solo player on the title screen, offline, with no session
- **WHEN** they pick "Controles"
- **THEN** the Controles card shows on paper, no network port is opened, and Esc returns to the title with "Controles" focused

#### Scenario: A run waits
- **GIVEN** a solo player who left a run on island 3, day 4
- **WHEN** the title shows
- **THEN** "Seguir el viaje" is first with the focus and its line says island 3, day 4

#### Scenario: A new run over the one that waits
- **GIVEN** a solo player with a run waiting
- **WHEN** they pick "Jugar a solas"
- **THEN** the game asks "¿Empezar otro viaje?", saying the other is lost, with "Cancelar" focused

### Requirement: Join screen
The join screen SHALL take a host's IP or name with an optional `:port` (default 7777). A blank or badly written address or a port outside 1 to 65535 is refused with a message and nothing connects. While connecting it shows "Conectando…", the address cannot be edited and "Volver" has the focus. On failure it shows the reason's line, keeps the address and focuses "Conectar", or "Toc, toc" when nobody answered at a public address and there is no connection of before to come back to; "Volver" cancels a join under way and returns to the title. Solo never shows this screen.

#### Scenario: Bad port
- **WHEN** the player enters "192.168.1.20:99999" and picks "Conectar"
- **THEN** the screen says the port is invalid and no connection starts

#### Scenario: A number missing
- **WHEN** the player enters "192.168.1" and picks "Conectar"
- **THEN** the screen says how an IP is written and no connection starts

#### Scenario: Nobody there
- **GIVEN** no host at the address
- **WHEN** the connection attempt fails
- **THEN** the screen says nobody answered, the address stays and the player can try again

#### Scenario: A name nobody knows
- **WHEN** the player enters a name the network does not know
- **THEN** the game keeps running while it is looked up, and the screen asks for the host's IP

#### Scenario: Volver cancels a join under way
- **GIVEN** a join still waiting on the backend
- **WHEN** the player picks "Volver"
- **THEN** the title shows, the game is offline, and no session starts later

### Requirement: Lobby
The lobby SHALL show four seats, the host first and marked, then the others by their place in the party ("The lobby's raft"), with empty seats reading "Libre"; its heading counts who is aboard ("A bordo (2/4)"). Only the host can start ("Empezar viaje", or "Seguir el viaje" where the party goes on with a run it left), alone or with others; clients see that they wait for the host. The host's lobby shows its local addresses first, then how others join from the active backend ("Inviting from the lobby"). A lobby opened by "Otra vez" says which trip of the group is about to start ("What the group has behind it"), or "Otro viaje con el mismo grupo." in a game that has ended no run with it. Under the seats stand, in one row, "Tu oficio: <nombre>", "Tu pinta" and "Recuerdos", which opens this install's Recuerdos page over the lobby; what is chosen there counts for the run about to start. The place on the raft of a friend who is still on the summary of the run before stays empty until they come. A client's focus on arrival SHALL be on "Tu oficio", never on the button that leaves, and on the host's Down from any of the three SHALL go to "Empezar viaje", never to the button that closes the game. Solo never shows the lobby: a lone player has the same three on the run summary.

#### Scenario: Two players meet
- **GIVEN** a host named Yuni in the lobby
- **WHEN** a client named Papo joins
- **THEN** both lobbies read "A bordo (2/4)" over the seats Yuni (hospeda), Papo, Libre and Libre, and only Yuni's has "Empezar viaje"

#### Scenario: Host on another port
- **GIVEN** a host that opened UDP port 7780
- **WHEN** its lobby shows
- **THEN** the host's LAN addresses show with ":7780", and the steps under "Desde otra casa" name port 7780

#### Scenario: A host alone
- **GIVEN** exactly 1 player hosting, with nobody joined
- **WHEN** the lobby shows
- **THEN** it reads "A bordo (1/4)" with three seats "Libre" and "Empezar viaje" focused

#### Scenario: The rematch lobby
- **GIVEN** a host and a client on their run summaries
- **WHEN** the host picks "Otra vez"
- **THEN** both lobbies say that it is trip 2 of this group and read "A bordo (2/4)" once the client is listed

#### Scenario: The host closes the lobby
- **GIVEN** a host's lobby with a joined client
- **WHEN** the host picks "Cerrar partida"
- **THEN** "¿Cerrar la partida? Quien esté a bordo vuelve al inicio." shows with "Cancelar" focused; "Cancelar" keeps the lobby, and "Cerrar" returns the host to the title and the client to the host-lost screen

#### Scenario: A host alone closes at once
- **GIVEN** exactly 1 player hosting, with nobody joined
- **WHEN** they pick "Cerrar partida"
- **THEN** the title shows with no question asked and the game is offline

#### Scenario: One player goes on with the party's run
- **GIVEN** a host alone who left a party's run for later
- **WHEN** they go on with it from the title
- **THEN** the lobby's button reads "Seguir el viaje"

#### Scenario: Recuerdos in the lobby
- **GIVEN** exactly 1 player hosting, with a keepsake open and not chosen
- **WHEN** they open "Recuerdos" in the lobby, choose it, go back and start the run
- **THEN** the keepsake is in their bag, and "Recuerdos" had the focus when the page closed

#### Scenario: A careless press does not leave
- **GIVEN** a client whose lobby has just shown
- **WHEN** they press the accept button once
- **THEN** their oficio window opens and they are still aboard

#### Scenario: Exactly 1 player hosting, with a controller
- **GIVEN** exactly 1 player hosting, with the focus on "Tu pinta"
- **WHEN** they push Down
- **THEN** the focus is on "Empezar viaje"

### Requirement: HUD layout
During a run the HUD SHALL keep to a 640×360 budget. The meters sit in one window inside (4,4) to (136,90), 132 wide, Salud first, each row the meter's own 7×7 picture, its label, a 50×7 bar at a fixed x and the value; Salud, Sed, Hambre and Energía always show, Ánimo and Calor only while they are not at rest ("Rows that rest hide"), Calor last, drawn as a thermometer (survival-meters "HUD bars"), and status rows follow only while they apply; the window is as tall as the rows on show. A label turns a steady orange at the warning step (50 or less, heat 50 or more) and a steady alert red at the critical one (25 or less, heat 75 or more), where the bar's outline and value also pulse; the label never pulses. Under the meters window, 2 px below its bottom edge and as wide as it, sits the raft chip while there is a raft ("Raft chip"). One window sits top-centre, centred on the screen, at (206,4) to (434,30): the clock's line and under it the journey's ("Journey row"); while the journey's line is hidden the window closes up to (206,4) to (434,20). The objective row sits under it inside (206,32) to (434,42) (a line that names friends may be wider, with the same middle, and takes a second row where one would reach the meters or the friends' window; what stands under it then stands a row lower), and the weather window to its right from (438,6), 10 px tall and as wide as its words. In co-op, teammates are listed top-right inside x 526 to 636, each with their name, a health bar over a thirst bar and a state word, and a teammate's name and health strip show over their head while health is not full. The bottom band is the inventory's and the centre holds no panel. An open sign note sits top-centre under the clock row, clear of the meters, the teammate list and the centre; the journey row and the objective row yield to it, and to any paper card whose rect reaches into their band. The libreta's paper card sits under the objective row at (200,44), 240 wide, clear of the meters and the teammate list, so both rows stay in view while it is read (under the note label while that shows); while the viewer rides a crossing it sits low and covers neither row ("At sea the paper leaves the water ahead clear"). The interact prompt keeps clear of the card. The secret cay's needle sits at (438,20) to (462,44), and the note label at (140,46) to (500,66).

#### Scenario: Solo HUD
- **GIVEN** a solo run, offline, with exactly 1 player
- **WHEN** the HUD is shown
- **THEN** it shows the meters, the clock row, the journey row, the objective row and the inventory strip, and no teammate list or quick-chat wheel

#### Scenario: Critical thirst
- **GIVEN** a player whose thirst is 20
- **WHEN** the HUD draws the thirst row
- **THEN** the Sed bar's outline and its value pulse while the label "Sed" is a steady alert red, and the pulse stops once thirst is above 25

#### Scenario: Warning step
- **GIVEN** a solo player, offline, with exactly 1 player, whose thirst is 40 and heat 60
- **WHEN** the HUD draws the meters
- **THEN** the labels "Sed" and "Calor" are a steady orange, nothing pulses, and every other label is cream

#### Scenario: Teammate down
- **GIVEN** a co-op run with Papo downed
- **WHEN** a teammate looks at the HUD
- **THEN** Papo's block reads "Cayó" beside his health bar, and his name and health strip show over his head

#### Scenario: The sign note keeps clear
- **GIVEN** a co-op run with three teammates listed and a sign note open showing the longest coast cay line
- **WHEN** the HUD is drawn
- **THEN** the note's rectangle overlaps none of the meters, the clock row, the teammate list, the inventory band or the centre, and the journey row and the objective row are hidden while the note is open

#### Scenario: The meters stay in their corner
- **GIVEN** a solo run, offline, with exactly 1 player who bleeds and has sunstroke, with Ánimo at 40
- **WHEN** the HUD is drawn
- **THEN** the meters window with its six meter rows and its "Insolación" and "Sangrando" rows lies inside (4,4) to (136,90), with Salud as its first row, and left of x 140, where the note label starts

#### Scenario: The rows under the clock
- **GIVEN** a solo run, offline, with exactly 1 player on the sandbar
- **WHEN** the HUD is drawn
- **THEN** the clock's line and the journey's share one window at (206,4) to (434,30), its middle the screen's, the objective row lies inside (206,32) to (434,42) centred under it, and neither overlaps the meters, the weather window, the needle's place, the note label, the teammate list's place or the crossing's strip

#### Scenario: The longest teammate block
- **GIVEN** a host with three clients, one named with 16 characters whose client is disconnected
- **WHEN** the host's HUD is drawn
- **THEN** the teammate list lies inside x 526 to 636 and y 4 to 90, shows that whole name and "Sin conexión", and overlaps neither the clock row, the objective row, the needle's place nor the sign note's place

#### Scenario: The top band holds together
- **GIVEN** a solo run, offline, with exactly 1 player in a squall carrying the broken compass, with the objective row showing its longest line in Spanish and in English
- **WHEN** the HUD is drawn
- **THEN** the meters window, the clock row, the objective row, the weather window, the needle and the note label's place overlap none of each other, nor the teammate list's place (x 526 to 636), nor the crossing strip's places ((220,68) to (420,80) and (160,81) to (480,91))

### Requirement: Settings
The settings screen SHALL hold the player name, fullscreen, the scale (automatic or 1× to 4×), the pixel filter, "Reducir destellos" (reduce flashes, off by default, in its "Comodidad" window) and "Volumen" (0 to 100 % in steps of 10, default 80 %; audio "Volume level"), and keep them per install across launches. A volume change is heard at once. Esc and the gamepad back button return to the previous screen from every menu screen; in the host's lobby, which closes for everyone, they do what its leave button does, with its question while anyone else is aboard. The screen SHALL open with the language chosen, never with the name being typed. Pressing or dragging along the volume's bar, here and in the sound window, SHALL pick that level.

#### Scenario: Name kept
- **GIVEN** a player who sets the name "Dayana" and closes the game
- **WHEN** the game starts again
- **THEN** the name is "Dayana" and it is the name the lobby shows

#### Scenario: Esc in the host's lobby
- **GIVEN** a host in the lobby with a joined player
- **WHEN** the host presses Esc
- **THEN** they are asked whether to close it, and the lobby stays while they have not said yes; a client pressing Esc in its lobby leaves it, and so does a host with nobody aboard

#### Scenario: Reduce flashes kept
- **GIVEN** a player who ticks "Reducir destellos" and closes the game
- **WHEN** the game starts again
- **THEN** the box is still ticked and hits and uses show without flashes

#### Scenario: Volume kept
- **GIVEN** a solo player, offline, on a fresh install, whose "Volumen" reads 80 %
- **WHEN** they step it down three times to 50 % and close the game
- **THEN** the game starts again at 50 %, and the level was applied to the sound as each step was taken

#### Scenario: The volume by its bar, solo
- **GIVEN** a solo player whose volume reads 80 %
- **WHEN** they click the bar's third cell
- **THEN** it reads 30 % and is heard at once

### Requirement: Player name
The player name SHALL be at most 16 characters, default "Balsero". Cleaning removes control characters and the marks that change text direction or draw nothing (zero-width characters, bidi overrides and isolates), and SHALL put together a letter and an accent that come as two characters. A player's name SHALL be shown as it is in every language, also where it is a word of the menus. A blank or unprintable name falls back to "Balsero".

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

### Requirement: Run summary
The run summary SHALL show what endings-progression's "Run summary", "Run summary totals", "Cause of death on the run summary", "Death one-liners" and "Restart from the summary" define, one row per player of the run with their name and fate, in the shell's theme. Those requirements own the summary's content and buttons. In solo it lists the one player. The list SHALL read from the reader outwards: their own row, what the run won, what the next run is like, the other players' rows, the libreta. "Recuerdos" SHALL open the Recuerdos page over the summary on every peer, and Volver or Esc SHALL come back to it. Up and down SHALL scroll the list, so a keyboard or a gamepad reaches all of it.

#### Scenario: Solo summary
- **GIVEN** a solo player who died after 3 minutes
- **WHEN** the summary shows
- **THEN** it lists their name as dead and a run length of 3:00, and offers "Otra vez" and "Volver al inicio"

#### Scenario: Co-op summary
- **GIVEN** a host Yuni and a client Papo who both died
- **WHEN** their summaries show
- **THEN** each lists Yuni and Papo as dead; Yuni's offers "Otra vez" and "Volver al inicio", and Papo's "Recuerdos" and "Volver al inicio", and no "Otra vez"

#### Scenario: Solo, points spent before going again
- **GIVEN** a solo player whose run has just banked 3 points
- **WHEN** they press "Recuerdos", buy Soga, go back and press "Otra vez"
- **THEN** the new run starts with 1 rope, with no title in between

### Requirement: Inventory band and world marks
During a run the HUD's bottom band (y 306 to 360) SHALL hold the local player's inventory strip, its selected item's line and refusal line, and the crafting list opens above it at the left edge (4,154 to 288,302) while the player is at a workbench (inventory-hud). In the centre the HUD draws only marks anchored to something in the world: a teammate's name tag, the interact prompt, the hidden mark and, on the frame of the view, the raft-site arrow ("Raft-site arrow"). Solo the same.

#### Scenario: Marks in the centre
- **GIVEN** a solo player standing within 1 tile of a coconut, crouched in brush
- **WHEN** the HUD is drawn
- **THEN** the interact prompt shows over the coconut and the hidden mark over the player, both anchored to their world positions, and no panel covers the centre

#### Scenario: The band in co-op
- **GIVEN** a host with one client
- **WHEN** each peer draws its HUD
- **THEN** the strip and its lines lie inside y 306 to 360 and overlap neither the meters, the clock row nor the teammate list

### Requirement: Teammate state word
In co-op, a teammate's row SHALL end with one state word, the first that applies: "Murió" when dead, "Sin conexión" while disconnected with their body waiting ("Al teléfono", grey too, when their phone said that it was leaving: coop-networking "A phone that leaves says so"), "Cayó" when downed, "Preso" while the coast guard has them, on the island or rowed away (followed by the seconds left, "Preso 54 s", while they wait to be set ashore again), "Sin señal" while silent (coop-networking "A silent teammate is said"), "Descansa" while they lie down to rest (not at the dominoes table), "En la luna" while they have done nothing at all for 90 s, "En la mar" while they are on a crossing the reader is not on, "Ya cruzó" once they are across while the reader has not left the island, else none. Nothing at all is no step, nothing done with the hands or the bag, no phrase, no pointing, and no key, button, touch or move of the mouse in any window, the libreta and the menus too; asleep, on the ground, held by the guard, on a crossing, hidden while a squad or a raid is about, or under a roof or in a dry pit while the hurricane blows, it does not count. "Sin conexión", "Sin señal", "Descansa", "En la luna", "En la mar" and "Ya cruzó" are grey. Every peer, a later joiner included, reads the same word for a teammate, but for the last two, which say where the teammate is from where the reader is: friends on one crossing read neither of each other. Solo has no teammate rows.

#### Scenario: A dropped teammate on a client
- **GIVEN** a host and two clients, Dayana and Papo, in a run
- **WHEN** Papo's client disconnects
- **THEN** Papo's row reads "Sin conexión" on the host's HUD and on Dayana's, not "Cayó"

#### Scenario: A late joiner sees the same word
- **GIVEN** Papo's client disconnected and his body waits on the sandbar
- **WHEN** another client joins the run during his 90 s
- **THEN** Papo's row on the joiner's HUD reads "Sin conexión"

#### Scenario: Back from a drop
- **GIVEN** Papo's client disconnected and Dayana's HUD shows his row as "Sin conexión"
- **WHEN** Papo joins again within 90 s from the same install
- **THEN** Papo's row on Dayana's HUD and on the host's shows no state word, and if his meters had him downed it reads "Cayó"

#### Scenario: Dead comes first
- **GIVEN** Papo's client disconnected and his body waits
- **WHEN** his meters kill him before he is removed
- **THEN** his row reads "Murió" on every peer

#### Scenario: Solo has no rows
- **GIVEN** a solo run, offline
- **WHEN** the HUD is shown
- **THEN** there is no teammate row and no state word anywhere

#### Scenario: A silent teammate
- **GIVEN** Papo's connection still open
- **WHEN** nothing has come from his game for 2 seconds
- **THEN** his row reads "Sin señal" on every other player's HUD until he is heard or given up

#### Scenario: A teammate lies down
- **GIVEN** a host and a client on an island
- **WHEN** the client's player lies down to rest, then gets up
- **THEN** their row on the host reads "Descansa", then nothing

#### Scenario: A friend rowed away
- **GIVEN** a host and a client on an island, and the coast guard has just rowed the client's player away
- **WHEN** the host looks at the crew list
- **THEN** the client's row reads "Preso" and the seconds until they are set ashore again, in the alert red, and nothing once they are back

#### Scenario: Away from the keyboard
- **GIVEN** three friends on an island
- **WHEN** Papo touches nothing for 90 s, and then takes a step
- **THEN** his row reads "En la luna" on the other two screens, then nothing

#### Scenario: Standing still on purpose
- **GIVEN** a friend on watch at the bow for 120 s, and another hidden in the brush for 120 s while a squad searches
- **WHEN** the others look at the crew list
- **THEN** neither reads "En la luna"

#### Scenario: Reading the libreta
- **GIVEN** a friend who turns a page of the libreta every 30 s for five minutes
- **WHEN** the others look at the crew list
- **THEN** their row has no state word

#### Scenario: The party parts
- **GIVEN** Yuni and Papo on an island
- **WHEN** Yuni leaves without him, and then her crossing ends while he is still there
- **THEN** her row on his HUD reads "En la mar" from the moment she leaves, then "Ya cruzó", and his row on hers reads neither

#### Scenario: Aboard together
- **GIVEN** three friends, two of whom left on one raft
- **WHEN** each looks at the crew list
- **THEN** the one ashore reads "En la mar" beside both, and the two aboard read it beside nobody

### Requirement: Spectating a teammate
In co-op, a player whose meters say dead SHALL watch a living teammate instead of their own body: their view follows that teammate's body and stays inside that body's view limits, on the island or on a crossing's sea. A rider waiting on the next island's shore watches the same way until the party lands. A player whom the coast guard takes SHALL go on seeing the boat they sit in until it is at the launch, and only then watch a teammate, with the short fade of a journey in between. The run summary still shows when every player still in the run is dead. Solo has no teammate to watch: a solo death goes straight to the run summary.

#### Scenario: A solo death goes to the summary
- **GIVEN** a solo run, offline, with exactly 1 player
- **WHEN** the player dies
- **THEN** the run summary shows, the view never leaves the player's own body, and no "Mirando a:" line shows

#### Scenario: A dead player watches a teammate
- **GIVEN** a co-op run with Yuni and Papo on the sandbar
- **WHEN** Yuni dies
- **THEN** Yuni's view follows Papo's body and no longer Yuni's own

#### Scenario: Watching a teammate at sea
- **GIVEN** Yuni is dead on the sandbar and Papo rides a raft crossing
- **WHEN** Yuni's view follows Papo
- **THEN** it shows Papo on the crossing's sea and stays inside that sea

#### Scenario: The last teammate dies
- **GIVEN** Yuni is dead and watches Papo, the only player still alive
- **WHEN** Papo dies
- **THEN** the run summary shows on every peer, as it did before this change

#### Scenario: A waiting rider watches the one still playing
- **GIVEN** a 2-player run where Yuni's crossing has ended and Papo still plays on the sandbar
- **WHEN** Yuni waits on the shore
- **THEN** Yuni's view follows Papo under the line "En la orilla. Esperando a: Papo", and it goes back to Yuni's own body when the party lands

#### Scenario: Taken by the guard
- **GIVEN** a 2-player run where the squad rows out with Yuni and Papo is free
- **WHEN** the dinghy is on its way to the launch
- **THEN** Yuni's view stays with the boat, no "En la orilla" line shows, and when it is there the picture turns to Papo with a short fade

### Requirement: Whom a spectator watches
A teammate SHALL be watchable while they are not dead and not waiting out of play on the shore. A disconnected teammate is watchable only while no connected teammate is, and is then marked as disconnected. On death the view goes to the watchable teammate nearest the dead player's body. Solo has no watchable teammate.

#### Scenario: The nearest teammate first
- **GIVEN** a co-op run with Yuni, Papo and Dayana, Dayana standing nearer to Yuni than Papo
- **WHEN** Yuni dies
- **THEN** Yuni's view follows Dayana

#### Scenario: Waiting riders are not watched
- **GIVEN** Yuni is dead, Papo waits on the next island's shore and Dayana still plays on the sandbar
- **WHEN** Yuni's view picks a teammate
- **THEN** it follows Dayana and never Papo

#### Scenario: Only a disconnected teammate left
- **GIVEN** Yuni is dead and the only other player, Papo, has a disconnected client whose body waits on the sandbar
- **WHEN** Yuni's view picks a teammate
- **THEN** it follows Papo's body and the line reads "Mirando a: Papo (sin conexión)"

#### Scenario: A connected teammate comes before a disconnected one
- **GIVEN** Yuni is dead, Papo's client is disconnected and Dayana is connected and alive
- **WHEN** Yuni's view picks a teammate
- **THEN** it follows Dayana, and stepping through teammates never reaches Papo while Dayana can be watched

### Requirement: Switching the watched teammate
A spectator SHALL step to the next or previous watchable teammate with D or A, → or ←, the gamepad's D-pad → or ←, and the mouse wheel. These step in the teammate list's order and wrap round. Holding a key or the stick does not repeat. A living player who is not waiting walks and picks slots with these keys, as before. Solo has nobody to step to.

#### Scenario: Stepping and wrapping
- **GIVEN** Yuni is dead and watches Dayana, and Papo is alive; the teammate list reads Dayana, then Papo
- **WHEN** Yuni presses D twice
- **THEN** the view follows Papo after the first press and Dayana again after the second

#### Scenario: Stepping back
- **GIVEN** Yuni is dead and watches Dayana, and Papo is alive; the teammate list reads Dayana, then Papo
- **WHEN** Yuni presses A
- **THEN** the view follows Papo

#### Scenario: The keys work on a gamepad
- **GIVEN** Yuni is dead and plays with a gamepad
- **WHEN** Yuni presses the D-pad's →
- **THEN** the view steps to the next watchable teammate

#### Scenario: A living player's keys walk
- **GIVEN** a co-op run with Yuni alive on the sandbar
- **WHEN** Yuni presses D
- **THEN** Yuni walks right and the view stays on Yuni's own body

#### Scenario: No key is bound twice
- **GIVEN** the project's input map
- **WHEN** the stepping keys are read
- **THEN** each is a key, button or wheel direction of an action a spectator has no other use for (walking, the slot strip, the engine's arrows), and no input is bound to two of the project's actions

### Requirement: Losing the watched teammate
When the watched teammate dies, is removed, or leaves play, the spectator's view SHALL move to the watchable teammate nearest that teammate's last position. A teammate leaves play by going to wait on the shore. With nobody watchable, the view goes back to the spectator's own body and the line hides. Solo never watches, so it never loses anyone.

#### Scenario: The watched teammate dies
- **GIVEN** Yuni is dead and watches Dayana, and Papo is alive
- **WHEN** Dayana dies
- **THEN** Yuni's view follows Papo

#### Scenario: The watched teammate leaves by a route
- **GIVEN** Yuni is dead and watches Dayana, and Papo is alive on the sandbar
- **WHEN** Dayana's crossing ends and she waits on the shore
- **THEN** Yuni's view follows Papo

#### Scenario: The watched teammate is removed
- **GIVEN** Yuni is dead and watches Papo, whose client dropped, and Dayana's crossing has ended
- **WHEN** Papo is removed after his time runs out
- **THEN** Yuni's view never points at a body that is gone: it follows a watchable teammate or goes back to Yuni's own body

### Requirement: The HUD while watching
While a player watches a teammate, the HUD's bottom band SHALL read "Mirando a: <name>" with the keys that switch while there is somebody else to watch. The meters panel shows the watched teammate's meters. The inventory strip and the interact prompt are hidden, and quick chat still works. The notices SHALL still show, over the ánima's keys and never on them; what the item in the player's own hand would do SHALL not. When watching ends, the HUD shows the player's own meters again. The line's text is HUD text data. A dead player SHALL also read, above the ánima keys, whether they come back at the next landing or no more this run; 5 s after a teammate dies who can still come back, the living SHALL read that they do if the party reaches the next island; and at that landing everyone SHALL read who is back. Solo never shows any of these lines.

#### Scenario: The line and the meters
- **GIVEN** Yuni is dead and watches Papo, whose thirst is 30
- **WHEN** Yuni looks at the HUD
- **THEN** the bottom band reads "Mirando a: Papo" with the switch keys, the thirst bar reads 30, and Yuni's inventory strip is hidden

#### Scenario: Only one friend alive
- **GIVEN** a run of two in which Yuni is dead
- **THEN** the line reads "Mirando a: Papo" without the switch keys

#### Scenario: Quick chat from the dead
- **GIVEN** Yuni is dead and watches Papo
- **WHEN** Yuni picks a quick-chat phrase
- **THEN** the phrase is said, as it is for a living player

#### Scenario: Back to the own HUD
- **GIVEN** a 2-player run where Yuni waits on the shore and watches Papo
- **WHEN** the party lands on the next island
- **THEN** Yuni's meters panel shows Yuni's meters, the strip shows again and the "Mirando a:" line hides

#### Scenario: Whether you come back
- **GIVEN** Yuni is dead, has not come back this run, and the island leads to another
- **WHEN** Yuni looks at the HUD
- **THEN** it reads "Vuelves en la próxima isla.", and after a second death or on the last island "Ya no vuelves en este viaje."

#### Scenario: What the party is told
- **GIVEN** Yuni is dead and watches Papo
- **WHEN** the crabs are on their way and Papo reads "¡Ahí vienen los cangrejos!"
- **THEN** Yuni reads it too, above the window with the ánima's keys

#### Scenario: One player offline
- **GIVEN** a run with exactly 1 player, offline
- **WHEN** that player leaves the island
- **THEN** the notices go with the inventory strip, as they always did

### Requirement: Spectating on every peer
Spectating SHALL be worked out on each peer from the state it already holds, with nothing sent over the network. It works the same for the host, a client, a client who joined during the run, and a player who took back a body that died while they were away. That last player watches as soon as they are back. Solo has no peer to reach.

#### Scenario: A client watches the host
- **GIVEN** a host, Yuni, and a client, Papo, in a run
- **WHEN** Papo dies
- **THEN** Papo's view follows Yuni with the line "Mirando a: Yuni", and Yuni's view stays on Yuni

#### Scenario: The host watches a client
- **GIVEN** a host, Yuni, and a client, Papo, in a run
- **WHEN** Yuni dies
- **THEN** Yuni's view follows Papo with the line "Mirando a: Papo"

#### Scenario: Back to a dead body
- **GIVEN** Papo's client dropped and his body died during his 90 s, and Yuni is alive
- **WHEN** Papo joins again from the same install within the 90 s
- **THEN** Papo's view follows Yuni at once

#### Scenario: A late joiner who dies
- **GIVEN** Dayana joined a run under way with Yuni and Papo alive
- **WHEN** Dayana dies
- **THEN** her view follows the nearer of Yuni and Papo, and the line names them as the roster does

### Requirement: Hit flash at the screen edges
On a hit to the body whose meters the HUD shows (the player's own, or the teammate they watch while dead), the screen edges SHALL flash red once and fade within 0.4 s. A bigger hit flashes stronger, and the smallest hit is still plain to see. It flashes at most three times a second, and never for another body's hit. With "Reducir destellos" on it does not flash. Solo shows it the same way with exactly 1 player, offline.

#### Scenario: Solo pinch flashes the edges
- **GIVEN** a solo run, offline, with exactly 1 player at 100 health
- **WHEN** a land crab pinches the player for 5
- **THEN** the screen edges flash red and are clear again 0.4 s later

#### Scenario: A bigger hit flashes stronger
- **GIVEN** two solo players at 100 health
- **WHEN** a crab pinches one for 5 and a shark bites the other for 25
- **THEN** the shark's flash is stronger than the crab's

#### Scenario: A client sees its own hit
- **GIVEN** a co-op run with Yuni hosting and Papo on a client
- **WHEN** a crab pinches Papo
- **THEN** Papo's screen edges flash, and Yuni's do not

#### Scenario: Watching a hurt teammate
- **GIVEN** a dead co-op player watching Papo
- **WHEN** a shark bites Papo
- **THEN** the watcher's screen edges flash

#### Scenario: No flashing with reduce flashes
- **GIVEN** a player with "Reducir destellos" on
- **WHEN** a shark bites them
- **THEN** the screen edges do not flash

### Requirement: Changes show on the bars
When the shown body's health falls, the Salud bar SHALL show the lost part in pale red, hold it 0.4 s, then shrink it over 0.5 s; a hit also shakes the bar by 1 px for 0.2 s. When any meter jumps up at once, its bar shows the gained part in a light tint of its colour, flashes once, and blends it into the fill within 1 s. With "Reducir destellos" on, no shake or flash; the parts still show. Solo the same with exactly 1 player, offline.

#### Scenario: A coconut lights two bars
- **GIVEN** a solo player at thirst 50 and hunger 50 with a knife and a coconut
- **WHEN** they drink the coconut
- **THEN** the Sed bar shows 50 to 65 in a light blue and the Hambre bar 50 to 55 in a light tint, both flash once, and both read as plain fill 1 s later

#### Scenario: A shark's bite leaves a chunk
- **GIVEN** a solo player at 100 health
- **WHEN** a shark bites them for 25
- **THEN** the Salud bar shows 75 filled and 25 in pale red, the pale red is gone 0.9 s later, and the bar shakes during the first 0.2 s

#### Scenario: A drain does not shake
- **GIVEN** a solo player whose thirst is 0
- **WHEN** health drains for 3 seconds
- **THEN** the Salud bar never shakes

#### Scenario: Switching bodies shows no loss
- **GIVEN** a dead co-op player whose HUD shows a teammate at 40 health
- **WHEN** the HUD switches to another teammate at 90 health
- **THEN** the Salud bar shows 90 with no pale red part

### Requirement: Drain glow on the health bar
While the shown body's health drains, the Salud bar's frame SHALL glow a dim, steady red, and the glow stops 1 s after the last loss. No glow shows for a hit alone. Solo shows it the same way with exactly 1 player, offline.

#### Scenario: Thirst at 0 glows
- **GIVEN** a solo player whose thirst reaches 0
- **WHEN** health starts draining
- **THEN** the Salud bar's frame glows dim red, and it stops 1 s after the player drinks and the drain ends

#### Scenario: A single hit does not glow
- **GIVEN** a solo player with full thirst
- **WHEN** a crab pinches them
- **THEN** the Salud bar's frame does not glow

### Requirement: Readable HUD and menu text
HUD and menu text SHALL have a contrast of at least 4.5:1 against the fill it is drawn on, except the alert red, which may go down to 4:1 on the dark window for a short alert word (Sangrando, Cayó, Murió), a critical meter's label or a pulsing value. HUD text is the small font at 8 px. In menus the logo is a picture ("The way in is drawn"), headings and window tabs are the big font at 16 px; buttons, fields and body text are the small font at 8 px. Meter labels sit on the window, never on a bar.

#### Scenario: Meter labels on the window
- **GIVEN** a solo run, offline, with exactly 1 player and every meter at 50
- **WHEN** the meters window is drawn
- **THEN** each label is cream on the dark window at 13:1 or more, and no label pixel lies on a bar

#### Scenario: Menu text
- **WHEN** the title, settings, lobby, join, credits and run summary screens are drawn
- **THEN** every label drawn on a panel or a button that is not disabled reaches at least 4.5:1 against it, a heading in the big font at 16 px and everything else in the small font at 8 px

#### Scenario: Alert words
- **GIVEN** a co-op HUD showing a downed teammate and its own player bleeding
- **WHEN** "Cayó" and "Sangrando" are drawn
- **THEN** each is in the alert red at 4:1 or more on the dark window

### Requirement: Pause and host-lost windows
The run menu and the host-lost screen SHALL show their title and buttons in one dark window centred in the view, over the dimmed run, with the title on a tab on the window's top edge and every button inside the window. The run menu shows in every mode (ui-shell "Run menu"). The host-lost screen shows only to clients. It closes an open run menu, takes the focus on "Volver a entrar" where it offers it ("The way back into a run"), else on "Volver", treats Esc and the gamepad back button as "Volver", and says what to do next.

#### Scenario: Solo pause in a window
- **GIVEN** a solo run, offline, with exactly 1 player
- **WHEN** the player presses Esc
- **THEN** a dark window centred in the 640×360 view shows the "Pausa" tab, "Seguir", "Ajustes", "Controles" and "Abandonar viaje", with focus on "Seguir", and the window lies inside the view

#### Scenario: Host lost
- **GIVEN** a client in a run with its run menu open
- **WHEN** the host disconnects
- **THEN** the run menu closes, the host-lost line, the next step, "Volver a entrar" and "Volver" show inside one centred dark window with its title tab, and "Volver a entrar" has the focus

#### Scenario: Esc leaves the host-lost screen
- **GIVEN** a client showing the host-lost screen
- **WHEN** the player presses Esc
- **THEN** the title shows and the game is offline

### Requirement: Menu windows
The title, settings, lobby, join, credits and run summary screens SHALL draw their panels as paper windows with even edges, their content centred, and a focused button with its ring inside the panel's inner area. An error line shows in cream on a red band: on the join screen for a failed join, and on the title for a failed host, where it stays until the title is left and no focus or pointer move clears it. Check boxes, dropdowns, their popups and scroll bars use the kit's pieces. Solo reaches the title, settings, credits and summary screens and sees them the same way.

#### Scenario: Join fails
- **GIVEN** the join screen and no host at the address
- **WHEN** the connection attempt fails
- **THEN** the reason's line (at an address of the same house "Nadie respondió en esa dirección.", with what to check) shows in cream on a red band inside the join panel, at 4.5:1 or more

#### Scenario: Hosting fails
- **GIVEN** exactly 1 player on the title, with the host port already taken
- **WHEN** they pick "Hospedar partida"
- **THEN** the title shows why on a red band, and moving the focus or the pointer over the buttons changes the description panel but leaves the band as it is

#### Scenario: A focused button inside its panel
- **GIVEN** a host's lobby with two players
- **WHEN** "Empezar viaje" has focus
- **THEN** the button and its focus ring lie inside the panel's inner area, clear of its border

#### Scenario: Solo summary
- **GIVEN** a solo player, offline, whose run has ended
- **WHEN** the run summary shows
- **THEN** its rows and buttons sit centred inside a paper window, and the panel's edges show the same border along their whole length

### Requirement: Run menu
The run menu SHALL offer "Seguir", "Libreta" (libreta-page, "Libreta page"), "Mapa" (el-mapa, "The map page"), "Ajustes", "Controles" and "Abandonar viaje", with "Seguir" focused when it opens. Its tab reads "Pausa" in solo and "Menú" in co-op, with "La partida sigue." under it. "Ajustes" and "Controles" open inside it in the dark run look, and Ajustes holds every setting but the name. Esc and the gamepad back button close one layer: an open view, else the menu. Solo and the host of a co-op run also have "Guardar y salir".

#### Scenario: Solo menu
- **GIVEN** a solo run, offline, with exactly 1 player
- **WHEN** the player presses Esc
- **THEN** the menu shows "Pausa" and the seven buttons with "Seguir" focused, and the simulation is frozen

#### Scenario: Co-op menu
- **GIVEN** a host with a client in a run
- **WHEN** the host presses Start on the gamepad
- **THEN** the host's menu shows "Menú", the line "La partida sigue." and "Guardar y salir", which the client's menu lacks, and nothing pauses

#### Scenario: Settings from a run
- **GIVEN** a solo run with the run menu open
- **WHEN** the player picks "Ajustes" and ticks "Sin malas palabras"
- **THEN** the setting is saved and applies at once, the view is a dark window with no name field, and Esc returns to the menu with "Ajustes" focused

#### Scenario: Esc closes one layer
- **GIVEN** a solo run with the run menu open on "Controles"
- **WHEN** the player presses Esc twice
- **THEN** the first press returns to the menu and the second closes it and resumes the run

#### Scenario: Seguir
- **GIVEN** a solo run with the run menu open
- **WHEN** the player picks "Seguir"
- **THEN** the menu closes and the run goes on from where it stopped

### Requirement: Abandoning a run
"Abandonar viaje" SHALL ask "¿Abandonar el viaje?" with "Cancelar" focused beside "Abandonar", and a line for the player's role. Confirming ends this player's run. From the second island on, or with their own player dead, they SHALL see what it was worth to them before the title (endings-progression "A run that goes on without its player"), and the line SHALL say that it counts; before that a lone player is told that the run is lost, and it goes to the title with no summary. Solo ends offline. A host closes the game for everyone, and the line says so and, while the run can be left for later, names "Guardar y salir"; their clients show the host-lost screen. For a client the button reads "Salir de la partida", the question "¿Salir de la partida?" and the action "Salir", and the line says that the run goes on without them, that the body waits up to 90 s, that what is theirs then stays with the run, and that the host is who saves when everybody stops; one who is caught or down SHALL read that, if they still are when the wait ends, they come back without what is theirs, and the last one playing (whoever else is not dead has gone and only their body waits) that the run ends if they do not come back, or that it ends at once if they are down. A client leaves as a disconnect does (coop-networking "Disconnect handling"). "Cancelar", Esc and the gamepad back button return to the menu.

#### Scenario: Solo abandons
- **GIVEN** a solo run, offline, with exactly 1 player, on its first island
- **WHEN** the player picks "Abandonar viaje" and then "Abandonar"
- **THEN** the question said "Este viaje se pierde.", the title shows, no summary was shown, the game is offline, and the simulation is no longer frozen

#### Scenario: Solo abandons further on
- **GIVEN** a solo run, offline, with exactly 1 player, on its second island
- **WHEN** the player picks "Abandonar viaje" and then "Abandonar"
- **THEN** the question said "El viaje se acaba aquí. Te llevas lo que ganaste.", and the summary shows before the title

#### Scenario: Cancel keeps the run
- **GIVEN** a solo run with the confirm showing
- **WHEN** the player presses Enter at once
- **THEN** "Cancelar" was focused, so the menu shows again and the run is kept

#### Scenario: The host abandons
- **GIVEN** a host with a client in a run, on the first island
- **WHEN** the host confirms "Abandonar"
- **THEN** the question said that the run is lost for everyone, and how to go on with it another day where that can be done, the host shows the title and the client shows the host-lost screen

#### Scenario: A client abandons
- **GIVEN** a host with a client named Papo in a run, on the first island
- **WHEN** Papo picks "Salir de la partida" and confirms "Salir"
- **THEN** Papo's game shows the title, and the host's HUD lists Papo as "Sin conexión" while his player waits

#### Scenario: A client abandons further on
- **GIVEN** that client on the second island
- **WHEN** Papo picks "Salir de la partida"
- **THEN** the line says that he takes what he won, that his body waits up to 90 s and that what is his then stays with the run, and "Salir" shows the summary with "El viaje sigue sin ti. Si te arrepientes, entra otra vez."

#### Scenario: A caught client abandons
- **GIVEN** that client on the second island, in the guard's hands
- **WHEN** Papo picks "Salir de la partida"
- **THEN** the line reads "Te llevas lo que ganaste. El viaje sigue sin ti. Tu cuerpo te espera hasta 90 s. Si para entonces sigue en el suelo o con la guardia, vuelves sin tus cosas."

#### Scenario: The last one alive abandons
- **GIVEN** a host who is dead and Papo, a client, alive on the second island
- **WHEN** Papo picks "Salir de la partida" and "Salir"
- **THEN** the line said "Te llevas lo que ganaste. No queda nadie más en pie. Tu cuerpo te espera 90 s; si no vuelves, el viaje se acaba.", and his summary says "Sin ti no queda nadie en pie. Si te arrepientes, apúrate."

#### Scenario: A dead client abandons
- **GIVEN** a client whose player is dead in a run that goes on
- **WHEN** they pick "Salir de la partida" and "Salir"
- **THEN** the confirm said that what they won so far counts, and the run summary shows with their end and "El viaje sigue sin ti. Si te arrepientes, entra otra vez."

### Requirement: Controles card
A Controles card SHALL list each control with its keyboard key and its gamepad buttons, read from the input map when it opens: moving, running, crouching and diving, interacting, using the item, giving or setting down an item (coop-hands, suelta-algo), picking an item, the item's card, the crafting list, quick chat, the menu, the map and fullscreen. It opens from the title on paper and from the run menu in the dark run look. Esc, the gamepad back button and "Volver" close it. On the title quick chat is marked "(en grupo)", and a solo run leaves it out.

#### Scenario: The card in a solo run
- **GIVEN** a solo run, offline, with exactly 1 player and the run menu open
- **WHEN** the player picks "Controles"
- **THEN** the card shows "Interactuar" with "E" and "A", "Menú" with "Esc" and "Start", "Dar o soltar objeto" with "G" and "Y", no quick chat row, in a dark window inside the 640×360 view

#### Scenario: The give row in co-op
- **GIVEN** a host with a client in a run and the run menu open
- **WHEN** the host picks "Controles"
- **THEN** the card shows "Dar o soltar objeto" with "G" and "Y" under "Usar objeto"

#### Scenario: The card follows the bindings
- **GIVEN** the interact action bound to F instead of E
- **WHEN** the card opens from the title
- **THEN** its interact row shows "F"

#### Scenario: Quick chat on the title
- **GIVEN** the title screen
- **WHEN** the card opens
- **THEN** the quick chat row reads "Chat rápido (en grupo)" with "Q" and "RB"

#### Scenario: The map row
- **GIVEN** a solo run, offline, with exactly 1 player and the run menu open
- **WHEN** the player picks "Controles"
- **THEN** the card shows "Mapa" with "M" and "Back", under "Menú"

### Requirement: First-launch name
While the player name is "Balsero" and this install has never been asked, the title SHALL open a name window over the menu: "¿Cómo te llamas?", a text field with the focus, "Listo" and, on a computer, "Letra grande", which is written in letters of 16 px with either size. "Listo" or Enter saves the cleaned name, and a blank keeps "Balsero". Esc skips. Either way the install is marked as asked and never asked again; "Ajustes" still changes the name. A join from outside the game goes ahead, and the window waits for a later title.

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

### Requirement: Clock strip
The clock row SHALL show, left to right: the day count ("Día 2"; "Day 2"), from 1 at the run's start and never reset by travel, and beside it, in grey, the phase word ("Phase words"); a strip of one day from dawn to dawn, 10 s a pixel, coloured by phase (dawn, day with its midday stretch marked, dusk, night), with a sun-yellow marker at the time of day; and the time left behind its mark ("Time left before dark"). Drawing only. With exactly 1 player, offline, it reads the local sky and freezes with the solo pause.

#### Scenario: A solo morning
- **GIVEN** a solo run, offline, with exactly 1 player, on day 1 at 09:00
- **WHEN** the clock row is drawn
- **THEN** it reads "Día 1", the moon mark with "en 11h" and "Mañana", and the marker stands an eighth of the way along the strip

#### Scenario: Travel keeps the day
- **GIVEN** a solo run, offline, with exactly 1 player, that reached the coast cay on day 2
- **WHEN** the clock row is drawn
- **THEN** it reads "Día 2"

### Requirement: The clock follows the host
The clock row SHALL read the session's sky: the host's clock, which every client follows between the host's resyncs, so the row is the same on every peer to within one resync. A client never runs a day count or a time of its own beyond the host's. With exactly 1 player, offline, the player's own game is the host.

#### Scenario: A client's clock matches the host's
- **GIVEN** a host and a client in a run on day 2 at 14:00
- **WHEN** each peer draws its clock row after a resync
- **THEN** both read "Día 2", "en 6h" and "Mediodía", with the marker at the same place

### Requirement: Time left before dark
The clock row SHALL show the time left before night begins (20:00) beside a moon mark, or at night the time left before dawn (06:00) beside a sun mark, as a time left and never as a time of day: "en" and in-game hours rounded up ("en 3h"; "in 3h"), or "en" and in-game minutes rounded up under one hour ("en 40m"). It is cream, and orange from dusk (18:00) until night. The row keeps its width. With exactly 1 player, offline, it reads the same.

#### Scenario: Dawn is not two in the afternoon
- **GIVEN** a solo run, offline, with exactly 1 player, at 06:00 on day 1
- **WHEN** the clock row is drawn
- **THEN** it reads the moon mark with "en 14h" and "Amanecer"

#### Scenario: Late afternoon turns orange
- **GIVEN** a solo run, offline, with exactly 1 player, on day 2 at 18:30
- **WHEN** the clock row is drawn
- **THEN** it reads "Día 2", the moon mark with "en 2h" in orange and "Atardecer"

#### Scenario: Night counts to dawn
- **GIVEN** a solo run, offline, with exactly 1 player, at 05:40 on day 1
- **WHEN** the clock row is drawn
- **THEN** it reads the sun mark with "en 20m" in cream and "Noche"

### Requirement: Phase words
The clock row's phase word SHALL be "Amanecer" at dawn, "Mañana" from 08:00 to 10:00, "Mediodía" from 10:00 to 16:00, "Tarde" from 16:00 to 18:00, "Atardecer" at dusk and "Noche" at night ("Dawn", "Morning", "Midday", "Afternoon", "Dusk", "Night" in English), so the day phase is never read as the day count's "Día". With exactly 1 player, offline, the words are the same.

#### Scenario: The afternoon word
- **GIVEN** a solo run, offline, with exactly 1 player, at 17:00
- **WHEN** the clock row is drawn
- **THEN** its phase word is "Tarde"

### Requirement: Objective row
The objective row SHALL name the local player's current goal in the session's language ("Objective while building the raft", "Objective at launch and at sea"), in a line that fits, inside (206,32) to (434,42) (one that names friends may be wider, with the same middle, and is read in two rows, all of its words shown, where one would reach the meters or the friends' window, or in three when three friends with long names have all lost their connection: what stands under the row then stands as much lower, also what was already on show), beside a small flag, and be hidden when no goal applies, while a sign note is open or a paper card shows in its place, while a screen is over the run and while the run summary shows. It reads only synced state, so a client's row follows the host's. Drawing only. With exactly 1 player, offline, the run can be won by following the row alone.

#### Scenario: A solo player's first frame
- **GIVEN** a solo run, offline, with exactly 1 player, once the run's opening card has left
- **WHEN** the HUD is drawn
- **THEN** the row reads "Arma la balsa: 0/2 cámaras" behind a small yellow flag, in a thin dark window inside (206,32) to (434,42), centred under the clock row

#### Scenario: The opening card leaves the rows in view
- **GIVEN** a solo run, offline, with exactly 1 player, whose opening card shows
- **WHEN** the HUD is drawn
- **THEN** the card's top is at y 44, centred on the view, under the objective row, and the objective row and the journey row both show

#### Scenario: A card at sea leaves the row in view
- **GIVEN** a solo player, offline, with exactly 1 player, riding a crossing while a libreta card shows
- **WHEN** the HUD is drawn
- **THEN** the card's bottom is at y 300, centred on the view, and the objective row and the journey row both show

#### Scenario: The sign note covers the row
- **GIVEN** a solo player, offline, with the objective row shown
- **WHEN** they open the hut note, and then close it
- **THEN** the objective row is hidden while the note is open and shows again after

#### Scenario: English
- **GIVEN** a solo player, offline, in English, with an empty inventory on the sandbar
- **WHEN** the HUD is drawn
- **THEN** the objective row reads "Build the raft: 0/2 tubes"

#### Scenario: Three names, one of them gone
- **GIVEN** a party of four with names of up to 16 letters, one of them already across, with "Normal" or with "Grande", and a note on show
- **WHEN** one of the three they wait for loses their connection
- **THEN** the goal is read whole in two rows, clear of the meters and of the friends' window, and the note stands under it

### Requirement: Objective while building the raft
While the raft is not built, and no other way off is the goal ("The goal follows another way off"), the objective row SHALL read the level's raft site and the local player's synced inventory. On a site with build stages it reads only what the stage being worked still needs (with every earlier stage's), the same items the site's prompt names; on a site without stages, the whole recipe. For the first such input, in recipe order, whose count in the site plus the inventory is below the need: "Arma la balsa: N/M <noun>" (N that sum, M the need, the noun the item's short name). Once all are covered: "Lleva to' pa' la balsa" until the site holds them, then "Dale a la balsa: P%", the build's progress. Solo, the counts are the player's own. In co-op this is the first player's row, and "The raft is everyone's" says what the others read.

#### Scenario: The first stage first
- **GIVEN** a solo player, offline, on the sandbar with an empty raft site, carrying nothing
- **WHEN** the HUD is drawn
- **THEN** the objective row reads "Arma la balsa: 0/2 cámaras", the tubes the first stage lashes

#### Scenario: Counting what is carried and what is in
- **GIVEN** a solo player, offline, carrying 4 driftwood, with 2 driftwood, 0 inner tubes and 0 rope in the raft site
- **WHEN** the HUD is drawn
- **THEN** the objective row reads "Arma la balsa: 0/2 cámaras"

#### Scenario: The next stage
- **GIVEN** a solo player, offline, carrying 6 driftwood, whose raft site holds 2 tubes and 1 rope and is worked to the end of its first stage
- **WHEN** the HUD is drawn
- **THEN** the objective row reads "Arma la balsa: 1/2 sogas"

#### Scenario: Everything in hand
- **GIVEN** a solo player, offline, carrying 6 driftwood, 2 inner tubes and 3 rope, with an empty raft site
- **WHEN** the HUD is drawn
- **THEN** the objective row reads "Lleva to' pa' la balsa"

#### Scenario: Building
- **GIVEN** a solo player, offline, whose raft site holds every input and is 40% built
- **WHEN** the HUD is drawn
- **THEN** the objective row reads "Dale a la balsa: 40%"

#### Scenario: A client's row follows the host's site
- **GIVEN** a host and a client on the sandbar, the client carrying nothing
- **WHEN** the host deposits 1 rope in the raft site
- **THEN** the client's objective row goes from "Arma la balsa: 0/3 sogas" to "Arma la balsa: 1/3 sogas"

### Requirement: Objective at launch and at sea
While the local player, alive, has left the island on a crossing, the objective row SHALL read "Aguanta hasta tierra" ("Make it to land"), or, while a friend lies on the ground out there, what they need ("A friend down across the sea"), and once they are across on their feet and wait for the rest, who is still on the way ("En la orilla. Esperando a: chela"). Whoever died reads what "What whoever died reads" gives them. Otherwise, while the island's built raft stands under the line its launch is warned at (50), it reads "Remienda la balsa: 18/100" ("Mend the raft: 18/100") with the raft's integrity and maximum, by day and by night, unless the raft is too worn to be let go (under 30) and another way off is ready, which is then the goal ("The goal follows another way off"). One at 30 or more, which may leave, is told so only where it can be mended: on an island that keeps a rope only for a raft too worn to leave (`ChainData.loose_raft_kit`, the last bar), and while neither the player nor a mate standing there carries a rope, or the cloth that braids one (or that a mechanic caulks with), and no mend that lacks at most its driftwood is open on her ("A mend in hand keeps the goal"), the row goes on to the lines after it. Otherwise, while the island's raft is built and the launch would not wait for the dark ("Objective waits for the dark"), it reads the island's launch line (content-data "Launch lines"), or the default "Zarpa pa'l norte" ("Set off north"). With exactly 1 player, offline, the lines are the same.

#### Scenario: Built, then at sea
- **GIVEN** a solo player, offline, on the sandbar at night with the raft built
- **WHEN** the HUD is drawn, and again after they launch
- **THEN** the row reads "Zarpa pa'l próximo cayo", then "Aguanta hasta tierra" for the whole crossing

#### Scenario: The coast cay uses the default line
- **GIVEN** a solo player, offline, who reached the coast cay with an intact raft, at night
- **WHEN** the HUD is drawn
- **THEN** the objective row reads "Zarpa pa'l norte"

#### Scenario: Solo lands with a broken raft
- **GIVEN** a solo player, offline, on an island by day whose beached raft is at 18 of 100
- **WHEN** the HUD is drawn, and again with the raft mended to 53
- **THEN** the row reads "Remienda la balsa: 18/100", then "Espera la noche pa' zarpar" while a patrol boat would see the launch

#### Scenario: The last bar has no rope for a raft that may leave
- **GIVEN** a solo player, offline, on the last bar at night with an empty bag and a raft at 40 of 100
- **WHEN** the HUD is drawn, and again with a rope in the bag
- **THEN** the row reads the launch line, then "Remienda la balsa: 40/100"

#### Scenario: Across before the rest
- **GIVEN** Yuni across and alive on the next shore, and chela still on the island
- **WHEN** Yuni's row draws
- **THEN** it reads "En la orilla. Esperando a: chela", and nothing else on the screen says it again

#### Scenario: Solo, nobody to wait for
- **GIVEN** one offline player whose crossing ended
- **WHEN** the row draws before the next island is up
- **THEN** it names nobody

### Requirement: Objective waits for the dark
While the island's raft is built, a patrol boat is out on the island and the day phase is one in which that boat's searchlight is off (dawn, day, dusk), the objective row SHALL read "Espera la noche pa' zarpar" ("Wait for dark to set off"), unless a squall or a weather that blinds sight is falling, or the guard is busy at a fire or a noise far from the raft (guardacostas-stealth "The guard busy at someone else's fire", "The guard drawn by your own fire"). It matches island-pressure's launch rule (owner, 2026-11-23): by day the patrol sees every launch; a squall keeps it in port. Solo, offline, the same.

#### Scenario: A solo player builds by day
- **GIVEN** a solo player, offline, on the sandbar at 09:00 with the raft built and a patrol boat out
- **WHEN** the HUD is drawn
- **THEN** the objective row reads "Espera la noche pa' zarpar"

#### Scenario: Night or a squall opens the window
- **GIVEN** the same player and boat
- **WHEN** the phase turns to night, or a squall starts falling by day
- **THEN** the objective row reads "Zarpa pa'l próximo cayo"

#### Scenario: No boat, no wait
- **GIVEN** a solo player, offline, on an island with the raft built and no patrol boat out, at 09:00
- **WHEN** the HUD is drawn
- **THEN** the objective row reads the island's launch line

### Requirement: The objective keeps secrets
The objective row SHALL never name the island the party stands on, and never name, count or point at a secret item, the chest or the hidden cay (secret-cay "Secrecy"); it reads only the level's raft site, its raft and a carrier somebody has begun to free, feed or mend, never another build site. With exactly 1 player, offline, the same holds.

#### Scenario: Nothing secret
- **GIVEN** a solo player, offline, on the hidden cay carrying the map and the broken compass, with its raft site empty
- **WHEN** the HUD is drawn
- **THEN** the objective row reads "Arma la balsa: 0/2 cámaras" and names neither the cay, the chest, the map nor the compass

### Requirement: Raft-site arrow
While the current island's raft site or built raft has its centre outside the view, the local player's HUD SHALL draw one small arrow pointing at it, where the line from the view's centre to the site crosses the frame (8,96) to (632,300), which keeps it off the HUD's windows, the horizon band and the bottom band. It points at the level's site by its name, never at another build site or anything secret. While the objective row sends the player under a roof against the hurricane, the arrow points at that roof instead, by the same rules. While the goal is another way off, it points at that carrier instead, by the same rules. It and its small picture ("Which arrow is which") SHALL lie on no name over a friend's head: they step along the edge they are on, six steps each way at the most, to the nearest place where both are clear, of the strips of health under those names too while there is one. With no such place the arrow stays where it was, without its picture. Solo, it points from the player's own view, and there is no name to step off.

#### Scenario: A solo player walks off
- **GIVEN** a solo run, offline, with exactly 1 player on the sandbar
- **WHEN** the player walks until the raft site is out of view to the west
- **THEN** an arrow on the frame's left edge points west at the site, and it goes away when the site comes back into view

#### Scenario: The arrow keeps off the windows
- **GIVEN** a solo player, offline, whose raft site lies far to the north-west, out of view
- **WHEN** the arrow is drawn
- **THEN** its rectangle lies inside (8,96) to (632,300) and overlaps none of the HUD's windows

#### Scenario: A client's arrow
- **GIVEN** a host and a client on the sandbar, the client's player standing where the raft site is out of view
- **WHEN** the client's HUD is drawn
- **THEN** the client's arrow points at the site from the client's own view, and the host's HUD shows no arrow while the site is in the host's view

#### Scenario: Solo, the hurricane is a minute away
- **GIVEN** a solo player, offline, in the open on the storm key, with the objective row reading "Busca techo al sureste" and the raft site out of view to the north
- **WHEN** the HUD is drawn
- **THEN** the arrow points at the roof in the south-east, and at the raft again once the hurricane has passed

#### Scenario: A hurt friend stands where the arrow is
- **GIVEN** two players, the raft off the top of the first one's picture and the other one hurt, standing just under that edge between the first and the raft
- **WHEN** their name shows over their head
- **THEN** the arrow and the picture of the raft stand beside the name on the same edge, and every letter is read

#### Scenario: A name in the corner
- **GIVEN** two players, and the other one's name over the arrow to the raft at a corner of the first one's picture
- **WHEN** there is a clear place for the arrow and for its picture a few steps along the edge
- **THEN** both are there, and every letter of the name is read

### Requirement: When the raft-site arrow hides
The raft-site arrow SHALL be hidden while what it points at (the site, or the other way off the goal is about) is on screen, while the local player has left the island on a crossing, while the crafting list or a sign note is open, while a screen is over the run, while it would touch a window of the HUD, a speech bubble, whoever is speaking, or a call of the guard, and while the player waits for the hurricane to pass under cover or has only a pit to dig. While the goal is a roof against the hurricane and that roof is on screen, the arrow SHALL stand right above it and point down at it, by the same rules; where that place is behind the windows at the top, it says which way, as for a roof off the screen. With exactly 1 player, offline, the same holds.

#### Scenario: No arrow at sea
- **GIVEN** a solo player, offline, on a crossing
- **WHEN** the HUD is drawn
- **THEN** no raft-site arrow shows

#### Scenario: Solo speaks where the arrow is
- **GIVEN** a solo player, offline, with the raft site off the top of the screen
- **WHEN** they say a line whose window reaches the arrow
- **THEN** the arrow is hidden until the line goes

#### Scenario: A friend speaks where the arrow is
- **GIVEN** two players side by side with the raft site off the top of the screen
- **WHEN** the other one says a line whose window reaches the arrow
- **THEN** the arrow is hidden until the line goes

#### Scenario: Solo, the roof is in sight
- **GIVEN** a solo player, offline, in the open a minute before the hurricane
- **WHEN** the roof that the objective row means comes into view
- **THEN** the arrow stands over it pointing down, and it goes away once they are under it

### Requirement: Journey row
The HUD SHALL show the run's progress in the top window's second line, at (210,17) to (430,27), under the clock's: on the left the words "Milla %d de %d" ("Mile %d of %d"), the miles from Cuba of the island the party stands on and the journey's total (`Journey.mile_at`, `Journey.total_miles`); on the right, starting where the day's strip starts above it, a track of the whole journey, to scale, with one pip per stop at its mile (cream once reached, sun yellow and taller for the island the party stands on, dark ahead) and a green land mark at the far end. The island is the island keeper's current index, the same on every peer. During a crossing the miles advance with that crossing's progress (`Journey.mile_between`), the island left counts as reached and a sun-yellow marker stands on the track at the miles sailed. A crossing to or from an off-graph island (the secret cay) is no leg of the journey: the row keeps the mile of the island left from its start to its end and the marker rests on that island's pip. The row is hidden while a sign note is open, while a paper card shows in its place and while a screen is over the run. A journey of other stops and miles is a data edit (`journey.tres`). Drawing only: it reads what the peer already holds and sends nothing. With exactly 1 player, offline, it reads the local run.

#### Scenario: The sandbar
- **GIVEN** a solo run, offline, with exactly 1 player on island 1
- **WHEN** the HUD is drawn
- **THEN** the row reads "Milla 0 de 90", its first pip is the current one and the other five are ahead

#### Scenario: The first reef
- **GIVEN** a solo run, offline, with exactly 1 player who has reached island 3
- **WHEN** the HUD is drawn
- **THEN** the row reads "Milla 20 de 90", pips 1 and 2 are reached, pip 3 is the current one and pips 4 to 6 are ahead

#### Scenario: The last island
- **GIVEN** a solo run, offline, with exactly 1 player who has reached island 6
- **WHEN** the HUD is drawn
- **THEN** the row reads "Milla 70 de 90", pips 1 to 5 are reached and pip 6 is the current one

#### Scenario: Halfway through a crossing
- **GIVEN** a solo player, offline, with exactly 1 player, halfway through the crossing that leaves island 3
- **WHEN** the HUD is drawn
- **THEN** the row reads "Milla 28 de 90", pip 3 is reached, no pip is the current one, and the marker stands between pips 3 and 4

#### Scenario: The final crossing
- **GIVEN** a solo player, offline, with exactly 1 player, at the end of the crossing that leaves island 6
- **WHEN** the HUD is drawn
- **THEN** the row reads "Milla 90 de 90"

#### Scenario: Every peer reads the same miles
- **GIVEN** a host and a client on island 4
- **WHEN** both HUDs are drawn
- **THEN** both rows read "Milla 35 de 90" with the same pips

#### Scenario: Every peer reads the same crossing
- **GIVEN** a host and a client riding the crossing that leaves island 1, 18 s into a 40 s crossing
- **WHEN** both HUDs are drawn
- **THEN** both rows are at sea, read the same mile to within 1, and show island 1 as reached

#### Scenario: A crossing to the secret cay
- **GIVEN** a solo player, offline, with exactly 1 player, halfway through a crossing from island 3 to the secret cay
- **WHEN** the HUD is drawn
- **THEN** the row reads "Milla 20 de 90" and the marker rests on pip 3

#### Scenario: A crossing from the secret cay
- **GIVEN** a solo player, offline, with exactly 1 player, who reached the secret cay from island 2 and is halfway through the crossing that leaves it
- **WHEN** the HUD is drawn
- **THEN** the row reads "Milla 6 de 90", and on arrival on island 3 it reads "Milla 20 de 90"

### Requirement: Act name on arrival
When the party arrives on an island whose act (`Journey.act`) differs from the act of the island it left, the journey row SHALL show the act's name (`Journey.act_name`: "El arrecife"; "The reef") in the sun yellow in place of the miles for 4 seconds of the time the row is on show, then the miles again; a paper card covering the row, and the shell's fade while it covers the picture, hold the name back until they leave. The run's first island announces nothing. The name never blinks or fades. With exactly 1 player, offline, it shows the same.

#### Scenario: Into the reef
- **GIVEN** a solo player, offline, with exactly 1 player, who arrives on island 3 from island 2
- **WHEN** the HUD is drawn
- **THEN** the row reads "El arrecife" in the sun yellow for 4 seconds and then "Milla 20 de 90" in cream

#### Scenario: The same act
- **GIVEN** a solo player, offline, with exactly 1 player, who arrives on island 2 from island 1, or on island 4 from island 3
- **WHEN** the HUD is drawn
- **THEN** the row reads the miles at once and names no act

#### Scenario: A covering card first
- **GIVEN** a solo player, offline, with exactly 1 player, who arrives on island 3 while a paper card covers the journey row for 6 seconds
- **WHEN** the card leaves
- **THEN** the row shows "El arrecife" for 4 seconds from then

#### Scenario: The dark of the landing first
- **GIVEN** a solo player, offline, with exactly 1 player, who arrives on island 3 under the fade of the landing
- **WHEN** the fade no longer covers the picture
- **THEN** the row shows "El arrecife" for 4 seconds from then

### Requirement: Raft chip
While the session has a built raft on the island (built there, or beached by a crossing) and during a crossing on a vessel, the HUD SHALL show the raft chip: a dark window 2 px under the meters window, as wide as it and 19 px tall, with a small raft and the words "Balsa %d/%d" ("Raft %d/%d": the integrity rounded up, and its maximum), one pip per fitting a raft can take, in the catalog's order (clavazón, defensas, toldo), cream when the raft has it and dark when not, and under them a 5 px bar of the integrity over its maximum. The words and the bar are cream, the warning orange while the integrity is under the launch's warning line (`launch_warn_below`, 50) and the alert red while it is under the refusal line (`launch_refuse_below`, 30). Ashore the chip reads the raft's state as the host sends it to every peer; at sea it reads the vessel of the viewer's crossing with the crossing strip's words, and the strip then leaves its own integrity words out and gives its whole width to the track. A vessel that is not a raft keeps the strip's steps (orange at half its maximum or less, red at a quarter or less) and shows no fitted pip. With no raft, for swimmers, and while a screen is over the run, there is no chip. Its place never moves and it never blinks; what happens to the vessel shows on it for a moment ("The raft's bar takes a blow"). Drawing only. With exactly 1 player, offline, it reads the local raft.

#### Scenario: No raft yet
- **GIVEN** a solo run, offline, with exactly 1 player and an unfinished raft site
- **WHEN** the HUD is drawn
- **THEN** no raft chip shows

#### Scenario: A raft just built
- **GIVEN** a solo run, offline, with exactly 1 player, who finishes the raft with only the four always-on meter rows on show
- **WHEN** the HUD is drawn
- **THEN** the chip reads "Balsa 100/100" in cream at (4,52) to (136,71), with three dark pips and a full bar

#### Scenario: A worn, fitted raft
- **GIVEN** a solo run, offline, with exactly 1 player, and a beached raft at 44 of 120 with the clavazón and the toldo
- **WHEN** the HUD is drawn
- **THEN** the chip reads "Balsa 44/120" in orange, its first and third pips are cream and its second dark

#### Scenario: A raft the launch refuses
- **GIVEN** a solo run, offline, with exactly 1 player, and a raft at 29
- **WHEN** the HUD is drawn
- **THEN** the chip's words and bar are the alert red; at 30 they are orange and at 50 cream

#### Scenario: At sea
- **GIVEN** a solo player, offline, with exactly 1 player, crossing on a raft at 70 of 100
- **WHEN** the HUDs are drawn
- **THEN** the chip reads "Balsa 70/100" under the meters, and the crossing strip shows its track across its whole width with no integrity words

#### Scenario: The chip follows the meters window
- **GIVEN** a solo run, offline, with exactly 1 player, with a raft, whose heat rises above 0
- **WHEN** the Calor row shows
- **THEN** the chip sits 10 px lower, still 2 px under the meters window

#### Scenario: Every peer reads the same raft
- **GIVEN** a host and a client beside a raft the host mended to 90 of 120
- **WHEN** both HUDs are drawn
- **THEN** both chips read "Balsa 90/120" with the same pips

### Requirement: Trend marks on the meters
Each meter row SHALL show, in the value column's hundreds place (the 8 px left of a value under 100), a mark for the meter's recent rate: nothing while it is steady or moves slower than its resting drain, one small down arrow while it falls at about its resting drain or faster, two while it falls fast, and one up arrow while it rises. The rate is the mean over the last 3 seconds of the values the HUD already holds, worked out on the peer that draws it, so nothing is sent for it; under half a second of history shows nothing, and a rebind, a spectate switch and a death start over. The thresholds come from the survival tuning: Sed one arrow at its resting drain and two from halfway to its sun or swim drain (the resting drain of a party's player, or that of whoever is alone in the run, a fifth faster); Hambre one at rest and two from halfway to working; Salud one at a bleed's drain and two from half the drain of dying of thirst; Ánimo one at the drain of a friend down or of a night alone, whichever is less, and two at twice a night alone's, and up from what a friend's company gives; Energía one at a slow drain and two at the raft's work or a hard swim; Calor one up arrow while it rises at a third of its rise in the sun or more (which one fire at midday gives in the shade) and one down arrow while it cools, never two. A fall is cream, a fast fall the warning orange, a rise the health green; Calor's colours are the other way round (a rise orange, a fall green). A value that reads 100 fills its column and shows no mark. The marks never move, blink or fade, with "Reducir destellos" on or off. An arrow on show SHALL stay until the rate falls under 0.9 of what it takes to show it, so a drain that sits on a threshold (the raft's work, a body that mends) shows one mark and not a blinking one. With exactly 1 player, offline, the marks read the local simulation.

#### Scenario: Resting thirst
- **GIVEN** a solo player, offline, with exactly 1 player, whose thirst is 70 and falls at the resting drain for 4 seconds
- **WHEN** the HUD draws the Sed row
- **THEN** one cream down arrow shows left of the value

#### Scenario: Thirst in the sun
- **GIVEN** the same player, whose thirst then falls at the sun's drain for 4 seconds
- **WHEN** the HUD draws the Sed row
- **THEN** two orange down arrows show

#### Scenario: Solo, out of the sun again
- **GIVEN** one offline Mecánico, whose background takes 0.01 of Sed a second more, in the sun long enough for two arrows
- **WHEN** they rest in the shade for 8 seconds
- **THEN** one arrow shows and no word, by day, at night and asleep

#### Scenario: Thirst at night
- **GIVEN** a solo player, offline, with exactly 1 player, whose thirst falls at the night's drain for 4 seconds
- **WHEN** the HUD draws the Sed row
- **THEN** one down arrow shows (a-solas: alone the night takes nothing off)

#### Scenario: Solo, a rate on the edge
- **GIVEN** a solo player, offline, with exactly 1 player, whose hunger falls at exactly the rate of two arrows, drawn in frames of uneven length
- **WHEN** the HUD draws the Hambre row for 10 seconds
- **THEN** two arrows show all the while

#### Scenario: A drink
- **GIVEN** a solo player, offline, with exactly 1 player, whose thirst is 40 and falling, who drinks 30
- **WHEN** the HUD draws the Sed row
- **THEN** one green up arrow shows at once, and the down arrow returns about 3 seconds later

#### Scenario: Heat rising
- **GIVEN** a solo player, offline, with exactly 1 player, standing in the midday sun
- **WHEN** the HUD draws the Calor row
- **THEN** one orange up arrow shows

#### Scenario: A full meter
- **GIVEN** a solo player, offline, with exactly 1 player, whose thirst reads 100 while it drains
- **WHEN** the HUD draws the Sed row
- **THEN** no mark shows, and one shows once the value reads 99

#### Scenario: A client's own marks
- **GIVEN** a client whose synced thirst falls in steps at the sun's drain
- **WHEN** the client's HUD draws the Sed row
- **THEN** two down arrows show, and no message was sent for them

### Requirement: Rows that rest hide
The Calor row SHALL be hidden while heat is 0 and not rising, but for the 8 s it stays once it has come ("A meter's row comes when it matters and stays"), and shown the moment heat is above 0. The Ánimo row SHALL be shown while morale is under 80 and while it falls fast enough for an arrow, but not for a small loss from 95 or more ("A meter's row comes when it matters and stays"), and once shown it SHALL stay while morale climbs; it hides once morale is 80 or more, 6 s have passed since it last moved and it has been on show for 8 s. A wear too slow for an arrow (an oficio's manía) does not bring it back at 80 or more. Salud, Sed, Hambre and Energía always show, as do the status rows while they apply. The meters window is as tall as the rows on show and never wider than 132. With exactly 1 player, offline, the rows follow the local player's meters.

#### Scenario: A rested player
- **GIVEN** a solo player, offline, with exactly 1 player, at the run's start in the shade
- **WHEN** the HUD is drawn
- **THEN** the meters window shows Salud, Sed, Hambre and Energía and is 132 by 46

#### Scenario: Heat returns the row
- **GIVEN** the same player, who steps into the sun
- **WHEN** heat rises above 0
- **THEN** the Calor row shows at once as the last meter row, and hides again once heat is back at 0 and has stopped falling, 8 s after it came at the soonest

#### Scenario: Morale falling above 80
- **GIVEN** a solo player, offline, with exactly 1 player, alone at night with morale 90
- **WHEN** morale falls
- **THEN** the Ánimo row shows, stays while morale is under 80, and hides again 6 s after its last move once morale is 80 or more

#### Scenario: Status rows under four bars
- **GIVEN** a solo player, offline, with exactly 1 player, who bleeds with heat 0 and morale 100
- **WHEN** the HUD is drawn
- **THEN** "Sangrando" shows under Energía

### Requirement: Teammates show thirst
In co-op each teammate block SHALL show, under the health bar and inside the same cell, a thinner thirst bar (34×4, sharing one line with the health bar's 34×6) on the Sed ramp, filled from the teammate's thirst as this peer already receives it; no new state is sent. A sliver of thirst shows at least one pixel, and a dead teammate shows no thirst bar. The block is 104×20: the teammate's colour and name on its first line, the bars and the state word on its second. With exactly 1 player, offline, there is no teammate list and so no thirst bar.

#### Scenario: A thirsty teammate
- **GIVEN** a host and a client, the client's thirst at 35
- **WHEN** the host's HUD is drawn
- **THEN** the client's block shows the thirst bar about a third full under the health bar

#### Scenario: A dead teammate
- **GIVEN** a co-op run with Papo dead
- **WHEN** a teammate's HUD is drawn
- **THEN** Papo's block reads "Murió" and shows no thirst bar

#### Scenario: Solo has none
- **GIVEN** a solo run, offline, with exactly 1 player
- **WHEN** the HUD is drawn
- **THEN** no teammate list and no thirst bar show

### Requirement: Libreta page
The run menu's "Libreta" SHALL open a paper page inside the 640×360 view with this player's libreta so far (the promise, then every line written, oldest first, each under its "Día n · Milla m" header) and the route: the journey's miles as a track to scale with one mark per stop labelled with its miles, each act's name beside its stretch, land at the far end, and the party marked on the stop it stands on or between two stops during a crossing. The page SHALL be read-only and local: it reads what this peer holds, sends nothing and changes nothing. It follows the run while open. It closes with the menu's back action (Esc, the gamepad back button) or "Volver", returning to the menu with "Libreta" focused; up and down scroll the lines. In a solo run the run stays frozen under it; in co-op the run goes on. The secret cay is never a mark. With exactly 1 player, offline, the page is the same.

#### Scenario: A solo player opens it
- **GIVEN** a solo run, offline, with exactly 1 player on island 1, and the run menu open
- **WHEN** the player picks "Libreta"
- **THEN** a paper page shows that player's promise under "Día 1 · Milla 0", the route reads "Milla 0 de 90" with stop 1 marked as the party's and five stops ahead, and the run stays frozen

#### Scenario: Lines so far
- **GIVEN** a solo player, offline, with exactly 1 player, who has reached island 3
- **WHEN** the page opens
- **THEN** it shows the promise and the lines of islands 2 and 3 under their headers, and the route marks stops 1 and 2 as reached and stop 3 as the party's, labelled "Milla 20"

#### Scenario: The route names the acts and land
- **GIVEN** the shipped journey
- **WHEN** the page opens
- **THEN** the route labels six stops "Milla 0", "Milla 6", "Milla 20", "Milla 35", "Milla 52" and "Milla 70", names "La costa", "Los cayos" and "La corriente" beside their stretches, and ends on "Milla 90 · Tierra"

#### Scenario: At sea
- **GIVEN** a player halfway through the crossing that leaves island 3
- **WHEN** the page is open
- **THEN** it reads "Milla 28 de 90" and "En el mar", and the party's mark stands between stops 3 and 4

#### Scenario: Back to the menu
- **GIVEN** a solo run with the page open
- **WHEN** the player presses Esc or the gamepad back button
- **THEN** the page closes, the menu shows with "Libreta" focused and the run is still frozen

#### Scenario: It changes nothing
- **GIVEN** a solo player, offline, with exactly 1 player, on island 2
- **WHEN** the page is opened and closed
- **THEN** the libreta holds the same entries, no card shows, and nothing of the run or the profile has changed

#### Scenario: Co-op
- **GIVEN** a host and a client on island 2, each with the page open
- **WHEN** the host closes it and the party reaches island 3
- **THEN** each page showed its own player's promise and the same route, nothing paused, and the client's open page now reads "Milla 20 de 90"

### Requirement: Ánimo mark
The meters window's Ánimo row SHALL keep the label "Ánimo" whatever the shown player's state, adding no row. The shown player's mark is the tier's word below the resting tier ("Bajón", "Hundío"; "Low", "Sunk" in English), "Visiones" ("Visions") while visions are forced at a tier that has none of its own, or the mourning word while a death holds Ánimo under its ceiling, and none otherwise; the words come from `animo_tuning.tres` and `duelo_tuning.tres`. When the local player's own mark comes or changes to another word, the notice row SHALL say it once as news, with what the state does and what lifts it ("Ánimo: Bajón. Enciende candela o busca compañía."; "Ánimo: Hundío. Te chupa la fuerza: candela, música o gente."); for forced visions, which the sun, a mushroom or the rum bring with Ánimo as high as it goes, it says what they do instead ("'Tás viendo visiones: no to' lo que ves 'tá ahí."); on a crossing, where neither fire nor music is at hand, and on the ground ("Who comes back and who does not"), it says the word alone; a mark that lifts says nothing, a language changed during the run is no other mark, and a watched teammate's mark is not said. The row SHALL show while that player is hallucinating even when morale is at rest. A solo player's HUD shows the same.

#### Scenario: Solo label
- **GIVEN** one offline player's HUD
- **WHEN** morale is 40, then 10, then 100
- **THEN** the Ánimo row's label reads "Ánimo" each time, and the mark is "Bajón", "Hundío" and none

#### Scenario: Solo mark on the notice row
- **GIVEN** one offline player's run HUD, the notice row empty
- **WHEN** morale drops to 40
- **THEN** the notice row reads "Ánimo: Bajón. Enciende candela o busca compañía." as news, and the Ánimo row still reads "Ánimo"

#### Scenario: Forced visions at rest
- **GIVEN** one offline player at morale 100 whose Ánimo row is hidden
- **WHEN** visions are forced
- **THEN** the row shows reading "Ánimo", the notice row reads "'Tás viendo visiones: no to' lo que ves 'tá ahí.", and the window has gained that row and no other

#### Scenario: Solo, another language in low spirits
- **GIVEN** one offline player at morale 40 whose notice row said "Ánimo: Bajón"
- **WHEN** they pick English in the pause menu and close it
- **THEN** the mark is "Low" and the notice row says nothing of it again

### Requirement: Ánimo veil
Each client SHALL draw the shown player's tier over the world, under the HUD's windows: the screen loses the share of colour and gains the dark edge the tier's data names (Bajón 35 % and 15 %, Hundío 70 % and 40 %), moving there at the data's rate per second so that no tier change is a single-frame jump, and clearing the same way. It is drawn from values that peer already has and changes nothing in the run. A dead player has none.

#### Scenario: Solo veil
- **GIVEN** one offline player whose morale drops to 40
- **WHEN** 0.1 s pass, and then 10 s
- **THEN** the colour lost is above 0 and under 10 % at first and 35 % at the end

### Requirement: Los aparecidos
While the local player is hallucinating, alive, not downed and no screen is over the run, their client SHALL draw at most one phantom at a time, chosen by a pure function of the run seed, that player's peer id and the clock (8 s slots, about 6 in 10 holding one): a still person in three pale tones at the edge of the view, seen through and with legs that come apart above the ground, or a dark head and shoulders if that spot is water (3 to 6 s, fading in and out), the same person each time that slot is asked for; the raft-site arrow flickering where the real arrow would sit, off a friend's name and away under a window, a list or at sea as the real one ("Raft-site arrow"), and off whatever else stands at that edge (the friends' arrows and their names, the smoke, the rag), or not there with no place clear of them; where the real one points the same way it lies on that one, and nothing more is seen (0.8 to 1.6 s); or a patrol chip's outline blinking on the horizon band (0.8 to 1.6 s). A figure SHALL fade away when the player comes within 72 px of where it stands and not return in its slot, and every phantom goes when the player stops hallucinating. Phantoms are never sent to any peer, never added to the run's scene, and nothing in the simulation reads them: no meter, position, inventory, creature or patrol changes because one was shown or dispelled. They are never a pick-up, a named person, a voice with words or a count of anything. With "Reducir destellos" on, the false marks do not blink. One offline player sees them by the same rules.

#### Scenario: Solo figure
- **GIVEN** one offline player with morale 10 in a run whose schedule holds a figure in some slot
- **WHEN** the clock reaches that figure's start
- **THEN** it stands at the player's position plus the slot's offset, fades in to full within 1 s, and is gone after its end

#### Scenario: Walking up to it
- **GIVEN** the same figure at full
- **WHEN** the player moves to 71 px from it
- **THEN** it fades out within 1 s, does not come back in that slot, and the player's morale has not changed

#### Scenario: Ánimo recovers
- **GIVEN** a solo player with morale 15 looking at a figure
- **WHEN** they light two fires
- **THEN** after the second they are not hallucinating and the figure fades away

#### Scenario: The same run, the same phantoms
- **GIVEN** run seed 1 and the solo player
- **WHEN** the first 12 slots are asked for twice
- **THEN** both answers are the same, and another peer id or run seed gives another answer

#### Scenario: Nothing in the run changes
- **GIVEN** a solo player seeing things
- **WHEN** 120 s of phantoms are drawn
- **THEN** the body's position, health, energy, thirst and statuses and the session's children are as they were

#### Scenario: Solo, words where the false arrow would be
- **GIVEN** a solo player, offline, who sees things, and a bubble where the arrow would stand
- **WHEN** the false arrow's time comes
- **THEN** it is not drawn, as the real one would not be

#### Scenario: Solo, a false arrow with a list open
- **GIVEN** a solo player, offline, who sees things
- **WHEN** the crafting list is open, or they are at sea, as the false arrow's time comes
- **THEN** it is not drawn

#### Scenario: A false arrow the way of a friend
- **GIVEN** two players, the first seeing things, and the other down and out of the first one's view to the east
- **WHEN** the false arrow points east
- **THEN** it stands a step up or down the edge, over neither the friend's arrow nor their name, and the friend's arrow has not moved

### Requirement: A teammate who is seeing things
Each client SHALL draw a small mark (three dots drifting over the head) over every other living player whose synced `hallucinating` flag is on, and never that player's phantoms. The mark is not drawn where it would cross what somebody is saying. No mark is drawn over the local player, whose own cue is the Ánimo row and the veil; so in a solo run there is no mark and nothing is lost.

#### Scenario: Host and client
- **GIVEN** a host and a client, and the host forces visions on the client's player
- **WHEN** the flag reaches the client
- **THEN** the client's view shows that player's phantoms and no mark; the host's view shows the mark over that player and no phantom

#### Scenario: Solo
- **GIVEN** one offline player seeing things
- **WHEN** the view is drawn
- **THEN** no mark is drawn

### Requirement: Spoken meter lines
When a living player's thirst, hunger, energy, Ánimo or Salud falls below 50 or below 25, or their Calor rises above 50 or above 75, their character SHALL say one short handwritten line in the speech bubble over their head. When their thirst or hunger reaches 0 they SHALL say a line that names it as what is killing them (at least two lines each), and while either is at 0 that line is said in place of any Salud line. Ashore the heat lines name a roof or the water, and never a palm as shade; in the guard's hands they follow "Heat in the guard's hands", and on a crossing "Heat at sea". There, where there is no roof, no fire, no bed and nothing in the bag can be used, a set that has a twin for it (its state and `_at_sea`: energy, Salud, Ánimo, a sting, bleeding, poison, and the heat sets of "Heat at sea") SHALL be said in its place; its lines name no cure to take, no meal, no bed and no fire, hold in the water as aboard, and there are at least three to a set. A swimmer's own set (`_in_water`) goes before it, in its own twin for a crossing where it has one (bleeding); a burn's serves in an island's water alone ("The body knows where the water is"). The lines are content (`game/resources/dialogue/meter_voices.tres`): at least eight per meter and step, and for a sunstroke and a sun burn, and at least three for each other wound, cure and swim, in Spanish with the spoken contractions and in English, some of them hints about what to do. Each set of lines SHALL start a run where a run's worth of them in a row (four) is what the host's player has not read, in the order they are written, or read the longest ago when all were, by the host's profile; every joiner gets those places, and how many times each player has spoken from each set, with the state of the run. Each time a player speaks from a set, the variant is (the set's start + the slot's distance + the times counted for them) modulo the number of variants, a wound's set too, so the same line is never said twice running. A time whose variant is the last one said by another player of the run SHALL be counted and passed over, up to the first that is nobody's last; when every variant is somebody's last, the next one is said. The place a joiner is given is no line said. A set said a given number of times a run passes nothing over. The slot's distance is 0, a half, a quarter and three quarters of the number of variants, rounded down, for the look slots 0 to 3, and in a set of fewer than four variants the look slot. So in a set with more variants than players nobody says what a friend has just said, however often each has spoken. In a run with no such places the start is the run seed. Every peer works this out from the meters the host replicates and shows the line over the speaker, so teammates see it (of two who fall due at the same moment each screen lets its own player speak first, and the words over them may differ that once, until the host's counts come with its sky); nothing is sent for a line and it never changes the simulation. Each peer keeps the lines its screen showed, its own player's and the others', in its profile when the run ends, is given up or is replaced by a new one. A solo player, offline, sees their own lines the same way, by their own profile.

#### Scenario: A solo player gets thirsty
- **GIVEN** a solo run, offline, with exactly 1 player whose meters are full
- **WHEN** their thirst falls to 45
- **THEN** a bubble over their own head shows one of the `thirst_50` lines in Spanish, the one the set starts at, for the show time in the tuning

#### Scenario: Calor counts the other way
- **GIVEN** a host and a client, both on their feet
- **WHEN** the host raises the client's Calor to 60
- **THEN** the host and the client each show the same `heat_50` line over the client's player, and nothing over the host's

#### Scenario: Solo, tired at sea
- **GIVEN** one offline player on a crossing, aboard or in the water
- **WHEN** their energy falls below 50
- **THEN** they say an `energy_50_at_sea` line, which sends them to no fire and no bed

#### Scenario: Both steps at once
- **GIVEN** a player at full Salud
- **WHEN** one hit leaves them at 20
- **THEN** they say a `health_25` line and no `health_50` line

#### Scenario: Solo, thirst is what kills
- **GIVEN** one offline player whose thirst has just reached 0
- **WHEN** their Salud falls past 50 and past 25
- **THEN** they say `thirst_0` lines and no `health_50` or `health_25` line

#### Scenario: Solo, many ways to be thirsty
- **GIVEN** a solo player, offline
- **WHEN** their thirst falls below 50 eight times in one run
- **THEN** they say eight different lines, and each step of the other meters has as many

#### Scenario: Solo, the next run goes on
- **GIVEN** a solo player, offline, who said the first four `thirst_50` lines in their first run
- **WHEN** their thirst falls below 50 in the next run
- **THEN** they say the fifth, and the first four come back only once all the others were said

#### Scenario: Solo, a run given up
- **GIVEN** a solo player, offline, who said the first two `thirst_50` lines
- **WHEN** they give the run up on its first island, start another and get thirsty
- **THEN** they say the third, and the run given up is not counted

#### Scenario: A guest, alone the next day
- **GIVEN** a player whose profile holds the second to the fifth `heat_50` lines, read as a guest
- **WHEN** they start a run of their own and the sun gets to them
- **THEN** the set starts at the sixth line

#### Scenario: A late joiner
- **GIVEN** a host whose player was burnt twice before a client joined
- **WHEN** the sun burns them again
- **THEN** both screens show the third line of the set

#### Scenario: Solo, burnt twice
- **GIVEN** one offline player
- **WHEN** the sun burns them, aloe cures it, and it burns them again
- **THEN** the second `burnt` line is not the first one

#### Scenario: One friend has it for the second time
- **GIVEN** two friends, one of whom has had a sunstroke before in this run
- **WHEN** both get one now
- **THEN** they say it in different words, on each screen

#### Scenario: Four friends in the sun
- **GIVEN** four players who have spoken of the heat a different number of times each
- **WHEN** any of them speaks of it again
- **THEN** it is neither their own last line nor the last one of any friend, on every screen

#### Scenario: Solo, one after the other
- **GIVEN** exactly one player, offline
- **WHEN** they are thirsty time after time
- **THEN** the lines come in the order they are written, and none is passed over

### Requirement: Spoken meter lines never spam
A step SHALL be said once and not again until the meter has climbed at least the re-arm margin above it. At least the cooldown SHALL pass between any two lines of one player, and at least the repeat time before the same player says the same step again; a step that falls due meanwhile waits and is said afterwards only if the meter is still below it, the lowest step first. A player who is downed, in a last stand, hidden, already under a speech bubble, or whose HUD shows a full screen says no line until that ends; a dead player says none. A meter already below a step when the player is first seen is not spoken about. The steps, the margin, both times, the settle time, the show time and the wrap width are data (`game/resources/meter_voice_tuning.tres`). Solo, the rule is the same.

#### Scenario: Wobbling around a step
- **GIVEN** a player who has just said a `thirst_50` line
- **WHEN** their thirst moves between 49 and 51 for several minutes
- **THEN** they say nothing more about thirst

#### Scenario: A second meter inside the cooldown
- **GIVEN** a solo player, offline, who said a thirst line 5 s ago
- **WHEN** their hunger falls below 50
- **THEN** nothing is said until 20 s have passed since the thirst line, and then the `hunger_50` line is said once

#### Scenario: A joiner who arrives thirsty
- **GIVEN** a player whose thirst is 40 when a peer first sees them
- **WHEN** nothing changes
- **THEN** no line is said for thirst below 50; one is said if thirst later falls below 25

### Requirement: Off-screen teammate pointers
While a living teammate on the local player's island has their centre outside the view, the local player's HUD SHALL draw one small arrow pointing at them, where the line from the view's centre to them crosses the frame (8,96) to (632,300), in one of eight directions, tinted so it is told apart from the raft-site arrow. A downed teammate's arrow SHALL be in the alert colour, blink (steady with reduce flashes on) and carry their name beside it. Each peer draws its own pointers from the positions and states it already has; nothing is sent and the simulation never changes. Solo there is no teammate, so nothing is shown; a companion of the party has no pointer.

#### Scenario: Solo shows nothing
- **GIVEN** a solo run, offline, with exactly 1 player
- **WHEN** the player walks until the raft site is out of view
- **THEN** no teammate pointer is drawn and the raft-site arrow shows as before

#### Scenario: A teammate walks off
- **GIVEN** a host and a client standing together
- **WHEN** the client's player is moved far to the east of the host's view, with the raft in view
- **THEN** the host's HUD shows one arrow on the frame pointing east at them, with no name, and none for the host's own player

#### Scenario: A downed teammate
- **GIVEN** a teammate out of view
- **WHEN** they go down
- **THEN** their arrow is marked downed and their name is drawn beside it, inside the frame and off the arrow

#### Scenario: The client's side
- **GIVEN** a host and a client
- **WHEN** the host's player is far to the west of the client's view and goes down
- **THEN** the client's HUD shows an arrow pointing west with the host's name

### Requirement: Teammate pointers keep clear and hide
A teammate pointer and a downed teammate's name SHALL never cover a HUD window, the raft-site arrow, another pointer or another name: a pointer whose place is taken moves along its edge of the frame to the nearest clear place within the tuning's steps, downed teammates first, and is not drawn where there is none; a name with no clear place gives way to its first letter, and that to nothing. The name over the head of a friend who is in the picture is kept clear in the same way: no name of a pointer is written on it, and a pointer steps off it, or to where its own first letter does, to the nearest place there is for both, off the strip of health under that name too while there is one. With no such place the pointer stays where it was, and says the first letter or nothing. No pointer is drawn for a teammate who is in view, dead, on a crossing or not drawn in the world, and none at all while the local player is at sea or the crafting list, a sign note or a full screen is up. Solo, nothing is drawn in any of these cases.

#### Scenario: The raft site and a teammate in the same direction
- **GIVEN** a host whose teammate and raft site are both out of view at the same point
- **WHEN** the HUD refreshes
- **THEN** both arrows show and their rects do not touch, and neither touches a HUD window

#### Scenario: Under a list or a screen
- **GIVEN** a pointer on show
- **WHEN** the crafting list opens, or a full screen shows
- **THEN** no pointer is drawn, and it returns when that closes

#### Scenario: A dead teammate
- **GIVEN** a downed teammate out of view with a pointer
- **WHEN** they die
- **THEN** their pointer goes

#### Scenario: A friend at the edge and another beyond it
- **GIVEN** three players, one of them hurt and standing at the right edge of the local player's picture, and another far to the east at the same height
- **WHEN** the arrow at the edge says whose it is
- **THEN** neither the arrow nor its name lies on the name over the hurt friend's head

#### Scenario: Somebody falls beyond a hurt friend
- **GIVEN** three players, one of them hurt and standing 50 px in from the right edge of the local player's picture
- **WHEN** the third goes down far to the east at the same height
- **THEN** their red arrow stands a step up or down the edge, with their name beside it, and both names are read

#### Scenario: Two fall in one place
- **GIVEN** three players, two of them down side by side far to the north of the third
- **WHEN** the third one's HUD refreshes
- **THEN** two red arrows stand along the top, each with its own friend's name or first letter, and neither name nor arrow touches another

### Requirement: Screen fade
The shell SHALL own one screen fade, drawn over the HUD and the screens and under the run menu, on this peer only. Its shade goes over in 8 even steps, never a smooth ramp. It is drawing only: it SHALL never pause or change the simulation, take input away from the game, or send anything to another peer, and the game is live under it. The game SHALL never wait more than 1 s for a fade, so that a stuck one can never hold a run, and only the host's trip to the next island waits at all, for the host's own ("A load stands still in the dark"); nobody waits for another peer's fade. Its times and colours are data (`game/resources/fade_tuning.tres`): 0.4 s out, 0.4 s in, a 1.5 s hold while a libreta line shows and 0.15 s otherwise. A key, button or mouse press later than 0.25 s into a travel or ending fade clears it within 0.2 s and still reaches the game (a friend's stays while the island is on its way, "A friend's screen waits in the dark for the island"). On a menu that nobody can see yet (the screen still darkens or is covered) that press picks nothing: the menu keeps its focus and hears the next one. A fade that starts before the last one was clear SHALL darken what is on show at that moment, and never cut to what stands under it. The screen SHALL never stay covered: 5 s after it stopped being clear the fade clears itself, whatever asked for it. The fade runs while the tree is paused. Other features drive it through `fade_out(colour, seconds)`, which covers the screen until `fade_in(seconds)` (asking again starts the 5 s anew), and `is_busy()`. Exactly 1 player, offline, gets every fade; nothing here needs a teammate.

#### Scenario: A threshold by itself
- **GIVEN** a clear screen
- **WHEN** a travel fade starts with no line
- **THEN** the screen is half covered at 0.2 s, covered at 0.4 s, clearing after 0.15 s more and clear 0.4 s after that

#### Scenario: A press skips it
- **GIVEN** a travel fade holding on its line
- **WHEN** the player presses any key
- **THEN** the line goes and the screen is clear 0.2 s later

#### Scenario: Never left covered
- **GIVEN** a feature that called `fade_out` with black and never calls `fade_in`
- **WHEN** 5 s pass
- **THEN** the screen is clear and the fade is not busy

#### Scenario: A held fade
- **GIVEN** `fade_out` with a night blue over 1 s
- **WHEN** 3 s pass and `fade_in` over 0.5 s is called
- **THEN** the screen was covered from 1 s on, a press did not skip it, and it is clear 0.5 s after the call

#### Scenario: In steps
- **GIVEN** exactly 1 player, offline, and a clear screen
- **WHEN** a travel fade runs
- **THEN** every shade drawn is a whole eighth of its colour

#### Scenario: Solo, a second fade before the first is clear
- **GIVEN** a solo player, offline, whose summary is coming up out of the dark
- **WHEN** they pick "Otra vez"
- **THEN** the summary darkens again from the shade it had, and the new run is not seen until the screen has been covered

#### Scenario: A press on a menu in the dark
- **GIVEN** a solo player who left a run, the title already under a screen that darkens, its first button in focus
- **WHEN** they press and let go of Enter 0.3 s after the fade began
- **THEN** the screen is clear 0.2 s later, no button was picked, and the next press works

### Requirement: Fade around travel
This peer's own launch, the end of its own crossing and every island load (the next island, a restart after a capture, a release) SHALL fade to black and back; a crossing's end and the island loaded after it are one fade. The line the libreta writes for the island reached SHALL read on the covered screen under its day and mile header, in rows as even as its words allow, and the libreta card still shows it afterwards; an island that writes no line (island 1, an island restarted) holds only the short time, and a note about someone met is never a loading line. The island is loaded, the players are landed and the clock runs exactly as with no fade, on the same cells and with the same meters; after a crossing it is built once the host's screen is dark, and with no window in the same frame.

#### Scenario: Solo travel
- **GIVEN** one offline player whose crossing from the sandbar ends
- **WHEN** the coast cay loads
- **THEN** the fade to black that the crossing's end started is still the one running, it shows the libreta's line for island 2 under "Día 1 · Milla 6", and the screen is clear 0.4 + 1.5 + 0.4 s after it began

#### Scenario: The game does not wait
- **GIVEN** no window and the same solo crossing's end run three times: with the fade stepped by hand, running, and stuck covered
- **WHEN** the island has loaded and 30 ticks pass
- **THEN** the island loaded in the same frame each time, the player stands on the same cell with the same health, energy and thirst, the tree is not paused and the clock ran the same

#### Scenario: Solo launch
- **GIVEN** one offline player at their raft
- **WHEN** the raft launches
- **THEN** the crossing already runs, the screen fades to black with no line and is clear 0.95 s later

#### Scenario: No word alone on the last row
- **GIVEN** a solo landing whose line takes a row and one word more
- **WHEN** it reads on the covered screen
- **THEN** its two rows are about as long as each other

### Requirement: Fade at the run's end
When the run ends, the screen SHALL fade to white on a peer whose player landed at the journey's end and to black on every other peer and for every other ending (death, the cutter); with "Reducir destellos" on, the landing's fade is a soft tone from the data, never full-screen white. A run that ends on a death SHALL close on whoever fell last, on every screen that has them in view: the game itself stays in view for 0.6 s with no HUD, bubble or crossing bar over it, then the dark closes round them in a circle over 0.75 s, rests at 44 px for 0.75 s and shuts, in at most 12 whole pictures a second, and the circle follows them if they drift. Nothing of the summary shows before the dark has shut, although it is the screen on show from the first frame; its 0.8 s before it takes a press, and what was won, begin when it can be seen. A press skips it once those 0.6 s have passed, and it is clear 3 s after the death at the latest. Any other end that is no landing, and a death out of the picture, SHALL hold its last moment instead: the still of it stands for 0.35 s, one step dimmer from its first frame, and then the dark falls over 0.8 s, slower than a walk to the next island; a run that ends while a fade is already falling goes on from there with no such breath. That fade clears 1.7 s after the run ended and never later than 2 s, and a press skips it as it skips any fade. A crossing that ends after the run is over SHALL NOT fade the screen again. The cross of somebody who has just fallen SHALL be drawn 2.4 s after they fell, dropping into the sand behind them with a little dust, and never over them in the frame they die; it stands and can be read from the first frame.

#### Scenario: A solo death
- **GIVEN** one offline player who dies of thirst
- **WHEN** the run ends
- **THEN** the summary is the screen on show in that frame and cannot be seen, the island stays in view for 0.6 s, the dark closes round them and shuts 2.3 s after they died, and the screen is clear on the summary within 3 s

#### Scenario: Solo, a death at sea
- **GIVEN** one offline player who dies swimming beside the raft
- **WHEN** the run ends
- **THEN** the circle closes on them and not on the raft, with no bar and no line of the crossing in it

#### Scenario: The last of four
- **GIVEN** four players, three of them dead, and all four screens on the same beach
- **WHEN** the last one falls
- **THEN** each screen closes on that player

#### Scenario: Taken by the cutter
- **GIVEN** a run that ends with everybody sent back
- **WHEN** the run ends
- **THEN** the still of the last moment stands dimmed for 0.35 s and the screen is black 0.8 s after that

#### Scenario: A solo landing
- **GIVEN** one offline player leaving the journey's last island alive
- **WHEN** the run ends
- **THEN** the fade is white, and with "Reducir destellos" on it is the soft tone

#### Scenario: A solo death at sea
- **GIVEN** one offline player who dies aboard a crossing
- **WHEN** the crossing reaches its end behind the summary
- **THEN** the summary stays on show and nothing fades over it

#### Scenario: A party's run over with a crossing under way
- **GIVEN** a host and a client whose run is over with a crossing still under way
- **WHEN** it ends
- **THEN** neither screen fades again

### Requirement: Death moment
When a player goes down or dies in front of a peer, that peer SHALL lower its Efectos, Ambiente and Música buses, under the levels the player gave them, by the tuning's amount for the fall and the hold and then bring them back; the Master bus (the volume setting) is not touched, and the buses are put back when the run's HUD goes. For a teammate who went down, a "go get them" cue SHALL run for the tuning's time: their off-screen pointer is drawn larger, through the teammate pointers' own emphasis (with "Reducir destellos" on, for as long as they are down: "Which arrow is which"), and while they are in view a chevron in the alert colour is drawn over them (bobbing; steady with reduce flashes on), over whatever is written there (a speech bubble, the interact prompt, a window of the HUD, a friend's name) and never on it while there is room above. It SHALL stand over their figure as it is drawn: over one who is dragged that is behind whoever drags them, and not over the place the host has for them. The cue ends when they stand or die. In co-op the local player's view SHALL rest on their own body for the tuning's time after they die before they watch a teammate; a body that died while its player was away is watched from at once. The moment has no word, no count and no joke (what a player on the ground reads to get up is the goal row's, "A player on the ground is told what gets them up"). Solo there is no teammate: the duck is the same, no cue is drawn, and the death goes to the run summary as before.

#### Scenario: A solo death ducks the mix
- **GIVEN** a solo run, offline, with exactly 1 player
- **WHEN** the player dies
- **THEN** the Efectos bus drops to the duck level, holds, and is back at 0 dB after the hold and the fade, and no cue is drawn

#### Scenario: Go get them
- **GIVEN** two players, one of them the local player
- **WHEN** the other goes down
- **THEN** the cue runs for them, their pointer is emphasised while they are out of view, and the local view is not held

#### Scenario: The cue ends
- **GIVEN** a cue running for a downed teammate
- **WHEN** they stand up, or the cue's time passes
- **THEN** the cue is over and their pointer is drawn at its own size, unless they are still down and "Reducir destellos" is on

#### Scenario: The view rests first
- **GIVEN** two players in co-op
- **WHEN** the local player dies
- **THEN** the view stays on their own body for the hold, and then follows the teammate

#### Scenario: The client's side
- **GIVEN** a host and a client
- **WHEN** the host player goes down on the host
- **THEN** the client's buses duck and the client's HUD runs the cue for the host player

#### Scenario: The mark keeps off the words
- **GIVEN** a downed teammate in view beside the local player, whose speech bubble stands where the chevron would
- **WHEN** the cue runs
- **THEN** the chevron is drawn over the bubble and touches no word of it

#### Scenario: The mark goes with the figure
- **GIVEN** a downed teammate in view, drawn a body's length behind whoever drags them
- **WHEN** the cue runs
- **THEN** the chevron is drawn over the figure on the sand and not over whoever drags it

#### Scenario: The mark keeps off a name
- **GIVEN** a downed teammate in view right under a friend who stands beside them with their name over their head
- **WHEN** the cue runs
- **THEN** the chevron touches no letter of the name

### Requirement: Heat haze steps
The HUD SHALL show the watched player's Calor on the screen before sunstroke: at each step of the tuning (shares of the sunstroke level, three of them) a warm wash reaches further in from the screen's edges with more alpha, its inner edge shimmering slowly. The alpha moves at the tuning's rate, never in one frame; with "Reducir destellos" on the wash holds still. It is hidden while the player has sunstroke, is dead, or a full screen is up. It is a layer of its own under the HUD's windows and SHALL NOT change the Ánimo veil or the sunstroke blur. Drawing only; solo it is the one player's own Calor.

#### Scenario: A solo player heats up
- **GIVEN** a solo run, offline, with exactly 1 player
- **WHEN** their Calor passes each step
- **THEN** the haze's step rises by one each time and its alpha eases to that step's, each stronger than the last

#### Scenario: Reduce flashes
- **GIVEN** "Reducir destellos" on and Calor past the last step
- **WHEN** time passes
- **THEN** the wash shows and nothing in it moves

#### Scenario: Sunstroke takes over
- **GIVEN** the haze at its last step
- **WHEN** the player gets sunstroke
- **THEN** the haze fades out and the blur shows

### Requirement: Leak count by the raft chip
At sea, while the raft chip shows the viewer's vessel, the HUD SHALL draw one water drop per open leak of that vessel in a row right of the chip, at most the tuning's count, off every HUD window; none while no leak is open or no chip shows. Drawing only; solo it is the one player's raft.

#### Scenario: Two leaks alone at sea
- **GIVEN** a solo raft crossing, offline, with exactly 1 player
- **WHEN** two leaks are open
- **THEN** two drops show right of the raft chip, on its row, and the raft's integrity is what the leaks alone make it

#### Scenario: A leak is plugged
- **GIVEN** two drops by the chip
- **WHEN** one leak is plugged
- **THEN** one drop shows

### Requirement: Companion badges
The run HUD SHALL show one badge for each NPC travelling with the party, up to the tuning's limit, stacked in the left column under the raft chip (under the meters window while there is no chip) at the meters window's width, wider only when its need would not show whole, and never past the notes' column. A badge SHALL be a HUD window of the window kit showing the companion's own head, cut from the figure they stand on the island with, their name, a health bar over a row that holds a thirst bar and a hunger bar side by side (thirst on the left half, hunger on the right, each bar shaded with the ramp of the player's own Salud, Sed or Hambre and drawn over the window), and the one line of what they need now. A companion with no meters shows no bars; one who is gone shows the head and the name greyed and the tuning's line, with no bars and no count. With no companion the badges are hidden. The badges SHALL hide while a screen is over the run, SHALL lie inside the 640×360 view, SHALL NOT overlap the meters window, the raft chip, the clock, the notice row or the inventory strip, and SHALL be kept clear of by the interact prompt as any HUD window. They SHALL read what this peer holds and write nothing. A solo player's HUD shows them the same.

#### Scenario: One companion, solo
- **GIVEN** one offline player and an NPC travelling with them at full health, thirst and hunger
- **WHEN** the HUD refreshes
- **THEN** one badge shows the NPC's head and name, three full bars and no need

#### Scenario: A thirsty companion
- **GIVEN** a companion whose thirst is at or under the tuning's line
- **WHEN** the HUD refreshes
- **THEN** the badge's need reads "Tiene sed" in the need colour

#### Scenario: A hungry companion
- **GIVEN** a companion at full thirst whose hunger is at or under the tuning's hunger line
- **WHEN** the HUD refreshes
- **THEN** the badge's need reads "Tiene hambre" and its hunger bar is under a third full

#### Scenario: More than the budget
- **GIVEN** four NPCs travelling with the party and a limit of three
- **WHEN** the HUD refreshes
- **THEN** three badges show, one under the other, clear of every other window

#### Scenario: Nobody travels with the party
- **GIVEN** a run with no companion
- **WHEN** the HUD refreshes
- **THEN** no badge shows

#### Scenario: A companion's node is freed
- **GIVEN** a badge on show
- **WHEN** the companion's node, or the whole session, is freed
- **THEN** the badge goes at the next refresh and nothing errors

#### Scenario: A long need shows whole
- **GIVEN** one offline player with a companion who needs a full night
- **WHEN** the HUD refreshes
- **THEN** the badge is wide enough to show "Necesita una noche" beside the bars

### Requirement: Luto on the Ánimo row
While the shown player's morale ceiling is under 100, the Ánimo row SHALL stay on show, and at the resting Ánimo tier its mark ("Ánimo mark") SHALL be the luto word ("De luto", "In mourning"), its label still "Ánimo"; a lower tier's name or the visions word takes the mark as before. The row shows no number of deaths and gains no new element. It is the same for a solo player's HUD, which never has a lowered ceiling.

#### Scenario: The row names the weight
- **GIVEN** a player at full morale whose Ánimo row is hidden
- **WHEN** a teammate dies and their ceiling becomes 85
- **THEN** the row shows, its bar reads 85 or less, its label reads "Ánimo" and its mark is "De luto"; after the rite the mark is gone

### Requirement: Choosing a background
"Jugar a solas" SHALL first open a window headed "¿Qué oficio llevas?" listing every background file by its Spanish name, the saved one marked and focused; choosing one there saves it with the install, closes the window and starts the solo run, and Esc or "Volver" closes it, starts nothing and gives "Jugar a solas" the focus back. The lobby SHALL have a row "Tu oficio: <name>", for the host and for every client, that opens the same window over the lobby; choosing there saves it and the row shows it. Ajustes SHALL keep a row "Oficio: <name>" that opens the same window. In every window the focused background shows its description, its skill line, the recipes only it knows ("Sabe hacer: …"), what it starts the run with ("Lleva: …", each item by its Spanish name with its count past one; "Lleva: lo que tiene puesto" for none) and its manía. Choosing one saves it with the install at once and closes the window; Esc or "Volver" closes it keeping the one it had. A fresh install plays the Pescador; a malformed saved value falls back to it. When a run starts, each peer's own player takes the background its install saved: the host checks that the sender owns the player and that the id names a background, keeps the first choice of the run and tells that peer. Inside a run the Ajustes row is hidden, as the name is. Each skill line SHALL name only what the game does for that background. A solo player chooses and plays the same way, offline, with nothing sent.

#### Scenario: Picking the Médico
- **GIVEN** a fresh install with Ajustes open
- **WHEN** the player presses "Oficio: Pescador", focuses "Médico" and presses it
- **THEN** the window showed "Sabe hacer: Suero casero", "Lleva: Sábila ×2, Trapo ×2" and the Médico's manía, the row now reads "Oficio: Médico", and the next solo run's player is a Médico

#### Scenario: Jugar solo asks the oficio first
- **GIVEN** an install that saved the Pescador, at the title
- **WHEN** the player presses "Jugar a solas", focuses "Mecánico" and presses it
- **THEN** the window read "¿Qué oficio llevas?" with the Pescador focused and "Lleva: Alicate, Clavos ×4" on the Mecánico, no run had started before the pick, and the run that starts is a Mecánico's, saved with the install

#### Scenario: Volver keeps the title
- **GIVEN** an install that saved the Médico, at the title
- **WHEN** the player presses "Jugar a solas", then "Volver"
- **THEN** no run starts, "Jugar a solas" has the focus and the Médico is still saved

#### Scenario: A client picks in the lobby
- **GIVEN** a client in the lobby whose install saved the Pescador
- **WHEN** they press "Tu oficio: Pescador" and pick "Médico"
- **THEN** the row reads "Tu oficio: Médico", and when the host starts the run the client's player is a Médico

#### Scenario: One background a run
- **GIVEN** a client whose player is a Médico in a run
- **WHEN** that client asks to be a Músico
- **THEN** the host still holds Médico and the client is told so

### Requirement: Eyes closed
While this peer's own player rests, its screen SHALL be covered by the screen fade (`ScreenFade.fade_out`, held for as long as the rest lasts, past the fade's safety time): a warm dark for a siesta or a wait for the dark, night blue for sleep (`rest_tuning.tres`). The cover hides the picture and the whole HUD, so the player sees no creature, no boat, no warning and no prompt; sound is unchanged. Over the cover and under the run menu, drawn on the same screen as the cover (not in the world's picture under it), the peer reads the hour now (which runs as fast as the night does), what it is doing ("Echando una siesta…", "Esperando la noche a la sombra…" or "Durmiendo…"), the party count in a party of two or more ("X de N durmiendo" asleep, "X de N descansando" in a siesta or a wait), their own energy as the HUD's bar with its number and the arrow of what it really does ("Trend marks on the meters"), beside it their Salud the same way when they lay down hurt or are hurt meanwhile (its arrow falls while hunger, thirst or a poison takes more than the rest gives, and none shows while it stands still), and "Cualquier tecla o botón pa' levantarte", with a picture of who sleeps over the lines ("Who sleeps is seen") and three small "z" rising and fading from this player's head in it. No hint or short line shows through a cover that is not the rest's own (travel, the run's end). Any key, button or mouse press, or a gamepad's trigger that has a work of its own (the attack's), asks the host to get the player up, and does no more than that (inventory-hud "No prompt for who rests"). The cover, the "z", the short lines and the bar's pulse keep the player's own time however fast the night runs. When the rest ends the cover clears in `open_eyes_s`, and a reason from the host shows as one line for its reading time, never under `note_s` seconds. Every peer draws a small "z z" over each resting body. This is drawing only: it changes nothing on the host. One offline player sees all of it on their own screen.

#### Scenario: Solo closes and opens their eyes
- **GIVEN** one offline player who starts a siesta
- **WHEN** 0.6 s pass, then 8 s more, then they press a key
- **THEN** the screen is fully covered after 0.6 s and still covered 8 s later, the title reads "Echando una siesta…", and after the press the cover clears and the mark over the body is gone

#### Scenario: Solo watches their energy come back
- **GIVEN** one offline player with energy 20 asleep by a fire
- **WHEN** 60 s of the night pass
- **THEN** the bar over their closed eyes has gone from 20 to 62; when they get up it goes and the HUD's own bar reads the same

#### Scenario: Solo, hurt
- **GIVEN** one offline player with 60 health and 20 energy asleep by a fire
- **WHEN** the night goes by
- **THEN** two bars stand side by side over their closed eyes, both rising; whoever lay down whole sees only their energy

#### Scenario: The lines are seen in a real run
- **GIVEN** one offline player on the first island, under the hut at night, in the game's shell
- **WHEN** they lie down to sleep
- **THEN** the cover closes, and over it, on the same screen, they read the hour, "Durmiendo…", their energy and "Cualquier tecla o botón pa' levantarte"; when they get up the lines go and the cover clears

### Requirement: Rest button and hint
The input map SHALL have a `rest` action (R on the keyboard, the right stick's button on a gamepad), listed on the Controles card as "Descansar, dormir" with its current bindings. While this peer's own player is on their feet and a rest would be accepted where they stand (by the rules a peer can read: the hour, the ground, the shade, a lit fire or a roof), the screen shows the standing hint "[R] Echar una siesta", "[R] Esperar la noche" or "[R] Acostarte a dormir" (the siesta and the sleep followed by what they give and take now, "(Energía +60)", when there is any: survival-meters "What a night's sleep pays is said"; the wait, for whoever would have more energy by nightfall, by "(y coges fuerza)") with the button's label for the device in use; within `wait_hint_tiles` (6) of what they leave on (the raft, or another way off that is ready: "The goal follows another way off") while it waits for the dark, a player in the sun reads "Pa' esperar la noche, [R] bajo techo" (a palm's shadow is no shade by the rules); at siesta time one with less than 25 energy who stands in the sun reads "Pa' una siesta, [R] bajo techo" ("Where the island has its shade" says what both read on an island with no roof); a player awake at night with nowhere to sleep reads "Fogatica y [R] al lado: descansas y la noche vuela" once a night, for `night_tip_s` (10) after `night_tip_after_s` (8) of it, while at least `night_tip_left_s` (90) of night is left, there is nothing ready to leave on (no raft built and no other way off ready), no threat is known and no friend is out on a crossing; with more than one living player on the island it reads "Fogatica y [R] to's: la noche vuela" ("Small fire, everyone [R]: the night flies by"), since the night flies only when all of them lie down; otherwise no hint. A line too wide for the room beside the meters window goes under it. A solo player sees the same hint.

#### Scenario: The hint follows the place
- **GIVEN** one offline player at 12:40 with energy 40
- **WHEN** they stand in shade, then in the sun, then at night by a lit fire, then the fire goes out
- **THEN** the hint reads "[R] Echar una siesta (Energía +28)", nothing, "[R] Acostarte a dormir (Energía +60)", nothing

#### Scenario: Solo, told how the night goes by
- **GIVEN** one offline player on their feet at nightfall, with no fire or roof near and the raft not built
- **WHEN** 9 s pass, then 10 more
- **THEN** the strip reads "Fogatica y [R] al lado: descansas y la noche vuela", then nothing for the rest of that night

#### Scenario: Two friends, told how the night goes by
- **GIVEN** a host and a client on their feet at nightfall, with no fire or roof near and the raft not built
- **WHEN** 9 s pass
- **THEN** both read "Fogatica y [R] to's: la noche vuela"; with the friend out at sea instead, the one ashore reads nothing

#### Scenario: Solo, the skiff is ready and no raft is built
- **GIVEN** one offline player on their feet at nightfall, with no fire or roof near, no raft and the skiff mended
- **WHEN** 9 s pass
- **THEN** no night tip shows

#### Scenario: Solo, worn out at noon
- **GIVEN** one offline player with 20 energy in the sun at siesta time
- **WHEN** they stand there
- **THEN** the hint reads "Pa' una siesta, [R] bajo techo"; with 40 energy there is none

#### Scenario: Solo, worn out at noon on the last bar
- **GIVEN** one offline player with 20 energy in the sun at siesta time, on an island with not one cell of shade
- **WHEN** they stand there
- **THEN** no hint sends them to a roof

### Requirement: Ánima keys
While the local player is dead, or waits alive on the next shore, and watches a living teammate in co-op, the HUD SHALL show one hint line above the watching line naming three keys (interact: Señalar, use: Avisar, give: Arrimar) for the device in use, each drawn as a key cap, and pressing one SHALL ask the host to do it at the spot the player looks at: the mouse's place in the world on a keyboard, the walk stick's lean from the watched teammate on a gamepad, kept within reach of that teammate. The local player sees a faint cursor at that spot; nobody else does. For one who waits alive the line SHALL begin with "Desde allá:" and not name an ánima, with no line about coming back and no crab; one the coast guard rowed away has no such keys. The hint line, and the line over it that says whether they come back, SHALL stand together in one window as wide as the longer of them, apart from the watching line, inside the screen in both languages, and marks of the world keep off it. Solo: the HUD has no ánima keys, hint or cursor.

#### Scenario: Dead and watching
- **GIVEN** a co-op player whose body died and who watches a teammate
- **WHEN** they press interact
- **THEN** one ask to point is sent, at a spot within reach of the watched teammate

#### Scenario: Alive, or solo
- **GIVEN** a co-op player alive on the island, or a solo player
- **WHEN** they press interact
- **THEN** no ask is sent and no hint line shows

#### Scenario: Read over the surf
- **GIVEN** a dead co-op player who watches a friend on a beach, in Spanish or in English
- **WHEN** the two lines show
- **THEN** both stand in one window that does not touch the watching line, and each key is a key cap

#### Scenario: Waiting on the next shore
- **GIVEN** a co-op player alive on the next shore who watches the friend still on the island
- **WHEN** the HUD draws
- **THEN** one line reads "Desde allá:" with the three keys, and the attack key turns them into nothing

### Requirement: Ánima marks
Every peer SHALL draw what the host says an ánima did, in the world, faint and brief: a pale ring where they pointed, pale streaks blowing across the spot of a warning from the threat's side with a quiet cue, and a small puff where a nudged item came to rest. Each has a dark edge, so that it shows on sand. Each fades and is gone within the mark's time (data). The marks are drawing only.

#### Scenario: A mark fades
- **GIVEN** a mark just shown
- **WHEN** half its time passes, then the rest
- **THEN** it is fainter, then gone

### Requirement: Apuntes
While this peer's own player is in play, on their feet, and either standing still or moving crouched or crawling, a creature within sight (9 tiles; 18 for the patrol boat) that is not on to anyone SHALL count as watched: its synced brain state is none of its note's aware or away states, a kind that stirs is calm, and for the patrol boat and its soldiers the player's own open eye is shut. Notes are taken of an animal in peace only: none while its warning runs (`windup` above 0), while it bites, holds somebody, goes back into hiding or flees, of a reef shark while this player is out at sea, where it only comes for the vessel or for whoever swims, and none while this player is held or for 3 s after they lost 3 health or more at once or swung at something. A scrap of the libreta SHALL stand over a watched creature with a pencil that writes a line across it as the seconds pass, under any speech bubble, so it is not taken for the creature's health, and clear above the creature's own head, however tall it is; it SHALL never lie over the head of the player who writes, but beside it, on the side the creature is on. After 10 unbroken seconds of watching a kind, its handwritten entry (one per creature kind, Spanish and English) SHALL be written in this peer's libreta as one more line, shown as any line is, once per kind a run; a frame in which the kind is not watched starts its count again. Notes last the run and are never sent to another peer. A note SHALL be "in use" when written while fewer than 3 are; the libreta page SHALL list every note under the lines with what it gives and a mark while in use. What a note says and what it marks SHALL be the creature's own states: the border guard is marked while he walks straight to a point and while he searches it, never on his round; the night crab is marked while it is about to pinch someone and while it chases, never while it only goes for food on the ground. A mark that would lie on the drawn figure of a player SHALL be drawn under it, so that none covers a player's body or face; any other is drawn over what stands there, a palm too. A press on the page SHALL put it in use or take it out, a fourth taking the place of the one longest in use. With exactly one player, offline, all of this is the same.

#### Scenario: Solo, ten seconds of watching a crab
- **GIVEN** exactly one offline player standing still 3 tiles from a crab that wanders
- **WHEN** 10 s pass
- **THEN** the libreta holds the crab's entry ("El cangrejo de noche va pa' la comida que dejaste tirá…"), the note is in use, and further watching writes nothing more

#### Scenario: A break starts the count again
- **GIVEN** a player who has watched a crab for 6 s
- **WHEN** they walk upright for a moment, then stand still again for 6 s
- **THEN** nothing is written yet; 4 s later it is

#### Scenario: The patrol with the eye open
- **GIVEN** a player standing still 3 tiles from a border guard, with their open eye showing
- **WHEN** 10 s pass
- **THEN** nothing is written; with the eye shut for 10 s the guard's entry is

#### Scenario: The page chooses which three
- **GIVEN** a player with four notes, the first three in use
- **WHEN** they press the fourth on the libreta page
- **THEN** it is in use and the first is not, and the heading reads "Apuntes · 3 de 3 en uso"

#### Scenario: Solo, the guard walks to the fire
- **GIVEN** one offline player with the guard's note in use, and a guard who has lost them 10 tiles off
- **WHEN** he walks to that place, searches it and goes back to his round
- **THEN** he is marked from his first step to the end of the search, and not after

#### Scenario: Solo, the crab and the bag
- **GIVEN** one offline player at night with raw fish in the bag, 6 tiles from a crab
- **WHEN** they stay there, then lay food on the ground, then stand beside the crab
- **THEN** the crab wanders, then goes for the food, and is marked only once it raises its claws at them

#### Scenario: Solo, in the boa's coils
- **GIVEN** one offline player who has no note on the boa, beside one that rises, holds them, lets go and goes back under
- **WHEN** they stand still all that time and 3 s more
- **THEN** no scrap is drawn and nothing is counted, and after that, with the boa hidden again, the scrap comes and the count starts from nothing

#### Scenario: Solo, struck by a ray
- **GIVEN** one offline player who takes notes on a stingray that lies still
- **WHEN** they step on it and are hurt
- **THEN** the scrap goes on that frame, does not come back for 3 s, and the count starts again

#### Scenario: Solo, on top of the animal
- **GIVEN** one offline player who stands still on the hole of a morena that sleeps
- **WHEN** the scrap is drawn
- **THEN** it stands beside their head and covers no pixel of it

#### Scenario: Solo, a noted ray at your feet
- **GIVEN** one offline player with the ray's note in use who stands just north of one
- **WHEN** its mark is drawn
- **THEN** their figure is drawn over the mark

#### Scenario: Solo, a shark comes for the raft
- **GIVEN** exactly one offline player on a crossing, still, whose shark has shown no fin yet, comes, strikes and goes round
- **WHEN** ten seconds of it go by
- **THEN** no scrap of the libreta stands over it or over the water it is under, and no line is written

#### Scenario: Solo, a guard comes up
- **GIVEN** exactly one offline player who stands still near a guard whose note is not written yet
- **WHEN** the scrap is drawn
- **THEN** it is over his cap with air between them, and covers neither the cap nor the face

### Requirement: A background opened by landing
A background whose data sets `needs_win` SHALL be offered only on an install whose profile holds a landed run. The profile (`perfil.cfg`, beside the settings file) SHALL keep `won` from the first run that ends with the party on land, for good. Until then the oficio window SHALL list such a background after the others as "<name>  (cerrado)", show one line saying how it opens in place of its description, skill, recipes and manía, and a press on it SHALL pick nothing and leave the window open. Once `won` is kept it is listed (still last) and picked like any other. The host does not check it. Exactly one player, offline, unlocks it by landing alone. Tests use a scratch profile and remove it.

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
A background whose data names a `voice_dialogue_id` SHALL speak from that dialogue in place of the common lines: its meter lines from the state named like the meter step ("thirst_25"), by the same timing and picking rules, and its quick-chat phrases from the state `quick_chat` in wheel order. A step or slot that dialogue lacks SHALL fall back to the common line. El Recomendado's dialogue SHALL hold the slogans that "Slogans for a whole run" counts for each meter step and one per quick-chat slot that says the same thing as the common phrase there, each in formal Spanish with an English translation, each invented (no real slogan, quote, person or brand), with no spoken contraction. Every other background keeps the common lines. With exactly one player, offline, he reads his slogans over his own head.

#### Scenario: Solo, his thirst speaks a slogan
- **GIVEN** exactly one offline player playing El Recomendado
- **WHEN** his thirst falls below 25
- **THEN** the bubble over him is one of his `thirst_25` slogans, such as "¡La sed es un rezago del pasado que superaremos con disciplina!"

#### Scenario: His quick chat is a slogan
- **GIVEN** the same player
- **WHEN** he says quick-chat slot 2 ("¡Dame agua!" for anyone else)
- **THEN** the bubble reads "¡Se solicita agua por los canales correspondientes!"

#### Scenario: A Pescador keeps the common lines
- **GIVEN** one offline player playing a Pescador
- **WHEN** their thirst falls below 25
- **THEN** the bubble is one of the common handwritten lines

### Requirement: Promise mark
The HUD's Salud row SHALL show a promise without a new row, a word or a number: the part of the bar above the player's maximum Salud is drawn dark, and a small candle stands in it, lit while a promise is owed and out once it was kept. The mark follows the meters the HUD shows (the local player's, or the watched teammate's for a spectator) from synced state. The player who made the promise SHALL read one line on the notice row when it is made and one when it is kept, in the game's language. Solo and co-op show the same mark.

#### Scenario: The mark appears and goes out
- **GIVEN** one offline player with no promise
- **WHEN** they make the promise, and later it is kept
- **THEN** first the bar's last fifth is dark with a lit candle in it; after it is kept the candle is out and the dark part stays

#### Scenario: A client sees their own mark
- **GIVEN** a client whose player made a promise on the host
- **WHEN** the state arrives
- **THEN** the client's Salud row shows the dark part and the lit candle

### Requirement: Tide mark
While the local player is on an island, the HUD SHALL show a tide mark in the gap left of the clock window, touching neither it nor the meters window: a small window with a painted post on the shore and the water at its foot at low tide and up it at high tide; an arrow for the way the tide turns next (up at low tide, down at high tide); and three pips that go out as the turn comes, one left in the last third. On an island the last tide takes, the water SHALL stand higher on the post at each step, with no sand left at the last. Inside the tide's warning time the arrow and pips are orange. The mark reads this peer's tide and changes nothing; with no tide, and for a player at sea, it is hidden. It is the same for 1 player offline.

#### Scenario: The mark through a tide, solo
- **GIVEN** 1 player, offline, on the sandbar just after a turn to high
- **WHEN** the HUD refreshes, and again 2 s before the next flood at low tide
- **THEN** the mark first shows high water with three pips and no warning, then low water with one pip and the warning colour

#### Scenario: Clear of the windows
- **GIVEN** the mark shown
- **WHEN** its rectangle is compared with the clock window's and the meters window's edge at 136 px
- **THEN** it overlaps neither

#### Scenario: No tide, no mark
- **GIVEN** a session with no tide keeper
- **WHEN** the HUD refreshes
- **THEN** the mark is hidden

#### Scenario: Solo at sea
- **GIVEN** 1 player, offline, who has left the island on a raft
- **WHEN** the HUD refreshes
- **THEN** the mark is hidden

### Requirement: Spoken water know-how
A player SHALL say, in the meter lines' bubble, how to make water when they hold what it takes: thirsty (under 50) with a nailon and a plastic jug, no still standing on the island and one possible where they stand and now: ground the still's recipe takes, no tide that is covering the island, and sun for one (ashore and out of the water, by day, with no rain, fog or norte's grey sky, and no squall, hurricane or fog announced: what a still counts, its shade aside); thirsty within 3 tiles of a lit fire (the raft's stove aside) with a plastic jug and the pot (in the bag or standing on that fire); and in the squall's warning, ashore and out of the water, on ground that takes one, with a packed catcher (a tarp alone makes no catcher off the bench). All three SHALL wait while the player is off the island: none can be made at sea. A tip whose time has not come waits: it is not counted as said. Each is said once per island (the rain line once per warning), the still's in a run no more often than it has ways, and only when the player is free to speak, like the meter lines; a peer that does not know a teammate's bag does not say it for them.

#### Scenario: Solo, thirsty with the still's parts
- **GIVEN** a solo run, offline, with exactly 1 player on a reef carrying a nailon and a plastic jug, and no still on the island
- **WHEN** their thirst falls under 50
- **THEN** a still line shows over them once, and falling under 50 again on the same island says nothing more

#### Scenario: Solo, thirsty at sea
- **GIVEN** a solo player at sea on a raft carrying a nailon and a plastic jug
- **WHEN** their thirst falls under 50, and later they land still thirsty
- **THEN** no still line shows at sea, and it shows once on land

#### Scenario: Solo, on the steel of the buoy
- **GIVEN** exactly 1 player, offline, thirsty with a nailon and a plastic jug, on a deck where no still can be set up
- **WHEN** they step from the deck onto sand
- **THEN** no still line shows on the deck, and it shows on the sand

#### Scenario: Solo, thirsty in a squall
- **GIVEN** exactly 1 player, offline, on a reef with a nailon and a plastic jug, in the rain
- **WHEN** their thirst falls under 50, and later the sky clears
- **THEN** no still line shows while it rains, and it shows once it has stopped

#### Scenario: A still already up says nothing
- **GIVEN** the same player with a still standing on the island
- **WHEN** their thirst falls under 50
- **THEN** no still line shows

#### Scenario: The squall's warning with a kit
- **GIVEN** a solo player carrying a packed rain catcher
- **WHEN** the squall's warning starts
- **THEN** a rain line shows over them once

#### Scenario: Solo, thirsty at night
- **GIVEN** a solo run, offline, with exactly 1 player on a reef at night, thirsty, carrying a nailon and a plastic jug
- **WHEN** the night passes and the sun comes up on them still thirsty
- **THEN** no still line shows at night, and one shows in the morning

#### Scenario: Solo, not in the rain, in the water or at sea
- **GIVEN** the same player by day in a squall, in fog, under the norte's grey sky, swimming, or aboard the raft
- **WHEN** their thirst is under 50
- **THEN** no still line shows; in the water or aboard the raft a squall's warning with a packed catcher shows no rain line either

#### Scenario: Solo on the buoy
- **GIVEN** exactly 1 offline player on the steel buoy, thirsty, with a plastic sheet and a jug, by day
- **WHEN** any time passes
- **THEN** they never say how to set up a still

#### Scenario: Solo, bad weather on its way
- **GIVEN** the same player on sand, with a squall, a hurricane or a bank of fog announced
- **WHEN** it is called off
- **THEN** the still line shows then, and not before; a hurricane's warning with a packed catcher shows no rain line

### Requirement: The map page
The run menu's "Mapa" SHALL open a paper page inside the 640×360 view with the island this peer's player stands on, north up: seen cells in full ink, cells only the charts showed lighter, nothing where the map knows nothing; the landmarks it knows; this player in red and the other living players on the island in the colour of their clothes ("The map is a chart"); a line with the island's name and how it was drawn, or "En el mar" at sea; a legend. Solo: one offline player sees the same page, the run frozen under it.

#### Scenario: A solo player opens the map
- **GIVEN** a solo run, offline, with exactly 1 player who has just landed on the reef
- **WHEN** the player opens the run menu and picks "Mapa"
- **THEN** a paper page shows the cells round the landing in ink and the rest blank, a red mark where the player stands, a line with the reef's name and "Lo que has visto", and the run stays frozen

### Requirement: The map page reads and changes nothing
The map page SHALL be read-only and local: it reads what this peer holds, sends nothing, changes nothing of the run, and follows the run while open (a co-op run goes on under the menu). Esc, the gamepad back button and "Volver" close it: opened from the menu, it returns to the menu with "Mapa" focused; opened from play by its own action, it returns to play. Solo: the same with one offline player.

#### Scenario: Back to the menu
- **GIVEN** a solo run with the map opened from the menu
- **WHEN** the player presses Esc
- **THEN** the page closes and the menu shows with "Mapa" focused

#### Scenario: Back to play
- **GIVEN** a solo run, offline, with exactly 1 player and the map opened with Back on a gamepad
- **WHEN** the player presses B
- **THEN** the map and the menu are gone, the run goes on and the player does not crouch

### Requirement: The map key
The map action (M; a gamepad's Back button) SHALL open the run menu straight on the map page, from play or from any view of the menu; with the map page open it SHALL close the menu and let the run go on. Solo: the same, freezing the run while the map shows.

#### Scenario: M opens and closes the map
- **GIVEN** a solo run, offline, with exactly 1 player and no menu open
- **WHEN** the player presses M, then M again
- **THEN** the first press shows the menu on the map page with the run frozen, and the second closes it and the run goes on

#### Scenario: On a gamepad
- **GIVEN** a solo run, offline, with exactly 1 player and no menu open
- **WHEN** the player presses Back, then Back again
- **THEN** the map shows and goes, as with M

### Requirement: What the map remembers
Each peer SHALL keep its own map of the island its own player stands on, from the island every peer builds from its seed and that player's position: four times a second, the cells within 10 tiles of the player by day, 6 at dawn and dusk and 3 at night are marked seen, for the rest of the stay. A new island starts a blank map. Nothing is sent, nothing of the run changes, and each player's map is their own. Solo: the one player's map, offline.

#### Scenario: Walking fills it in
- **GIVEN** one offline player on a reef by day, with a blank map
- **WHEN** they walk 20 tiles along the beach
- **THEN** every cell within 10 tiles of the path is seen and a cell 15 tiles inland of the path is not

#### Scenario: The night shows less
- **GIVEN** one offline player standing still at night on a blank map
- **WHEN** the map looks
- **THEN** cells within 3 tiles are seen and a cell 4 tiles away is not

#### Scenario: A new island, a new map
- **GIVEN** a player whose map of island 2 is half seen
- **WHEN** the party lands on island 3
- **THEN** the map is of island 3 and only the cells round the landing are seen

#### Scenario: Each peer its own map
- **GIVEN** a host and a client on the same island, standing far apart
- **WHEN** both maps look
- **THEN** the host's map has the cells round the host and the client's map the cells round the client, and no message carried either

### Requirement: The charts chart the island
While this peer's player carries an item that reveals layouts (the charts), every cell of the island they stand on SHALL be known to their map as charted, drawn lighter than a seen cell, and the page's line says "Con las cartas: la isla entera". What was charted stays for the stay when the charts leave the bag. Solo: one offline player with the charts sees the whole island.

#### Scenario: The charts in the bag
- **GIVEN** one offline player who lands on a reef carrying the charts
- **WHEN** the map looks
- **THEN** every cell of the reef is known, the cells away from the player are charted, and the landmarks of the whole reef are on the page

### Requirement: What the map marks
The map SHALL show only the island's terrain and these landmarks, each where the map knows its cell: the raft's site, the bench, shelters and huts, fresh water to drink, tide pools, palms and signs. It never shows a pick-up (so no secret item and no unknown plant's place), a hiding spot, the start of a route or a creature. Solo: the same.

#### Scenario: Only what is known is marked
- **GIVEN** one offline player who has seen the reef's beach round the landing and not its far end
- **WHEN** the map lists its landmarks
- **THEN** the palms and the raft's site near the landing are listed, the palms of the far end are not, and no pick-up, hiding spot or route start is listed

### Requirement: Nothing secret on the map
On a secret island (the hidden cay) the charts SHALL chart nothing: its map fills in only where the player walks. The secret pieces (the broken compass, the map with no north) reveal no layout: carrying them charts nothing. Solo: the same.

#### Scenario: The hidden cay is never charted
- **GIVEN** one offline player carrying the charts on the hidden cay
- **WHEN** the map looks
- **THEN** only the cells round the player are known

#### Scenario: The secret map is no chart
- **GIVEN** one offline player carrying the map with no north and no charts
- **WHEN** the map looks on a reef
- **THEN** only the cells round the player are known

### Requirement: Telling the last tide
On an island that floods (weather-daynight "The last tide") this peer's own player SHALL say on landing that the tide is rising and that it is time to get off the island, and at each step the step's line, once (the notice row when they cannot speak). At the last step a player whose raft the water floated off with them aboard SHALL say a line for it instead, on the bank and on the buoy: they are aboard and it is time to row, with no choice between the raft and the water. A step under a screen or in the dark breaks its wave then and is told after it, as the tide then stands. The weather window counts the time the ground has left, with the step's hint, or with "Marea" alone where the hint and the time would reach under the teammates' window; the tide mark lights a pip per step to come. A step that comes when this peer's player has already left the island (for one who died, when the friend they watch has: "The clocks of the shore on show") is told to nobody: no line and no wave; the last step, which floats a loose raft off with them, is told. The norte says nothing there. The same with exactly 1 player, offline.

#### Scenario: Solo hears the tide rise
- **GIVEN** a solo player on a final bar
- **WHEN** the first step floods ring 1
- **THEN** the player's bubble says the first step's line once, the weather window reads "Sube la marea 3:00" and the tide mark lights two pips

#### Scenario: Four on the bar
- **GIVEN** a host and three clients on a final bar, their windows of teammates on show
- **WHEN** the first step floods ring 1
- **THEN** each of them reads "Marea" with all the numbers of the time that is left, clear of the teammates' window

#### Scenario: The norte keeps quiet on the bar
- **GIVEN** a solo player on a final bar whose norte level rises to 1
- **WHEN** the HUD reads it
- **THEN** no norte line is said

#### Scenario: Solo knows from the landing
- **GIVEN** one offline player landing on the bar or on the buoy
- **WHEN** the picture clears
- **THEN** they say that the tide (or the swell) is rising and that it is time to get off the island, naming no raft (the goal row says what the raft needs, if anything), and the weather window reads "Marea" with the minutes and seconds left of the six

#### Scenario: A step behind the inventory
- **GIVEN** one offline player with the inventory open when a step comes
- **WHEN** they close it
- **THEN** the splash was heard as the step came, and they say its line now, once

#### Scenario: Solo already at sea
- **GIVEN** a solo player who left the bar on the raft after its first step
- **WHEN** the second step takes more of the sand
- **THEN** the player says nothing about it

#### Scenario: Solo, the raft floats off with them
- **GIVEN** a solo player on a final bar whose raft is not yet launched
- **WHEN** the last step takes the sand and the raft floats off with them aboard
- **THEN** they say that the bank is closed and they are aboard, and to row, and not that it is the raft or the water

### Requirement: Telling the hurricane
On the storm key each peer's HUD SHALL tell the hurricane from the synced weather: while it is warned the weather window reads "Ciclón" with the time left before it comes in (minutes and seconds), and while it blows "Ciclón" with a boss bar of the time it has left; this peer's own player says a line in a bubble only this peer sees when the hurricane is warned (on landing), when it comes in and when it passes (or, with no standing player of its own, the notice row shows the line's short hint). A player who joins or comes back while it is still on its way SHALL say the warning too, for there is time to heed it; one who comes while it blows, or after, is not told what already came. As it comes in, the bar SHALL wait while it would cover something the storm is seen to take (art-pass "The hurricane is seen to take what it takes"), and that line, whose bubble goes wherever there is room, while any of that is in this peer's picture: at most the two seconds that it can last. What this peer's own player was saying as the storm comes in, unless it warns, SHALL fade at once, so the wreck is seen and the storm's line waits for no joke; what they still had to say of it, the lines that waited behind it, and any thought that comes meanwhile SHALL come after the storm's line, and nobody on this peer's screen says a word about a meter until that line is said. A line that warns (an animal that can hurt, a wound, a sunstroke, a meter that is killing them) stays its time, and so does what warns behind it; the storm's line comes after that, and a thought that waited there comes after the storm's line like any other. On a peer whose own count gets there first, both SHALL also wait for the host's word that the storm is in, 2 s at most. What a player says who has never seen a hurricane (its line in the album) SHALL come after that line and never over it. A refused launch shows the line that nothing leaves until the hurricane passes. Drawing only: nothing is sent for it. With exactly 1 player, offline, the lone player's HUD tells the same.

#### Scenario: Solo reads the countdown
- **GIVEN** one offline player 30 s after landing on the storm key
- **WHEN** the HUD is drawn
- **THEN** the weather window reads "Ciclón 2:00" and the player said the warning line once

#### Scenario: The storm's bar
- **GIVEN** one offline player 60 s into the hurricane
- **WHEN** the HUD is drawn
- **THEN** a boss bar named "El ciclón" stands three quarters full

#### Scenario: Joining before it comes
- **GIVEN** a host on the storm key with the hurricane warned
- **WHEN** a client's HUD comes up there before it breaks
- **THEN** the client's player says the warning line once, and with the hurricane already blowing it is not said

#### Scenario: Solo, the raft is under the bar's place
- **GIVEN** one offline player whose raft lies where the storm's bar opens
- **WHEN** the hurricane takes it
- **THEN** the bar comes once the raft's pieces are gone, and not before

#### Scenario: Solo, the raft at their feet
- **GIVEN** one offline player who stands north of their untied raft and has never seen a hurricane
- **WHEN** it comes in
- **THEN** no bubble opens while the raft is going, then they say what to do about the storm, and the line for the first sight of it after that

#### Scenario: A guest ahead of the host
- **GIVEN** a client beside the party's untied raft whose own count reaches the storm half a second before the host's word
- **WHEN** the hurricane comes in
- **THEN** on the client's screen the bar opens once and the line is said once, both after the raft has gone

#### Scenario: Solo, thirsty as the storm comes in
- **GIVEN** one offline player who begins to say that they are thirsty, beside their untied raft
- **WHEN** the hurricane comes in a second later
- **THEN** their words are gone within 0.25 s, the raft is seen to go, and the storm's line is said as soon as it has gone

#### Scenario: Solo, a danger was being told
- **GIVEN** one offline player who is saying that they bleed
- **WHEN** the hurricane comes in
- **THEN** that line stays until it can be read, and the storm's comes after it

#### Scenario: Solo, a thought behind a danger
- **GIVEN** one offline player whose thought about the rain was cut short by a wound and waits behind the wound's line, beside their untied raft
- **WHEN** the hurricane comes in
- **THEN** they read the wound's line, see the raft go with no thought over it, read the storm's line, and then the thought

#### Scenario: A guest's joke
- **GIVEN** a guest whose player says on the guest's screen that it is hot, beside the party's untied raft
- **WHEN** the host's storm comes in
- **THEN** on the guest's screen those words fade and the storm's line follows the raft's loss

### Requirement: The hurricane in the album and the libreta
The hurricane (`el_ciclon`) SHALL be a kind of the album and of the apuntes like every creature, though it has no body to stand within sight: this peer's player sees it the first time ever it blows on the island they stand on (the album keeps it and the player says its sight line once, as for any kind), and watches it, for the apuntes table's seconds unbroken, standing still or crouched on a sheltered cell (a roofed cell or a pit not under water) while it blows; its entry is then written in the libreta. A warning is not the hurricane, and out in the open it is not watched. Local only, as the album and the apuntes are: nothing is sent. With exactly 1 player, offline, the lone player sees it and writes it the same way.

#### Scenario: Solo sees it blow and writes it from the roof
- **GIVEN** one offline player on the storm key who has never seen the hurricane
- **WHEN** the hurricane is warned, then comes in, and the player stands in the open for 12 s, then still under the family's roof for 10 s
- **THEN** the album keeps it only once it blows, the sight line is said once, nothing is written from the open and its libreta entry is written from the roof

### Requirement: Telling a chain variant
When this peer's island is a chain variant with a landing line, or a standard island whose chain or shape has one (the shipwreck reef, the lighthouse, the storm cay, each shape of the reef), this peer's own player SHALL say it once in a bubble only this peer sees (the notice row, when that player cannot speak). Any other island says nothing, and a variant never says the standard's. A joiner hears it on joining. The map page names a variant by its name. Nothing is sent. The same with exactly 1 player, offline.

#### Scenario: Solo lands in the dark
- **GIVEN** a 1-player run, offline, landing on island 4 `lighthouse_caridad`, variant `apagado`
- **WHEN** the island has loaded and the HUD steps
- **THEN** the player says "La casa del farero, allá pa'l este, 'tá a oscuras... Ahí no queda nadie." once, with the way it lies on that island, and the map page names the island "El faro a oscuras"

#### Scenario: The standard lighthouse says nothing
- **GIVEN** a 1-player run, offline, landing on island 4 `lighthouse_caridad`, the standard variant
- **WHEN** the island has loaded and the HUD steps
- **THEN** no variant line is said: they say the chain's own once, "Allá pa'l este 'tá la casa del farero, y hay alguien viviendo ahí.", with the way it lies on that island

#### Scenario: Nobody standing to say it
- **GIVEN** a peer whose own player cannot speak (dead, downed or lying at 0 health) when its island turns out to be the dark lighthouse
- **WHEN** the HUD steps
- **THEN** the notice row shows the line and no bubble is drawn

#### Scenario: Solo lands on the shipwreck reef
- **GIVEN** a 1-player run, offline, landing on the standard `wreck_freighter`, with the freighter out of the picture to the east
- **WHEN** the island has loaded and the HUD steps
- **THEN** the player says "El carguero 'tá pa'l este, trepao en el arrecife. Ahí adentro algo bueno tiene que quedar." once

#### Scenario: Solo lands on two reefs
- **GIVEN** a 1-player run, offline, whose islands 3 and 5 are plain reefs, a horseshoe and a hook
- **WHEN** each has loaded and the HUD steps
- **THEN** the player says each shape's own line once, with the way its empty raft lies, and the map page names them "El arrecife de la herradura" and "El arrecife del anzuelo"

### Requirement: The broken well's prompt
At a broken well the interact prompt SHALL say what it needs: with a rope in the player's inventory "Amarrar soga nueva al cubo" ("Tie a new rope to the bucket") with the hold's ring, and without one "Falta una soga pa'l pozo" ("Needs a rope for the well"), on which a press does nothing. Once the well is fixed the prompt is the lighthouse well's own. With exactly 1 player, offline, the lone player reads the same.

#### Scenario: Solo reads what the well needs
- **GIVEN** a 1-player run, offline, at the broken well of the dark lighthouse with no rope
- **WHEN** the prompt is drawn, then the player picks up a rope and it is drawn again
- **THEN** it reads "Falta una soga pa'l pozo" first and "Amarrar soga nueva al cubo" with the hold's ring after

#### Scenario: Fixed, it draws
- **GIVEN** the dark lighthouse's well fixed
- **WHEN** a player stands at it with the bucket up
- **THEN** the prompt is the lighthouse well's draw

### Requirement: The route's forks
The libreta page's route SHALL mark every fork this peer's player knows. Under a fork stop's miles it lists the short name of every island that stop offers this run (its content file's short name, or its name when it has none), one a line, in the order the stop deals them. The island the party stood on at a stop passed or stands on now, and the heading of the next stop (the stop's first offer while nobody has turned it), are in ink with a tick before their name; every other island listed is faded, with a dot before it. This peer knows the fork of every stop passed and of the next stop (each is told on landing), and every stop that the top of a lookout showed this peer's player while they stood on the lookout's island (the lighthouse's top shows every stop left); its libreta keeps what a lookout showed for the rest of the run. A stop that is not a fork shows its miles alone. The marks fit the route's column in both languages. Local and read-only: nothing is sent and the run does not change. With exactly 1 player, offline, the page is the same.

#### Scenario: Solo reads the next fork
- **GIVEN** one offline player on island 3 of a run whose island 4 offers two islands
- **WHEN** they open the libreta
- **THEN** under stop 4's miles both islands are listed by their short names, the heading in ink and the other faded, and stop 5 shows its miles alone

#### Scenario: Solo climbs the lighthouse
- **GIVEN** one offline player on the lighthouse key at island 4
- **WHEN** they climb its lookout, cross to island 5 and open the libreta
- **THEN** stop 5's fork was marked from the climb on, and on island 5 stop 4 lists the lighthouse in ink and the island not taken faded

#### Scenario: A turned heading
- **GIVEN** a libreta page open on an island with a fork ahead
- **WHEN** a player turns the heading to the other island
- **THEN** the ink moves to the new heading

#### Scenario: Only the players on the island see from the top
- **GIVEN** a host and two clients, one client's player away from the lighthouse key
- **WHEN** the host's player climbs the lookout
- **THEN** the host's and the other client's libretas mark every fork left, and the away client's does not

### Requirement: A hidden creature is seen once it shows
A creature that hides (the scorpion under its stone) SHALL count as seen by the album only once it has shown itself within the album's sight of this peer's player: while it is hidden it is a stone, and the album neither keeps it nor says its line. Once it comes out (it stung someone, or a blow brought it out) within sight, the album keeps it and says its sight line over this peer's player, as for any first sighting. The libreta's note on it counts the watch only while it is out (its note's away state is the hidden one), so its entry is written after 10 unbroken seconds of watching it out, as for any creature (its 15 s out leave room for that). Each peer judges this for its own player from the creature's synced state. With exactly 1 player, offline, the same holds.

#### Scenario: Solo, a stone is not a scorpion yet
- **GIVEN** exactly one offline player who has never seen a scorpion, standing 3 tiles from a hidden one for 20 s
- **WHEN** the album and the libreta look round
- **THEN** the album has not kept the scorpion, no line is said, and the libreta has no scorpion entry

#### Scenario: Solo, it comes out
- **GIVEN** the same player
- **WHEN** they punch the stone and it comes out
- **THEN** the album keeps the scorpion and its sight line is said once
- **WHEN** they stand still 3 tiles from it for 10 s while it is out
- **THEN** the libreta holds the scorpion's entry

### Requirement: The iguana in the album and the libreta
The iguana SHALL have an album sight line said the first time a player ever sees one (the bestiary's note that it has seen more rafts than you have), a codex description and a codex hint that names the counter (from behind, at noon; never cornered against the water), in Spanish and English. It has a libreta note written after 10 s of watching it unseen, which does not count while it flees, cowers or is at bay. The note's perk marks an iguana on the watcher's screen while it basks. With exactly 1 player, offline, the same holds.

#### Scenario: Solo, the note marks the noon
- **GIVEN** exactly one offline player who has watched an iguana unseen for 10 s, so its note is in use
- **WHEN** an iguana basks at noon within their sight
- **THEN** a mark shows over it, and none shows while it rests outside noon

### Requirement: Telling the half-built hotel
On a storm key that drew the hotel, this peer's own player SHALL say once, as any chain variant's landing line is told, "¡Un hotel a medio hacer, allá pa'l sur! Si aguantó tanto ciclón, aguanta otro conmigo adentro." (English: "A half-built hotel, off to the south! If it's stood this many hurricanes, it'll stand one more with me inside."), with the way it lies on that island. The map page names the island "El hotel a medio hacer". A standard storm key says no variant line.

#### Scenario: Solo lands at the hotel
- **GIVEN** a 1-player run, offline, landing on island 5 `storm_family`, variant `hotel`
- **WHEN** the island has loaded and the HUD steps
- **THEN** the player says the hotel's line once, with the way it lies from the landing, and the map page names the island "El hotel a medio hacer"

### Requirement: The pool's prompt
At the hotel's pool the interact prompt SHALL read "Sacar agua de la piscina" ("Draw water from the pool") with the hold's ring; a press with no room in the bag takes nothing. With exactly 1 player, offline, the lone player reads the same.

#### Scenario: Solo reads the pool
- **GIVEN** a 1-player run, offline, standing at the hotel's pool
- **WHEN** the prompt is drawn
- **THEN** it reads "Sacar agua de la piscina" in Spanish and "Draw water from the pool" in English

### Requirement: The feral dog in the album and the libreta
The feral dog SHALL have, in Spanish and English, an album sight line said the first time a player ever sees one, a codex description and a codex hint naming its counters (fire, water or the raft at night, meat in hand, the crouching dog, two kills, a Músico's song). Its libreta note is written after 10 s of watching it unseen, which does not count while it growls, circles, crouches, darts or backs off. The same holds for one offline player.

#### Scenario: Solo, the note's mark
- **GIVEN** one offline player whose feral dog note is in use, hunted at night by three feral dogs within their sight
- **WHEN** a dog crouches to spring
- **THEN** a mark shows over that dog while it crouches, and over no dog that circles

### Requirement: Telling the fishing village
On a coast cay that drew the village, this peer's own player SHALL say "Pa'l este hay un caserío. El que tenía bote ya se fue. El que no, hizo uno." ("There's a fishing village to the east. Whoever had a boat left. Whoever didn't, made one.") once, as any variant's landing line is told, and the map page names the island "El caserío" ("The fishing village") with the village's description. A standard coast cay says no variant line. With exactly 1 player, offline, the lone player says it.

#### Scenario: Solo lands in the village
- **GIVEN** a 1-player run, offline, landing on island 2 `coast_cay`, variant `caserio`
- **WHEN** the island has loaded and the HUD steps
- **THEN** the player says the village's line once, and the map page names the island "El caserío"

#### Scenario: The bunker says nothing new
- **GIVEN** a 1-player run, offline, landing on the standard coast cay
- **WHEN** the island has loaded and the HUD steps
- **THEN** no variant line is said and the map page names the island "El cayo de la costa"

#### Scenario: Solo with company
- **GIVEN** one offline player landing in the village with the other balseros camped by the landing
- **WHEN** the line is said
- **THEN** it does not say that nobody is there, and the houses lie the way it says

### Requirement: Telling the twin bars
On a run whose island 1 drew the twin bars, this peer's own player SHALL say "Dos bancos y un canal por el medio... Aquí alguien se va a mojar." ("Two sandbars and a channel down the middle... Somebody's getting wet here.") once, as any variant's line is told, and the map page names the island "Los bancos gemelos" ("The twin sandbars") with the twin bars' description. A run that starts on the crescent says no variant line. The sign on the ford's north bank reads "Por aquí se cruza seco cuando la marea 'tá baja. Si 'tá alta, arrastra los pies, que el canal 'tá lleno de rayas." ("You cross here dry when the tide's out. When it's in, shuffle your feet: the channel's full of stingrays."). With exactly 1 player, offline, the lone player says the line and reads the sign.

#### Scenario: Solo starts on the twin bars
- **GIVEN** a 1-player run, offline, whose island 1 `sandbar` drew the variant `gemelos`
- **WHEN** the island has loaded and the HUD steps
- **THEN** the player says the twin bars' line once, and the map page names the island "Los bancos gemelos"

#### Scenario: The crescent says nothing new
- **GIVEN** a 1-player run, offline, starting on the standard sandbar
- **WHEN** the island has loaded and the HUD steps
- **THEN** no variant line is said and the map page names the island "El banco de arena"

#### Scenario: Solo reads the ford's sign
- **GIVEN** a 1-player run, offline, on the twin bars, standing at the sign on the ford's north bank
- **WHEN** they press interact
- **THEN** the note shows the ford's words in full

### Requirement: Telling the buoy
On a final island that drew the buoy, the map page and the libreta SHALL name it "La boya" ("The buoy") with its own description, each player says the buoy's landing line once (on the notice row when they cannot speak), and the last tide's three steps are told with the buoy's lines and hints. The mast's sign reads like any sign. In English the lines are the English ones, which keep their Cuban words.

#### Scenario: Solo, the buoy's text
- **GIVEN** exactly one offline player landing on a pinned buoy in Spanish
- **WHEN** they open the map page, then read the mast
- **THEN** the page names "La boya" and the mast shows the painted channel, in Cuban speech

### Requirement: The bull shark in the album and the libreta
The bull shark SHALL have, in Spanish and English, an album sight line said the first time a player ever sees one, a codex description and a codex hint naming its counters (company within 5 tiles, the bank before the circle ends, any noise that reaches it). Its libreta note is written after 10 s of watching it unseen, which does not count while it circles or strikes; with the note in use, a mark shows over a bull shark while it circles. The same holds for one offline player.

#### Scenario: Solo, the line and the note
- **GIVEN** exactly one offline player who has never seen a bull shark, standing still on the river's bank 3 to 6 tiles from one that patrols
- **WHEN** they watch it for 10 s
- **THEN** the album says its line once and the libreta writes its note and puts it in use

#### Scenario: Solo, the note's mark
- **GIVEN** the same player with the bull shark's note in use, swimming alone in the river
- **WHEN** the bull shark comes and circles them
- **THEN** a mark shows over it while it circles, and none while it patrols or comes on

### Requirement: The lionfish and the hole in the album and the libreta
The lionfish SHALL have, in Spanish and English, an album sight line said the first time a player ever sees one, a codex description and a codex hint naming its counters (go round it, the spear from two tiles). Its libreta note is written after 10 s of watching it; with the note in use, a mark shows over every lionfish, set or bristling, as over the urchins. The hole's sign opens its note like every flavour sign. The same holds for one offline player.

#### Scenario: Solo, the line and the note
- **GIVEN** exactly one offline player who has never seen a lionfish, standing on the hole's rim 2 to 4 tiles from one
- **WHEN** they watch it for 10 s
- **THEN** the album says its line once and the libreta writes its note and puts it in use

#### Scenario: Solo, the note's mark
- **GIVEN** the same player with the lionfish's note in use
- **WHEN** they look at the hole's ring
- **THEN** a mark shows over each lionfish on it

#### Scenario: Solo, reading the sign
- **GIVEN** the same player beside the hole's sign
- **WHEN** they press interact on it
- **THEN** its two lines open on their screen, and nothing else changes

### Requirement: The set-piece panel
A press at a set piece's site (it has a thing's priority: within reach the nearest thing is offered, so a player on the site's cell gets the site and one on a pick-up or sign beside it gets that) SHALL open the set-piece panel on that player's HUD: the piece's name, its words, then one row per choice, each saying what it does in at most two rows, a row whose needs do not hold for that player now dimmed. The prompt names what a player would look at with the HUD's own words for the piece when it has them (the living-room raft: "adentro de la casa"), else the piece's name. Up and down move the highlight; interact asks the host for the highlighted choice and closes the panel; a dimmed row asked shows its refusal line and asks nothing; pause closes it and picks nothing. It also closes when the player is more than 3 tiles from the site, goes down or leaves, when a screen takes the HUD, or when the piece closes. Nothing in it changes the game. One player offline: the same, the ask a local call.

#### Scenario: Solo opens the living-room raft
- **GIVEN** one offline player who is no Mecánico, at the house's door with the piece open
- **WHEN** they press interact
- **THEN** the panel shows "La balsa en la sala", its words and three rows, the window's dimmed

#### Scenario: A dimmed row
- **GIVEN** that panel open
- **WHEN** the player highlights the window's row and presses interact
- **THEN** its refusal line shows, the panel stays open and nothing was asked

#### Scenario: Pause picks nothing
- **GIVEN** that panel open
- **WHEN** the player presses pause
- **THEN** the panel closes and the piece is still open

#### Scenario: Walking away
- **GIVEN** that panel open
- **WHEN** the player walks 4 tiles from the door
- **THEN** the panel closes

### Requirement: A new day stands out in the clock row
When the day count goes up, the clock row's "Día N" SHALL show in the sun yellow for 3 s and then return to the row's colour. The number SHALL turn as a wheel does: the old one goes up out of the row and the new one comes from below, within 0.2 s, in whole pixels, cut at the row. The first day a peer shows SHALL not be marked.

#### Scenario: Solo, first dawn
- **WHEN** one player offline sees the night end and the count go from 1 to 2
- **THEN** the 1 goes up and the 2 comes from below, and "Día 2" shows in the sun yellow for 3 s

### Requirement: The raft chip's words are never cut
The raft chip SHALL show its words ("Balsa 120/120") on a row of their own, with the integrity bar and the fitting pips on the row under them, so the longest words fit however many fittings the catalog has.

#### Scenario: Eight fittings
- **WHEN** the catalog has eight fitting recipes and the raft reads 120/120
- **THEN** "Balsa 120/120" shows whole

### Requirement: HUD windows never stack
The rest hint that stands for as long as the place allows a rest SHALL hide while a HUD window of its session lies on its strip (the libreta's card, the note label) and show again when that window leaves; while the hurricane blows it SHALL stand under the hurricane's own bar instead. A line the rest overlay tells for a while (what broke a sleep, the night's tip) SHALL sit under that window instead and return to the strip when it leaves. A page of the libreta SHALL not show while the crafting list, the item's card or the quick-chat wheel is open over the page's place; it waits with the reading time it has left. A note under the clock SHALL wait the same way while a sign is being read, and a page at the foot of the view SHALL stand over a notice of two rows. The same holds with exactly 1 player.

#### Scenario: The run's first card
- **WHEN** one player offline stands where a rest is possible while the libreta's first card shows
- **THEN** "Echar una siesta" does not show, and shows on its strip once the card has left

#### Scenario: Solo, woken under a page
- **GIVEN** one player offline and a page of the libreta on show
- **WHEN** a line of the rest overlay with its own time is told
- **THEN** it shows whole under the page

#### Scenario: Solo, a page comes while the crafting list is open
- **GIVEN** one player offline with the crafting list open
- **WHEN** the libreta writes a page
- **THEN** no page shows over the list, and it shows for its whole reading time once the list is closed

#### Scenario: Solo, under a roof in the hurricane
- **GIVEN** one offline player under a roof while the hurricane blows, its bar at the top
- **THEN** the hint to lie down shows under the bar

### Requirement: At sea the paper leaves the water ahead clear
While the viewer rides a crossing, the libreta's card SHALL sit with its bottom at y 300, clear of the top of the view where hazards come in, and the clock and journey rows SHALL stay shown.

#### Scenario: The first card on the water
- **WHEN** a solo player launches while a libreta page shows
- **THEN** the card sits low and the rock coming down from ahead stays in view

### Requirement: The island's warnings stay on the island
A player away from the island (launched by a route, at sea or waiting on the next shore, or held off it as a taken captive) SHALL NOT be shown the island's raid warning or raid line, a patrol or squad call window, or the patrol's horizon chip, and SHALL NOT hear its landing steps. A warning or call on show as they leave SHALL go. A companion's words on show as they leave are no such call: whatever they were about, they stay for their time ("A goodbye is read whole"). Teammates still on the island see and hear them as before.

#### Scenario: Solo, launched while a raid gathers
- **GIVEN** a 1-player run with a raid gathered at its nest and the warning on the notice row, offline
- **WHEN** the player launches the raft
- **THEN** the warning leaves the row and does not come back while they are at sea

#### Scenario: Solo, launched while the patrol boat is on the horizon
- **GIVEN** a 1-player run at night with the patrol boat's horizon light on the band and its call in a window, offline
- **WHEN** the player launches the raft
- **THEN** the chip and the window go, and a new call from the boat opens no window

### Requirement: Sin malas palabras
Ajustes SHALL offer a "Sin malas palabras" check box, off on a fresh install, saved at once and kept across launches, in the title's Ajustes and in the run menu's Ajustes. While it is on, every handwritten line and found text that has a clean variant SHALL show that variant on this install's screen; while it is off, the lines show as written. The setting is never synced and never changes the simulation. It works the same with exactly 1 player, offline.

#### Scenario: Off by default
- **GIVEN** a fresh install
- **WHEN** Ajustes opens
- **THEN** "Sin malas palabras" is not ticked and lines show as written

#### Scenario: Turned on in a solo run
- **GIVEN** one offline player in a solo run with "Sin malas palabras" ticked
- **WHEN** a line with a clean variant is shown
- **THEN** the clean variant is shown

#### Scenario: Switched from the run menu
- **GIVEN** a solo run with "Sin malas palabras" ticked
- **WHEN** the player unticks it in the run menu's Ajustes
- **THEN** the next line shows as written, and the choice is saved

### Requirement: Idioma
Ajustes SHALL offer an "Idioma" picker with Spanish and English, each named in its own language, Spanish on a fresh install, saved at once and kept across launches, in the title's and the run menu's Ajustes. With English chosen, the menus, the HUD with its meters and status words, the end-of-run summary, and the data's names and lines SHALL show in English where English exists, and in Spanish otherwise. The choice is never synced. It works the same with exactly 1 player, offline.

#### Scenario: Spanish by default
- **GIVEN** a fresh install on a system set to English
- **WHEN** the title shows
- **THEN** its buttons read in Spanish

#### Scenario: A solo run in English
- **GIVEN** an install with "Language: English" chosen
- **WHEN** one offline player starts a solo run
- **THEN** the title, the HUD's words and the run's lines read in English

#### Scenario: Switched back mid-run
- **GIVEN** a solo run in English
- **WHEN** the player picks "Idioma: Español" in the run menu's Ajustes
- **THEN** the HUD reads in Spanish from its next refresh, and the choice is saved

#### Scenario: Every menu line has English
- **GIVEN** the shell's scenes, the words the title, the pause and the summary keep in scripts, and the meters' scene
- **WHEN** each Spanish text is looked up in English
- **THEN** each has an entry that keeps its placeholders

#### Scenario: One player reads their end in English
- **GIVEN** one offline player with English chosen who died of thirst
- **WHEN** the summary shows
- **THEN** their row reads "Died (thirst)", and the learned skills, points and keepsakes under it are in English

### Requirement: Tu pinta
Ajustes (on the title) and the lobby SHALL offer "Tu pinta", a window where a player picks their body (man or woman), skin (light, olive or dark) and hair (one of eight), sees their figure as it changes, and can go back to their seat's usual look. Each change SHALL be saved at once and kept across launches. A fresh install uses the seat's usual look. Inside a run the row is hidden. It works the same with exactly 1 player, offline.

Over a lobby with friends aboard the window SHALL show each of them as they look now, over the same clothes they wear on the raft, beside their name. While the player's picked hair is a friend's too, its note SHALL say whose, and that in the water and at night the two look the same; the look is still the player's to keep. While the host has dealt them another hair (coop-networking "Nobody is dealt a friend's hair") the figure SHALL have it and the note SHALL say why. On a phone the mirror is smaller while the row of friends shows, so the whole window stays in the picture. With nobody else aboard, or outside a lobby, there is no such row or note.

The figure SHALL be the player's own: in a lobby, their seat's look and colour, also when the seat changes while the window is open; elsewhere, the first seat's. It SHALL stay in its place through every change. A press of a key, a button or the mouse, and a push of a controller's stick however long, SHALL each be one change.

A change of body SHALL bring the hair that body usually has in the four seats' looks, unless the player's hair is another one, which was picked and stays. Changing the body and changing it back SHALL end in the same look, also when the window is closed and opened again in between.

#### Scenario: Picking a look for a solo run
- **GIVEN** one offline player in the title's Ajustes
- **WHEN** they open "Tu pinta", step the body and the hair, and start a solo run
- **THEN** their player is drawn with that body and hair

#### Scenario: Back to the usual look
- **GIVEN** a picked look
- **WHEN** the player presses "La de siempre"
- **THEN** the setting is empty and the seat's look is drawn

#### Scenario: Picking in the lobby
- **GIVEN** a client in a host's lobby
- **WHEN** it changes its look
- **THEN** the host keeps the new look for when the run starts

#### Scenario: Solo, back and forth
- **GIVEN** exactly one offline player with the usual look, a man, in "Tu pinta"
- **WHEN** they press the body's row ten times
- **THEN** the figure is a woman with her own hair and clothes after every odd press, the same man after every even one, and always in the same place

#### Scenario: A hair picked by hand
- **GIVEN** a player who picked hairstyle 6
- **WHEN** they change the body
- **THEN** the hair stays

#### Scenario: Solo, the window closed in between
- **GIVEN** exactly one offline player, a man who picked hairstyle 7, a woman's usual one
- **WHEN** they change the body, close the window, open it again and change the body back
- **THEN** he has hairstyle 7

#### Scenario: One push of the stick
- **GIVEN** a controller, with the focus on the body's row
- **WHEN** the player pushes the stick to one side and lets go
- **THEN** the body changes once

#### Scenario: A guest in the second seat
- **GIVEN** a client in a host's lobby whose usual look is the second seat's woman in red
- **WHEN** it opens "Tu pinta"
- **THEN** the window shows her, and changing the body twice shows her again

#### Scenario: The hair of a friend
- **GIVEN** a lobby with José, who has hairstyle 7, and Yuni
- **WHEN** Yuni picks hairstyle 7 in "Tu pinta"
- **THEN** the window shows José beside his name and its note says that the two have the same hair, and Yuni keeps it

#### Scenario: Exactly one offline player sees no friends
- **GIVEN** exactly one offline player in the title's Ajustes
- **WHEN** they open "Tu pinta"
- **THEN** there is no row of friends, and the note speaks only of their own look

### Requirement: Spoken water lines
A player SHALL say, in the meter lines' bubble, a "swimming tires" line the first time in a run that they swim off an island with nothing to stand on, land or shallows, within three tiles, one of its own the first time they are in the water of each crossing (where no float gives the breath back: state `swim_first_at_sea`), and a "winded" line when they become winded in the water, again only after they had their breath back. The lines are handwritten data in the meter voices' dialogue (states `swim_first` and `winded`) and are said like the meter lines: not while down, hidden or already speaking. Whoever goes over the side of a vessel SHALL say no line of the meters, these or any other, for the first 1.5 s in the sea: the fall, the splash and the float of what it cost are seen first, with no words on them. With exactly 1 player, offline, the player says them over themself.

#### Scenario: Solo, the first swim
- **GIVEN** a solo run, offline, with exactly 1 player who has not swum yet
- **WHEN** they swim more than three tiles from the land and its shallows
- **THEN** a "swimming tires" line shows over them, and swimming again later on that shore says nothing more

#### Scenario: Solo, beside the beach
- **GIVEN** one offline player who has not said the line yet
- **WHEN** they swim two tiles from the sand, or from water they can stand in
- **THEN** nothing is said until they swim farther out

#### Scenario: Solo, overboard
- **GIVEN** the same player, who has said that line, on their first crossing
- **WHEN** they fall in
- **THEN** a line about the open sea shows over them, and falling in again on that crossing says nothing more

#### Scenario: Solo, the fall is seen
- **GIVEN** one offline player on their first crossing whom the swell throws in, tired enough to say so
- **WHEN** they fly over the side, go under and come up
- **THEN** no bubble is over them until they are up, and "-10 Energía" is read alone where it is born; then the line about the open sea shows

### Requirement: Every cause of death has English
With English chosen, the label of every fixed cause of death SHALL show in English, the hurricane's and the lightning's included.

#### Scenario: Solo, killed by the hurricane
- **GIVEN** a solo run in English
- **WHEN** the hurricane kills the player
- **THEN** the summary names "the hurricane"

### Requirement: The clock's moon reads as a moon
The clock row's moon mark SHALL be a full disc with darker craters, not a crescent, because at 5x5 pixels a crescent beside the hours reads as the letter C. Drawing only; the same with exactly 1 player.

#### Scenario: A solo morning's clock
- **GIVEN** a solo run at 09:00
- **WHEN** the clock row is drawn
- **THEN** a disc stands before the "en 11h" left until dark

### Requirement: The prompt while a creature holds you
While a creature holds the local player, the interact prompt SHALL show over their head the interact key and how to get free ("Zafarse: dale seguido" / "Break free: keep tapping"), in place of any other prompt, and SHALL go as soon as they are free.

#### Scenario: Solo held by a crocodile
- **GIVEN** one offline player grabbed by a crocodile beside a driftwood pick-up
- **WHEN** the drag begins
- **THEN** the prompt shows the key and "Zafarse: dale seguido", not the driftwood

### Requirement: Nothing covers the cutter's warning
From a cutter's call to the end of its sweep or chase, and while any other danger's call has the crossing's line row (crossing "A danger's call comes first"), on the crossing the viewer rides, the libreta's card SHALL not show: a page on show steps aside with the reading time it has left and comes back after, and a new page waits. No spoken need starts a speech bubble in that time; it waits as under a full screen. Each peer does this for its own screen. The same holds with exactly 1 player.

#### Scenario: Solo, a page open as the cutter calls
- **GIVEN** a solo player at sea reading a libreta page with 4 s left
- **WHEN** the cutter is called, and later loses the raft in the dark
- **THEN** the page is hidden from the call on and shows again afterwards for its 4 s

#### Scenario: Solo, thirsty as the cutter calls
- **GIVEN** a solo player at sea whose thirst falls below 25 after the call
- **WHEN** the cutter passes
- **THEN** the thirst line is said after the pass, not over the warning

#### Scenario: Solo, a page open as a squall nears
- **GIVEN** a solo player at sea, not tied down, reading a libreta page
- **WHEN** the squall is 10 s away
- **THEN** the page is hidden until they tie down or it has hit, and then shows for the time it had left

### Requirement: Smoke inland
While somebody on the island whom this peer's player has not met stands out of the view, the player's HUD SHALL show one wisp of smoke at the view's edge, where the line from the view's centre to them leaves its own frame, which starts right under the rows at the top: the nearest first, then the next. A person is met once the player has been within `met_tiles` (9) of them with them in view, and everyone within `camp_tiles` (10) of that person is met too. The smoke says that somebody is there, not who. There is none for a person whose data says they hide, in weather that keeps patrols in port or blinds sight, for a player at sea, held or taken, or under a screen, and it never covers a HUD window, an arrow or what the player is saying, and up to four rows of speech over the player's head do not move it, in normal or in large letters. On the first `lines_a_run` (2) islands where it shows, the player remarks on it once, in a bubble only that peer sees. Each peer draws its own; nothing is sent and the simulation never changes. The numbers are data (`smoke_sign_tuning.tres`).

#### Scenario: Solo, somebody across the island
- **GIVEN** one offline player landing on an island where Ramón stands 40 tiles east
- **WHEN** 12 s pass
- **THEN** smoke climbs at the view's east edge and the player says "Mira ese humo. Por allá hay gente."

#### Scenario: Solo, met
- **GIVEN** that player
- **WHEN** they walk up to him, and later back to the beach
- **THEN** his smoke is gone and does not come back, and the next person's shows if there is one

#### Scenario: Somebody who hides
- **GIVEN** an island where only El Chino crouches in the brush
- **WHEN** a player lands
- **THEN** there is no smoke

#### Scenario: Two players
- **GIVEN** a host and a client on the same island, both far from its one person
- **WHEN** the host's player meets them
- **THEN** the host's smoke goes and the client's stays

#### Scenario: Solo, somebody to the north
- **GIVEN** one offline player with somebody unmet beyond the view's north edge
- **WHEN** the player says something four rows long
- **THEN** the smoke's sign stands right under the goal's row, clear of the words, and has not moved

### Requirement: Menus with a gamepad alone
Every menu SHALL work with a gamepad alone: the D-pad or the left stick moves the focus to every button that can be pressed, A presses the focused one and B goes back as Esc does. While a window is open over a screen, the focus SHALL stay inside that window.

#### Scenario: A solo run with the gamepad
- **GIVEN** exactly 1 player, offline, on the title with only a gamepad
- **WHEN** they press A on "Jugar a solas" and choose an oficio with A
- **THEN** the run starts, Start opens the menu, and A on "Seguir" goes on

#### Scenario: A window on top
- **GIVEN** Ajustes with the oficio window open over it
- **WHEN** the player moves with the D-pad
- **THEN** the focus never reaches a button of Ajustes, and B closes the window and gives the focus back to the button that opened it

### Requirement: The window follows the settings
Ajustes SHALL show fullscreen as it is, also when F11 changes it while Ajustes is open. Only fullscreen and the scale SHALL size the window: a new pixel filter leaves it as the player sized it. The window SHALL never be smaller than 640×360.

#### Scenario: F11 in Ajustes
- **GIVEN** a solo player, offline, with Ajustes open and the game in a window
- **WHEN** they press F11
- **THEN** the game goes fullscreen and "Pantalla completa" reads ticked

### Requirement: Changing keys and buttons
The Controles card SHALL offer "Cambiar teclas" on the title and in the run menu: a list of the actions with their key and their gamepad button, each drawn as a key, under the headings "Teclado" and "Mando", which stay while the list scrolls. The one that waits for its new input SHALL be drawn pressed down and yellow. Choosing one and pressing another input SHALL change it at once, on this install only, and keep it across launches. Every key the HUD names SHALL be the chosen one. "Restablecer" SHALL bring back the game's own.

#### Scenario: A new key
- **GIVEN** exactly 1 player, offline, in "Cambiar teclas" from the title
- **WHEN** they choose "Interactuar" and press T
- **THEN** T interacts and E no longer does, prompts read "[T]", and it is still so after the game starts again

#### Scenario: Co-op
- **GIVEN** a host with a client in a run
- **WHEN** the client changes a key in the run menu
- **THEN** only the client's own keys change, and the run goes on meanwhile

### Requirement: Every action keeps an input of its own
An input another action uses SHALL be swapped with it, unless that action answers another one too, which it then keeps. Inputs the menus, the slots and the pause need SHALL be refused, and Esc or Start SHALL give up a change.

#### Scenario: A key in use
- **GIVEN** "Interactuar" on E and "Usar objeto" on F
- **WHEN** the player gives F to "Interactuar"
- **THEN** "Usar objeto" is on E, and the window says they were swapped

#### Scenario: A key the menus need
- **WHEN** the player answers with Enter
- **THEN** nothing changes and the row still waits for a key

### Requirement: The address to give a friend
A host's lobby SHALL name the one address a friend on the same network most likely needs ("Para unirse: 192.168.1.70"), with its port when it is not 7777 and a "Copiar" button that puts it on the clipboard as the join screen takes it. Up to two other addresses follow under it, those of virtual adapters last. With no network it says that nobody can join. Solo never shows the lobby.

#### Scenario: A virtual adapter
- **GIVEN** a computer with a Wi-Fi address 192.168.1.70 and a virtual machine's 172.20.0.1
- **WHEN** its player hosts
- **THEN** the lobby says "Para unirse: 192.168.1.70" and lists the other below

#### Scenario: Another port
- **GIVEN** a host that opened port 7780
- **WHEN** the lobby shows
- **THEN** the address reads "192.168.1.70:7780", and "Copiar" copies exactly that

#### Scenario: A host alone with no network
- **GIVEN** exactly 1 player hosting on a computer with no network
- **WHEN** the lobby shows
- **THEN** it says nobody can join, and "Empezar viaje" still starts the run

### Requirement: Comfort window
Ajustes SHALL open a "Comodidad" window, from the title and inside a run, with the text size (Normal, Grande), the screen shake (Completo, Leve, Nada), "Reducir destellos", "Zafarse manteniendo la tecla", "Un toque en vez de mantener la tecla" and "Agacharse y correr con un toque". The last two are off on a fresh install. Each change is saved with the install's settings and applied at once, on this screen only. Esc and "Volver" return to Ajustes. With 1 player everything works offline.

#### Scenario: Kept
- **GIVEN** a player who picks "Grande" and closes the game
- **WHEN** the game starts again
- **THEN** the text is still large

#### Scenario: Inside a run
- **GIVEN** exactly 1 player in a run
- **WHEN** they open Ajustes, "Comodidad" and tick "Reducir destellos"
- **THEN** it applies at once and Esc closes only the window on top

#### Scenario: One press, kept
- **GIVEN** a player who ticks "Un toque en vez de mantener la tecla" and closes the game
- **WHEN** the game starts again
- **THEN** it is still ticked

### Requirement: Large text
With "Grande" the words read in a run SHALL be drawn with 16 px letters: talk and scene cards, signs and found texts, the libreta's card, notes, notices, prompts and speech bubbles in rows 16 px apart, and the item card, the crafting list and the trade, choice, dominoes, locker and set-piece panels in rows 15 px apart, with the item line over the slots as tall as its letters. Each window grows to hold its text, stays clear of the meters, the clock, the notice row and the slots, and no word is lost. A page of the libreta waits while the item card or the crafting list is open over its place ("HUD windows never stack"). The halves of the domino padlock are twice as large. The sky panel's picture keeps its size; the run's own windows are in "Large letters reach the run's windows" and the menus in "Menus in large letters on a computer". Solo: the same.

#### Scenario: A long line of talk
- **GIVEN** "Grande" and 1 player talking to Ramón
- **WHEN** he says his longest line
- **THEN** all of it shows inside the card

#### Scenario: Any item's card
- **GIVEN** "Grande" and 1 player holding any item of the game, in Spanish or in English
- **WHEN** they open its card
- **THEN** all its words show, inside the view and clear of the meters, the clock, the notice row and the slots

#### Scenario: A trade in large letters
- **GIVEN** "Grande" and 1 player at Ramón's trade panel
- **WHEN** it opens
- **THEN** his offers, his mood and the keys read in large letters in the same rows

#### Scenario: Back to normal
- **WHEN** the player picks "Normal" again
- **THEN** every window reads as before

### Requirement: Someone drew you the island
While the run flag the map tuning names for the island's chain is set, every cell of that island SHALL be known to each peer's map as charted, and the page's line says "Como te lo enseñaron: entero". The mangrove key's flag is set by Yamilé's favour. It lasts for the run and only on that chain; a secret island is never charted. Solo: the same.

#### Scenario: Solo, the mangrove on the map
- **GIVEN** one offline player on the mangrove key, away from most of it
- **WHEN** Yamilé's favour is done and the map looks
- **THEN** every cell of the key is known and the line says they were shown it

### Requirement: Heads to win in Tu pinta
The hair row of "Tu pinta" SHALL offer, after the pack's eight hairs, the hairs and hats this install's profile has won, by name. A head not won SHALL never be named or counted; the window says only that some are won on the way, and not even that when the ones left are won by a secret item. Solo: the same.

#### Scenario: Solo, a hat won
- **GIVEN** an install that has won the yarey hat
- **WHEN** its player steps the hair row past the eighth hair
- **THEN** the row names the hat, the figure wears it, and the next step goes back to the first hair

#### Scenario: Only the secret one left
- **WHEN** every head but the red-band hat is won
- **THEN** the window says nothing of heads to win

### Requirement: Un solo inglés
The game's English SHALL read as one hand wrote it: US spelling, a "cay" for an island of the run (the Florida Keys and Key West keep their names, and a key opens a door or sits on a keyboard), "fresh water" for agua dulce, people who stand in line, straight quotes, and one name for each thing: what a text calls an item, a creature, a vessel or a place SHALL be the name the game shows for it (the patrol boat, the Fuel drum, a sandbar and never a bar, a run for a whole game and a crossing for one leg of sea). Slang that carries the game (*guagua*, *resolver*, *libreta*, *asere*, *bodega*, *almendrón*) SHALL stay in Spanish; a Spanish word that is not slang and that no text explains SHALL be translated. A joke of the Spanish SHALL land in the English, in words an English reader laughs at, not word for word. A prompt SHALL read as one sentence, so a name that starts with an article is written into it. Every Spanish text of the data SHALL have its English. What a player reads around a run (Recuerdos with its logbook, the oficio window, the credits) SHALL be in the chosen language and stay inside the 640×360 view in both. A line said on the crossing SHALL fit the two rows it is drawn on, in both languages. It is the same for one player offline and for a party, each reading their own language.

#### Scenario: One English across the data
- **WHEN** every English text of the resources and the menu catalog is read
- **THEN** none has a British spelling, a "key" or "cayo" that means an island, a "queue", "sweet water" or a curly quote

#### Scenario: Nothing left without English
- **WHEN** the resources are read
- **THEN** every Spanish text a screen can show has an English one beside it

#### Scenario: A solo player reads the log in English
- **GIVEN** one offline player with English chosen and five runs behind them
- **WHEN** they open Recuerdos
- **THEN** the level's line, what was carried over, what was taught and the logbook read in English

#### Scenario: The oficio window holds its longest text
- **GIVEN** the window at the start of a run, in Spanish or in English
- **WHEN** any oficio is chosen
- **THEN** the whole window is on the view

#### Scenario: The cutter's warning is read whole
- **WHEN** the crossing says a warning, a set encounter's line, or how sargassum and a waterspout are dodged, in either language
- **THEN** it takes two rows at most

#### Scenario: One name for each thing
- **WHEN** every English text of the resources and the menu catalog is read
- **THEN** none says "nailon", "jejenes", "candela", "apagón", "carné" or another word no player was taught, "fuel jug" for the Fuel drum, "the guard's boat" for the patrol boat, "the last bar" for the last sandbar, or "the trip" for the run in a menu

#### Scenario: Solo, talking to someone named with an article
- **GIVEN** one offline player beside the tourist
- **WHEN** the prompt to talk shows
- **THEN** it reads "Hablar con el turista" or "Talk to the tourist", with no capital in the middle

### Requirement: A landing line can be read
An island's landing line SHALL show for its reading time (1 s plus 1 s per 15 characters), never under 4 s, in the bubble or on the notice row. The same with exactly 1 player, offline.

#### Scenario: Solo reads the whole line
- **GIVEN** one offline player landing on the shipwreck reef
- **WHEN** the player says the island's line, of a hundred characters
- **THEN** it stays over them for more than seven seconds

### Requirement: The device in use from the title on
A run's HUD SHALL name the inputs of the device the player used last from its first frame, whichever screen they used it on. The mouse's pointer SHALL hide while a gamepad is in use and show again when the mouse moves or a mouse button is pressed; a key brings it back too, unless it has rested away in a run ("The game's own pointer").

#### Scenario: A solo run begun with a gamepad
- **GIVEN** exactly 1 player, offline, on the title
- **WHEN** they press A on "Jugar a solas" and the run starts
- **THEN** the first prompt and the item line name gamepad buttons, and no pointer shows

### Requirement: Writing with a gamepad
A gamepad's accept button on a text field (the first-launch name, the name in Ajustes, the host's address) SHALL open letters on the screen over that window. The D-pad walks them and goes round the edges; A writes one; X deletes, Y leaves a space and Start is "Listo", which the field takes as Enter; B returns to the field with what is written and closes nothing else. The D-pad and X go on while held. The hint names the buttons as the gamepad in use prints them. An address has no space key. A keyboard's keys write in it too. A field never grows past its length.

#### Scenario: A name from the couch
- **GIVEN** a fresh install, offline, with exactly 1 player holding a gamepad
- **WHEN** they press A on the name, write "Ñico" and press Start
- **THEN** the window closes and the player is called "Ñico"

#### Scenario: Back to the field
- **GIVEN** the letters open over the name window
- **WHEN** the player presses B
- **THEN** the field has the focus with what was written, and the name window is still open

### Requirement: The last address
The join screen SHALL open with the address this install tried last, kept with its settings and never sent anywhere. At a keyboard the field has the focus with the address selected; with a gamepad "Conectar" has it. A stored value that is not a well-formed address is dropped.

#### Scenario: The same friend tomorrow
- **GIVEN** a player who joined "192.168.1.20" yesterday
- **WHEN** they open "Unirse" and press Enter or A
- **THEN** the game connects to "192.168.1.20"

### Requirement: Letters apart in the large font
The headings' and the large text's font SHALL draw "fi", "fl" and "ff" as separate letters.

#### Scenario: Tu oficio
- **WHEN** a heading reads "Tu oficio"
- **THEN** its "f" and its "i" are two letters

### Requirement: Sound window
Ajustes SHALL open a "Sonido" window, from the title and inside a run, with "General" (the volume Ajustes also shows), "Música", "Ambiente", "Efectos" and "Voces", each 0 to 100 % in steps of 10. A step is saved and heard at once, on this computer only. A step button at its end is off and hands the focus to the other one of its row. Esc and "Volver" return to Ajustes.

#### Scenario: Quieter music
- **GIVEN** exactly 1 player on the title, offline
- **WHEN** they open Ajustes, "Sonido" and step "Música" down three times
- **THEN** the title's music is quieter at once, "General" is as it was, and the next launch keeps 70 %

#### Scenario: The same volume in both windows
- **WHEN** the player lowers "General" and goes back
- **THEN** Ajustes shows the new "Volumen"

### Requirement: Sounds in writing
The "Sonido" window SHALL have "Escribir en pantalla lo que suena", off on a fresh install, saved and applied at once, on this computer only. While it is on, a window of the run's HUD, in the lower left corner on a computer, SHALL name each sound that has words as it is heard, with an arrow on the side it comes from when it comes from one, for 2.5 s, or for as long as its danger takes to come ("A bolt's warning goes as the bolt falls"). The same sound heard again SHALL keep its row. A looping warning SHALL stay written while it is heard, and another loop SHALL be written as it starts to be heard, or as soon as a row is free for it. The window SHALL hold three rows, or two of large letters, and on a phone under an open list as many as fit there; a new sound takes the place of the one that would go first, warnings that go on SHALL leave a row for the rest, and what warns of something about to fall SHALL give its row to no other sound. It SHALL stay clear of the strip and the notice row, and hide while a screen covers the run. A sound too far to be heard is not written, and the game's own volume changes nothing. On a phone, where that window stands and when it writes without the box are phone-play's ("A phone with its sound off writes what is heard", "Written sounds clear of the thumbs"). It never changes the simulation.

#### Scenario: A bark to the left
- **GIVEN** exactly 1 player, offline, with the option on and the volume at 0 %
- **WHEN** a dog barks to their left
- **THEN** the corner shows "Ladrido" with an arrow to the left, and it goes after 2.5 s

#### Scenario: A patrol's motor
- **GIVEN** the option on
- **WHEN** a patrol's motor is heard for a minute and fades
- **THEN** "Motor: patrulla" stays for that minute and goes soon after

#### Scenario: Two motors and a clap of thunder
- **GIVEN** two warnings that stay on show, with Normal letters and no list open
- **WHEN** it thunders
- **THEN** all three are written

#### Scenario: Off
- **GIVEN** a fresh install on a computer, or on a phone whose volume is up
- **WHEN** a run is played
- **THEN** no sound is written

#### Scenario: Solo, a bolt in a full window
- **GIVEN** exactly 1 player, offline, with the option on and large letters, so two rows
- **WHEN** a gust is heard, half a second later a bolt is called, and right after it thunders
- **THEN** "Viene un rayo" stays until the bolt falls, and the gust's row is the one that goes

### Requirement: Vibration setting
"Comodidad" SHALL have "Vibración del mando", on at a fresh install, saved and applied at once, on this computer only. It SHALL shake the gamepad in hand once as it is turned on, and with it off no gamepad shakes.

#### Scenario: Off
- **GIVEN** a player with a gamepad who unticks "Vibración del mando"
- **WHEN** they are hit, now or after the next launch
- **THEN** the gamepad stays still

### Requirement: Status rows count down
The "Picao" row SHALL show the sting's synced time left out of the tuned sting time, and the "Envenenao" row the poison's synced time left out of the time its latest dose left, each bar emptying as the time runs out and starting full again when the status starts again. A status that is on with no time to count shows a full bar. With exactly 1 player, offline, the rows work the same.

#### Scenario: Solo sting halfway
- **GIVEN** a 1-player run, offline, whose player was stung 15 s ago with a 30 s sting time
- **WHEN** the HUD draws the "Picao" row
- **THEN** its bar is half full

#### Scenario: A second dose fills the bar
- **GIVEN** a solo player with 10 s left of a 40 s poison
- **WHEN** a 30 s dose lands
- **THEN** the "Envenenao" bar is full again and empties over 30 s

### Requirement: The way back into a run
When a client loses the host during a run, the host-lost screen SHALL offer "Volver a entrar", with the focus, above "Volver". To a player who was alive it SHALL say that their body waits up to 90 seconds, or up to 30 when they were still on the island and everybody else alive already waited on the next shore, if the game is still open, and that a host whose game closed can open the run again, which they then start on the shore, without what they did on that island. To one who had died it SHALL say in place of both that, if the run goes on, they go in as they were, to watch, and, if they have not come back yet in that run and there is another island ahead, that they come back to life on the next one. "Volver a entrar" joins the same host again through the join screen, which says how the try goes and keeps the address for another. A run its host left for later or called off says so instead (coop-networking "The host leaves a run for later", "The host calls a run off"), and one called off has no "Volver a entrar". With no host to go back to, or outside a run, the screen has "Volver" alone. Solo never shows it.

#### Scenario: One press back
- **GIVEN** a client that lost its host during a run
- **WHEN** the player presses "Volver a entrar"
- **THEN** the join screen shows the same address, connecting

#### Scenario: Leaving instead
- **WHEN** the player presses "Volver" or Esc
- **THEN** the title shows, after the summary of a run that counted ("A run that goes on without its player")

#### Scenario: Dead when the line fell
- **GIVEN** a client whose player died on the second island and has not come back yet in this run
- **WHEN** the host's line falls
- **THEN** the screen says that they go in to watch and come back to life on the next island, and says nothing of a body that waits

#### Scenario: Called off
- **GIVEN** a host and a client in a run
- **WHEN** the host confirms "Abandonar" and the client is told
- **THEN** the client's screen has "Volver" alone

#### Scenario: The others were already across
- **GIVEN** Papo alone on the island, with Yuni and chela on the next shore
- **WHEN** his line goes
- **THEN** his screen says up to 30 seconds

#### Scenario: The line falls at sea
- **GIVEN** everybody else waiting on the next shore, and Papo on his own crossing
- **WHEN** his line falls
- **THEN** his screen says up to 90 seconds

### Requirement: Nothing covers what the player is saying
While the local player has a speech bubble, the coast guard's loudhailer window SHALL be placed clear of it, and the libreta's card SHALL move to the foot of the screen when the bubble reaches it and stay there until it leaves. Solo the same.

#### Scenario: Solo, the first sight of the coast guard
- **GIVEN** one offline player whose bubble names the patrol boat
- **WHEN** the boat hails and a libreta page shows
- **THEN** neither the hail's window nor the card overlaps the bubble

### Requirement: Pasting an invitation
The join screen SHALL take the whole message the host sent and leave only its address in the field. The word that holds the host's house, when the message has one, is kept with this computer's settings beside that address, for "Toc, toc" and for coming back. "Pegar" reads what was copied, only when pressed, and leaves the focus on "Conectar"; with no address in it, the screen says so and keeps what was there.

#### Scenario: The invitation pasted whole
- **GIVEN** the host's invitation copied from a chat
- **WHEN** the player picks "Pegar"
- **THEN** the field shows only the host's address and port, and one press on "Conectar" tries it

### Requirement: Inviting from the lobby
With ENet, the host's lobby SHALL offer "Copiar invitación" beside its likeliest address, say that its addresses work in the same house and that Windows may ask about the network, and offer "Desde otra casa" ("Inviting from another house").

#### Scenario: The lobby's own invitation
- **GIVEN** a host whose likeliest address is 192.168.1.70 on port 7777
- **WHEN** they pick "Copiar invitación"
- **THEN** the message copied holds the game's version, how to join and that address

### Requirement: Inviting from another house
"Desde otra casa" in the host's lobby and "Invitar" in the host's run menu SHALL open a window with the steps for a friend in another house: the public address to look up and write, the invitation to send, and the friend's "Toc, toc" to paste. For whoever would rather open the port by hand it also names the router's usual page, the UDP port the host opened and this computer's address, unless the router has opened it or the window is saying what to do with Windows. "Copiar invitación" copies a message with the version, how to join and that address, and keeps the address on this computer for next time. Solo and clients never see it.

#### Scenario: The invitation is copied
- **GIVEN** a host on UDP port 7780 who wrote a public address with no port
- **WHEN** they pick "Copiar invitación"
- **THEN** the message copied holds that address with port 7780, and the window says to send it

#### Scenario: An address that cannot work from outside
- **WHEN** the host writes 192.168.1.70, or one that is badly written
- **THEN** the window says why and nothing is copied

#### Scenario: A run already going
- **GIVEN** exactly 1 player hosting, in a run
- **WHEN** they open the run menu
- **THEN** "Invitar" is there and opens the same window, while a solo run's menu has no "Invitar"

### Requirement: Un solo español
The game's Spanish SHALL be written one way in every data text and menu, the clean speech variants included. A dropped d SHALL leave no mark (*mojao*, *podrío*, *mojá*), while *pa'*, *na'*, *to'*, *to'a* and *'tá* keep theirs. Speech inside a text SHALL be in «». A thing SHALL have one name: the squall *la turbonada*, the hurricane *el ciclón* and its island *el cayo de la tormenta*, the torch *el mechón*, glasses *espejuelos*, a radio set *el radio*. The HUD's words SHALL be spoken ("pa'l pozo"), while menus, notices and official papers keep standard Spanish. Where a recipe's description counts a material, the count SHALL be the one the recipe takes.

#### Scenario: One Spanish across the data
- **WHEN** every Spanish text of the resources and the menus is read
- **THEN** none has an apostrophe for a dropped d, a straight quote around speech, or a second name for the squall, the storm's island, the torch, the glasses or the radio

#### Scenario: A recipe's words count its materials
- **WHEN** a recipe's Spanish description says a number of sticks, ropes, tubes, rags, nails or tarps that the recipe takes
- **THEN** the number is the recipe's own, so the sail says two sticks

#### Scenario: A solo player reads the screens around a run
- **WHEN** one offline player opens Recuerdos after a few runs and reads the end of a run, in Spanish
- **THEN** no line is in English

#### Scenario: A prompt reads as a sentence
- **WHEN** a solo player stands by a palm, then by a lit fire
- **THEN** the prompts read "[E] Trepar la mata de coco" and "[E] Apagar la fogata"

### Requirement: A chosen keepsake's button is whole
On the Recuerdos page every keepsake's button SHALL show its whole name, in Spanish and in English, with no letter cut by the button's edge. One that can come has a check box at its right end, ticked when it is chosen; one still closed has none.

#### Scenario: Solo, the longest name chosen
- **GIVEN** one offline player who has opened every keepsake
- **WHEN** they choose the Medalla de la Caridad
- **THEN** the button reads "Medalla de la Caridad" whole, and its box is ticked

### Requirement: The quick press
In co-op the quick-chat button let go within 0.2 s SHALL point: at the spot under the mouse, or on a gamepad at the thing nearest where the walk stick leans. Held longer, it opens the wheel, whose phrases all fit inside its window with a line under them saying what the quick press does. Where a quick press points at nothing (at sea, for somebody dead, with no friend connected) that line SHALL not show. With "Un toque en vez de mantener la tecla" on a keyboard or a gamepad, two presses within 0.35 s point and one opens the wheel, and the line and the Controles row say so. The Controles card has a row for it.

#### Scenario: A quick press
- **WHEN** a player presses and lets go of Q within 0.1 s
- **THEN** the wheel never shows, no phrase is said and the spot under the mouse is pointed at

#### Scenario: The wheel at sea
- **WHEN** a player on a crossing holds Q
- **THEN** the eight phrases show and no line speaks of pointing

#### Scenario: The dead do not point
- **WHEN** a player who died ashore holds Q
- **THEN** the phrases show and no line speaks of pointing

#### Scenario: One press instead of a hold
- **GIVEN** "Un toque en vez de mantener la tecla" on, at the keyboard
- **WHEN** the wheel opens
- **THEN** the line under it reads "Dos toques: señalar"

### Requirement: Marks from the party
A pointed spot SHALL show for 6 s on every peer ashore as four corners in the pointer's clothing colour, with a plate giving their name and what this peer sees there, in its own language. It follows a creature that moves. A concealed item or a creature in hiding is never named. When the spot is out of view the plate stands at the edge of the view with an arrow, clear of the HUD's windows and the other arrows.

#### Scenario: A coconut in view
- **WHEN** Papo points at a coconut in Yuni's view
- **THEN** Yuni reads "Papo: ¡Mira! Coco" over it

#### Scenario: Something hidden
- **WHEN** Papo points where a concealed item lies
- **THEN** Yuni reads "Papo: ¡Mira!" and no name

### Requirement: Words from out of view
A quick-chat phrase said by a teammate on the same island, or on the same crossing, SHALL show for up to 4 s on a plate with an arrow toward them when they are out of view, at the view's edge (or the free place nearest it), and when their bubble has no place to be read whole, at the free place nearest them, over no player and no name where there is such a place. The plate of a teammate in view SHALL stay where it is while nothing covers it, also after the bubble has ended; at the view's edge it follows their direction. It shows with a list, a trade or a sign open, clear of them, and not under a whole screen. While their bubble can be read it is enough. A player who watches a teammate is where that teammate is, and one who walks as a crab is where the crab is. A phrase belongs to the place it was said in: an island, one crossing, or La captura's scene. When reader and speaker go on to another together, the phrase goes in that same frame; when only one of the two does, with half of its time to come, the other's phrase goes to the notice row. In La captura's scene no bubble shows over any player, not over the dead either, so whatever any of them says, the reader too, SHALL be read for its 4 s on a plate with no arrow, over the window of whoever speaks in the scene, one above another; also when the scene stands before the open sea. Solo has no teammate and shows none.

#### Scenario: Help from far away
- **GIVEN** Papo is out of Yuni's view to the east
- **WHEN** he says "¡Ayuda!"
- **THEN** Yuni reads "Papo: ¡Ayuda!" at the east edge

#### Scenario: Help from behind the meters
- **GIVEN** Papo stands where Yuni's meters' window covers him
- **WHEN** he says "¡Ayuda!"
- **THEN** Yuni reads "Papo: ¡Ayuda!" for 4 s beside the window, with an arrow toward him

#### Scenario: A shark, and no room on the raft
- **GIVEN** a host and a client on one raft, with no room over, under or beside the client for a bubble
- **WHEN** the client says "¡Cuidao!"
- **THEN** the host reads it on a plate near them, and a third player who stayed ashore reads it in the notice row instead

#### Scenario: Watching the raft
- **GIVEN** a dead client left ashore who watches a teammate on a raft
- **WHEN** another rider says "¡Cuidao!" out of view
- **THEN** the client reads it at the view's edge, as the teammate they watch does

#### Scenario: Left on the sand
- **GIVEN** Papo ashore and out of view, who has just said "¡Espérate!"
- **WHEN** Yuni pushes off without him
- **THEN** she reads "Papo: ¡Espérate!" in the notice row

#### Scenario: Caught together
- **GIVEN** two captives in La captura's scene, ashore or after a cutter's ram
- **WHEN** one of them says "¡Ayuda!" from the wheel
- **THEN** both read it on a plate over the scene's window, clear of it and of the black bars, and it goes when the scene ends

#### Scenario: Said on the beach, not at sea
- **GIVEN** a friend's "¡Espérate!" on a plate beside the reader's meters
- **WHEN** the raft is launched with both aboard before its 4 s are up
- **THEN** the plate goes with the beach, and nothing of it is read at sea or in the notice row

#### Scenario: Solo, the quick-chat button
- **GIVEN** exactly 1 player, offline
- **WHEN** they hold the quick-chat button
- **THEN** no wheel opens, nothing is said and there is no plate

#### Scenario: The dead speak in the scene
- **GIVEN** a friend who died beside the landing, and the captain's scene that plays there with the last of the others
- **WHEN** the friend says "¡Ayuda!" from the wheel
- **THEN** every peer reads it once, on the plate over the scene's window, and no bubble is over the beach

### Requirement: The raft is everyone's
In co-op, the counts of "Objective while building the raft" SHALL also include what teammates carry who are standing, connected, free and on the same island (the hands). Each hand has a place. The host deals the places once an island, when the party has landed, so that together they walk the least to what lies near where each one stands (a step in the water counts as 4 ashore), and tells every peer; the deal stays as people walk. Whoever was not in it, and any deal in which no order is shorter, goes by peer id. The first place reads what the stage being worked lacks. Every other place, and the first once the stage lacks nothing it could bring, reads one input the whole build still lacks: the inputs are dealt to the places in the order the stages ask for them, then again to the ones with the most units for each player, and a place whose input is covered reads the next one short. A player who carries something the stage waits for, once all of it is in somebody's hands, reads "Lleva to' pa' la balsa". When nothing is short and they carry none of it, the row reads "Otros traen lo que falta" ("The others have the rest"), or with one other hand "<name> trae lo que falta" with that friend's name. With exactly 1 player the counts are the player's own and the row follows the stage.

#### Scenario: Four friends on the sand
- **GIVEN** four players with empty bags and an empty raft site that asks for 2 tubes, 3 ropes and 6 pieces of wood
- **WHEN** each HUD is drawn
- **THEN** the rows read "Arma la balsa: 0/2 cámaras", "Arma la balsa: 0/3 sogas", and twice "Arma la balsa: 0/6 madera"

#### Scenario: A teammate has a tube
- **GIVEN** an empty raft site, Papo (second place) carrying 1 inner tube and Yuni nothing
- **WHEN** the HUDs are drawn
- **THEN** Yuni's row reads "Arma la balsa: 1/2 cámaras" and Papo's "Arma la balsa: 0/3 sogas"

#### Scenario: Somebody finishes their errand
- **WHEN** Yuni finds the last tube
- **THEN** Papo's row goes on asking for rope

#### Scenario: Nothing left to fetch
- **GIVEN** Papo carries all the build still needs and Yuni none of it
- **THEN** Yuni's row names Papo as the one who has the rest, and Papo's "Lleva to' pa' la balsa"

#### Scenario: Papo goes down
- **WHEN** Papo is downed
- **THEN** what he carries no longer counts

#### Scenario: Whoever lands beside the tubes
- **GIVEN** two friends landing far apart, the second beside the two tubes and the first beside the rope
- **WHEN** their goals are drawn
- **THEN** the second is asked for tubes and the first for rope, on both screens

#### Scenario: Alone
- **GIVEN** exactly 1 player, offline, carrying 1 inner tube
- **THEN** the row reads "Arma la balsa: 1/2 cámaras"

### Requirement: Friends who rest say so
While teammates rest and the local player is on their feet and free to rest, the hint row SHALL read how many of the party rest and how to join them, or what is missing where they stand (shade, a fire, a roof in the hurricane). In a party of two it SHALL name the friend who rests in place of the count ("Papo descansa. [R] y el tiempo vuela"); one at the dominoes table does not rest and is counted. It SHALL say that time flies only to the last one up, whose rest makes it so; to the others it says how to join. While teammates only take a siesta, a player who cannot take one there reads nothing. A resting player whose party has one player up reads that player's name after the count. Solo shows none of it.

#### Scenario: One waits, one works
- **GIVEN** a host and a client by day, on an island that has a roof, beside a raft that waits for the dark, the client resting in shade
- **WHEN** the host's player stands in shade, then in the sun
- **THEN** the host reads the client's name and "descansa. [R] y el tiempo vuela", then the name and "descansa. [R] bajo techo", and the client reads "1 de 2 descansando. Falta" and the host's name

#### Scenario: One of three rests
- **GIVEN** three players by day beside a raft that waits for the dark, one of them resting in shade
- **WHEN** a second one stands in shade, and then lies down
- **THEN** the second reads "1 de 3 descansan. [R] pa' sumarte", and then the third, in shade, "2 de 3 descansan. [R] y el tiempo vuela"

#### Scenario: Alone
- **GIVEN** exactly 1 player, offline, in shade beside a raft that waits for the dark
- **WHEN** they stand, then lie down
- **THEN** the hint reads "[R] Esperar la noche", and no count or name shows over their closed eyes

### Requirement: What a client's lobby has selected
A client's lobby SHALL open with its trade button selected, so a second press of the button that connected them does not leave the lobby. The host's opens on "Empezar viaje", and a lobby that is still opening on "Salir". Solo never shows the lobby.

#### Scenario: One press too many
- **GIVEN** a friend who typed the host's address and pressed Enter twice
- **WHEN** the lobby opens before the second press
- **THEN** their trade window opens and they are still aboard

### Requirement: Leaving a run for later
"Guardar y salir" SHALL ask first, saying where the run goes on and what is lost, with "Cancelar" focused. Confirming keeps the run and shows the title. While anybody alive in the run is at sea, caught or fallen, the menu SHALL say why not and ask nothing. Caught comes first, also for whoever the patrol has already taken off the island, then at sea, then fallen; at sea it adds that on land it can be done ("En alta mar no hay dónde parar. En tierra sí."). When the file can't be written the run SHALL go on and a notice say so.

#### Scenario: Solo leaves
- **GIVEN** a solo run, offline, with exactly 1 player on an island
- **WHEN** they pick "Guardar y salir" twice
- **THEN** the title shows with "Seguir el viaje" focused

#### Scenario: At sea
- **GIVEN** a solo player crossing on a raft
- **WHEN** they pick "Guardar y salir"
- **THEN** the menu says there is nowhere to stop on the open sea, that on land there is, and stays open

#### Scenario: A teammate down
- **GIVEN** a host with a client whose player lies downed
- **WHEN** the host picks "Guardar y salir"
- **THEN** the menu says somebody is down and stays open

#### Scenario: Solo, rowed away
- **GIVEN** exactly 1 offline player whom the patrol has caught and taken off the island
- **WHEN** they pick "Guardar y salir" while the captain talks
- **THEN** the menu says it can't be done with the patrol there, and nothing about the open sea

### Requirement: Nothing is said in the dark
The hurricane's lines and an island's landing line SHALL wait until this peer's picture is clear: not under the crossing's black, a sleeper's closed eyes or a screen over the run. What the storm did meanwhile is told as it then stands. A landing line also waits while the player's own bubble is up, so the hurricane's warning is read whole first. It may name the way from the landing to the island's signature place (north, south, east or west). The same with exactly 1 player, offline.

#### Scenario: Solo reads the warning, then the hotel
- **GIVEN** one offline player landing at the half-built hotel
- **WHEN** the crossing's black clears
- **THEN** the hurricane's warning is over them for its whole reading time, and the hotel's line comes after it

#### Scenario: The storm comes in under a screen
- **GIVEN** one offline player with a screen over the run when the hurricane comes in
- **WHEN** the screen goes
- **THEN** they say that it is here, once

### Requirement: The way to the place
A landing line that speaks of a place SHALL name the way there from the landing, or from where the player stands when the line had to wait for a talk, a bubble or a screen to end, for clear air or for a hunt to be over ("By then the way is from where they stand"), one of eight (north, northeast, east and so on; between two when the shorter side is at least half the longer), true on every seed: the hotel, the quarry, the blue hole, both faces of the lighthouse and a plain reef's empty raft. On the family's storm cay it says a plank house with people in it stands that way and takes a hurricane, after the storm's own warning. The same with exactly 1 player, offline.

#### Scenario: Solo hears where to ride the storm out
- **GIVEN** one offline player landing on the standard storm cay
- **WHEN** the hurricane's warning has been over them for its whole time
- **THEN** they say "Allá pa'l sur hay una casa de tablas, con gente. Si llevan años aquí, esa casa aguanta un ciclón." with the way it lies on that island

#### Scenario: The way it names gets there
- **GIVEN** the lighthouse cay and the storm cay, both faces, and the quarry, on six run seeds each
- **WHEN** a lone player walks the way the line names
- **THEN** the place comes into the picture

### Requirement: The title keeps its place
Closing a page opened from the title ("Ajustes", "Créditos", "Controles", "Recuerdos") SHALL return to the title with the button that opened it focused. The same offline, with 1 player.

#### Scenario: By gamepad
- **GIVEN** the title, offline, with exactly 1 player on a gamepad
- **WHEN** they open "Ajustes" with A and close it with B
- **THEN** the title shows with "Ajustes" focused, and another A opens it again

### Requirement: Going on with the party's run
While a co-op run waits, "Hospedar partida" SHALL say so and ask "¿Seguir el viaje del grupo?", naming the island, the day and the companions still alive, with "Seguir" focused, "Viaje nuevo" and "Cancelar". "Viaje nuevo" asks again before the kept run is lost. The lobby of a run gone on with SHALL say its island and day, and to the host who has not come yet; who was in it picks no oficio or look.

#### Scenario: Going on
- **GIVEN** a host whose run with Papo waits on island 2
- **WHEN** they pick "Hospedar partida" and "Seguir"
- **THEN** the lobby says "Sigue el viaje: isla 2, día 1." and that Papo is missing, until he joins

#### Scenario: A new run instead
- **GIVEN** a host whose run waits
- **WHEN** they pick "Viaje nuevo"
- **THEN** "¿Empezar otro viaje?" shows with "Cancelar" focused

#### Scenario: Solo is not asked
- **GIVEN** a solo player, offline, with a co-op run waiting and no solo one
- **WHEN** they pick "Jugar a solas"
- **THEN** the oficio window opens with no question

### Requirement: A window over the settings dims them
"Comodidad", "Sonido" and every other window opened over a menu SHALL stand alone: the window it covers goes while it is open, the page behind is dark, and all of it is back, with the focus where it was, when it closes. The window that asks for the oficio SHALL take the title's logo, menu and signs away in the same way; the title's questions and the window that asks the name SHALL take its menu and signs, and leave the logo.

#### Scenario: Solo, the sound window
- **GIVEN** one player on the settings, on the title or in a run
- **WHEN** they open "Sonido"
- **THEN** no button and no word of the settings shows round it, and the settings are back when it closes

#### Scenario: Solo, the oficio over the title
- **GIVEN** exactly 1 player, offline, on the title
- **WHEN** they pick "Jugar a solas"
- **THEN** the oficio window stands over the sea alone, and the title is whole again if they go back

### Requirement: Opening the game to the internet
The host's window for a friend in another house SHALL offer "Abrir por internet", which asks the router to let the game's port in. Nothing is asked before that press. While the router answers the button waits and the window says so. Once open, the public address is written in its place, with its port where the router gave another, the steps by hand go away, "Copiar invitación" has the focus and the button reads "Cerrar por internet". When the router does not answer or says no, the window says which and keeps the steps. When the router has no public address, it says that this router is behind another one, which may be the company's box or one that several homes share, and keeps the steps. What the host has written or gone on to in the meantime stays when the router says no, and the address a router tells while it opens nothing is written only where the field is as it was. On Windows, when the firewall holds a rule that shuts this copy of the game out, the window says so whatever the router said, with a button that opens the page where it is changed; when that cannot be read it says nothing about it. A platform whose friends need no port has no button, and solo and clients never see it.

#### Scenario: One press, exactly 1 player hosting
- **GIVEN** exactly 1 player hosting on UDP port 7780, with a router that says yes
- **WHEN** they press "Abrir por internet" and then "Copiar invitación"
- **THEN** the message copied holds the router's public address and port 7780

#### Scenario: Only looking
- **WHEN** the host opens the window and closes it again
- **THEN** the router was asked nothing

#### Scenario: A router with it turned off
- **WHEN** no router answers
- **THEN** the window says it may have UPnP turned off and shows the steps

#### Scenario: A router behind another
- **GIVEN** a router whose own address is 192.168.0.10
- **WHEN** the host presses "Abrir por internet"
- **THEN** the window says that this router is behind another one, and does not say that the company shares an address

#### Scenario: Windows said no
- **GIVEN** a firewall rule of Windows that blocks this copy of the game
- **WHEN** the router says yes
- **THEN** the window says that Windows does not let the game through and offers the page that changes it

### Requirement: Letters of the game's own
Every text SHALL be drawn in the game's own two pixel fonts, each letter as wide as it needs and every digit as wide as the others, built from drawings kept as text (`tools/art/letters/`). They SHALL hold every letter of every shipped text in Spanish and English. A window SHALL work out what fits by measuring its words, never by counting letters, at the size they are read at.

#### Scenario: A solo player reads a long item line
- **GIVEN** exactly 1 player, offline, with "Vaso de agua de lluvia" selected beside a downed teammate named with 16 letters
- **WHEN** the item line shows
- **THEN** it names the item, the key, the verb and the whole teammate, and nothing is cut

#### Scenario: No letter from elsewhere
- **WHEN** every text of the content, the scenes and the English translation is read
- **THEN** both fonts draw each of its letters themselves

#### Scenario: A counter that runs
- **WHEN** a number on the HUD goes from 11 to 88
- **THEN** its place and its width stay the same

### Requirement: Keys drawn as keys
A key or button named between brackets in any text SHALL be drawn as one key cap with the name on it, in the text's colour, for every input the game names on a keyboard, an Xbox, a PlayStation and a Nintendo gamepad. A name with no cap SHALL show between its brackets. A row SHALL never break inside one.

#### Scenario: Solo, a prompt
- **GIVEN** exactly 1 player, offline, beside a palm
- **WHEN** the prompt shows
- **THEN** its "[E]" is a key with an E on it

#### Scenario: A gamepad's cross
- **GIVEN** exactly 1 player, offline, using a gamepad, and a line with "[Cruz ↑]" at the end of a row
- **WHEN** the row is broken
- **THEN** the key is whole on one row

### Requirement: The same news in other words
What this peer's own player says on their own on every run SHALL have at least two other ways besides its first, in Spanish and in English: the landing line of each kind of island that has one, each level of the norte, each step of the last tide (the sandbar's and the buoy's), the line a weather starts with, lightning that falls near, each moment of the hurricane, the red tide and the king tide. A squall felt coming SHALL have at least nine. The texts other requirements quote for these are the first ways.

When the player says one, the way SHALL be the first of those they never said, in this run or in an earlier one that ended, the first way before the others; with all said, the one said longest ago. What is said is kept with the run, saved with it, and goes to the profile when the run ends.

Every way SHALL name the same thing, give the way to the same place, tell the same advice and, but for the first, take at most 120 characters. Each peer chooses for its own screen; nothing is sent and the run does not change. Solo: the same with exactly 1 player, offline.

#### Scenario: Solo, four runs
- **GIVEN** exactly one player, offline, on a new profile
- **WHEN** the first step of the sandbar's last tide comes in each of four runs
- **THEN** the first run says it as it always was, the second and the third in two other ways, and the fourth as the first

#### Scenario: Solo, twice in a run
- **GIVEN** exactly one player, offline, on whom two squalls fall on the same island
- **WHEN** the second starts
- **THEN** they do not say what they said at the first

#### Scenario: Solo, the way to the place
- **GIVEN** exactly one player, offline, on their second run to a reef with a blue hole
- **WHEN** they land
- **THEN** they speak of the hole in other words, and still say which way it lies

### Requirement: The smoke, the crabs and the gull in other words
What this peer's own player says of the first smoke seen inland, the line as the crabs leave their nest, and what a rider says of the gull on their head (as it lands there, on seeing it at sea, when it steals and when it leaves something) SHALL have at least two other ways besides the first, in Spanish and in English, chosen as in "The same news in other words". Each SHALL still say what the first does: that there are people by the smoke, that the crabs are stopped by water or fire, that the gull means land is near. The crabs' line fits the notice row. Solo: the same with exactly 1 player, offline.

#### Scenario: Solo, the smoke of the next run
- **GIVEN** exactly one player, offline, who said their line about the smoke in an earlier run
- **WHEN** they see the smoke of people they have not met
- **THEN** they say in other words that somebody is over there

### Requirement: The lines that came back most have more ways
What this peer's own player says of the norte's first two levels, of lightning close by and of the smoke of somebody not met yet SHALL have at least six ways each; of the norte's third level, five; and of the sea cave whose back is under water or has just dried, three each. On the crossing, the squall far off SHALL have at least six, the sargassum ahead five, what sank four and the hit the ropes took eight. The gull's tip, added to the notice of its first theft in a run, SHALL have at least four.

The first is the plain one, and each peer's game SHALL show the first way its player has not read, in this run or an earlier one of their profile, then the one read longest ago, and keep it while it shows. A second hit the ropes take on one crossing is told in another way than the first.

Every way SHALL tell the same fact and the same advice: that it only gets worse, that there is no water without sun, to get down, which way the people are, what the sargassum costs and gives, to shoo the gull or tie the bundle. All are in Spanish and English and spoken in Cuban. Nothing is sent and no rule changes. Solo: the same with exactly 1 player, offline.

#### Scenario: Solo, the ropes on the next crossing
- **GIVEN** a lone player whose ropes took part of two hits on a crossing
- **WHEN** they take another on the next crossing
- **THEN** the row tells it in a third way

#### Scenario: Solo, the sargassum in six crossings
- **GIVEN** a lone player who meets a mat of sargassum in each of six crossings
- **WHEN** it is called
- **THEN** the first five are told in five ways, the plain one first, and the sixth as the first

#### Scenario: Solo, the gull robs a returning player
- **GIVEN** a lone player robbed by a gull in an earlier run
- **WHEN** a gull robs them for the first time in this one
- **THEN** the notice names what it took and gives the same tip in other words

### Requirement: Top window closes up
The top window SHALL hold the clock's line and the journey's as one piece, and be only as tall as the lines on show: 26 px with both, 16 px while a sign note or a paper card takes the journey's place, so what covers the rows never lies over a half-empty window. The same for 1 player, offline.

#### Scenario: A note closes it up, solo
- **GIVEN** a solo run, offline, with exactly 1 player on the sandbar
- **WHEN** they open the hut note, and then close it
- **THEN** the top window is 16 px tall with the clock's line alone while the note is open, clear of the note, and 26 px tall with both lines again after

### Requirement: Windows as wide as their words
A window that says one thing and leaves (a notice, the crossing's line, a note under the clock, a sign, a page of the libreta, the rest overlay's line, a call window, a speech bubble, a prompt) SHALL be as wide as its words and their margins, up to the most its own requirement allows, and stay centred where it stands. Words that take more than one row SHALL break into rows about as long as each other: the narrowest width that takes no more rows than the widest allowed, counted as the letters are laid out: no row opens with a full stop, a comma or a closing mark, so the word that does goes with the one before it. The same holds in both languages, with large letters, and with exactly 1 player.

#### Scenario: Solo, a short notice
- **GIVEN** one player offline
- **WHEN** the notice row shows "Eso no se come."
- **THEN** its window is as wide as those words and their margins, centred on the view, not 400 px

#### Scenario: Solo, a long notice
- **GIVEN** one player offline
- **WHEN** a line that takes two rows shows on the notice row
- **THEN** the shorter row is at least half as long as the longer one, and no word is lost

#### Scenario: Solo, a short sign
- **GIVEN** one player offline at the crossed sticks
- **WHEN** they read them
- **THEN** the note is narrower than 240 px, centred, with every word whole

#### Scenario: Solo, a line that goes on after a pause
- **GIVEN** one player offline whose head the gull has just hit
- **WHEN** they say "¡Me cagó el galleguito! ...Bueno, dicen que es buena suerte."
- **THEN** the bubble has as many rows as were counted for it, and none of one short word

### Requirement: Oficio and look from the summary
A lone player's run summary SHALL have the buttons "Tu oficio" and "Tu pinta" beside "Recuerdos", which open the oficio window ("Choosing a background") and the look window over it, one at a time. The oficio window opens on an oficio this run opened, else on the one the page's line has just named (endings-progression "What the next run sets out with"), else on the saved one. Picking one leaves the focus on "Otra vez"; closing either window with nothing picked gives it back to its button. A party's summary has neither: its lobby does. In every oficio window an oficio that has landed on this install SHALL carry a little flag, and the focused one SHALL say how many runs, once any run has landed.

#### Scenario: Solo, the hat just won
- **GIVEN** a lone player whose run won a hat
- **WHEN** they press "Tu pinta", put it on, press "Volver" and then "Otra vez"
- **THEN** the new run starts with the hat on, with no title in between

#### Scenario: Which ones have landed
- **GIVEN** an install that landed twice as a Pescador and never as a Músico
- **WHEN** the oficio window opens
- **THEN** the Pescador has a flag and reads "Este ya vio la Yuma 2 veces.", and the Músico reads "Este todavía no ha visto la Yuma."

#### Scenario: A party of two
- **GIVEN** a host and a client on their summaries
- **WHEN** they look at the buttons
- **THEN** neither has "Tu oficio" or "Tu pinta", and the lobby after "Otra vez" has both rows

### Requirement: The crab on screen
A dead player who may go on as a crab SHALL read which key does it. As a crab they see it with a camera of its own, read "Cerca de: <name>" and the four keys (carry or drop, warn, joke, stop), and the walk keys walk it. Every peer SHALL draw each crab with its player's name over it and its load on its back, and its jokes in a bubble, each in the reader's language. The living read once for each death that their friend is back as a crab. A solo HUD has none of it.

#### Scenario: Going down
- **GIVEN** a dead player who watches a teammate ashore
- **WHEN** they press attack
- **THEN** a crab with their name appears beside that teammate and their view follows it, and pressing it again gives the teammate's view back

#### Scenario: Solo
- **GIVEN** exactly 1 player, offline
- **WHEN** they play and die
- **THEN** no line, key or crab of this appears

### Requirement: Windows as tall as what they say
The windows that people and things open beside the player (a trade, a talk's answers, a find, the raft's locker, the domino lock) SHALL be as tall as the rows they show: their head over a thin rule, their rows, the highlighted one on a blue bar, and the keys apart at the foot. Those at the left edge SHALL end where the crafting list ends (y 302, or 290 with large letters) and grow upwards, never past the crafting list's own room. Every row of every shipped window SHALL fit whole in Spanish and English at both sizes of letters. Where one reaches the libreta's card it SHALL be drawn over it. With exactly 1 player, offline, the same.

#### Scenario: Solo, a short window
- **GIVEN** one offline player at a trader with two offers
- **WHEN** the trade opens
- **THEN** its window ends at y 302 and is only as tall as its head, its rows and its keys

#### Scenario: Solo, large letters
- **GIVEN** one offline player with "Grande" letters
- **WHEN** any shipped find opens
- **THEN** each of its rows is whole inside the window

#### Scenario: Solo, a window opened under the libreta's card
- **GIVEN** one offline player with "Grande" letters and the day's page on the libreta's card
- **WHEN** they open the raft's locker
- **THEN** all of the locker's window shows, over the card

### Requirement: Going on with a kept run never stands still
While a run waits to be gone on with, the game SHALL make its islands on a thread from the moment the title shows, and a friend's game from the moment it comes into that run's lobby. "Seguir", and "Empezar viaje" in that lobby, SHALL go on at once when they are made. Otherwise a line SHALL cover the picture until they are, with the game still drawing and nothing pressed meanwhile doing anything.

#### Scenario: Pressed before the island is made
- **WHEN** the player alone picks "Seguir el viaje" for island 4 as soon as the title shows
- **THEN** a line covers the picture, a press does nothing, and then the run goes on at the shore of island 4

#### Scenario: The island is made already
- **WHEN** the player alone picks "Seguir el viaje" some seconds after the title showed
- **THEN** the run is there with no line

#### Scenario: A co-op run kept for later
- **WHEN** its host, alone, picks "Empezar viaje" before the island is made
- **THEN** the line covers the lobby and then the run goes on at that island

#### Scenario: Another screen meanwhile
- **WHEN** an invitation takes the player to another screen while the line is up
- **THEN** the line goes and the kept run does not go on

### Requirement: Nothing else waits for a kept run's island
A new run, a join, leaving the lobby and the end of another run SHALL NOT wait for any island that is still being made: not a kept run's, and not the next one of the run that is left. Closing the game SHALL stop them at the end of the try under way and keep nothing of them.

#### Scenario: A new run instead
- **WHEN** the player alone starts a new run while the kept one's island is still being made
- **THEN** the new run begins at once

#### Scenario: Closed meanwhile
- **WHEN** the game is closed while the island is being made
- **THEN** it closes, and no thread is left behind

#### Scenario: Left right after a landing
- **WHEN** the player alone leaves a run while its next island is still being made
- **THEN** the title is there at once, and a new run, or the same one gone on with, can begin at once

#### Scenario: The lobby of a kept co-op run
- **WHEN** its host opens its lobby and leaves it while its island is still being made
- **THEN** the title is there at once

### Requirement: Telling us of a fault
Ajustes SHALL offer "Contar un fallo", from the title and from the run menu. It opens a window with one text, whole and readable: a line for the player's own words, the version, how the run last stood, and the log of this session, of the last one that crashed, if any, and, with no run in this one, of the last that had it. It SHALL be short enough to paste as one comment (16000 letters). "Copiar" SHALL put it on the clipboard. The game SHALL send nothing by itself.

#### Scenario: From a run that is stuck
- **GIVEN** exactly 1 player, offline, in a run that will not go on
- **WHEN** they open the run menu, Ajustes and "Contar un fallo", and press "Copiar"
- **THEN** the clipboard holds the version, the run's seed, the island, the day and the hour, and the window says where to paste it

#### Scenario: From the title after a crash
- **GIVEN** a solo run on the second island when the program died
- **WHEN** the player opens the game again and then "Contar un fallo"
- **THEN** the text holds the log of the session that died, with its seed and its island, before this session's

#### Scenario: The crash was not the last time
- **GIVEN** a solo run that died, and a session after it that closed by itself
- **WHEN** the player opens the game again and then "Contar un fallo"
- **THEN** the text still holds the log of the session that died

#### Scenario: Played, closed, and told afterwards
- **GIVEN** a solo run left with "Guardar y salir", and the game closed
- **WHEN** the player opens the game again and then "Contar un fallo"
- **THEN** the text says how that run stood on top, and holds its log under "LA ÚLTIMA VEZ QUE JUGASTE"

#### Scenario: A long evening
- **GIVEN** 1 player who has played for 3 hours
- **WHEN** they open "Contar un fallo"
- **THEN** the text is under 16000 letters, with the first lines and the last ones of the log

### Requirement: The report as a file
The window SHALL offer "Guardar en un archivo", which writes the text as a file, with the solo run left halfway if there is one, and opens its folder. On a phone it is not offered.

#### Scenario: A file
- **GIVEN** 1 player with a solo run left halfway
- **WHEN** they press "Guardar en un archivo"
- **THEN** a text file with the report and the run is in the game's folder, the folder opens, and the window names the file

#### Scenario: The disk refuses
- **WHEN** the file cannot be written
- **THEN** the window says so and "Copiar" still works

### Requirement: No name and no address in the report
The text SHALL hold no player's name, no internet address, no player id, nothing this install proves who it is with (its key) and no user name of the computer, whoever wrote the line they were in.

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

### Requirement: The title after a crash
When the session before this one did not close by itself, the title SHALL say so once, with where to tell it, and never again in that launch.

#### Scenario: After a crash
- **GIVEN** 1 player whose game died in the middle of a run
- **WHEN** the title shows
- **THEN** a line says that the game closed suddenly last time and names Ajustes and "Contar un fallo", and going to Ajustes and back does not bring it again

#### Scenario: After closing the window
- **GIVEN** a player who closed the game by the window's X in the middle of a run
- **WHEN** the title shows
- **THEN** it says nothing of it

### Requirement: The goal on the title
From an install's first finished run on, the title screen SHALL show, under the game's name and over the menu, the thing to try next that the last run's summary ended on ("The closest thing to win"), in at most two rows. Before the first run, and with nothing left to win, it shows none. The same with exactly 1 player, offline.

#### Scenario: Solo, back another day
- **GIVEN** exactly one player offline whose last summary ended on "Pa' la próxima, un recuerdo: Medalla de la Caridad."
- **WHEN** the game is opened again
- **THEN** the title shows the same line, over "Jugar a solas" or "Seguir el viaje"

#### Scenario: A new install
- **GIVEN** an install that has finished no run
- **WHEN** the title shows
- **THEN** it has no such line

### Requirement: A wound in the water
A line set of the spoken lines MAY have words of its own for a player who is swimming, said in its place. Bleeding SHALL have them: they say that the player is in the water already, and never that they will not get in. The same with exactly 1 player, offline.

#### Scenario: Solo, cut while swimming
- **GIVEN** exactly 1 offline player, swimming, with nothing in the bag that stops the bleeding
- **WHEN** a rock cuts them
- **THEN** their character says one of the lines for bleeding in the water

### Requirement: Heat where there is no shade
On an island with no roof ("Where the island has its shade") a player's spoken lines for Calor and sunstroke SHALL name the water as the way to cool down, and SHALL NOT send them to a roof, under a norte's grey sky as well, also where roots, the beached car or a pit give shade; those for a burn, and for Calor while they bleed, do the same only where no cell gives shade. As soon as there is a roof the usual lines are said. While the player bleeds their Calor lines name the cut first, and the water only for after it is closed (survival-meters "Heat under a grey sky, and with a wound"). A burn told by night, a plant's burn and one whose cure is in the bag keep their own words (survival-meters "A burn is said"). A speaker with their own set of lines keeps it. The same with exactly 1 player, offline.

#### Scenario: Solo on the last bar at noon
- **GIVEN** exactly 1 offline player on the last bar, which has no roof
- **WHEN** their Calor rises past 50
- **THEN** their character says a line that names the water

#### Scenario: A roof goes up
- **GIVEN** the same player, with a roof now over one cell of the bar
- **WHEN** their Calor rises past 75
- **THEN** one of the usual lines is said

#### Scenario: Solo on the last bar, bleeding
- **GIVEN** exactly 1 offline player on the last bar, which has no roof, with an open cut
- **WHEN** their Calor rises past 50
- **THEN** their character says to see to the cut first, and sends nobody to a roof or to shade

#### Scenario: Solo, only roots
- **GIVEN** exactly 1 offline player on an island whose only shade is its mangroves
- **WHEN** their Calor rises past 50
- **THEN** their character says a line that names the water and no roof to go to

### Requirement: The last tide stays with the bar
The weather window SHALL NOT tell the last tide to a player who has left the island it floods. A teammate still ashore keeps it.

#### Scenario: Solo at sea after the last tide
- **GIVEN** exactly 1 offline player whose raft the last step has carried off
- **WHEN** the crossing goes on
- **THEN** the weather window does not say that the bar is gone

### Requirement: The objective follows the hurricane
While the storm key's hurricane is warned or blowing, the objective row of a player standing on the island SHALL read, in this order: a friend on the ground, when that comes first ("The goal while a friend is on the ground"); with the raft built and not tied, until 30 s before the storm, "Amarra la balsa ya"; from a minute before the storm until it passes, "Busca techo al <rumbo>" with the way to the nearest roof or dry pit that the surge has not taken and will not take, or, once the storm blows, to any roof if that is nearer, since one with the sea on its floor still shelters (the nearest cover of all when none lasts; "Cava un hueco en la duna" where there is none), and on such a cell "Aguanta aquí a que pase"; otherwise the usual goal, except that a raft ready to leave reads "Espera que pase el ciclón", because the sea is closed. Each within 27 glyphs. It reads only synced state. The same with exactly 1 player, offline.

#### Scenario: Solo, out in the open
- **GIVEN** a 1-player run on the storm key, offline, with the player on open scrub
- **WHEN** 45 s are left before the hurricane
- **THEN** the row reads "Busca techo al" and the way to the nearest roof, and "Aguanta aquí a que pase" once they are under it

#### Scenario: Solo, with a raft
- **GIVEN** a 1-player run on the storm key, offline, with the raft built and two minutes left
- **WHEN** the player has not tied it, and then ties it
- **THEN** the row reads "Amarra la balsa ya", then "Espera que pase el ciclón"

#### Scenario: Solo, a car and a shack by the water
- **GIVEN** a 1-player run at the half-built hotel, offline, with the player by the beached almendrón, and then in the rental shack that the surge reaches
- **WHEN** 30 s are left before the hurricane
- **THEN** both times the row reads "Busca techo al" and the way to a roof that stays dry

#### Scenario: Solo, already under a roof when it blows
- **GIVEN** the same player under the rental shack's roof, and then in the back of it, behind the roof
- **WHEN** the hurricane blows and the surge has come in there
- **THEN** the row reads "Aguanta aquí a que pase", and then "Busca techo al" and the way to that same roof

#### Scenario: Solo, in a pit on the beach
- **GIVEN** a 1-player run on the storm key, offline, with the player in a pit on the second ring of the beach
- **WHEN** the hurricane has blown for 10 s
- **THEN** the row reads "Busca techo al" and the way to a cover that lasts

### Requirement: The way in is drawn
The title SHALL show the game's name as a drawn logo at the screen's own pixels. Every button of the title and of the run menu SHALL have a picture of its own before its words. The title's ways to play stand in one column and the other four buttons in two columns under them, below the horizon with or without a run to go on with. The description panel, with the red band under it when hosting failed, SHALL stand beside the focused button, clear of the menu, the raft and the version. The goal for next time SHALL stand on a dark plate over the horizon, with the objective's flag, as wide as its words and two rows at the most; with none there is no plate.

#### Scenario: The title, exactly 1 player, offline
- **GIVEN** a solo player with a run on island 3, in Spanish or in English
- **WHEN** the title shows
- **THEN** the logo is over the nine buttons, each with its own picture and its words whole, and the last ends over the version's row

#### Scenario: The hint follows the focus
- **WHEN** the focus moves from "Jugar a solas" to "Salir"
- **THEN** the panel moves level with it, inside the view and clear of the raft

#### Scenario: Walking it with a gamepad
- **GIVEN** the focus on "Recuerdos"
- **WHEN** the player presses down, right and down on the D-pad
- **THEN** the focus is on "Ajustes", then "Controles", then "Salir"

#### Scenario: The run menu
- **GIVEN** a solo run, offline
- **WHEN** the player presses Esc
- **THEN** each button shows its picture and its words, inside one window with room round them

### Requirement: Each choice beside its name
"Ajustes", "Comodidad" and "Sonido" SHALL show each choice on the same row as its name, and a volume as ten cells, one lit for each 10 %, with its number at the end of the row. "Ajustes" SHALL be as wide in a run as on the title, end where its rows do and stay in the middle of the view. A check box stands level with its words, and a text field that takes the focus has its caret after what is written.

#### Scenario: A volume turned down, exactly 1 player, offline
- **GIVEN** the music at 100 % in "Sonido"
- **WHEN** the player presses its "-"
- **THEN** nine cells are lit and the row reads "90 %"

#### Scenario: Settings in a run
- **GIVEN** a solo run with the run menu open
- **WHEN** the player opens "Ajustes"
- **THEN** the dark window is as wide as the title's, shorter by the rows it leaves out, and in the middle of the view

### Requirement: Keys drawn as caps in the Controles card
The Controles card SHALL draw each key and each gamepad button as a cap, as the HUD's prompts do, and SHALL lay a band under every other row.

#### Scenario: A row with two keys
- **GIVEN** a solo player on the title, offline
- **WHEN** they open "Controles"
- **THEN** "Agacharse, bucear" shows a cap for Ctrl and one for C, and one for B and one for LT under "Mando"

### Requirement: The lobby's raft
The lobby SHALL show a raft at sea with everybody aboard standing on it, the host first and then by look slot, so that whoever left and came back stands where they stood, each over their own name, in the clothes of the look slot they will have in the run and in the look they picked in "Tu pinta", or the one the host dealt them. With somebody else aboard, a small arrow over one figure SHALL say which is this screen's own player. A free seat SHALL be an empty place on the deck over "Libre". While the host's session opens the raft is empty. The whole lobby SHALL fit the picture with four players aboard and its longest lines, in Spanish and in English.

#### Scenario: A host alone
- **GIVEN** exactly 1 player hosting, with nobody joined, who picked a look in "Tu pinta"
- **WHEN** the lobby shows
- **THEN** they stand alone at the raft's first place in that look, over their name, and the other three places are empty over "Libre"

#### Scenario: Four aboard
- **GIVEN** a host and three friends
- **WHEN** the lobby shows on any of the four computers
- **THEN** the four stand on the raft, each over their own name and in clothes of a different colour

#### Scenario: Picking a look in the lobby
- **WHEN** a player steps the hair in "Tu pinta" and closes it
- **THEN** their figure on the raft has it, on their own screen and on everybody else's

#### Scenario: A friend goes out and comes back
- **GIVEN** a host and three friends in the lobby
- **WHEN** the second leaves and joins again
- **THEN** nobody else changes clothes meanwhile, the rest stand in the same order, and the second is back where they stood, in the same clothes

#### Scenario: Which one is me
- **GIVEN** three friends aboard and exactly 1 player hosting another game alone
- **WHEN** each of the four looks at their lobby
- **THEN** each of the three has the arrow over their own figure, and the one alone has none

### Requirement: The other language on the first window
The first launch's name window SHALL offer the game's other language with one button, named in that language. Pressing it SHALL change the window and the title at once, save the choice, keep the name being written and give the name field the focus back.

#### Scenario: An English speaker, solo
- **GIVEN** a fresh install, offline, with exactly 1 player who has typed "Dana"
- **WHEN** they press "Language: English" and then Enter
- **THEN** the window asked "What's your name?", the name is "Dana", and the title reads in English now and on the next launch

#### Scenario: Spanish first
- **GIVEN** a fresh install on a computer set to English
- **WHEN** the title shows
- **THEN** the window reads in Spanish, with "Language: English" beside "Listo"

### Requirement: The hands on screen
With an empty hand and a teammate in reach ashore, the bag's line SHALL name the give key and the game. A dared player reads who dares them and the key that takes it; while they choose, the three hands with their keys (interact, use, give) and the seconds left; and once chosen, whom they wait for. While they choose, those keys SHALL do nothing else until let go. A solo HUD has none of it.

#### Scenario: The key by a bush
- **GIVEN** a player choosing a hand beside something to pick up
- **WHEN** they press interact
- **THEN** the hand is rock and the thing stays where it is

#### Scenario: Solo
- **GIVEN** exactly 1 player, offline
- **WHEN** they play
- **THEN** no line of it appears

### Requirement: First launch on a small screen
The first time it is opened, the game SHALL take the whole screen when the taskbar and a title bar leave no room for a window at 2× and the whole screen does, and SHALL open in a window otherwise. The choice is kept as the fullscreen setting, and the player's own later choice stands. A window SHALL be placed so that its title bar is in sight whenever the picture and the bar both fit. Solo and co-op behave the same.

#### Scenario: A 1366×768 laptop
- **GIVEN** 1 player, offline, who opens the game for the first time on a 1366×768 screen with a taskbar
- **WHEN** the first window shows
- **THEN** the game is on the whole screen at 2×, and F11 leaves it and is remembered

#### Scenario: A 1280×800 laptop
- **GIVEN** a first launch on a 1280×800 screen with a taskbar of 48 px
- **WHEN** the first window shows
- **THEN** it is a window of 1280×720 whose title bar and X can be seen

#### Scenario: A copy that was opened before
- **GIVEN** a player on a small screen whose settings say "window"
- **WHEN** the game opens, also when the player id kept beside it is missing or damaged
- **THEN** it opens in a window

### Requirement: A player on the ground is told what gets them up
While the local player is downed or in a last stand the objective row SHALL say so before any other goal, in the session's language, with the whole seconds left (a second begun counts), in the kit's yellow: with a teammate standing who could come, "En el suelo: pide agua · 72 s" ("You're down: ask for water · 72 s"); with nobody who could come and something in the bag that would stand the player up now, "En el suelo: tómate algo · 9 s" ("You're down: drink something · 9 s"); with nobody and nothing that would, "En el suelo y sin agua limpia · 9 s" ("Down, with no clean water · 9 s"), also with rum or dirty water in the bag; on a crossing, where nobody drinks, "Sin fuerzas: aguanta hasta tierra · 60 s" ("Out of strength: hold on till land · 60 s"); across already, while the others are still to land, "Llegaste, pero no te puedes parar" ("You made it, but you can't stand up"), with no seconds ("A friend down across the sea"). Something that would stand them up is an item whose reviving use the host would accept this moment, so a coconut counts only with a blade. The dead and captives read no such line. Every line fits the row. With exactly 1 player, offline, the lines are those of nobody who could come.

#### Scenario: Alone with water in the bag
- **GIVEN** a solo player, offline, on land on run 1 with driftwood and a rain cup in the bag
- **WHEN** their health reaches 0
- **THEN** the row reads "En el suelo: tómate algo · 12 s" in yellow, and after they drink and stand it is the usual goal in its usual colour

#### Scenario: Alone with nothing
- **GIVEN** a solo player, offline, with only driftwood
- **WHEN** their health reaches 0
- **THEN** the row reads "En el suelo y sin agua limpia · 12 s"

#### Scenario: A coconut and no blade
- **GIVEN** a solo player in a last stand with a coconut and nothing that opens it
- **THEN** the row says there is no clean water; with a knife in the bag too, it says to drink

#### Scenario: A friend stands
- **GIVEN** two players on an island, the local one downed and the other standing
- **THEN** the row reads "En el suelo: pide agua · 90 s"

#### Scenario: Across on the ground
- **GIVEN** two friends, one of whom landed on the ground while the other is still to come
- **THEN** the first one's row reads "Llegaste, pero no te puedes parar", with no seconds, and once the other lands "En el suelo: pide agua" with the seconds that were left

### Requirement: The libreta says what can be won in this run
From the second run of an install on, the libreta page SHALL have a block headed "Lo que hay pa' ganar" ("Up for grabs") after what people asked for, ashore and at sea. It holds the thing to try next that the title named, without "Pa' la próxima", with how far the record is counting what this run has done so far (crossings by route, getting up, the coast guard's capture, islands reached and creatures killed). A thing this run cannot give, because it asks to land with another oficio, SHALL give its place to the next one. Nothing else is left out: the heading and the lines SHALL be true of a goal that only a later run can give, as landing alone is for a party. A closed keepsake whose record the run has completed, or that a favour done in it opens, reads "Ya está: al acabar el viaje, <nombre> entra en tus recuerdos." ("Done: <name> joins your keepsakes when the run ends."), and the next thing to try comes under it. The page still changes nothing: the profile hears of it when the run ends. In co-op each peer reads its own profile's.

#### Scenario: Solo, the knot is one crossing away
- **GIVEN** exactly one player, offline, with two raft crossings on record and the knot closed
- **WHEN** they open the libreta during a run
- **THEN** the block names the Nudo del pescador, what it asks for and "(2 de 3)"

#### Scenario: Done in this run
- **GIVEN** that player, who has just finished a third raft crossing
- **WHEN** they open the libreta
- **THEN** the block says the knot joins their keepsakes when the run ends, and names something else to try

#### Scenario: Ramón has his photo
- **GIVEN** exactly one player, offline, who has given Ramón his son's photo in this run, with one raft crossing on record
- **WHEN** they open the libreta
- **THEN** the block says the knot joins their keepsakes when the run ends, and names something else to try

#### Scenario: Another oficio
- **GIVEN** a pescador whose title named the Casete de son, which asks to land as a músico
- **WHEN** they open the libreta
- **THEN** the block names something this run can still give

#### Scenario: A first run
- **GIVEN** a player who has never finished a run
- **WHEN** they open the libreta
- **THEN** there is no such block

#### Scenario: A goal for another day
- **GIVEN** exactly one player, offline, on the fourth island, whose turn is on another way off the sandbar
- **WHEN** they open the libreta
- **THEN** the block is headed "Lo que hay pa' ganar" and names it, as the title did

### Requirement: What was won waits with a badge
A keepsake opened or an ending read for the first time SHALL carry a badge on the Recuerdos page until that side of the page has been shown, across sessions. Its button there, the button that turns to its side and the title's "Recuerdos" show the badge, and the side opens with the focus on the first thing that has one; with none, on the first that is open. The badge has a shape and a sign, not only a colour. Two copies of the game on one profile agree on it.

#### Scenario: Solo, a medal won yesterday
- **GIVEN** one offline player whose last run opened the Medalla de la Caridad and who then closed the game
- **WHEN** they open the game and then Recuerdos
- **THEN** the title's "Recuerdos" has the badge, the page opens on the medal with its badge, and the next time neither has one

#### Scenario: A new ending
- **GIVEN** a player who read *Solo* for the first time
- **WHEN** Recuerdos opens
- **THEN** "Finales" has the badge, and pressing it opens on *Solo*

### Requirement: The Recuerdos page can be read at a glance
What is closed on the Recuerdos page (a keepsake, an ending, a boost out of reach) SHALL be a pale row whose letters contrast with it at least 4.5 to 1. A focused boost SHALL say its price, how many points are missing when the bank does not reach, or, with every rank bought, what giving one back returns. "−" is out while the player owns no rank, and the focus never stays on it then. With every boost bought the points line says that the points are for the raft, and once everything for the raft is bought too, that all of it is.

#### Scenario: Solo, one point short
- **GIVEN** one offline player with 1 point and Soga at 2
- **WHEN** they focus Soga
- **THEN** the page reads "Cuesta 2 puntos. Te falta uno."

#### Scenario: Everything bought
- **GIVEN** a player who owns every rank, every name and everything that flies, with 12 points banked
- **WHEN** the page opens
- **THEN** it reads "Puntos: 12. Ya lo compraste todo."

#### Scenario: Solo, every boost bought
- **GIVEN** one offline player who owns every rank and nothing for the raft, with 12 points banked
- **WHEN** the page opens
- **THEN** it reads "Puntos: 12. No caben más: gástalos en la balsa."

### Requirement: A long list shows its bar
Every list of the shell that holds more than its frame shows SHALL have the kit's scroll bar at its right, at least 6 px wide and clear of the text.

#### Scenario: Solo, a long summary
- **GIVEN** one offline player whose summary does not fit its frame
- **WHEN** it shows
- **THEN** the bar stands at the right of the list

### Requirement: The page of what has been seen
The Recuerdos page SHALL have a third side, "Lo visto", behind a button of its own, with three lists: the journey's cays, each variant apart, the ways off a cay, and the people a run may meet ("Who is who"), each heading with how many of how many. A row seen SHALL show its name; one not seen SHALL read "¿?", a cay with its first mile, paler and still able to take the focus. Beside the lists the focused row SHALL say what it is and how many times, or where to look for it, and never the name of what was not seen. Under the page, in view wherever the lists are scrolled, one line SHALL say how many of how many cays, ways off and people the player has seen, used and met, and that the last two are further down; the people are the ones who remember a player from one run to the next and wait on some cay, and whoever waits on none is listed and counted only once met. The page SHALL open on its first heading with the focus on the first row not seen. It works with keys, pad and mouse, the same with exactly 1 player, offline.

#### Scenario: Solo, first look
- **GIVEN** exactly one player offline who has only stood on the sandbar and left by raft
- **WHEN** they press "Lo visto"
- **THEN** the first list reads "Cayos: 1 de 18" with *El banco de arena* by name and the rest as "¿? · milla N", the second "Maneras de salir: 1 de 15", the third "Gente: 0 de 25", the focus is on the first "¿?", and the line under the page reads "Cayos: 1 de 18 · Más abajo, maneras de salir: 1 de 15 y gente: 0 de 25"

#### Scenario: All of it
- **GIVEN** a profile that has seen every cay and every way off and met everybody
- **WHEN** the page opens
- **THEN** no row reads "¿?" and the note is "Ya lo viste todo. Ahora te toca contarlo."

### Requirement: Saving a run does not hold the game
While a run is played, the save made every few seconds, or at once after a wound or a capture, SHALL do the disk's part away from the game's own thread. It SHALL hold the run as it stood when the save began. Reading, leaving, ending or reporting the run SHALL wait for a save on its way, so nothing older is ever written over something newer. It works the same solo and for a co-op host.

#### Scenario: The last word
- **WHEN** a solo player leaves the run while a save is on its way
- **THEN** the file holds the run as it was left, marked as closed

#### Scenario: A run that ends
- **WHEN** a run ends while a save is on its way
- **THEN** no file of that run remains

### Requirement: Whose arrow it is
While two or more living teammates are on the local player's island, the pointer of each one who is out of view and on their feet SHALL carry the start of their name (8 glyphs at most, data, and more only where that is the start of another friend's name too) beside it, in the colour of their square in the crew list lightened to read over the ground; where that would touch a HUD window it carries the first letter instead, and where that would too, nothing. Arrows so near each other that a name of one would touch another's arrow or name SHALL each carry the first letter, so one friend's name never reads as the name of all. Where two friends' first letters are the same, each carries as many as tell them apart, or their number where the names are the same (coop-networking "Names aboard are told apart"); capitals and accents tell nobody apart. Every arrow is placed before any name, whoever is down first, and an arrow whose first letter would lie on another arrow or on another arrow's letter steps on along its edge, as far as any arrow steps and no farther than that letter needs, so each has its own. A whole name, of whoever is down first, is written only where it lies on none of that. With one teammate the pointer carries no name while they stand, unless the site's arrow shows without its picture ("Which arrow is which"). With exactly 1 player, offline, nothing is drawn.

#### Scenario: Three friends the same way
- **GIVEN** four players on one island and three of them far to the east of the host's view
- **WHEN** the host's HUD refreshes
- **THEN** three arrows show on the east side, each with its own friend's name in that friend's colour, and no name or arrow touches another

#### Scenario: Three friends side by side
- **GIVEN** the same three far to the south, their arrows in a row at the foot of the view
- **WHEN** the host's HUD refreshes
- **THEN** each arrow has its own friend's first letter in that friend's colour

#### Scenario: Two players
- **GIVEN** a host and one client on the island, the client out of view and standing, and the raft's arrow with its picture
- **WHEN** the host's HUD refreshes
- **THEN** the arrow has no name

#### Scenario: Solo
- **GIVEN** one offline player
- **WHEN** the raft site is out of view
- **THEN** only the raft's arrow shows, with no name

#### Scenario: Three names with one beginning
- **GIVEN** Yuni, Yoel and Yanet far to the south of the host's view, side by side
- **WHEN** the host's HUD refreshes
- **THEN** their arrows read "Yu", "Yo" and "Ya"

#### Scenario: Three friends to the east, read from the sofa
- **GIVEN** four players on one island, large letters on the host's screen, and three friends together far to the east
- **WHEN** the host's HUD refreshes
- **THEN** three arrows show on the east side, each with a name of its own

#### Scenario: Long names, down and standing, the way of the raft
- **GIVEN** four players, the raft and the three others far to the north of the host's view, two of these down with names of eleven letters
- **WHEN** the host's HUD refreshes, in either size of letters
- **THEN** each friend's arrow has at least their first letter, touches neither another arrow nor its letter, and is no more than three steps from where it points

### Requirement: Large text at sea and between islands
With "Grande" the crossing's line, the call windows and the libreta's line on the dark screen between two islands SHALL be drawn with the same 16 px letters as the other words read in a run, in rows 16 px apart. The crossing's line takes at most 360 px and three rows, a call at most 240 px and four rows (the coast guard's own three), the libreta's line at most 600 px. No word is lost, in Spanish or in English, and the crossing's line stays clear of the meters and of the raft's window. With "Normal" the three read as before. Solo: the same.

#### Scenario: A danger at sea in large letters
- **GIVEN** "Grande" and 1 player on a crossing
- **WHEN** the line calls the squall
- **THEN** it reads in large letters in a window that holds it, under the crossing's bar

#### Scenario: Every line at sea fits
- **GIVEN** "Grande"
- **WHEN** any line the crossing can show is put on its row, in Spanish or in English
- **THEN** it takes at most three rows

#### Scenario: A shout in large letters
- **GIVEN** "Grande" and 1 player on an island
- **WHEN** the coast guard's squad calls the smoke
- **THEN** all its words read in large letters inside the view

#### Scenario: The page between two islands
- **GIVEN** "Grande" and 1 player who has just landed
- **WHEN** the libreta's line shows on the dark screen
- **THEN** its header and its words read in large letters, in the middle

#### Scenario: Back to normal at sea
- **GIVEN** 1 player on a crossing with "Grande"
- **WHEN** they pick "Normal"
- **THEN** the line reads in small letters again

### Requirement: The raft's page
The Recuerdos page SHALL have a fourth side, "La balsa", behind a button of its own, with the names and the things to fly in one list, each under a heading with how many of how many. A row SHALL show the name and its price, or a check box once bought; one that cannot be paid SHALL be paler and still take the focus. Beside the list the page SHALL show the points, the raft with the focused row on it, what is said of it and what a press does; in English a name keeps its Spanish and has its meaning beside it. While a boost is still for sale the page SHALL be readable, sell nothing and say what opens it. From the moment it sells until the first purchase its button SHALL carry the badge of something new. It SHALL open on what the raft has on, or else on the first thing that can be bought, scrolled into view. On a phone the first tap on a row that can be bought SHALL only read it, and the second buy it. It works with keys, pad, mouse and touch, the same with exactly 1 player, offline.

#### Scenario: Solo, buying and taking off
- **GIVEN** exactly one player offline with every boost bought and points enough
- **WHEN** they press a name twice
- **THEN** the first press buys it and puts it on the raft beside the list, and the second takes it off and keeps it

#### Scenario: Too dear
- **GIVEN** the same player with 1 point
- **WHEN** the focus is on a name of 3
- **THEN** the page says that it costs 3 points and that 2 are missing

#### Scenario: Solo, on a phone
- **GIVEN** exactly one player on a phone with every boost bought and points enough
- **WHEN** they tap a name once
- **THEN** its line is read and nothing is bought; a second tap on it buys it

### Requirement: The raft's name in the lobby
The lobby's heading SHALL say whose raft it is by name when the host's has one, with how many are aboard, on every player's screen, and SHALL change as the host picks another on the Recuerdos page. The lobby of a run left for later SHALL say the name and the number it left with. What each player flies SHALL wave from a pole behind their figure on the lobby's raft. With no name the heading SHALL stay as it was.

#### Scenario: A host alone
- **GIVEN** exactly 1 player hosting whose raft has a name and a thing on its pole
- **WHEN** the lobby shows
- **THEN** the heading reads "A bordo de" and the name with "(1/4)", and the thing waves behind them

#### Scenario: A friend arrives
- **WHEN** a friend joins that lobby
- **THEN** their heading has the same name with "(2/4)"

### Requirement: What the group has behind it
The lobby that follows "Otra vez" SHALL say, in place of "Otro viaje con el mismo grupo.", which trip of this group is about to start and the furthest mile it got to: "Viaje 3 de este grupo. Lo más lejos: milla 45." ("Trip 3 for this group. Farthest: mile 45."); for a group that never left the first cay, "Viaje 2 de este grupo. Lo más lejos: todavía se ve Cuba." ("Trip 2 for this group. Farthest: Cuba is still in sight."); once the group has reached land, "Viaje 4 de este grupo, que ya sabe llegar.", and from its second landing on how many there are, "Viaje 6 de este grupo. Ya llegaron 2 veces." The host counts the runs that ended with them as host, in memory and in the file of a run left for later, and tells it to everybody who comes into that lobby, so every lobby says the same, that of somebody who came late or back included; whoever goes back to the title forgets it, until its host opens the run they left for later. The last mile is told only of a landing: a raft lost in the breakers got to the one before it, here, on the summary and in the profile, also one that kept mile 90 before this rule and never landed. A lobby with no run behind it says neither. Solo: exactly 1 player, offline, has no lobby and counts nothing.

#### Scenario: The second trip
- **GIVEN** a host and a client whose first run ended on the first cay
- **WHEN** the host picks "Otra vez" and the client "Al bote"
- **THEN** both lobbies say it is trip 2 of this group, and that Cuba is still in sight

#### Scenario: Somebody who sailed with another group
- **GIVEN** a client whose game had ended five runs with somebody else before it joined this host
- **WHEN** the first run with this host ends and the host picks "Otra vez"
- **THEN** both lobbies say it is trip 2 of this group

#### Scenario: Back to the lobby after the call
- **GIVEN** a client who went back to the title after the first run, and a host who then picked "Otra vez"
- **WHEN** the client joins that host again before the run starts
- **THEN** their lobby says it is trip 2 of this group, as the host's does

#### Scenario: Whoever goes home
- **GIVEN** a client in that lobby
- **WHEN** they go back to the title and host a game of their own
- **THEN** its lobby says nothing of trips

#### Scenario: A run alone
- **GIVEN** exactly 1 player, offline, whose run has ended
- **WHEN** they pick "Otra vez"
- **THEN** the next run starts, and no trip was counted

#### Scenario: A group that keeps making it
- **GIVEN** a host and a client who have landed together twice in five runs
- **WHEN** the host picks "Otra vez" and the client "Al bote"
- **THEN** both lobbies read "Viaje 6 de este grupo. Ya llegaron 2 veces."

#### Scenario: A trip in two evenings
- **GIVEN** a host and a client on their third trip together, left for later
- **WHEN** another evening they go on with it, it ends and the host picks "Otra vez"
- **THEN** the lobby says it is trip 4 of this group

#### Scenario: A host alone in two evenings
- **GIVEN** exactly 1 player hosting, on the second trip of a group whose others went home
- **WHEN** they leave it for later, go on with it alone, it ends and they pick "Otra vez"
- **THEN** the lobby says it is trip 3 of this group

### Requirement: The game opens as its window was
From its second start on, the program SHALL open on the whole screen or in a window as the game last sized it, at the same size and place, before the title is ready, and the picture it waits with SHALL have the title's own size there, enlarged by whole pixels, so that nothing moves when the title comes. On the first start, after a window on another screen, or when what was kept cannot be read, it SHALL open as a new game does and the settings size it as the title comes. The player's settings SHALL still decide. Nothing of this on a phone. The same with exactly 1 player, offline.

#### Scenario: Alone on a small laptop
- **GIVEN** exactly 1 player, offline, on a 1366×768 screen, whose game opened on the whole screen once
- **WHEN** they open it again
- **THEN** the sundown stands on the whole screen from the first moment, twice its size with black around it, and the title's buttons come up over it

#### Scenario: A window
- **GIVEN** a game last seen in a 1920×1080 window on a 2560×1440 screen
- **WHEN** it opens again
- **THEN** the window that waits has that size and place

#### Scenario: Another screen since then
- **GIVEN** a game last seen in a window on a laptop's own screen
- **WHEN** a second screen stands to its left and the game opens again
- **THEN** the title comes up on the laptop's own screen

#### Scenario: What was kept is broken
- **GIVEN** a file that cannot be read
- **WHEN** the game opens
- **THEN** it opens as the first time and leaves a good one

### Requirement: The oficio window's place
The oficio window SHALL show, beside the focused oficio's words, a picture of the place it comes from with the player's own figure standing in it, in the look they picked in "Tu pinta". What the oficio carries and what only it makes SHALL show as their items' pictures beside their lines, and each oficio SHALL stand in the list beside a tool of its trade. A closed oficio SHALL show its place in the dark with nobody in it. The window SHALL keep one size and place whatever oficio is focused, inside the picture, in Spanish and in English. It is the same with exactly 1 player, offline.

#### Scenario: Alone, choosing an oficio
- **GIVEN** exactly 1 player, offline, who picked a woman's look in "Tu pinta"
- **WHEN** they press "Jugar a solas" and go down the list
- **THEN** that same figure stands in each oficio's place, the Médico's lines have the aloe, the cloth and the serum beside them, and the window never moves

#### Scenario: A closed oficio
- **GIVEN** an install where no run has landed
- **WHEN** El Recomendado is focused
- **THEN** his place is dark and empty beside the line that says how he opens

### Requirement: The mirror of Tu pinta
"Tu pinta" SHALL show the player's figure walking in a mirror and turning round, so the look is seen from every side; a change turns it to the front. Each row SHALL have an arrow at both ends: a press on the row goes on to the next choice, and a press on its left arrow goes back, with a mouse or a finger; the left and right keys and a gamepad go both ways too. On a phone the mirror SHALL be twice as big and the arrows SHALL be buttons of their own beside the row.

#### Scenario: Going back with the mouse
- **GIVEN** exactly 1 player, offline, with "Tu pinta" open
- **WHEN** they click the hair row and then its left arrow
- **THEN** the first click shows the next hair and the second one the hair they had

#### Scenario: Seen from behind
- **GIVEN** exactly 1 player, offline, with "Tu pinta" open and the figure turned away
- **WHEN** they press the body's row
- **THEN** the figure turns to the front with its new body

#### Scenario: A press let go outside
- **GIVEN** exactly 1 player, offline, who pressed a row's left arrow and let go of the button away from it
- **WHEN** they press Enter on the row
- **THEN** it goes on, not back

#### Scenario: Alone on a phone
- **GIVEN** exactly 1 player on a phone, with "Tu pinta" open
- **WHEN** they tap the arrow at the left of the hair row
- **THEN** the hair before it shows in the mirror, whose figure still stands on its floor

### Requirement: The look of a teammate's name over their head
While a teammate's name shows over their head ("HUD layout"), it SHALL be in the colour of their square in the crew list, lightened to read over the ground and the sea, with the game's dark line around every letter. While their health is not full, the health strip under it SHALL be a framed bar 18 px wide with 2 px of health in it: green, orange from the step where the Salud row warns (50 or less) and red from its alert step (25 or less). Any health at all SHALL show at least 1 px. Neither the night nor the weather SHALL dim them. The strip SHALL end on the head's anchor and cover no hair. No name SHALL cover another: with friends side by side, whoever stands nearest the viewer keeps their name in its place and the others' go up a row at a time, each strip still on its own head. No strip SHALL lie on a name either: the name it would lie on, the nearest one's too, goes up the few pixels that clear it. No edge of the picture SHALL cut a name: at its sides the name steps aside while whoever has it is in the picture, at most half its own width, the longest name as well as the shortest; a name that an edge would cut all the same, at the top, at the bottom or at the side of a friend who has walked past it, is not drawn, and the strip stays. A solo player sees no name over anybody.

#### Scenario: A hurt friend in the rain
- **GIVEN** two players on bright sand in a squall, one of them with 12 health
- **WHEN** the other looks at them
- **THEN** the name reads in that friend's colour with a dark line round it, and the strip under it shows 2 px of red

#### Scenario: Three friends round a fire
- **GIVEN** four players, three of them hurt and a tile and a half apart
- **WHEN** the fourth looks at them
- **THEN** the three names stand one over another, every letter seen, and each strip stays over its own head

#### Scenario: One player offline
- **GIVEN** a run with exactly 1 player
- **WHEN** they are hurt
- **THEN** no name or strip shows over their head; their health is the Salud row

#### Scenario: Two hurt friends on one spot
- **GIVEN** two hurt teammates, one a few pixels behind the other
- **WHEN** the local player looks at them
- **THEN** both names are read whole, and neither strip lies on a letter

#### Scenario: A hurt friend at the edge
- **GIVEN** a hurt teammate standing 6 px from the left edge of the local player's picture
- **WHEN** their name shows
- **THEN** all of it is inside the picture, over them, and it is gone once they have walked past the edge, where their arrow is (with their name, where there is another friend to take them for: "Whose arrow it is")

#### Scenario: A friend below the picture
- **GIVEN** a hurt teammate whose name would show only its first row of pixels over the bottom edge
- **WHEN** the picture is drawn
- **THEN** no part of the name is drawn

### Requirement: The look of the wait before a run
While a run that cannot start yet is being made, the screen SHALL show the voyage's raft on a few strokes of sea over the line that says so. The raft SHALL move a step up and down with the line's dots, the strokes of the sea a step to the side with them, and nothing else SHALL move.

#### Scenario: Going on with a kept run
- **GIVEN** one player who presses "Seguir el viaje" on a late island
- **WHEN** the island is still being made
- **THEN** the raft rides over the line until it is ready, and both go together

### Requirement: The look of what a dead player reads
While a dead player watches a teammate, the line that says whether they come back and the line of what their hands can do SHALL stand in one window centred over "Mirando a:", as wide as its words, with every key and button drawn as a key, clear of "Mirando a:". A solo player has no such window: their death ends the run.

#### Scenario: Dead beside a friend
- **GIVEN** two players offline from the net on one machine, one of them dead and watching the other
- **WHEN** they look for what they can still do
- **THEN** the window of the two lines stands over "Mirando a:" with none of their words covered, and E and F are drawn as keys

#### Scenario: One player offline
- **GIVEN** a run with exactly 1 player
- **WHEN** they play
- **THEN** no such window exists

### Requirement: The look of the wait of whoever was rowed away
While a co-op player waits for the coast guard to set them ashore, the line that counts the time left SHALL stand in a window as wide as it is, over the watching line and apart from it, with the notices over it, and marks of the world SHALL keep off it. Solo never gets here: a lone player rowed away has the run's end.

#### Scenario: Rowed away
- **GIVEN** a client whose player the coast guard rowed away, watching the host
- **WHEN** the wait is counted
- **THEN** "Te sueltan en 0:48: andan buscando gasolina." stands in its own window over "Mirando a:"

### Requirement: One name for each key
A key with a name instead of a letter SHALL have the same name in every line of the game: in Spanish Mayús, Ctrl, Alt, Intro, Espacio and Tab, in English Shift, Ctrl, Alt, Enter, Space and Tab.

#### Scenario: The bar in Spanish
- **GIVEN** one player with the game in Spanish and the keys as they come
- **WHEN** a line of the run names the key that strikes
- **THEN** it says "Espacio", as "Controles" does

### Requirement: The look of a dare
While a friend within reach dares the player to rock, paper, scissors, or the player has a hand to choose, the line of "The hands on screen" SHALL stand right over the item line, in the player's letter size, with every key and button drawn as a key, and a notice SHALL stand over it. Meanwhile the item line SHALL not say that the give key gives anything, and while a hand is to be chosen it SHALL not show at all. A solo player is never dared and has no such line.

#### Scenario: Three hands and a notice
- **GIVEN** two players, one of them choosing a hand with a coconut picked in the strip
- **WHEN** a notice says that the water ran out
- **THEN** the notice stands over the three hands, each beside its key, and nothing says that a key drinks or gives the coconut

#### Scenario: The friend walks off
- **GIVEN** two players, one dared by the other
- **WHEN** the one who dared walks out of reach
- **THEN** the line goes and the item line says again what the give key does; it comes back when they do

### Requirement: The look of a lost connection
The window that says the connection with the host was lost SHALL stand over the menus' own sea and sky, darkened, and not over a black screen, and its buttons SHALL have the menus' pictures. A question's window SHALL be as tall as what it says. A solo player loses no host.

#### Scenario: The host's computer goes off
- **GIVEN** a client in a run
- **WHEN** the host goes away
- **THEN** "Conexión perdida" stands over the sea, with "Volver a entrar" and "Volver" under it, each with its picture

### Requirement: The look of the letters written with a gamepad
In the window of letters a gamepad writes with, what is written SHALL stand in a field like the one it goes to, and the line that says what each button does SHALL draw the buttons as buttons, in Spanish and in English. The same with exactly 1 player, offline.

#### Scenario: A name with no keyboard
- **GIVEN** one player with a gamepad at their first launch
- **WHEN** they write their name
- **THEN** it grows in a field over the letters, and under them X, Y and Start are drawn beside what they do

### Requirement: Words of the HUD are drawn whole
Every sign, row and window of the HUD SHALL draw its words with their accents and the caps of its keys with all their rows, in both languages and both sizes of letter. A word too long for its row SHALL be cut at its side and nowhere else.

#### Scenario: Solo, the hour of the day
- **GIVEN** exactly 1 player, offline, at noon
- **WHEN** the HUD says "Mediodía"
- **THEN** the accent is drawn whole

#### Scenario: Solo, a key on the prompt
- **WHEN** the prompt says "[E] Recoger"
- **THEN** the cap of the E has its first and its last row, and the ring of a timed hold stands level with it

### Requirement: No row holds one short word
A text of a menu, of a card or of a person that takes more than one row SHALL NOT end in a row shorter than a quarter of the others because one short word was left over: its rows break earlier. It SHALL take no more rows for it than it took. A count SHALL stay on the row of the thing it counts.

#### Scenario: Solo, the title's hint
- **GIVEN** exactly 1 player, offline, on the title
- **WHEN** the first button's hint takes several rows
- **THEN** its last row is no single short word, in either language

#### Scenario: Rows as they were
- **WHEN** a text's last row is long enough by itself
- **THEN** the text is broken where it was

### Requirement: The downloaded game breaks its rows as the tested one
The exported game SHALL carry the engine's own rules for where a row may break, so that every text takes the rows it takes in the project, and a space that never breaks holds.

#### Scenario: A count in the exported game
- **GIVEN** exactly 1 player, offline, in the exported game
- **WHEN** a recipe's row in the libreta is full after "0/3"
- **THEN** the count goes down with its thing, as in the project

### Requirement: A list shows whole rows and the whole ring
A scrolled list of a menu SHALL keep what it cuts inside its window's frame, and SHALL show the yellow ring of the row in focus on all four sides, at both ends of the list too.

#### Scenario: Solo, down a long list
- **GIVEN** exactly 1 player, offline, on the page of the keys
- **WHEN** they walk down past the last row on show
- **THEN** the row in focus has its ring whole

### Requirement: What is closed looks closed
In the dark look of a run's menu an empty check box SHALL be an empty box. A choice that is closed or waits SHALL look so before it is pressed, with words that can still be read.

#### Scenario: Solo, a box in a run
- **GIVEN** exactly 1 player, offline, in the settings of a run
- **WHEN** a check box is off
- **THEN** it is drawn as a dark box with a pale edge, and with its mark when it is on

#### Scenario: Solo, a closed oficio
- **GIVEN** a fresh profile on the oficio window
- **WHEN** the last row is closed
- **THEN** its plate and its icon are pale and "(cerrado)" can be read

### Requirement: One sign gives way whole
Where two signs of the HUD meet, one of them SHALL go whole or stand clear, and none is cut in two. Under a paper (a sign's note, a page of the libreta, the night sky) the tide mark, the compass and the journey's row go while they would be cut. Under a window open over the left side (the crafting list, a trade, a set piece, a raft's locker) the raft's chip and a companion's badge go in the same way, and the places of the others stay. A friend's name and strip go under the prompt, under the plate of what somebody points at and under the window of what somebody calls out. The plate takes a side clear of windows, bubbles and the prompt, and of the friends' names and this player's own figure where there is such a side. A bubble keeps clear of the dominoes' window.

#### Scenario: Solo, the night sky
- **GIVEN** exactly 1 player, offline, ashore with the broken compass
- **WHEN** they look at the sky with the charts
- **THEN** the journey's row, the tide mark and the compass show no half over the window, and are back when it closes

#### Scenario: A name under the prompt
- **GIVEN** two players, one of them hurt, side by side at a sign
- **WHEN** the prompt of the sign covers the name of the hurt one
- **THEN** the name and its strip are not drawn, and come back as the prompt goes

#### Scenario: A name under a call
- **GIVEN** two players ashore, one of them hurt and standing behind somebody who calls out
- **WHEN** the window of the call covers the name of the hurt one
- **THEN** the name and its strip are not drawn, and come back as the window goes

#### Scenario: Alone
- **GIVEN** exactly 1 player
- **THEN** there are no names, plates or strips of friends to give way

### Requirement: The game's own pointer
The mouse's pointer SHALL be drawn in the master palette at the whole number the window draws the 640×360 view at, and drawn again when that number changes: an arrow, a glove that points over a button, a slider, an inventory slot or a crafting row that a click works on, and a bar over a text field. Over a button that is off it SHALL be the arrow. During a run it SHALL go once the mouse has rested 3 s over nothing that a click presses, and come back as the mouse moves or clicks; in the menus it stays, also in the one that stops a run alone. It changes nothing but what is seen. The same with exactly 1 player, offline.

#### Scenario: Alone on the title
- **GIVEN** exactly 1 player, offline, in a 1920×1080 window
- **WHEN** they move the mouse over "Jugar a solas"
- **THEN** the pointer is the glove, three screen pixels to each of its own

#### Scenario: Walking with the keys
- **GIVEN** exactly 1 player, offline, in a run, with the mouse left still over the sand
- **WHEN** three seconds pass
- **THEN** the pointer is gone, and it is back as soon as the mouse moves

#### Scenario: Solo, in the menu that stops the run
- **GIVEN** exactly 1 player, offline, who walks with the keys, with the pointer gone
- **WHEN** they press Esc and move the mouse
- **THEN** the pointer is back over the menu, and stays while the menu is open

### Requirement: The picture the program opens on
While it loads, the program SHALL show the title's own picture with the logo and no other word, enlarged without blurring, so that the title comes up over the same picture.

#### Scenario: Opening the game
- **WHEN** a player opens the program
- **THEN** they see the sundown and "90 Millas" from the first moment, and then the title's buttons over it

### Requirement: The smoke inland reads as smoke
The smoke that says somebody is on the island SHALL be drawn as a small fire with separate puffs that rise, grow, lean and come apart, each with a dark edge, in the master palette, at its own size and never stretched. It SHALL stand in a small window of the HUD's, with the raft site's arrow beside it pointing at whoever keeps the fire, so that it is never taken for a fire on the sand under it. The same with exactly 1 player, offline.

#### Scenario: Solo, over the surf
- **GIVEN** one offline player with somebody unmet beyond the view's east edge, where the edge is white surf
- **WHEN** the smoke shows
- **THEN** its puffs and its fire stand out from the foam by their dark edges, and go on rising

#### Scenario: Solo, over the beach
- **GIVEN** one offline player with somebody unmet beyond the view's south edge, and a fuel drum on the sand there
- **WHEN** the smoke's sign passes over the drum
- **THEN** it reads as a sign in its window with an arrow down, and not as the drum burning

### Requirement: The look of the run's end
The run summary SHALL draw the journey as one painted strip from Cuba to Florida, to scale, with an island at each stop's mile, shown whole once the run's raft has reached it on the strip and as a far shape before that. Each total SHALL have its own picture before it, and each line under "Para el próximo viaje" the mark of what it speaks of. Each player's row SHALL show that player's own head, in the look they played with, lit when they lived and dark when they died, and at its end a picture of what they died of: the animal itself, or the cause's own picture for what is no animal. A player removed from the run shows a shadow. The window SHALL stay whole inside the 640×360 view whatever it holds: the list scrolls. Drawing only: nothing is sent, saved or changed. The same with exactly 1 player, offline.

#### Scenario: Solo, taken by a shark on island 5
- **GIVEN** exactly 1 player, offline, whose run ended at mile 52 by a reef shark
- **WHEN** the summary shows and the raft has sailed
- **THEN** the first five islands are whole and the sixth is a far shape, their own head stands dark beside "Murió (Tiburón de arrecife)", and the shark is at the row's end

#### Scenario: Four players and everything to tell
- **GIVEN** a party of four with companions, texts and prizes to count
- **WHEN** the summary shows
- **THEN** the window is whole on the screen, its buttons included, and the list scrolls

### Requirement: A boss's window
A bodied boss's bar and the hurricane's SHALL be drawn in one kind of window of the HUD's kit: a picture in its corner, the name, the bar and one line. The picture SHALL be the boss's own, named in its data, and SHALL show whether it is calm, about to hurt or out of the fight; while a boss is about to hurt, the window's edge SHALL be red. A boss that changes below a share of its health SHALL have a mark on its bar there. The hurricane's picture SHALL show whether the sea is coming up, and its bar, which is time and not health, SHALL not have the colour of health. The window SHALL be as wide from the first as the longest line it may say in the session's language, clear of the meters' window and the teammates'. Any health above none lights at least one pixel. Drawing only; the same with exactly 1 player, offline.

#### Scenario: Solo, el tigre strikes
- **GIVEN** a 1-player run on the shipwreck reef, offline, with the player near el Tigre
- **WHEN** she raises her fin to strike
- **THEN** her window shows her with her mouth open and its edge turns red, and both go back as the blow ends

#### Scenario: Furious
- **GIVEN** el Tigre under half her health, past the mark on her bar
- **WHEN** she is not striking
- **THEN** the line says she is furious in the warning colour, and the window's edge stays as it was

#### Scenario: Solo in the hurricane
- **GIVEN** a 1-player run on the storm key, offline, while it blows
- **WHEN** the sea stops coming up
- **THEN** the picture goes from a sea over the palm to a beach, and the bar goes on emptying in blue

### Requirement: A mark's words stay off what is being said
The words of a teammate's mark on a spot in view SHALL stand over the spot, else under it, else to one side, wherever they cover no bubble of the local player and no window of the HUD. They SHALL keep the side they have while nothing covers it.

#### Scenario: The player is talking
- **GIVEN** a teammate's mark on a coil of rope just behind the local player's bubble
- **WHEN** the mark is drawn
- **THEN** its words stand under the rope, and the bubble is read whole

#### Scenario: Somebody walks by
- **GIVEN** a teammate's mark whose words stand under a coil of rope because a name stood over it
- **WHEN** the name goes on
- **THEN** the words stay under the rope

### Requirement: The look of what is kept
Every row of the Recuerdos page, but for those of "La balsa", whose raft shows what is looked at, SHALL have a picture at its left end, inside the button: a keepsake and a boost their own, each cay and each way off a small scene of its own, each person their face, each ending read its stamp. A keepsake, a cay, a way off or a person that is not won, seen or met yet SHALL show its dark shape alone, and an ending not read an empty place; no picture gives a name away. The keepsake or boost looked at SHALL stand larger in a case over its words. The level, the points and the counts of "Lo visto" SHALL have, after their words, one cell for each step, the reached ones lit, as long as the row has room. Each button that turns the page SHALL have the picture of the side it leads to. The three sides SHALL have one size, in Spanish and in English, with every word whole; the list of the last runs SHALL leave out its oldest ones where it would take more rows than stand beside the keepsakes, and the side of the endings SHALL have every one of them. A press on a picture is a press on its row. Drawing only: nothing is sent or saved. The same with exactly 1 player, offline.

#### Scenario: Solo, a keepsake still closed
- **GIVEN** exactly one player offline who never killed a shark
- **WHEN** they look at the grandfather's knife
- **THEN** its row and the case show a knife's dark shape, and the words say how it opens

#### Scenario: Solo, the cays still to see
- **GIVEN** exactly one player offline who has been on the sandbar only
- **WHEN** they turn the page to "Lo visto"
- **THEN** the sandbar's row shows its hut and its palm by day, seventeen rows show each a different dark shape, and one cell of eighteen is lit after "Cayos: 1 de 18"

#### Scenario: Solo, four runs that ended in long words
- **GIVEN** exactly one player offline with two lines of record and four last runs, each ending in more than a row of words
- **WHEN** the page opens
- **THEN** the paper is as tall as its other sides, the newest runs are there, and the side of the endings has the four

#### Scenario: A cay with no picture yet
- **GIVEN** a journey with a cay whose picture nobody has drawn
- **WHEN** its row shows
- **THEN** it has the empty place, and nothing fails

#### Scenario: On a phone
- **WHEN** the page turns to "Lo visto" on a phone
- **THEN** its list and its words take the whole page, and the rows still closed are pale

### Requirement: A prize that the page keeps shows its picture there
On the run summary, the prize for cays seen, ways off used, people met or an ending read for the first time SHALL show the picture that the first of them has on the Recuerdos page.

#### Scenario: Solo, the blue hole
- **GIVEN** exactly one player offline whose run stood on the blue hole for the first time
- **WHEN** the summary shows
- **THEN** the prize "Primera vez en: el hoyo azul." has the hole's little scene

#### Scenario: Solo, two new faces
- **GIVEN** exactly one player offline who met Mirta and then Tito for the first time in this run
- **WHEN** the summary shows
- **THEN** the prize that names them has Mirta's face

### Requirement: The libreta is a notebook
The libreta page SHALL be drawn as a notebook open on its wire: the writing on the left page, the route on the right one, both as wide. A section's heading is underlined, and every heading stands in another ink than what it heads. With "Grande" the writing and the route's words SHALL be large and keep to their page. The route SHALL run between two shores over a sea that darkens with each act, with an island for each stop, dots for the way ahead and a line for the way sailed, and the party's raft where the party is, ashore or between two stops.

#### Scenario: On island 3, exactly 1 player, offline
- **GIVEN** a solo player on island 3
- **WHEN** the libreta opens
- **THEN** the writing ends before the wire and the route begins after it, the raft stands at "Milla 20", the stops behind are joined by a line and the ones ahead by dots

#### Scenario: Large text
- **GIVEN** a solo player with "Grande"
- **WHEN** the libreta opens
- **THEN** every line of the writing is in large letters inside the left page, and the route's stops are in large letters too, apart from each other

### Requirement: The map is a chart
The map page SHALL be drawn as a chart: a frame marked off, a rose with north up, the coast in ink where the map knows both the land and the water. Each landmark SHALL be a picture of its own, the same on the chart and in the legend, and no two alike. This player is a red pin with its tip on the ground they stand on, drawn over everything. Each living friend on the island SHALL be a shape of their own, by their place in the party (a square, a disc, a diamond, a triangle), in the colour of their clothes, the one of the crew list, with a dark line round it, on the ground they stand on or beside this player's pin or another friend's mark that would cover it; the legend SHALL show each shape with the friend's name, cut short where it has no room and never the same for two. The cells of one roof SHALL be marked once. When the whole island is known the sea reaches the frame; otherwise what the map does not know is blank paper. Brush, trees, cliffs and the water one stands up in SHALL each carry a pattern (dots, little crowns, strokes, short lines that lie down) that anybody can tell from its ground by how light it is, also where only the charts showed them; every clump of them SHALL show at least one stroke, however small it is and however small a cell is drawn.

#### Scenario: Just landed, exactly 1 player, offline
- **GIVEN** a solo player who has just landed
- **WHEN** they open the map
- **THEN** the ground round them shows with a red pin on it, and the rest of the chart is paper inside its frame

#### Scenario: With the charts
- **GIVEN** a solo player who carries the charts
- **WHEN** they open the map
- **THEN** the sea fills the frame, the island keeps inside it, and its hut is one picture

#### Scenario: Three friends on the island
- **GIVEN** a player with three friends on the island, one of them on the same spot
- **WHEN** they open the map
- **THEN** it shows their red pin whole and three marks of three shapes and colours, none over another, and the legend names the three

#### Scenario: Where to hide, without green
- **GIVEN** a solo player, offline, who cannot tell green from brown, on an island with patches of brush among the dunes
- **WHEN** they open the map
- **THEN** the brush they have seen is dotted, a bush of one cell too, and the dunes are plain

#### Scenario: Where to wade, whatever the eyes
- **GIVEN** a solo player, offline, who cannot tell one blue from another, with the charts of an island
- **WHEN** they open the map
- **THEN** the shallows round it have short lines and the water where one swims has none

### Requirement: What lies below is seen
Whatever scrolls SHALL show a bar beside it while it does not fit, wide enough to be seen. The libreta SHALL also say "Más abajo" at its foot while more of the writing lies below, and stop saying it at the end.

#### Scenario: A long libreta, exactly 1 player, offline
- **GIVEN** a libreta with more lines than fit
- **WHEN** it opens, and then the player scrolls to its end
- **THEN** the bar and "Más abajo" show at first, and "Más abajo" is gone at the end

### Requirement: A postcard of each cay seen
On "Lo visto", the cay in focus SHALL show a view of itself over its words, held on the page by its corners, once the player has been there; before that, the empty place it will have, and nothing of the cay. The view is the game's own picture of the cay, a pixel for a pixel, in the master palette. A way off SHALL show the little scene of its row three times the size, or its dark shape while it was never used. A person SHALL show whole, from head to feet, three times the size, as they stand in the world, or their dark shape while they were never met; the captain, who stands on no cay, shows his portrait. Every cay of the journey and each of its variants SHALL have its postcard; one that has none yet shows its little scene. The page SHALL keep its size with each of them, every word whole, in Spanish and in English, on a computer and on a phone. The postcards SHALL be in memory only while the page is. Drawing only: nothing is sent or saved. The same with exactly 1 player, offline.

#### Scenario: Solo, the sandbar again
- **GIVEN** exactly one player offline who has been on the sandbar
- **WHEN** they look at it on "Lo visto"
- **THEN** the hut with its hammock, the beach and the sea stand over its words, held by four corners

#### Scenario: Solo, a cay still to see
- **GIVEN** exactly one player offline who never saw the blue hole
- **WHEN** its row has the focus
- **THEN** the page has an empty place with its edge marked and "¿?", and the words say around which mile it is

#### Scenario: A way off
- **GIVEN** exactly one player offline who once left on the turtle and never on the dolphins' wake
- **WHEN** they go from one row to the other
- **THEN** the turtle's scene shows large and in colour, and the other's as a dark shape

#### Scenario: On a phone
- **WHEN** the fishing village's row has the focus on a phone, in Spanish or in English
- **THEN** its postcard and all its words are on the page, over the buttons

#### Scenario: Solo, somebody met and somebody not
- **GIVEN** exactly one player offline who once met Old Tomás and never Mirta
- **WHEN** they go from one row to the other
- **THEN** he stands there with his straw hat, and she as a dark shape with the shape of her headscarf

### Requirement: The night over the sky window
Behind the stars of the sky panel the night SHALL be drawn in the master palette, darker toward the top, with the Milky Way where it truly lies among them, so that it turns round Polaris with them and goes under the sea with them, and with their glints on the sea below the horizon. The panel SHALL be as tall as the sky and the rows of words it holds, at both sizes of letters, and name its keys as keys. Nothing in it is a star that can be picked. The same with exactly 1 player, offline.

#### Scenario: Alone with her charts
- **GIVEN** exactly 1 player, offline, with the panel open from her charts
- **WHEN** the sky turns
- **THEN** the Milky Way has turned as much as the stars it lies among

### Requirement: A bark in writing
A dog's bark SHALL show its word in the game's own letters on a dark plate over the dog, about its middle, on every peer that sees it, so it reads on sand, on grass and on water. A solo player sees it the same.

#### Scenario: The stray dog barks on the beach
- **GIVEN** exactly 1 player, offline, near the stray dog on the sand
- **WHEN** it barks
- **THEN** "¡JAU!" stands whole on its plate over the dog

### Requirement: Rows that break where a thing ends
When a line of the HUD takes more than one row, a short aside in brackets such as "(cabían 6)" SHALL stay on one row, and no row SHALL start with the dot that parts two things.

#### Scenario: A coconut when hardly thirsty
- **GIVEN** exactly 1 player, offline, with large letters, who drinks a coconut that gives several things
- **WHEN** the notice of what it gave takes two rows
- **THEN** each "(cabían 2)" or "(no cabe)" is whole on its row and neither row starts with "·"

### Requirement: What is coming is drawn
The crossing's strip SHALL show the shore left behind, the shore ahead (a cay, or Florida's coast over the Strait) and, on the water between them at the share of the way gone, a picture of what the viewer rides: one for each vessel, and a swimmer for whoever has no vessel left. The clouds that announce a squall SHALL run along the whole top of the view, behind every window, from the warning until the squall starts. Every picture is in the master palette. The same with exactly 1 player, offline.

#### Scenario: Solo, halfway on a raft
- **GIVEN** one offline player halfway through a raft crossing
- **WHEN** they look at the strip
- **THEN** a raft stands in the middle of it, between a dim cay on the left and a green one on the right, with a lighter water behind it

#### Scenario: Solo, the raft breaks
- **GIVEN** one offline player whose raft has broken
- **WHEN** they look at the strip
- **THEN** a swimmer is where the raft was

#### Scenario: Solo, the last crossing
- **GIVEN** one offline player who has left the last island
- **WHEN** they look at the strip
- **THEN** the shore ahead is a coast with its lights on

### Requirement: Who sleeps is seen
While this peer's own player rests with their eyes closed, a picture SHALL stand over the lines of "Eyes closed": every member of the party who rests, this player first, sat asleep in their own look and pinta at twice the size they have on the island. By the picture's people SHALL stand the fire when this player sleeps by one, a roof of palm leaves on two posts, over all of them, in a siesta or a wait for the dark in the shade, or the family's bed with its net down, which holds its sleepers, for whoever lies in it. Under them SHALL run the day's strip of the clock, its marker at the hour now. The "z" SHALL rise from this player's head. The fire, the breath and the "z" SHALL keep their own pace however fast the rest makes the world run. Nothing of the island outside SHALL be told by it. Somebody who lies down or gets up SHALL come into it or leave it at once. One offline player sees themselves.

#### Scenario: One player by their fire
- **GIVEN** one offline player who lies down at night by a lit fire
- **WHEN** their eyes are closed
- **THEN** they see their own figure asleep beside a burning fire, and the strip's marker goes along the night

#### Scenario: A friend lies down too
- **GIVEN** three players, one of them asleep by a fire
- **WHEN** a second one lies down
- **THEN** the sleeper sees both, one on each side of the fire, and "2 de 3 durmiendo. Falta" with the third one's name

#### Scenario: Solo, a siesta
- **GIVEN** exactly one offline player who lies down in the shade by day
- **WHEN** their eyes are closed
- **THEN** they see their own figure asleep under a roof, with no fire and no palm

### Requirement: The lines of the dominoes table stand in a window
While this peer's own player sits at the dominoes table, what they do, the count and how to get up SHALL stand in one window as wide as its words, under the objective's row and off the middle of the screen, and under any window of the HUD that already stands there (a friend's note, a boss's bar). A short line shown meanwhile SHALL stand under that window.

#### Scenario: Sitting down to play
- **GIVEN** two players at the table
- **WHEN** the game starts
- **THEN** both see themselves and the table with no words over them, and the three lines in the window above

#### Scenario: One player offline with a companion
- **GIVEN** a run with exactly 1 player and a companion near the table
- **WHEN** they sit down to play
- **THEN** the window says what they do and how to get up, with no count

#### Scenario: One player offline with nobody near
- **GIVEN** a run with exactly 1 player and no companion near the table
- **WHEN** they ask to play
- **THEN** no window opens, and the line says it takes somebody to play with

### Requirement: A load stands still in the dark
In the running game, the island a crossing leads to SHALL be built once the travel fade covers the host's screen, while the riders wait out of play. This is the one thing that waits for a fade, and it SHALL wait 1 s at most, whatever becomes of the fade; a press that skips the fade skips the wait. With no window, the island SHALL load right after the frame in which the crossing ended, as before.

#### Scenario: Alone, landing
- **GIVEN** one offline player whose crossing ends
- **WHEN** the next island is built
- **THEN** the screen is already covered, and the island's line reads on that same fade

#### Scenario: A stuck fade
- **GIVEN** the same crossing's end with a fade that never advances
- **WHEN** a second has passed
- **THEN** the island is built all the same

#### Scenario: Leaving meanwhile
- **GIVEN** a solo player whose screen is getting dark
- **WHEN** the run is left for the title
- **THEN** no island is built

#### Scenario: The window closed meanwhile
- **GIVEN** a solo player whose raft has crossed with a rope in its crate, and whose screen is getting dark
- **WHEN** the game's window is closed, and the run is gone on with
- **THEN** the player is on the next island, with the raft and the rope

#### Scenario: A host who did not ride
- **GIVEN** a dead host whose party has just crossed
- **WHEN** the next island is due
- **THEN** the host's screen gets dark first, as a rider's does

### Requirement: A friend's screen waits in the dark for the island
On a client, the fade that ends a crossing SHALL stay covered from the moment it covers until the host's island arrives, and a press SHALL NOT clear it meanwhile. The fade's own safety time still clears it. Once the host is gone or the run is over it SHALL clear at once.

#### Scenario: A press while the host's screen gets dark
- **GIVEN** two players whose crossing has just ended, and a host whose screen takes its whole second to get dark
- **WHEN** the friend presses a key
- **THEN** the friend's screen stays dark until the next island is on it

#### Scenario: A newcomer in that moment
- **GIVEN** the same two players
- **WHEN** a third joins before the island is built
- **THEN** all three land on it together

### Requirement: The map costs nothing to keep open
The map page SHALL work out the island's drawing only when what the map knows of it changes. A player walking on it, a page of another size or another language SHALL not work it out again. What the page shows SHALL be the same either way.

#### Scenario: A friend walks, two players
- **GIVEN** the host with the map open while a friend walks along the beach
- **WHEN** the friend's pin moves
- **THEN** only the pins are drawn elsewhere, and the island's drawing is the one made before

#### Scenario: More of the island seen, exactly 1 player, offline
- **GIVEN** a solo player's map
- **WHEN** they have seen more of the island
- **THEN** the page shows it

### Requirement: The crew list says who is after what
While a teammate's goal row names a thing to find, their block in the crew list SHALL show that thing's short name in grey in the state word's place. A state word ("Cayó", "Descansa" and the rest) takes that place whenever there is one. Solo has no crew list.

#### Scenario: Two friends
- **GIVEN** Yuni and Papo beside an empty raft site
- **THEN** Yuni's list reads "sogas" by Papo, and Papo's "cámaras" by Yuni

#### Scenario: Papo falls
- **WHEN** Papo is downed
- **THEN** his block reads "Cayó"

### Requirement: Free hands ashore are told a job
While the local player stands on an island, free and awake, and the goal row leaves them nothing to do (the others bring what is missing; another hand mends or works the raft; the launch waits for the dark; or the ready raft waits for a teammate who is away from it), the notice row SHALL name one job after a quiet spell, then another after a pause (both data). In order: a drink for the thirstiest teammate, when the player carries one and they do not; then drinks to have before setting off and for the landing, a spare plank and rope once the raft is built, food for the same, and watching the patrol boat, each player beginning one further on by their place in the party; then, with the raft ready, a fire on the shore, far from it, to draw the guard; the fishing line, for whoever has one, and never under a red tide, when what bites makes them sick; and a coconut thrown to a friend to bat. A drink is what gives at least `drink_gain` (10) of thirst once it has taken back what it takes, so neither sea water, rum nor beer is one. A job already covered by what the party carries is skipped. Each is said once an island. Nothing is said over another line, an open paper or a screen, while a raid comes or while soldiers are ashore. It changes nothing in the run. With exactly 1 player, offline, the jobs that take a friend are never named.

#### Scenario: Four friends, the raft in the making
- **GIVEN** four players and a raft site that has everything
- **WHEN** a quiet spell passes
- **THEN** the first reads only the goal row, and each of the others a job

#### Scenario: Somebody has work
- **GIVEN** a player whose goal row asks for wood
- **THEN** no job is named, however long they stand

#### Scenario: A thirsty friend
- **GIVEN** Papo's thirst at 20 with nothing to drink, and Yuni with free hands and a coconut
- **THEN** Yuni's next job is to take Papo something to drink

#### Scenario: Alone
- **GIVEN** exactly 1 player, offline, by day with the raft built and a patrol boat out
- **WHEN** they wait on their feet
- **THEN** they read, one after another, of drinks, spares and food, and never of a friend, a lookout or the decoy fire

#### Scenario: Solo, a red tide
- **GIVEN** exactly 1 player, offline, with a fishing line, waiting for the dark on a cay under a red tide
- **WHEN** they wait on their feet
- **THEN** they read of drinks and spares, and nothing sends them to fish

### Requirement: Friends complain one at a time
On each peer's screen, a teammate's spoken meter line (steps, wounds, what is killing them, swimming and water know-how) SHALL wait while another player within the tuning's turn distance (7 tiles, `game/resources/meter_voice_tuning.tres`) has a speech bubble, and SHALL be said once nobody near them is speaking, if what it speaks of still holds. The line of the screen's own player SHALL never wait for a teammate. Nothing is sent and the simulation never changes. Solo there is no teammate, so every line shows as soon as it is due.

#### Scenario: Two friends get thirsty at once
- **GIVEN** a host and a client standing side by side
- **WHEN** the thirst of both falls to 45 in the same frame
- **THEN** each screen shows only its own player's line, and the friend's line once that one is gone

#### Scenario: Far apart
- **GIVEN** a host and a client more than 7 tiles from each other
- **WHEN** the thirst of both falls to 45 in the same frame
- **THEN** both lines show at once

#### Scenario: Solo
- **GIVEN** a solo run, offline, with exactly 1 player
- **WHEN** their thirst falls to 45
- **THEN** their line shows at once

### Requirement: Who knocked at the lobby
The host's lobby SHALL say, on a line of its own, who could not come in: the other version and its own, with who has to download the game again; another copy of the same version; or the name of whoever found it full. The line SHALL go when somebody boards or leaves. A client's lobby shows none.

#### Scenario: A friend with last week's game
- **GIVEN** a host of version 0.1.900 in the lobby
- **WHEN** a friend with 0.1.850 tries to join
- **THEN** the host reads "Alguien quiso entrar con la versión 0.1.850 y la tuya es la 0.1.900. El del número más bajo tiene que bajar el juego nuevo."

#### Scenario: The fifth
- **GIVEN** four players in the lobby
- **WHEN** Quinto tries to join
- **THEN** the host reads "Quinto quiso entrar, pero ya son cuatro." and Quinto reads "La partida está llena: ya van cuatro. Cuando alguien se baje, prueba otra vez."

### Requirement: A lobby nobody reaches
After 45 seconds with nobody else aboard, the note of a host on a computer SHALL say where Windows keeps the permission it asks for only once, and that everybody needs the same version. The usual note SHALL come back when somebody boards. The run can start with one player all the while.

#### Scenario: One player waits
- **GIVEN** one player hosting, alone for 45 seconds
- **THEN** the note reads "¿No entra nadie? Busca en Windows «Permitir una aplicación a través del Firewall» y marca 90 Millas. Y tengan todos la misma versión." and "Empezar viaje" still starts the run

### Requirement: A host who has not opened yet
When nobody answers at the game this copy was in when its host left, the join screen SHALL say that the host does not answer, to press "Conectar" again at once if the game is still open (a line that dropped, and a body that waits), and to wait for them if it closed, instead of the advice for an address nobody answers at. For an address outside this house it SHALL add that a game opened again needs "Abrir por internet" pressed again. For a house's address while this device is on no network like it, it SHALL add to check the network first, because it has to be the host's. An answer (another version, a full game) is told as it is.

#### Scenario: Back too soon
- **GIVEN** a friend whose host closed the game
- **WHEN** they press "Volver a entrar" before the host hosts again
- **THEN** the join screen reads "Quien hospeda no contesta. Si la partida sigue abierta, dale a «Conectar» otra vez ya. Si se cerró, espera a que la abra."

#### Scenario: On another network
- **GIVEN** a friend who was playing at 192.168.0.20 and whose device is now on no network like it
- **WHEN** they press "Volver a entrar" and nobody answers
- **THEN** the line ends "Antes mira tu red: tiene que ser la misma que la de quien hospeda."

### Requirement: What a stop costs
"Guardar y salir" SHALL say first how many whole minutes this island has been played since it was reached or gone back to, or, under 3 minutes, that there is no better moment. A player who has played 25 minutes since they sat down, or since they last read it, SHALL read once, 8 seconds after an island begins, that it is a good moment to stop: the host and a solo player that everything up to there is saved, a guest that the host is who saves. While another window's run is in the file, so that nothing of this one is kept, the host or the solo player of this window SHALL NOT be told so, and it stays owed until the next island. A guest's game does not know what the host's file holds, so a guest reads their own line as always.

#### Scenario: Solo, 22 minutes in
- **GIVEN** exactly 1 player, offline, 22 minutes into an island
- **WHEN** they pick "Guardar y salir"
- **THEN** the window begins "Llevas 22 minutos en esta isla."

#### Scenario: Just landed
- **GIVEN** a host whose party landed a minute ago
- **WHEN** they pick "Guardar y salir"
- **THEN** the window begins "Acaban de llegar a esta isla: es el mejor momento."

#### Scenario: Solo, a second window
- **GIVEN** exactly 1 player, offline, 25 minutes into a run whose file another window holds
- **WHEN** an island begins
- **THEN** nothing says that it is saved up to there; once the file is free, the next island says so

### Requirement: Whose computer has the run
The title of a player who left a run as a guest SHALL say beside "Unirse" who hosted it and on which island it was, and that the host opens it, for 30 days or until that run ends in front of them. Picking "Hospedar partida" SHALL say so once, with "Cancelar" focused, before a new run is hosted. A party run of their own that waits is asked about instead.

#### Scenario: The wrong one hosts
- **GIVEN** one player whose last run was as Yuni's guest, on island 3
- **WHEN** they pick "Hospedar partida"
- **THEN** a window says that the run they share, if Yuni saved it, is in Yuni's game, and "Viaje nuevo" opens a lobby and is not asked again

### Requirement: Eyes close together
While this peer's own player rests (asleep, in a siesta, waiting or in the family's bed) and somebody of the party on the island is still up, the screen SHALL not be covered: the player sees the island and the HUD, and a small window under the goal reads "Con un ojo abierto…", the party count with who is missing, and how to get up. Once the whole party rests the cover closes as "Eyes closed" says, and it clears again if somebody gets up. No action prompt shows over a player who rests. Drawing only: what the rest gives, what ends it and the pace of the clock do not change. Solo the whole party is one player, so the cover closes at once.

#### Scenario: One friend still works
- **GIVEN** a host on their feet and a client who lies down to sleep
- **WHEN** the client's player is asleep
- **THEN** the client's screen shows the island and reads "Con un ojo abierto…" and "1 de 2 durmiendo. Falta" with the host's name

#### Scenario: The last one lies down
- **GIVEN** that client, asleep with one eye open
- **WHEN** the host's player lies down too
- **THEN** both screens are covered and read "Durmiendo…", and the night runs faster

#### Scenario: Solo
- **GIVEN** a solo run, offline, with exactly 1 player under the hut at night
- **WHEN** they lie down to sleep
- **THEN** the screen is covered at once and reads "Durmiendo…"

### Requirement: A palm is no roof
When a heat line falls due for a player who stands on an island's sand, under no shade, within 2.5 tiles of a palm (`palm_tiles` in the meter voices' tuning), their character SHALL say in its place that a palm gives coconuts and no shade, and name a roof or the water; where the island has no shade, the water alone. Each player says it once a run; every other heat line is the usual one. A palm gives no shade. Every peer works it out as it does the other lines. Solo the same.

#### Scenario: Solo, waiting out the heat by a palm
- **GIVEN** one offline player on the first island two tiles from a palm
- **WHEN** their Calor passes 50
- **THEN** the bubble over them says a palm line, for example "La mata de coco da coco, pero sombra na'. Un techo, o pa'l agua."

#### Scenario: Once is enough
- **GIVEN** the same player, still by the palm
- **WHEN** their Calor passes 75
- **THEN** they say a `heat_25` line

#### Scenario: Away from the palms
- **GIVEN** one offline player with no palm within 2.5 tiles
- **WHEN** their Calor passes 50
- **THEN** they say a `heat_50` line, and the palm's line is still theirs to say

### Requirement: News on the summary's buttons
A button of the run summary SHALL have the "!" badge while something new waits behind it: "Recuerdos" while the profile holds something won and not looked at, or its points buy a boost, or the raft's page has opened and sold nothing yet; "Tu oficio" and "Tu pinta" after a run that opened an oficio or a look, until that window has been opened from this summary. Each reads this install's own profile; nothing is sent. Under "Para el próximo viaje" the summary SHALL leave out a level that was 0 and is 0, and the heading with it when no line is left.

#### Scenario: Solo, a new keepsake
- **GIVEN** exactly one player offline whose run opened a keepsake
- **WHEN** the summary shows
- **THEN** "Recuerdos" has the badge, and loses it when the player comes back from that page with no points that buy anything

#### Scenario: Solo, the hard oficio
- **GIVEN** exactly one player offline whose first landing opened *El Recomendado*
- **WHEN** the summary shows, and the player opens "Tu oficio" and closes it
- **THEN** the button had the badge before and has none after

#### Scenario: Landing at level 0
- **GIVEN** a player at level 0 who lands
- **WHEN** the summary shows
- **THEN** no line speaks of the level

### Requirement: A red rag inland
While the thing somebody left far inland stands with nothing taken from it, out of the view, and this peer's player has not yet been within `seen_tiles` (9) of it with it in view, the player's HUD SHALL show a red rag waving on a pole at the view's edge, where the line from the view's centre to it leaves the band the smoke keeps to, in a small window with an arrow beside it that points the way, as the smoke's. Once an island, `line_delay_s` (9 s) after it stands and never over something the player is saying, the player SHALL say which way it lies from where they are ("Allá pa'l norte hay un trapo rojo en un palo. Alguien dejó algo.", or another of at least five ways, the one they have not said or said longest ago), in a bubble only that peer sees. On the cay where the pole that a bottle's letter tells of stands, they SHALL say that this rag is another one. What hides the smoke inland hides the rag: a screen, fog, a squall, a player at sea, held or taken. It SHALL never cover a HUD window, an arrow or the smoke. Each peer draws its own; nothing is sent and the simulation never changes.

#### Scenario: Solo, on landing
- **GIVEN** one offline player landing on island 3 with the suitcase 50 tiles north
- **WHEN** 9 s pass and they are saying nothing
- **THEN** a red rag waves at the top edge of the view and they say it is to the north

#### Scenario: Solo, seen and left
- **GIVEN** that player
- **WHEN** they walk up to it, take nothing and go back to the raft
- **THEN** the rag does not come back

#### Scenario: Two players
- **GIVEN** a host and a client, both far from it
- **WHEN** the host's player takes something from it
- **THEN** the rag goes on both screens

#### Scenario: Solo, two rags in a run
- **GIVEN** one offline player who said on one island that a red rag flies to the north
- **WHEN** another stands to the north on a later island
- **THEN** they say so in other words, and name the north

#### Scenario: Solo, on the cay of the letter
- **GIVEN** one offline player on the cay where the bottle's letter sends them to a pole with a rag, and a suitcase far inland
- **WHEN** they say where the suitcase's rag flies
- **THEN** they say that it is not the bottle's

### Requirement: Red edges on the brink
While the body whose meters the HUD shows is alive with 25 Salud or less, or 40 or less while a drain is taking it, the screen edges SHALL stay red under the HUD's windows, deeper the less is left. The red SHALL breathe slowly and never go out while it lasts, and hold steady with "Reducir destellos" on. It SHALL clear within a second once there is more. The numbers are `hurt_cue_tuning.tres`'s (`brink_*`). Solo shows it the same way with exactly 1 player, offline.

#### Scenario: Solo, dying of thirst
- **GIVEN** one offline player with no water left in them and Salud falling
- **WHEN** it reaches 40
- **THEN** the edges turn red and stay, deeper each second, until they drink or fall

#### Scenario: A remedy clears it
- **GIVEN** a player at 20 Salud with red edges
- **WHEN** a remedy takes them to 60
- **THEN** the edges are clear within a second

#### Scenario: Hurt and safe
- **GIVEN** a player at 38 Salud whom nothing is draining
- **THEN** the edges are clear

#### Scenario: Reduce flashes
- **GIVEN** a player with "Reducir destellos" on at 10 Salud
- **THEN** the edges are red and do not change from one frame to the next

### Requirement: Low in the water
The spoken lines for energy and health at 50 and at 25 SHALL have words of their own for a player who is swimming, said in their place: they ask for something that floats or a way out of the water, and never speak of sitting, resting or a remedy. The same with exactly 1 player, offline.

#### Scenario: Solo, the raft gone
- **GIVEN** one offline player swimming where their raft came apart
- **WHEN** their energy falls under 50
- **THEN** their character asks for something that floats, and does not say they will sit down

### Requirement: Work without a ring says to hold
A tap on work that lasts while the button is held and shows no ring (a paddle, a rope, a brace, a drag) SHALL say to hold the button, also to a player who has filled a ring before. In the one-press mode it says nothing, since a press is enough.

#### Scenario: Solo, a tap on the paddle
- **GIVEN** one offline player at a paddle
- **WHEN** they tap the button
- **THEN** the notice says "Mantén [E] apretá."

### Requirement: The landing says what it took
When the raft lands with fewer points than it had at sea, the notice row SHALL say once how many and that it can be mended, as soon as the row is free.

#### Scenario: Solo, a hard landing
- **GIVEN** one offline player whose raft had 52 points at sea
- **WHEN** it lands with 22
- **THEN** the notice says the landing took 30

### Requirement: Rest at sea says why not
The rest key on a crossing under way SHALL say that nobody sleeps at sea, not that it is not the hour. Whoever has landed and waits for the others, or is held by the patrol, reads neither: no hour would help them, and there is no land left to hold on for.

#### Scenario: Solo, the rest key on the raft
- **GIVEN** one offline player on a crossing
- **WHEN** they press the rest key
- **THEN** the notice reads "En el mar no se duerme: aguanta hasta tierra."

#### Scenario: Landed before the others
- **GIVEN** a player whose crossing has ended and who waits for the rest of the party
- **WHEN** they press the rest key
- **THEN** no line sends them to land, nor to an hour of the day

### Requirement: Pages wait for trouble to pass
No page of the libreta SHALL show while the viewer lies on the ground or swims on a crossing. The page on show steps aside with the time it has left and comes back after.

#### Scenario: Solo, falling with a page open
- **GIVEN** one offline player reading a page
- **WHEN** they fall to the ground and drink something in time
- **THEN** the page was away meanwhile and comes back with its time

### Requirement: The raft's list stays where it opened
The list of the raft's jobs SHALL stay open from every spot along the raft where its press is answered, and SHALL shut when the player walks off.

#### Scenario: Solo, at the raft's far end
- **GIVEN** one offline player at the end of the raft away from its jobs' own point
- **WHEN** they press to put something on it
- **THEN** the list opens and stays

### Requirement: The page with the keys follows the hand
The page that says how to play SHALL name the buttons of the device in use when it comes out, and SHALL be written again when the player changes device while it shows, keeping the time it has left.

#### Scenario: Solo, a controller picked up
- **GIVEN** one offline player who reads the page after starting on the keyboard
- **WHEN** they press a button of a controller
- **THEN** the page names the controller's buttons and goes on with its time

#### Scenario: Solo, before it comes out
- **GIVEN** one offline player whose page still waits behind the promise
- **WHEN** they change to a controller and the page comes out
- **THEN** it names the controller's buttons

### Requirement: The hurricane says what it took
When the hurricane comes in, each player on the island SHALL read on the notice row, as soon as it is free, that it took a raft that was not tied down, that its remains lie on the shore and that the sea is coming for them, or how many points it shook off a tied one; and that it tore up the stills and rain catchers, if any stood.

#### Scenario: Solo, an untied raft
- **GIVEN** one offline player with an untied raft and a solar still on the storm key
- **WHEN** the hurricane comes in
- **THEN** they read that it took the raft because it was not tied, and then that it tore up what was making water

#### Scenario: Solo, a tied raft
- **GIVEN** one offline player whose tied raft has 60 points
- **WHEN** the hurricane comes in
- **THEN** they read that it shook 25 off it and that it held

### Requirement: The raft's list opens on the tie
While the hurricane is on its way and the raft can still be tied down, the raft's list SHALL open on the tie, before the mend.

#### Scenario: Solo, a worn raft before the storm
- **GIVEN** one offline player with an untied raft of 60 points and the hurricane warned
- **WHEN** they open the raft's list
- **THEN** the tie is highlighted, with the rope it needs

### Requirement: The player finishes what they are saying
A line that the weather, a squall felt coming, the tide, the red tide, the norte, the hurricane, the wind on something worn, smoke or a rag seen far off or a landing makes the local player say SHALL wait while there is a line over their head that has not had its reading time (1.5 s and 0.07 s a glyph), and be said after it, in the order they came. A line that cannot wait (a danger, a wound, an answer, a chat phrase, the water entering the cave they are in) SHALL be said at once (a wound waits only for a line that could not wait either, and for a friend beside them who is speaking); one of the first kind that it cuts before it was up for six tenths of its reading time, all its times together, SHALL be said again after it. A line that has waited 15 s, or whose speaker can no longer speak, SHALL be dropped. When a player is taken to sea or set down on a beach, what is over their head and what waits behind it SHALL go, on every screen. This holds the same with exactly 1 player, offline.

#### Scenario: Rain while the sun's line is up
- **GIVEN** one offline player who has just said what cures a sunstroke
- **WHEN** fog comes in
- **THEN** the sunstroke's line stays its whole reading time, and then the player says the fog's

#### Scenario: A danger cuts in
- **GIVEN** a player half a second into a line about the sky
- **WHEN** they see a shark
- **THEN** the shark's line shows at once, and the sky's is said again after it

#### Scenario: Old news
- **GIVEN** a line that has waited 15 s behind others
- **WHEN** its turn would come
- **THEN** it is not said

#### Scenario: Said at sea
- **GIVEN** one offline player in the water at the end of a crossing, saying that swimming tires and there is nowhere to catch one's breath
- **WHEN** they land on the next island
- **THEN** nothing is over their head until they say something of the new beach

#### Scenario: A wound cuts in
- **GIVEN** one offline player who has just begun to say what the sky is up to
- **WHEN** something bites them and they bleed
- **THEN** what cures it is said at once, and the sky's line after it

### Requirement: Leaving a text field with the keyboard
In every text field of the menus (the name on the first launch and in "Ajustes", the address in "Unirse" and in the invitation), while it is being written in, Down and Up SHALL move the focus to what is under or over the field, if anything is, and what is written SHALL stay. Coming back to the field with an arrow key, it SHALL be written in again at once, after what was there. Esc SHALL go back from the window at the first press, as in every other window. A word that an input method is still composing keeps its keys. Solo: the one player meets it on the first launch.

#### Scenario: Solo, an English speaker on the first launch
- **GIVEN** one offline player at the window that asks for a name, the caret in the field
- **WHEN** they press Down and then Right
- **THEN** the button of the other language is focused and what they had written is still there

#### Scenario: Esc in "Ajustes"
- **GIVEN** "Ajustes" opened from the title, the caret in the name
- **WHEN** Esc is pressed once
- **THEN** the window closes and the name written is kept

### Requirement: What the guard calls out is read whole
The arrow to the raft, the arrows and names of the other players and the smoke inland SHALL keep clear of every call window on show, by the same rule they follow for a speech bubble. A call window SHALL be placed clear of every speech bubble on show, whoever is speaking, where the view has room for both. The same holds for exactly 1 player, offline.

#### Scenario: A call beside somebody who speaks
- **GIVEN** exactly 1 player, offline, somebody on the island who is speaking, and a soldier beside them
- **WHEN** the soldier calls out
- **THEN** neither the call nor the line covers any of the other

#### Scenario: The arrow to the raft
- **GIVEN** exactly 1 player, offline, and a call at the view's edge
- **WHEN** the arrow to the raft would be drawn over it
- **THEN** it waits until the call is gone

### Requirement: Marks at the view's edge keep clear of what is said
The arrow to the raft, the arrows to the other players and the smoke inland SHALL not be drawn over any speech bubble on show, whoever is speaking: the player, a friend or somebody on the island. An arrow to another player and the smoke SHALL slide along the view's edge until they are clear, and wait where there is no room; the arrow to the raft keeps its place and SHALL be hidden until the line is gone. The same holds for exactly 1 player, offline.

#### Scenario: Somebody else speaks beside a lone player
- **GIVEN** exactly 1 player, offline, who says nothing, and somebody beside them who speaks
- **WHEN** the arrow to the raft or the smoke inland would be drawn over that line
- **THEN** the arrow to the raft is hidden until the line goes, and the smoke stands clear of it or waits

### Requirement: A boss stays behind with its island
A boss's bar and the boss music SHALL go as soon as this screen's player has left the boss's island, however near the shore they left from, also while the island's creatures are at rest because nobody is ashore. A friend still ashore near the boss keeps both. Exactly 1 player, offline, the same.

#### Scenario: Solo, off with the dolphins beside the crocodile
- **GIVEN** one offline player near El Viejo, whose bar is up
- **WHEN** they leave with the dolphins
- **THEN** the bar and his music go, and the crossing's own bar is in plain sight

### Requirement: A language changed during a run reaches the screen at once
When the language is changed from a run's pause menu, the HUD's lines, the selected item's line, the objective and every row of the pause menu, the skills' levels included, SHALL be in the new language at once, with no need to move, pick anything, open the menu again or close it: at sea the crossing's strip and its line too, the companions, the storm and a boss by name, the libreta's card with the pages that wait behind it, and the quick-chat wheel. Whatever people, boxes, trades, set pieces and the capture's scene say from then on SHALL be in the new language. What was already said (a notice, a bubble, a note), and a notice that already waits its turn on the row, SHALL keep the words it was written in. The same with exactly 1 player, offline.

#### Scenario: Solo, from Spanish to English
- **GIVEN** exactly one player offline with the pause menu open in Spanish
- **WHEN** they pick English in the settings
- **THEN** the menu's levels, the objective and the line of what is in their hand read in English

#### Scenario: Solo, at sea
- **GIVEN** exactly one player offline on a crossing, with "¡Amárrate, que ahí viene!" on the sea's row and the game paused
- **WHEN** they pick English in the settings
- **THEN** the row reads "Tie yourself down, here it comes!" with the menu still open

#### Scenario: Solo, on the first page
- **GIVEN** exactly one player offline on their first run, with the promise on the libreta's card and "Cómo se juega" waiting behind it
- **WHEN** they pick English in the settings
- **THEN** the promise reads in English at once, and the page after it is "How to play"

#### Scenario: Solo, Ramón afterwards
- **GIVEN** exactly one player offline who changed Spanish for English in the middle of a run
- **WHEN** they talk to Ramón
- **THEN** he answers in English, and what he trades is listed in English

### Requirement: The logbook fills its page
The logbook of Recuerdos SHALL list the last seven runs, or as many as there are when they are fewer. Beside the keepsakes, where a long cause of death takes two rows, the oldest SHALL be left out so that every line shown is whole; where the page scrolls all seven show. The same with exactly 1 player, offline.

#### Scenario: Solo, ten runs
- **GIVEN** exactly one player with ten runs in their profile, each told in one row
- **WHEN** they open the logbook
- **THEN** the seven newest are listed, newest first, and none is cut

### Requirement: The picture always fits its window
Whatever word of the window's size is lost on the way to the engine, the picture SHALL be at the largest whole scale the window it is in allows within a second, in a paused game too, with no touch of the player's, and a line of it SHALL be left for a fault report. A window that was mended SHALL still not go under 640x360. The same with exactly 1 player, offline.

#### Scenario: The whole screen opens on a busy computer
- **GIVEN** a game kept on the whole screen of 1920x1080, and the last change of size as it opens lost, so the picture is fitted to 1920x1056
- **WHEN** the title has been on the screen for a second
- **THEN** the picture is three times the view and reaches the four edges

#### Scenario: Solo, the whole screen from the pause menu
- **GIVEN** exactly one player offline who switches the whole screen on from the paused game's settings, and the last change of size lost
- **WHEN** a second has gone by, the menu still open
- **THEN** the picture reaches the edges there too

### Requirement: The goal while a friend is on the ground
While a friend lies downed on the same island, the objective row of the one who is to go SHALL read "Dale agua a <name> · N s" when something in their bag would stand the friend up, and "Búscale agua a <name> · N s" when nothing would (on the journey's last island, that there is no water there: "No water on the last island"), N the seconds the friend has left, in the color of a warning. One player goes for each fallen friend: somebody with such a drink before somebody without; of those with one the nearest, of those without by their place at the raft. The others keep their own goal. While a hurricane is announced the friend comes before its goals; while it blows, only a friend under cover (the same roof or another) with the drink in the bag of the one who goes, and otherwise the hurricane's goal stands; a friend who lies out in the wind is passed over then and takes nobody's cup. With exactly 1 player nobody else can fall, and the row while they are down themselves is unchanged.

#### Scenario: Two friends and no drink
- **GIVEN** a run of two, Mari with an empty bag
- **WHEN** Yuni goes down with 87 s left
- **THEN** Mari's row reads "Búscale agua a Yuni · 87 s"

#### Scenario: A cup in hand
- **WHEN** Mari picks up a cup of clean water
- **THEN** her row reads "Dale agua a Yuni" with the seconds left, and once Yuni is up it goes back to the raft

#### Scenario: One of three goes
- **GIVEN** three friends, one down, the farther of the other two with a cup
- **THEN** the one with the cup reads that goal and the other goes on with the raft

#### Scenario: Alone
- **GIVEN** exactly 1 player, offline
- **THEN** the row never names a friend

#### Scenario: Under the same roof in the hurricane
- **GIVEN** two players under a roof while the hurricane blows, one of them down
- **THEN** the other reads "Dale agua a" and the name with a cup of water in the bag, and "Aguanta aquí a que pase" without one; with 1 player the row is the hurricane's

### Requirement: The game speaks to who the player is
Each screen SHALL read its texts for its own player: a woman when their body, or before a run the look picked in the seat they sit in, is a woman's; in a lobby whoever picked none has the look the host dealt them. A change of body in "Tu pinta" SHALL change the words at once, and changing it back SHALL change them back. It works the same with exactly 1 player, offline.

Whoever gave no name SHALL be shown as "Balsera" when she is a woman and "Balsero" when he is a man, with the same number, on every screen; the name in the settings and in the party's list stays "Balsero". Where a run writes down somebody who is no longer there (a kept co-op run, a guest's own part of one, a player removed after a drop), it keeps the name as it was shown. A name somebody wrote stays as it is.

In the run's summary, each player's nickname and the line of how they arrived or were lost SHALL be in that player's form, and the title of the ending where only one arrived SHALL be in the form of the one who did.

The window where a trade is picked, and the endings kept in "Recuerdos", SHALL draw the player's own seat's look when they picked none, and in a lobby the one the host dealt them (coop-networking "Nobody is dealt a friend's hair").

#### Scenario: Solo, there and back
- **GIVEN** exactly one offline player with no name of their own, in the title's Ajustes
- **WHEN** they pick a woman in "Tu pinta", and later a man
- **THEN** the name reads "Balsera", and later "Balsero"

#### Scenario: A man and a woman in one raft
- **GIVEN** a run with a man and a woman
- **WHEN** her character says she is soaked
- **THEN** both screens read it in her form

#### Scenario: The only one who arrived
- **GIVEN** a run where only a woman landed
- **WHEN** the summary opens on a man's screen
- **THEN** the ending is called "Sola"

#### Scenario: A hair dealt by the host
- **GIVEN** a client in the lobby who picked no look and whose usual hair is on somebody else
- **WHEN** they open "Tu oficio", and then "Recuerdos"
- **THEN** both draw them with the hair they have on the lobby's raft

### Requirement: Labels for everybody
The menus SHALL name no player in one gender. The title's row for one player reads "Jugar a solas" (it was "Jugar solo"), and whoever hosts is "quien hospeda" (it was "el anfitrión"). A teammate's state word reads "Murió" (it was "Muerto"), "Sin conexión" (it was "Desconectado"), "Cayó" (it was "Caído"), and "Preso" or "Presa" in that teammate's own form. The radio contest offers its prize to "the first raft that calls in" (it was "the first balsero who calls").

#### Scenario: The title
- **WHEN** the title screen opens in Spanish
- **THEN** its row for one player reads "Jugar a solas"

#### Scenario: A teammate's state
- **GIVEN** a run with a man and a woman
- **WHEN** she is downed, and later the coast guard has her
- **THEN** his crew list reads "Cayó", and later "Presa"

### Requirement: Each fallen friend gets a friend of their own
With more than one player on the ground, the goal row SHALL send a different standing player for each while there are enough, the one with the least time left first: somebody with a drink that stands them up before somebody without; of those with one the nearest, of those without by their place at the raft, so nobody's row changes as they walk off to look for water; whoever is left over reads the usual goal. With exactly 1 player nobody is sent.

#### Scenario: Two down, two standing
- **GIVEN** four players, one down with 30 s and one with 80 s, and one of the others with a cup of water
- **THEN** the one with the cup reads the name of the friend with 30 s and the other reads the other name

#### Scenario: Solo
- **GIVEN** exactly one player, offline
- **THEN** the row is the raft's

### Requirement: Who has the rest is counted without the viewer
When the missing materials are in others' bags, the row SHALL name the friend if exactly one other player can bring them, and say "Otros" ("Others") otherwise, for a viewer who is dead or caught too. Solo this row never shows.

#### Scenario: Watching two friends
- **GIVEN** three players, one of them dead, and everything in one friend's bag
- **THEN** the dead player reads "Otros traen lo que falta"

### Requirement: A friend who comes back keeps their place
A player who drops and comes back SHALL take their own place in the raft's errands again on every screen, so nobody's errand changes, on a raft site laid after the landing too, where the places go by peer id. Solo there are no places.

#### Scenario: A guest's line drops
- **GIVEN** two players, the guest sent for the tubes
- **WHEN** the guest drops and comes back
- **THEN** the guest is still sent for the tubes

### Requirement: The hurricane's toll waits until it breaks things
What the hurricane took SHALL be counted from when it breaks things on that peer, so a guest whose sky runs ahead reads it too. Solo it is the moment the storm comes in.

#### Scenario: A guest a moment ahead
- **GIVEN** a guest whose sky blows before the host's, and an untied raft
- **WHEN** the host's storm comes in
- **THEN** the guest reads that the hurricane took the raft

### Requirement: The arrows stay in the row
In every menu window, left and right SHALL move the focus to the control drawn beside it in the same row, if there is one, with the arrows and with a gamepad's cross. In "Cambiar teclas" up and down SHALL go along the column of keys or of gamepad buttons.

#### Scenario: The row under the volume
- **GIVEN** exactly 1 player, offline, in Ajustes with "Sonido" focused
- **WHEN** they press right, and then left twice
- **THEN** the focus goes to "Contar un fallo", back to "Sonido" and to "Comodidad"

#### Scenario: Music softer and louder
- **GIVEN** 1 player in the "Sonido" window with the "+" of "Música" focused
- **WHEN** they press left
- **THEN** the focus is on the "-" of "Música"

#### Scenario: A key and its button
- **GIVEN** 1 player in "Cambiar teclas" with the key of "Correr" focused
- **WHEN** they press right, and then down
- **THEN** the focus goes to the gamepad button of "Correr", and then to the button of "Agacharse, bucear"

### Requirement: A list goes where its highlight goes
In the libreta left and right SHALL bring the note they light into view, so that Enter never changes one the player does not see. Changing a note, or anything written anew on the page meanwhile, SHALL leave the lit note where it is: what is written over it makes the page longer and does not push it down, and with the note further down than what is in view nothing on show moves. When up and down have taken the page away from the lit note, Enter SHALL bring it back into view and change nothing, and the next Enter changes it. A list that scrolls to its end SHALL show its last row whole, with the tails of its letters.

#### Scenario: The notes at the foot of the page
- **GIVEN** exactly 1 player, offline, whose libreta holds notes and does not fit its page
- **WHEN** they open it and press right
- **THEN** the page scrolls to the first note, which is lit

#### Scenario: A note ticked with the keyboard
- **GIVEN** exactly 1 player, offline, with the last note of a long page lit
- **WHEN** they press Enter
- **THEN** the page stays where it is, and the note is lit and shows its tick

#### Scenario: A day written while a note is lit
- **GIVEN** exactly 1 player, offline, with the last note of a long page lit
- **WHEN** a day, an errand or a thing to make is written over the notes
- **THEN** the note is at the same height on the screen, lit

#### Scenario: Solo, scrolled away from the note
- **GIVEN** exactly 1 player, offline, with a note lit who scrolled up until it was out of view
- **WHEN** they press Enter twice
- **THEN** the first press shows the note as it was, and the second ticks it

#### Scenario: The end of the summary
- **GIVEN** a solo run that ended, with a libreta longer than the list
- **WHEN** the player scrolls the summary to its end
- **THEN** a "g" in the last row has its tail

### Requirement: The invitation copied last
The lobby's button SHALL say "Copiada" only until the host comes back from "Desde otra casa", where the other invitation may have been copied over the first.

#### Scenario: Both invitations
- **GIVEN** a host alone in the lobby who pressed "Copiar invitación"
- **WHEN** they open "Desde otra casa", copy the invitation there and come back
- **THEN** the lobby's button reads "Copiar invitación"

### Requirement: The goal follows another way off
While the raft is not built, or stands too worn to be let go, the goal row SHALL follow a carrier that somebody has begun to free, feed or mend, if it takes everybody alive still on the island, whoever is on the ground or held by the guard included: once ready, to leave on it (or to wait for the hurricane or the dark, as with the raft). Before that, and only while no raft is built, the raft site holds nothing and the party does not yet carry all that the raft's first stage takes, it reads what the carrier still takes, counting what the party carries, or, once that is in hand, to take it there for whoever carries some of it, and that the others have the rest for whoever carries none. The arrow leads to it.

#### Scenario: A lone player mends the launch
- **WHEN** a lone player has bailed out the stranded launch and has no nails
- **THEN** the row reads "La lancha: 0/4 clavos" and the arrow leads to the launch
- **AND** once it is mended the row reads "Vete en la lancha"

#### Scenario: The raft is already begun
- **WHEN** the raft site holds a tube and the launch is only bailed out
- **THEN** the goal is still the raft

#### Scenario: Not everybody fits
- **WHEN** three players are ashore, one of them on the ground, and La Vieja, who carries two, is cut loose
- **THEN** the goal is still the raft

#### Scenario: The raft's first stage is in the bag
- **WHEN** a lone player who carries 2 tubes and 1 rope cuts La Vieja loose
- **THEN** the row still reads "Lleva to' pa' la balsa"

#### Scenario: A friend has the nails
- **WHEN** two friends are ashore, the launch is bailed out, and one of them carries its four nails and the other nothing
- **THEN** the first reads "Lleva to' pa' la lancha" and the other that their friend brings the rest

#### Scenario: A raft too worn to leave
- **WHEN** a lone player's raft stands at 18/100 and the launch beside it is ready
- **THEN** the row reads "Vete en la lancha"; with the raft at 40/100 it still reads to mend the raft

### Requirement: What was said of the island stays there
When a player sets off, any hint about the island's ways off or the fork ahead SHALL leave the screen, with the pages still to come. It is each player's own: the others ashore keep theirs.

#### Scenario: Leaving while a hint is on show
- **WHEN** a lone player boards the launch while the notice row tells of the arrow beside the raft
- **THEN** the row is empty of it at sea

### Requirement: The sail and the breeze
With a sail fitted, on an island that has the crossing under sail, the raft's launch prompt SHALL say whether the breeze that shortens the crossing further is blowing; the sail pulls without it. Where whoever boards could ride the Gulf Stream (escape-routes "Ride the Gulf Stream") it says nothing of the breeze, which would not shorten that crossing. It never refuses the launch.

#### Scenario: A calm morning
- **WHEN** a lone player stands at a raft with its sail up and no breeze blows
- **THEN** the prompt adds "Con brisa llegas más rápido."

#### Scenario: Solo, the Gulf Stream is shorter
- **WHEN** a lone Maestro with compass and charts stands at a raft with its sail up on the last bar, in a calm or a breeze
- **THEN** the prompt says nothing of the breeze

### Requirement: The notice row is read over a window
The notice row SHALL be drawn over the crafting list, the set-piece panel and every other window that stands over the bag, so both rows of a line are read whole while one is open. Exactly 1 player, offline, the same.

#### Scenario: Solo, a refused choice
- **GIVEN** exactly one offline player with a set piece's panel open and a line of two rows on the notice row
- **WHEN** both are on the screen
- **THEN** no part of the line lies under the panel

### Requirement: A raft mended first needs no telling
What the landing cost the raft SHALL NOT be said once the raft has more points than it landed with: whoever mended it knows both that it was loose and how it is mended.

#### Scenario: Solo, mended before it was said
- **GIVEN** one offline player whose raft landed with 70 points of the 100 it had at sea, the notice row taken
- **WHEN** they mend it before the row is free
- **THEN** the row never says what the landing cost it

### Requirement: The hurricane is announced once
What the player says the first time ever they see the hurricane SHALL NOT repeat what they say as it comes in, in Spanish or in English.

#### Scenario: Solo, the first hurricane
- **GIVEN** one offline player who has never seen the hurricane
- **WHEN** it comes in
- **THEN** one line says it is here and where to go, and the next says something else

### Requirement: Heat at sea
On a crossing a player's spoken lines for Calor, a burn and sunstroke SHALL NOT send them to a roof, to a tree's shade or into the water, nor ask for anything of the bag, which cannot be used on a crossing; what cures ashore is left for the shore. A burn told by night keeps the night's words ("The body knows where the water is"). Ashore the usual lines are said. A speaker with their own set of lines keeps it. The same with exactly 1 player, offline.

#### Scenario: Solo, noon in the middle of a crossing
- **GIVEN** exactly 1 offline player on a raft with no awning, at noon
- **WHEN** their Calor rises past 50
- **THEN** their character says a line of the crossing's own, and none that names a roof, a palm or a coconut

#### Scenario: Solo, burnt at sea
- **GIVEN** the same player, with aloe in the bag or without
- **WHEN** the sun burns them by day
- **THEN** the line asks for nothing out of the bag, and sends them to no shade

### Requirement: Toc, toc
When nobody answers at a public address, the join screen SHALL offer "Toc, toc". It opens a window that says what it does, and asks nothing before a press. That press has the friend's router asked, and the friend writes their public address unless the router told it. "Copiar toc, toc" copies a message for the host and the window waits, saying what is missing and that the message serves for ten minutes, until the friend is in, the wait ends or they press "Volver", which closes the port again. In the window about other houses, for the host in the lobby or in a run, "Pegar toc, toc" takes that message out of whatever was copied, and so does the field where the public address is written, which keeps the address it had. The window then says that the friend's house is being called, and then that they are in, or why the game would not have them. A text that is no "Toc, toc" is said to be so, an invitation pasted there and a "Toc, toc" pasted on the join screen are each said to belong in the other window, and when a friend has the host's own public address the host is told what a friend in the same house types, or which invitation to send them where this computer's address at home is not known. A public address, a text or a focus the player has gone on to is not taken from them when the router answers. Solo never sees any of it.

#### Scenario: The whole way, exactly 1 player hosting
- **GIVEN** exactly 1 player hosting and a friend who got no answer at the host's public address
- **WHEN** the friend copies their "Toc, toc" and the host pastes it
- **THEN** the friend's window gives way to the lobby and the host's window says they are in

#### Scenario: Not what was asked for
- **WHEN** the host pastes their own invitation, or any other text
- **THEN** the window says what it is, and nobody is called

#### Scenario: Pasted where the address goes
- **GIVEN** a host with their public address written
- **WHEN** they paste the friend's whole message into that field
- **THEN** the friend's house is called and the field still holds the host's address

#### Scenario: The same message, after leaving
- **GIVEN** a friend who came in this way and is gone
- **WHEN** the host pastes the same message again
- **THEN** the friend's house is called again, and the window does not say they are in

#### Scenario: In as far as the game
- **GIVEN** a friend with another version of the game
- **WHEN** the two houses meet
- **THEN** the host's window says that somebody with another version wanted to come in, and which

#### Scenario: Giving up
- **GIVEN** a friend waiting
- **WHEN** they press "Volver"
- **THEN** the port in their router is closed and the join screen is as before

### Requirement: What changes on the screen says so
A piece of the HUD or of the run menu that changes SHALL say so with one small motion or one held colour, and then be still. A motion SHALL move the drawing only, in whole pixels: the piece's rect, its size, its words, how long they show and the press it takes are the final ones from the first frame, and a piece that leaves is gone for the game at once while a copy of its picture thins out within 0.15 s. Words SHALL move at most 4 px and be at rest within 0.15 s; what goes from one place to another (the interact prompt, a speech bubble, a card or a line that makes room) goes the whole way, and is at rest within 0.15 s too, but for the window of a boss or of the hurricane, which gives way in steps over about a quarter of a second and goes back up the same way once the paper that stood there has left. One change SHALL have one motion, a value shown for the first time is no change, and no motion repeats for something that did not change: with nothing happening, nothing on the HUD moves but what a rule names (a critical meter, a cure a player needs, the chevrons of a called danger). Motions go on while a solo run is paused, so its menu moves too. With "Reducir destellos" on, blows do not shake and no colour blinks; slides, pops and held colours stay. Drawing only, on this peer only.

#### Scenario: Solo, at rest
- **GIVEN** a solo run, offline, with exactly 1 player who stands still for 2 s after the last change
- **WHEN** the HUD is drawn
- **THEN** every piece is drawn on its own rect and no motion runs

#### Scenario: Solo, a press during a motion
- **GIVEN** a solo run, offline, with exactly 1 player
- **WHEN** a panel opens and the player presses a key on its first frame
- **THEN** the panel takes the press as if it were at rest

### Requirement: Paper slides in and out
The libreta's card and a sign's note SHALL slide in 4 px from under the top rows, or from below where the card sits at the foot of the screen, and slide out the same way as they thin out. A page that follows another on the card SHALL be a short sideways flick. The note under the top rows SHALL pop in and thin out. The same note asked for again while it shows SHALL not move. A card that has to make room SHALL walk to a place near it, and leave and enter for a far one. The time a page can be read SHALL not change. Solo the same.

#### Scenario: Solo, the first page of an island
- **GIVEN** a solo run, offline, with exactly 1 player who lands on an island
- **WHEN** the libreta's card comes up
- **THEN** it slides down into its place within 0.1 s, stays its whole reading time, and then slides up as it thins out

#### Scenario: Solo, a sign closed at once
- **GIVEN** a solo player, offline, with a sign's note open
- **WHEN** they press interact
- **THEN** the note is closed on that frame, the player can walk on, and its paper thins out behind

### Requirement: The raft's bar takes a blow
When the vessel on the raft chip loses 3 points or more at once, the chip's bar SHALL show the lost part in the alert red (in cream over a red bar), hold it 0.4 s and drain it over 0.5 s, as the health bar does, and the chip SHALL shake 1 px for 0.2 s. A slower loss only trails. A repair of 3 points or more SHALL show its gained part in green for a moment, and the pip of a piece just fitted SHALL drop into its place in the sun yellow. The words and the filled part SHALL be the true value from the first frame. Another vessel, another maximum, or a chip that was hidden is no blow; the raft on the beach after a landing is another vessel than the one that crossed, so what the landing wore off is none. With "Reducir destellos" on the chip does not shake. Each peer draws it from the state it holds. Solo the same.

#### Scenario: Solo, a rock hits
- **GIVEN** a solo player, offline, on a raft at 100 of 100
- **WHEN** a rock takes 40
- **THEN** the chip reads "Balsa 60/100" at once, shakes for 0.2 s, and the 40 points stay red on the bar for 0.4 s and then drain

#### Scenario: Solo, bringing up the raft
- **GIVEN** a solo player, offline, whose raft is hidden behind a screen at 90 and is at 60 when the screen goes
- **WHEN** the chip shows again
- **THEN** it reads 60 with no lost part and no shake

#### Scenario: Solo, the next island
- **GIVEN** a solo player, offline, whose raft reaches the next island at 52 and is beached at 22
- **WHEN** the chip goes from the sea's reading to the beach's
- **THEN** it reads 22 with no lost part and no shake

### Requirement: The goal and the hour are felt
A new goal in the objective row SHALL pop in and be sun yellow for 1.5 s; a goal whose count moved SHALL only pop; the same goal back after a paper or a screen covered it SHALL do neither. While the screen fades the row waits, and says it once the screen is clear. A new word for the part of the day SHALL pop, and be orange for 3 s at dusk and at night; at dawn it is sun yellow for 3 s and still, beside the day's number that turns. The weather's window SHALL drop into its place when it comes up, pop when it names something else, stand still while it counts down, and thin out when it goes. The first goal, day and part of the day shown after the HUD is bound are no change, and nor is the same goal, day or part of the day in another language. Solo the same.

#### Scenario: Solo, the count and the goal
- **GIVEN** a solo player, offline, whose goal reads "Arma la balsa: 0/2 cámaras"
- **WHEN** they pick up one tube, and later have both
- **THEN** the row pops at 1/2 in its own cream, and pops in sun yellow when the goal is another one

#### Scenario: Solo, night falls
- **WHEN** a solo player, offline, sees the dusk end
- **THEN** "Noche" pops into the clock row and is orange for 3 s

#### Scenario: Solo, a note covers the goal
- **WHEN** a solo player, offline, opens a sign and closes it with the same goal
- **THEN** the goal is back with no pop and no colour

### Requirement: Panels come from their side
The crafting list and the panels that open in its place SHALL slide in 4 px from the left, the side they hang on; the item card, the run menu, its views and a question over a menu SHALL slide up 4 px; the quick-chat phrases SHALL open out from the middle of their wheel. Each is at rest within 0.1 s, and the dark behind a menu comes in three even steps meanwhile. Focus and presses SHALL be live from the first frame, and closing SHALL take one frame. Solo the same.

#### Scenario: Solo, the run menu
- **GIVEN** a solo run, offline, with exactly 1 player
- **WHEN** they open the run menu
- **THEN** the run is frozen and "Seguir" has the focus on the first frame, and the menu slides up as the dark comes in

#### Scenario: Solo, the bench
- **WHEN** a solo player, offline, opens the crafting list and closes it on the next frame
- **THEN** it is gone on that frame

### Requirement: A boss's bar arrives
The window of a boss's bar and the hurricane's SHALL grow from its middle to its whole width in 0.2 s, and then show its picture, its bar and its words. What a blow took SHALL stay in cream on the bar for 0.4 s and drain over 0.5 s; the hurricane's bar is time and takes no blow. Its picture SHALL step back 2 px at a blow, and 2 px forward as the boss opens its jaws, and be back in its place within 0.15 s. When a boss becomes enraged its window SHALL shake 1 px for 0.3 s; any other new line under a bar pops. A window that goes, because its boss is far, or slain, or the hurricane has passed, SHALL thin out in 0.3 s; after a last blow it first shows what that blow took, with the picture of a boss out of the fight and no line. Until the stroke of that last blow is seen to land (art-pass "A swing, then its blow") the window SHALL stand as it was. The bar's filled part SHALL be the true share from the first frame. With "Reducir destellos" on nothing shakes. Each peer draws it from the state it holds. Solo the same.

#### Scenario: Solo, the tiger shark comes near
- **GIVEN** a solo player, offline, on a cay the tiger shark circles
- **WHEN** it comes within 18 tiles
- **THEN** its window grows from the middle and then shows its picture, its name and what it does

#### Scenario: Solo, the last blow
- **GIVEN** a solo player, offline, and a boss with 10 points of health left
- **WHEN** a blow kills it
- **THEN** its bar shows the lost part in cream, thins out and is gone within a second, and leaves nothing behind

#### Scenario: Solo, the bar does not tell first
- **GIVEN** a solo player, offline, who swings at a boss with its last health
- **WHEN** the arm is still drawn back
- **THEN** the bar, its picture and its line are as they were, and the bar empties as the stroke lands

### Requirement: A squall's clouds come down
The clouds along the top of the view that announce a squall SHALL come down from over the view in 2.5 s, move west 3 px a second while they show, and lift out of it in 1.2 s once the squall is here or gone, all in whole pixels. A player who comes in with the squall already announced SHALL find them in their place. Each peer draws them from the sky it holds. Solo the same.

#### Scenario: Solo, a squall is announced
- **GIVEN** a solo player, offline, under a clear sky
- **WHEN** a squall is announced
- **THEN** its clouds come down over the top of the view and move west until it is here

### Requirement: An arrow that comes up nudges
The raft-site arrow SHALL nudge 2 px the way it points, twice within half a second, when it comes up because the site left the view (or was out of it when the run's screen came up, or it turned to another thing off the screen, as a roof before the hurricane), and then stand still. While the screen fades it waits, and nudges once the screen is clear. It SHALL not nudge when it comes back from under a window, a screen or a list, nor again within 4 s of the last time. A teammate's pointer SHALL nudge once when that teammate leaves the view. Their rects SHALL not move. Solo, the raft-site arrow does all of this and there are no pointers.

#### Scenario: Solo, walking off
- **GIVEN** a solo player, offline, with the raft site in view
- **WHEN** they walk until it is out of view
- **THEN** the arrow comes up at the frame, nudges twice towards the site and stands still

#### Scenario: Solo, back from the crafting list
- **GIVEN** a solo player, offline, with the arrow on show
- **WHEN** they open and close the crafting list
- **THEN** the arrow is back and does not nudge

### Requirement: A status that begins hops
When a status row comes up in the meters window its icon SHALL hop 2 px twice in 0.4 s, and its word SHALL be cream for that long before it takes its colour. With "Reducir destellos" on the word has its colour from the first frame. A status a body already has when the HUD is bound to it does neither. Solo the same.

#### Scenario: Solo, a cut
- **WHEN** a solo player, offline, starts to bleed
- **THEN** the "Sangrando" row comes up, its icon hops twice, and its word goes from cream to red

### Requirement: A run begins and ends on a page turned
In the game itself, every change between a menu and a run SHALL go through the screen fade in the travel colour: into a run (solo, "Otra vez", a run gone on with, a lobby's start, a join under way), and out of a run or its summary (to the title, to a new lobby, to the host-lost screen). The screen as it was darkens, the next one already stands and works under it, and that one comes up: 0.95 s, 0.2 s after a press. From one menu to another there SHALL be no fade, and the host-lost screen stands over it, in plain sight and taking presses from its first frame. What a player reads first in a run, the libreta's first page and a line somebody says, SHALL wait with all its time until the first picture is clear. The page is each peer's own: nothing waits for it, nothing is sent, and no peer waits for another's. A shell that is not the game itself (a test's, a bot's, a recording's) SHALL turn no page unless it is told to. Exactly 1 player, offline, gets all of it.

#### Scenario: A solo run begins
- **GIVEN** the title and exactly 1 player, offline
- **WHEN** they start a run alone
- **THEN** in that frame the run is on with its balsero on the beach, the menu darkens as it was, and the island is clear 0.95 s later

#### Scenario: The first page of the libreta
- **GIVEN** a solo run that has just begun, with a page written on the libreta's card and a line said by the balsero
- **WHEN** the screen is still dark
- **THEN** neither is on show and neither has lost any of its reading time; both come with the clear screen

#### Scenario: Home from a run
- **GIVEN** a solo player in a run, or on its summary
- **WHEN** they go back to the title
- **THEN** the title is there in that frame under a page that clears by itself, and opening Ajustes from it has none

#### Scenario: Nobody waits for a teammate's page
- **GIVEN** a host and a client, the host's fade standing still over a dark screen
- **WHEN** the run starts, ends, and the host picks "Otra vez"
- **THEN** the client's run, summary and new lobby come when they always did, each on a page of its own that clears; one still reading their summary has no page turned under them, and goes on a page of their own at "Al bote"

#### Scenario: The same run under it
- **GIVEN** the same solo run started twice from one seed, with and without a page
- **WHEN** half a second passes
- **THEN** the island, the pick-ups, the player's place and meters are the same

### Requirement: A leaf turns
When the ending's libreta turns its leaf, and when the Recuerdos page goes from one of its sides to another, the old page SHALL lie over the new one and be uncovered in 0.3 s, in 6 even steps, by the edge of a leaf that goes from right to left, or from left to right when it is a page the player has already passed. The new page SHALL have its words, places, focus and clicks from the first frame, and the leaf SHALL take no press. Drawing only: nothing waits for it. Solo and co-op are the same.

#### Scenario: Solo, both leaves full
- **GIVEN** a solo landing whose libreta has filled both leaves
- **WHEN** the next day is written
- **THEN** a leaf crosses the libreta from right to left, and the day stands at the top of a clean pair

#### Scenario: Solo, back to the keepsakes
- **GIVEN** a solo player on the "Finales" side of the Recuerdos page
- **WHEN** they pick "Recuerdos"
- **THEN** the leaf goes from left to right, and the first keepsake has the focus at once

### Requirement: A countdown is never covered
The weather window holds one text. While the hurricane is warned it SHALL read the hurricane's countdown, and while the final bar still has time left it SHALL read the tide's to a player who is on the island, whatever weather holds meanwhile. Only with nothing to count does it read the current weather's name, then the squall felt coming, the tide's last word, the norte and the wind that fills a sail. With exactly 1 player, offline, the lone player's window reads the same.

#### Scenario: Solo waits for the hurricane in fog
- **GIVEN** a 1-player run, offline, on the storm key in fog, with the hurricane 100 s away
- **WHEN** the HUD is drawn
- **THEN** the weather window reads "Ciclón 1:40" and not "Neblina"

#### Scenario: Solo works on the last bar in a squall
- **GIVEN** a 1-player run, offline, on the final bar in a squall, with five of its six minutes left
- **WHEN** the HUD is drawn
- **THEN** the weather window reads "Marea 5:00", and "Turbonada" only once the bar has no time left

### Requirement: The goal while the guard holds a friend
While the guard holds a friend ashore where they can be set free (led to the dinghy or sitting in it), the objective row of every player who is free and on their feet on that island SHALL read "Suelta a Papo sin guardia al lao", after water for a friend on the ground and what a hurricane asks, and before the raft. The captive's own SHALL read who can do it ("¡Que te venga a soltar Yuni!"); hauled aboard the boat, or with nobody free, "Te agarró la guardia: aguanta". Solo: a lone player is never held with somebody free, so the first is never read.

#### Scenario: One of three is caught
- **GIVEN** three friends on an island and Papo led away by a soldier
- **WHEN** each peer draws its objective row
- **THEN** Yuni's and chela's say to set Papo free and Papo's names Yuni

#### Scenario: Alone
- **GIVEN** exactly one player, offline
- **WHEN** their objective row is drawn
- **THEN** it never says to set anybody free

### Requirement: A friend hard to make out has their name over them
A living teammate's name SHALL show over their head, with no health strip while their health is full, for as long as this player cannot tell them by their clothes: while they swim, float or dive and there are two or more living friends it could be where they are, on the island or on the crossing; while the dark of an island's night, as this screen draws it, hides them; and while the fog hides them from whoever this screen looks at, the player or, once they are dead or gone from the island, the friend they watch. It SHALL go one second after they can be seen again, so that it does not blink at the edge of a light. By day and dry, inside a light, and aboard a raft at night, no name shows for this. Each peer decides it for its own screen; nothing is sent and the simulation never changes. A dead friend's crab has its player's name in the same colour. With exactly 1 player there is nobody to name.

#### Scenario: Three heads in the water
- **GIVEN** four players on an island by day, three of them swimming
- **WHEN** the fourth looks at them
- **THEN** each of the three has their name over their head, in their own colour

#### Scenario: Overboard
- **GIVEN** four players on a crossing by day, three of them in the water
- **WHEN** the fourth looks at them
- **THEN** each of the three has their name over their head

#### Scenario: The rest are at sea
- **GIVEN** a player who died ashore and whose three friends set out, two of them now in the water
- **WHEN** they watch the crossing
- **THEN** each of the two has their name over their head

#### Scenario: The only friend there is
- **GIVEN** two players on an island by day, one of them swimming
- **WHEN** the other looks at them
- **THEN** no name shows, and at night outside every light it does

#### Scenario: Round the fire
- **GIVEN** two friends inside the light of a fire at night
- **WHEN** one of them walks out of it
- **THEN** their name shows once the dark hides them, and goes a second after they are back in the light

#### Scenario: Exactly one offline player at night
- **GIVEN** a run with exactly 1 player, offline
- **WHEN** they swim, and when they stand in the dark
- **THEN** no name shows over anybody

### Requirement: The crew list has one order
The crew list SHALL list the friends by the place each has in the party (their look slot), not by when they came in, so the list has the same order on every screen, but for the reader who is left out of it, and the same from one trip to the next. The lobby's raft and the map's legend go by the same places. With exactly 1 player there is no list.

#### Scenario: Whoever comes back
- **GIVEN** a party of four in a trip
- **WHEN** the second drops out and joins again
- **THEN** on every other screen the four still go in the order they had

#### Scenario: Exactly 1 player
- **GIVEN** a run with exactly 1 player, offline
- **WHEN** the HUD is drawn
- **THEN** it has no crew list

### Requirement: What a rest did is said on waking
When a player gets up from a rest with closed eyes (a night, a siesta, a wait, the family's bed), however it ended, each row of their meters window but Calor SHALL say beside it, for 9 s, by how many points it moved meanwhile, in the points the row shows: "+31" in the green of a rise, "-13" in cream. Ánimo that fell because the night was spent with no light and nobody near says so: "-12 a oscuras". The Ánimo row, which hides at rest, shows for as long as it has this to say. A meter that did not move says nothing, and after those seconds the rows go back to saying why they move ("Why a meter moves"). It is worked out on the peer that draws it from what that peer has synced. Whoever falls while asleep reads no bill. The dominoes table, whose eyes are open, has none. With exactly 1 player, offline, the same.

#### Scenario: Solo, a night by the fire
- **GIVEN** one offline player with 45 health and 12 energy asleep by a fire from half past two
- **WHEN** dawn gets them up
- **THEN** beside the rows they read how much Salud and Energía rose and how much Sed and Hambre fell, and each number is the difference between what the row said when they lay down and what it says now

#### Scenario: Solo, a night in the dark
- **GIVEN** one offline player asleep under a roof with no fire near
- **WHEN** they get up with 8 Ánimo less
- **THEN** the Ánimo row says "-8 a oscuras"

#### Scenario: Solo, a little Ánimo lost
- **GIVEN** one offline player with 100 Ánimo who sleeps a while in the dark with the family's photo
- **WHEN** they get up with 95
- **THEN** the Ánimo row shows with "-5 a oscuras" beside it, and hides again after it

#### Scenario: A client's own bill
- **GIVEN** a host who stays up and a client who sleeps
- **WHEN** the client gets up
- **THEN** the client reads what its own meters did, and the host reads nothing

### Requirement: Why a meter moves
Beside the meters window, on the line of each row, one or two words SHALL say why that meter moves out of the ordinary, or why it does not come back: "al sol", "a nado", "obra", "picá", "calor", "siesta", "sal" or "tóxico" for Sed and Hambre falling fast; "sed", "hambre", "ciclón", "ahogo" for Salud falling and "sana" while the body mends, by itself or lying down, beside Hambre too, which pays for it; "corriendo", "nadando", "obra", "bichos", "sin ánimo" for Energía falling, and "cogiendo aire" while a stop gives it back or "música" while a song does; "soledad", "bichos", "cayó alguien", "música" or the place's own word (`AnimoAura.why_es`) for Ánimo; "al sol" or "candela" for Calor. Where several things move a meter the same way the word is that of the one that moves it the most: thirst before the hurricane and the hurricane before hunger, the sun before a sting, the song before the fire or a friend, and for what sinks Ánimo whichever takes most then. A swim says "a nado" before a poison that takes less than it. Where something that has no word here takes most of it (a wound, a poison or a burn, whose own rows say so, or jellyfish, beside hunger; the points that blows cost, beside insects or a sunk Ánimo) the row says nothing rather than name the smaller cause. Work is the reason only when the job itself costs that meter, swimming only while it does (on an island, not while floating still), and insects only for the meter that they bite. What a glass of sea water takes is known to the host alone: every peer says "sal", in the water too, when Sed falls clearly faster than the place, the hour, a sting, a poison (which doubles it at most) and the job in hand account for, once the rate has settled. Of a body that rests or sits at the dominoes a client says neither "sal" nor "tóxico", since only the host knows how fast time goes then. Whoever plays gives music only while alive. A meter that moves at its own pace says nothing. A sudden change, which its floating number told already, says nothing either. Where nothing moves and something should, the word says what to do and keeps its cream: "toma" or "come" beside a hurt body that lacks water or food to mend, "sécate" beside one that lacks neither and stands in the island's water, where nothing mends, "come o duerme" beside a tired one whose stop has given all it gives ("come" alone while neither the hour, nor a hurricane blowing, nor a raft waiting for the dark lets anybody lie down), "barriga vacía" beside one that an empty stomach holds at half its energy. The words are read on the peer that draws them, from the ground, the sky, the work in hand and the company that peer already knows, five times a second; nothing is sent for them. A word comes in its arrow's colour, goes quiet after 5 s and stays while the arrow does; one whose reason has just ended stays with its arrow for 3 s at most, and none does over somebody who is down. The row's window does not change its size for it, a word on the two top rows is short enough to end where the tide's mark begins, and the rest of the HUD keeps clear of it. One offline player reads their own; whoever watches a teammate reads the teammate's.

#### Scenario: Solo, thirst in the sun
- **GIVEN** one offline player standing in the sun by day
- **WHEN** Sed falls at the sun's pace
- **THEN** its row shows two arrows and "al sol" beside them; in the shade both go

#### Scenario: Solo, hurt and hungry
- **GIVEN** one offline player with 60 health, hunger 40 and thirst 80, ashore and dry
- **WHEN** they look at the Salud row
- **THEN** it stands still and says "come"; with hunger back over 50 the arrow rises and it says "sana"

#### Scenario: Solo, hurt and cooling off
- **GIVEN** one offline player with 60 health, fed and watered, who stands in the sea at noon
- **WHEN** they look at the Salud row
- **THEN** it stands still and says "sécate"

#### Scenario: Solo, a tired player who stops
- **GIVEN** one offline player with 10 energy who stands still
- **WHEN** the breather reaches its cap of 25
- **THEN** the row said "cogiendo aire" while it rose; from then on it says "come o duerme" at night, at siesta time, while the hurricane blows or with a raft waiting for the dark (but not with a hurricane warned, when nobody may lie down), and "come" at any other hour

#### Scenario: Solo, a glass of the sea
- **GIVEN** one offline player in the shade who drank sea water a while ago, and works at a bench
- **WHEN** Sed falls at 0.37 a second (0.12 for being alone in the shade, 0.25 of salt)
- **THEN** its row says "sal", not "obra", and in the water "sal" too, not "a nado"; whoever has only just left the sun or the water never reads it, nor "tóxico" for bad food, which takes Salud and no Sed

#### Scenario: Solo, a song by the fire
- **GIVEN** one offline Músico with Ánimo 40 beside a lit fire
- **WHEN** they play
- **THEN** the Ánimo row says "música" while the song lasts, and "candela" before and after

#### Scenario: Solo, thirsty in the hurricane
- **GIVEN** one offline player with no Sed left, out in the hurricane
- **WHEN** they look at the Salud row
- **THEN** it says "sed", which takes four times what the wind does; with water drunk it says "ciclón"

#### Scenario: Two friends, one of them down
- **GIVEN** two players by day, more than five tiles apart, one of them down
- **WHEN** the other looks at their own Ánimo row
- **THEN** it shows one arrow down and "cayó alguien"; standing among mosquitoes, which take more, it says "bichos"; within five tiles the fallen friend's own company gives half of it back, a fall too slow for an arrow, and the row says nothing

#### Scenario: Solo, a meal tells itself
- **GIVEN** one offline player who eats
- **WHEN** Hambre jumps
- **THEN** its number floats and no word stands beside the row for it

### Requirement: The rules of the meters are said
The first time each of these happens to them in a run, a player's balsero SHALL say it in a speech bubble, in one of several ways: that a fed and watered body mends by itself; that catching their breath stops at a quarter; and that the night is worse alone in the dark. The first time on each island they SHALL say which of food and water a hurt body lacks to mend. Out of strength, they SHALL say it each time it happens. Each is said only once the thing has gone on for a few seconds, but for two: the end of the breather, and being out of strength, are said at once, the second only ashore and out of the water. None is said over another line, a danger or closed eyes, and each only on that player's own peer. With exactly 1 player, offline, the same.

#### Scenario: Solo, the first wound
- **GIVEN** one offline player with 60 health, fed and watered, ashore
- **WHEN** 4 s pass
- **THEN** they say that it closes by itself on a full stomach, and do not say it again in that run

#### Scenario: Solo, out of strength twice
- **GIVEN** one offline player whose energy runs out, comes back over 8 and runs out again
- **WHEN** each happens ashore
- **THEN** they say so both times

### Requirement: A friend's words are read whole or not drawn
What a teammate says SHALL be drawn only while the whole of it can be read: inside the view and clear of the HUD's windows, over them, under them or to a side. Until then nothing of it is drawn and nothing else makes room for it. Its time runs meanwhile: a line that found no room before it ended is not said again. A line is remembered as read once it has been drawn long enough to be understood. What a dead teammate's crab says is that teammate's. A teammate's name with a window of the HUD over part of it SHALL go whole, with its strip. The local player's own words, and what the people of the island say, are always drawn. A resting player's mark SHALL go while they say something. Drawing only: nothing is sent.

#### Scenario: Papo behind the meters
- **GIVEN** a host and a client on one island, the client standing where the host's meters' window covers them
- **WHEN** the client's character says a line about the sun
- **THEN** the host sees no piece of it, and sees it whole if the client walks out before it ends

#### Scenario: Papo's crab behind the meters
- **GIVEN** a dead client whose crab walks behind the host's meters' window
- **WHEN** the crab tells a joke
- **THEN** the host sees no piece of it

#### Scenario: A friend talking in their sleep
- **GIVEN** a host who is up and a client taking a siesta in view
- **WHEN** the client's character says a line
- **THEN** the host reads the line over them with no "z z" under it, and the "z z" comes back when it ends

#### Scenario: Solo, at the dominoes table
- **GIVEN** exactly 1 player, offline, at the table with a companion, eyes open
- **WHEN** their character says a line
- **THEN** the tile over their head goes while the line is up and comes back when it ends

### Requirement: A player's own words come first
Where the lines teammates were already saying leave the local player's own line no place to be read whole, it SHALL take the place it would have without them, and theirs SHALL move clear of it or go until there is room, in the same picture. A phrase a teammate chose from the wheel, and what the people of the island say, SHALL keep their place against it. In any other case the older line stays and the newer one moves. With exactly 1 player, offline, nobody else's words are there to move.

#### Scenario: Four on a raft
- **GIVEN** a host and three teammates on one raft, two of whom are saying something
- **WHEN** the host's character says a line that would end under the crossing's bar
- **THEN** the host reads all of their own line, and no teammate's line is drawn over it

#### Scenario: A shark and a sunburn
- **GIVEN** a teammate who has just said "¡Cuidao!" in the only place there is
- **WHEN** the host's character says a line about the sun
- **THEN** "¡Cuidao!" stays where it is

### Requirement: The words on the dark screen wait for the dark
Between two places, the day, the mile and the line under them SHALL not be drawn while the screen is less than seven tenths dark, neither on the way in nor on the way out. How long the screen is dark, and the line whole, does not change. The same with exactly 1 player, offline.

#### Scenario: Solo, landing
- **GIVEN** exactly 1 player, offline, whose raft reaches an island while they say a line
- **WHEN** the screen goes dark and comes back
- **THEN** in no picture do the day and its line stand over what the player says

### Requirement: The raft's window never covers the meters
The raft's window SHALL stand under the meters' window as tall as that window is in the same picture, also in the one where a row comes or goes. The same with exactly 1 player, offline.

#### Scenario: Solo, the first burn
- **GIVEN** exactly 1 player, offline, with a raft
- **WHEN** a new row comes to the meters' window
- **THEN** no picture shows the raft's window over it

### Requirement: Windows La captura hides push no words
While La captura's scene has the HUD's windows put away, no bubble, name or plate SHALL move or hide for one of them. They keep clear of what the scene itself draws: its black bars and the window of whoever speaks. The same with exactly 1 player, offline.

#### Scenario: Solo, caught
- **GIVEN** exactly 1 player, offline, in La captura's scene, and a guard ashore under the place of the clock's window
- **WHEN** the guard says something
- **THEN** it is read whole, clear of the black bar over him and where the clock would have been

### Requirement: Called back to the game
Whoever waits on the next shore while going on is offered (escape-routes "Going on without waiting") SHALL read, over the keys of their hands, the key that asks for it and who would no longer be waited for ("[R] Seguir sin esperar a Papo"; on a phone the button for resting comes back for it), and while a call is on, whom it calls and the seconds left ("Llamando a Papo… Si nadie contesta, seguimos en 12 s"). The one called SHALL see a window over everything, menus included, that asks whether they are still there, says who waits and in how many seconds they will be carried over, with a bell every 6 s and the game's mark in the taskbar asking for attention. The key that answers does nothing else until it is let go: no step, no blow, nothing used, dropped, opened, said or pointed at. When they answer, the others read "¡Apareció Papo!". Once carried over, their screen SHALL say so in plain words, in the form of a man or a woman, and, while they are on their feet, that they landed with everything they had, until 8 s after the first thing they press; another call in the meantime does not take that word away. On the journey's last island the run's ending takes its place. Solo has neither window.

#### Scenario: The seconds
- **GIVEN** a call that began 18 s ago
- **WHEN** both screens are looked at
- **THEN** each says 12 s

#### Scenario: Back from the door
- **GIVEN** a friend who was carried over ten minutes ago and has touched nothing since
- **WHEN** they press a key
- **THEN** they still read what happened, for 8 s

#### Scenario: Alone
- **GIVEN** exactly one player, offline
- **WHEN** the HUD is built
- **THEN** it holds no such window

#### Scenario: The key that answers
- **GIVEN** a friend who is called and who presses the key of a blow
- **WHEN** the call ends
- **THEN** no blow is struck until that key is let go and pressed again

### Requirement: A window at the top never cuts the word beside a bar
While a note at the top or an open paper lies on the word beside a row of the meters window, that word SHALL not be drawn, and it SHALL come back once the note or the paper has gone if it is still true. A page of the libreta that waits, not drawn, for a list to close lies on nothing. Words on the rows that nothing covers stay. Solo the same.

#### Scenario: Solo, a long note with large letters
- **GIVEN** one offline player with large letters, sitting by company that lifts their spirits, "company" beside the Morale bar
- **WHEN** a note of two or three lines comes up at the top and reaches over the end of that word
- **THEN** no part of the word shows while the note is up, and it reads whole after

### Requirement: The first row has the focus, and a frame round a tick box stands off it
Ajustes SHALL open with its first row focused, from the title and inside a run, for a solo player and in co-op alike. The sun-yellow frame round a row that begins with a tick box SHALL leave clear pixels between the frame and the box, on every screen that has one.

#### Scenario: Solo, Ajustes from the pause menu
- **GIVEN** one offline player in a run who opens Ajustes by keyboard
- **WHEN** the window shows
- **THEN** the language row, its first, has the focus, and Down goes through every other row in order

#### Scenario: A tick box with the focus
- **WHEN** the focus comes to "Pantalla completa (F11)"
- **THEN** the frame goes round the box and its words and touches neither

### Requirement: Signs at the edge make room for the prompt
The signs that stand at the view's edge (the smoke inland, the rag on its pole, the arrows toward teammates) SHALL keep clear of the prompt, as they do of the HUD's windows and of what is being said: over a raft it stands as high as the signs along the top. The smoke and the rag SHALL also step along their edge off the name and the strip over a friend's head, where there is a place for them, and stay where they were where there is none. The same with exactly 1 player, offline.

#### Scenario: Solo, smoke to the north
- **GIVEN** one offline player beside the raft, whose prompt stands over the raft, and somebody's smoke at the top of the view above it
- **WHEN** both show
- **THEN** the smoke stands beside the prompt, and every word of the prompt is read

#### Scenario: A hurt friend stands where the smoke is
- **GIVEN** two players, somebody neither has met far to the east, and one of the two hurt and standing at the east edge of the other's picture
- **WHEN** the smoke shows at that edge
- **THEN** it stands above or below the friend's name, and every letter is read

### Requirement: Nothing is said by a colour alone
Whatever a colour says in a run or in a menu, a shape, a word, a number, a place or a movement SHALL say too, so that whoever cannot tell some colours, or any, plays the same game. A place, a step or a cell that is empty SHALL be hollow where a full one is whole, or stand at least 3:1 from it in how light it is. There is no setting for it. With exactly 1 player, offline, the same.

#### Scenario: A solo player who sees no red bleeds
- **GIVEN** one offline player with 60 Salud and a wound that will still take 30
- **WHEN** they look at the Salud row
- **THEN** the half of the fill that is going is hollow, with a row of the fill's own colour over it and under it, and reads as neither full nor empty

#### Scenario: A squad rowing in
- **GIVEN** the landing warning at its second step
- **WHEN** it is seen in greys
- **THEN** two of its pips are whole and two are hollow

### Requirement: The chosen button has a dark line round its ring
What has the focus, a note of the libreta too, SHALL have the sun-yellow ring round it and a dark line one pixel wide outside the ring, on paper and on the dark windows. A list that scrolls with the focus SHALL keep both in sight. With exactly 1 player, offline, the same.

#### Scenario: The last row of a list
- **GIVEN** a solo player in "Lo visto", whose list is longer than its window
- **WHEN** they go down to its last row
- **THEN** the ring and its dark line are whole on every side of it

#### Scenario: On paper, with a controller
- **GIVEN** a solo player in "Ajustes", which lies on sand-coloured paper
- **WHEN** they go down the page with the controller
- **THEN** each button they reach has the yellow ring with a dark line round it

### Requirement: Which arrow is which
The arrow to the raft's site, or to the raft, SHALL carry the raft's small picture beside it, on its inner side and inside the edge the arrows keep to; the arrow to a roof, or to another way off that the goal is about, carries the flag of the goal's row. The arrow that stands over a roof in view carries none. Where a window of the HUD, somebody's words or a friend's name with no clear place beside it are in the picture's way, the arrow goes without it. While the site's arrow has no picture, for that or because it stands over a roof in view, a lone friend's arrow says the start of their name. The false arrow of somebody who sees things carries what the real one would, and nothing where the real one would have nothing. While a teammate is down, the arrow to them SHALL stay at its large size for as long as they are down when "Reducir destellos" stops its blinking; without it, as before, it blinks. With exactly 1 player, offline, there is only the raft's.

#### Scenario: One friend and the raft, both out of view
- **GIVEN** two players on an island, the raft and the friend out of the first one's view
- **WHEN** the two arrows show
- **THEN** the raft's has the picture of a raft beside it and the friend's has none

#### Scenario: The roof and the friend
- **GIVEN** two players with the hurricane near, the goal's roof and the friend both out of the first one's view
- **WHEN** the two arrows show
- **THEN** the roof's has the goal's flag beside it and the friend's has none

#### Scenario: The roof in view and the friend out of it
- **GIVEN** two players on their feet with the hurricane near, the goal's roof in the first one's view and the friend out of it
- **WHEN** the two arrows show
- **THEN** the roof's has no picture and the friend's says the start of their name

#### Scenario: Words where the picture goes
- **GIVEN** a solo player who sees things, with a bubble where the picture of an arrow would be
- **WHEN** the true arrow or the false one points there
- **THEN** neither has a picture

#### Scenario: Somebody falls, with fewer flashes
- **GIVEN** three players, "Reducir destellos" on for one of them, and both friends out of their view
- **WHEN** one friend has been down for 20 s
- **THEN** that friend's arrow is still twice the size of the other's, and neither blinks

### Requirement: A word that waits under a note loses nothing
A word beside the meters window that is not drawn because a note at the top or a paper lies on it ("A window at the top never cuts the word beside a bar") SHALL come back as fresh as it was, in its arrow's colour, and the seconds for which a row says what a rest did ("What a rest did is said on waking") SHALL not run meanwhile. What counts is the letters: a word that the note only comes near, as on Energía's row, stays. With exactly one player, offline, all of this is the same.

#### Scenario: Solo, a wide note
- **GIVEN** one offline player whose Ánimo row says "soledad", whose Energía row says "come o duerme" and whose Sed row says "sed"
- **WHEN** a note as wide as it gets shows under the clock
- **THEN** "soledad" is not drawn while the note is up, the other two stay, and "soledad" is back in its arrow's colour when the note goes

#### Scenario: Solo, a note as one gets up
- **GIVEN** one offline player who slept in the dark and whose Ánimo row says "-5 a oscuras"
- **WHEN** a note of thirteen seconds covers it one second later
- **THEN** the row says it again for the rest of its nine seconds once the note has gone

### Requirement: The raft's work hides no salt
Beside a job that costs Sed (the raft's), Sed's row SHALL say "obra" while the place, the hour, a sting and the job account for how fast it falls, and "sal" or "tóxico" when it falls clearly faster than all of them together, unless the job takes clearly more than what is left over. With exactly one player, offline, this is the same.

#### Scenario: Solo, sea water and the raft
- **GIVEN** one offline player in the shade who drank a glass of the sea and works on the raft
- **WHEN** Sed falls 0.62 a second (0.12 the place, 0.25 the job, 0.25 the salt)
- **THEN** its row says "sal"; with no sea water in them it says "obra"

### Requirement: A companion's death is told
When a companion of the party dies, ashore or on a crossing, the notice row SHALL say so once to every player in the run, by the companion's name, as an alert. It SHALL wait while that player could not read it: asleep, with a screen, an open talk or the crossing's black in front of them, away from the island, or with another alert on the row; of several, the first to die goes first. There SHALL be at least three ways to say it, and a player SHALL read the one they have not read before. None SHALL say how the companion died or laugh at the death; each SHALL end on something to do or to smile at (npcs-dialogue "Reírse de to'"). A player who joins later SHALL NOT be told of it. The badge does not change. Solo: the same with exactly 1 player, offline.

#### Scenario: Solo, in the middle of the night
- **GIVEN** a lone player asleep while El Chino, sick, dies beside them
- **WHEN** they wake up
- **THEN** the notice row says that El Chino is gone, once

#### Scenario: Solo, lost on the crossing
- **GIVEN** a lone player whose raft broke and took Papo with it
- **WHEN** they stand on the next beach and the black is gone
- **THEN** the notice row says his name

#### Scenario: Two in one run
- **GIVEN** one offline player who has read that Papo died
- **WHEN** Tania dies too
- **THEN** the row says it in other words

#### Scenario: Somebody who was not here
- **GIVEN** a host whose companion died an hour ago
- **WHEN** a client joins the run
- **THEN** the client reads nothing about it

### Requirement: An order says who and what
A line that tells the player what to do SHALL name the action with its verb, and in English SHALL name whom it falls on when that is the player ("Tie yourself down"). In English a thing the player looks for, carries or makes SHALL have the name the bag or the goal gives it: what holds water is a jug. A word that stays in Spanish SHALL carry its meaning beside it the first place a player has to act on it, and an ending's Spanish name its meaning in brackets. Solo: the same words, offline.

#### Scenario: Solo, the squall's order in English
- **GIVEN** one offline player on a raft at sea, in English
- **WHEN** a squall is about to land on them
- **THEN** the line reads "Tie yourself down, here it comes!", and the prompt at the ropes "Tie yourself down"

#### Scenario: The boat that gives a ride
- **GIVEN** any cay the fishing boat passes
- **WHEN** the player reads how to leave it, in Spanish or English
- **THEN** it tells them to light a fire, and to flash a mirror at noon

### Requirement: One sunstroke, told once
While a sunstroke lasts a player SHALL say no Calor step: it counts as said, and is armed again as any other once the Calor has gone back down. The stroke itself is said first, and the burn that came with it once it has passed (survival-meters "A burn is said"). Solo, offline, the same.

#### Scenario: Solo, the warning that came late
- **GIVEN** exactly one player, offline, whose Calor passed 75 while an earlier line of theirs held the turn
- **WHEN** the sunstroke strikes before that step is said
- **THEN** they say the stroke, and no Calor step while it lasts

#### Scenario: Solo, hot again
- **GIVEN** the same player, who cooled off to Calor 10
- **WHEN** their Calor passes 50 again
- **THEN** they say so

### Requirement: The visions' notice waits for the body
The notice that this peer's player sees things SHALL wait until what they are saying over their head was read, and then show for the row's own reading time. If the visions end first, it SHALL NOT show. The same with exactly 1 player, offline.

#### Scenario: Solo, visions from the sun
- **GIVEN** exactly one player, offline, whose sunstroke brings visions
- **WHEN** their body says the stroke
- **THEN** the notice row says nothing of the visions until that bubble is gone, and then says it for as long as it takes to read

#### Scenario: Solo, over before the bubble
- **GIVEN** the same player, whose visions end while the bubble is still up
- **WHEN** the bubble goes
- **THEN** the row says nothing of them

### Requirement: The body knows where the water is
While it rains a player SHALL say no Calor step. Ashore in the rain, thirst SHALL be said in words that ask for something to catch it with, a tarp or a rain catcher (sets `thirst_50_lloviendo`, `thirst_25_lloviendo`, `thirst_0_lloviendo`). At sea, where nothing can be drunk, rain or not, it SHALL be said in words that wait for the shore and name no well, tarp or catcher (`thirst_50_at_sea`, `thirst_25_at_sea`, `thirst_0_at_sea`). A burn told by day in the water of an island, wading too, SHALL be said in words for that (`burnt_in_water`); by day at sea, on a deck or in the water, in the sea's own (`burnt_at_sea`), whatever ground the island left behind had there; by night the night's words (`burnt_noche`) serve in both places. A speaker with their own set of lines keeps it. Solo, offline, the same.

#### Scenario: Solo, thirsty in a squall
- **GIVEN** exactly one player, offline, ashore in a squall
- **WHEN** their thirst falls below 50, below 25 and to 0
- **THEN** each time what they say names a tarp or a rain catcher

#### Scenario: Solo, a downpour is no oven
- **GIVEN** the same player, whose Calor stands at 80 when the squall falls
- **WHEN** it rains on them
- **THEN** they say nothing of the heat

#### Scenario: Solo, thirsty on the raft
- **GIVEN** exactly one player, offline, on a crossing in the rain
- **WHEN** their thirst reaches 0
- **THEN** what they say wants land, and no well and no rain catcher

#### Scenario: Solo, burnt on the raft
- **GIVEN** exactly one player, offline, dry on the deck of a raft that has left the island
- **WHEN** the sun burns them
- **THEN** what they say speaks of the crossing, and of no water one step away nor of a plant ashore

### Requirement: What kills is not said twice in a breath
When a player says that thirst or hunger is killing them, the meter lines' cooldown SHALL start as after any step, and that meter's steps SHALL count as said. What a player says of a wound or of having swum SHALL start it too, since the meter it moves speaks of the same thing. Solo, offline, the same.

#### Scenario: Solo, the health falls with the thirst
- **GIVEN** exactly one player, offline, whose thirst has just reached 0 and who has said so
- **WHEN** 6 s later their health falls below 50
- **THEN** they say nothing yet, and say again that thirst is killing them only when the cooldown has passed

### Requirement: An empty hook in other words
The notice that nothing took the bait SHALL have at least three ways, which take turns by what this player's game has shown. The same with exactly 1 player, offline.

#### Scenario: Solo, three empty waits
- **GIVEN** exactly one player, offline, fishing from the shore
- **WHEN** three waits running bring nothing
- **THEN** the notice row tells it in three ways, and all three say to go again

### Requirement: Whoever was met stays met
Whoever this peer's player has met on an island of the journey SHALL raise no smoke when the guard takes the party back there, and an island whose smoke the player has remarked on, or whose people have called out to them, SHALL NOT be remarked on again in the run. Solo the same.

#### Scenario: Solo, back where the lady lives
- **GIVEN** exactly one player, offline, who has talked to the lady of the cay and is then sent back to it by the guard
- **WHEN** the cay stands again with her out of the view
- **THEN** no smoke points at her and the player does not wonder who is there

### Requirement: A landing line speaks of what was just read
What the player says of the island after its arrival page SHALL take up what that page named and not announce it again (the freighter lies to the east), and an advice in it SHALL be one that a lone player can follow (the bull shark goes for whoever swims alone, and noise scares it off). Solo the same.

#### Scenario: Solo, the river mouth
- **GIVEN** exactly one player, offline, with no companion, who lands on the cay with the river
- **WHEN** they say any of the ways of its line
- **THEN** it says that noise drives the bull shark off, and does not tell them to go in with somebody

### Requirement: Heat at sea under a grey sky
On a crossing under the grey sky of a norte, the heat's first step SHALL be told in words that name no sun overhead (`heat_50_at_sea_nublao`, three of them), as it already is ashore. A speaker with their own set of lines keeps it. The same with exactly 1 player, offline.

#### Scenario: Solo, a norte at sea
- **GIVEN** exactly one player, offline, on a raft under a norte's grey sky
- **WHEN** their heat reaches 50
- **THEN** what they say speaks of the cloud, and of no sun that burns

### Requirement: The fire's lesson waits for the guard to go
The lesson that a fire keeps a person company SHALL wait while a soldier is ashore or a boat is in sight, because its fire and its smoke are what the guard comes to. It is said later, once they are gone. The same with exactly 1 player, offline.

#### Scenario: Solo, soldiers in the dark
- **GIVEN** exactly one player, offline, alone at night with a squad ashore and the lesson still to be told
- **WHEN** it would be due
- **THEN** nothing is said of a fire, and it is said once the squad has gone and it is due again

### Requirement: A cay already told
What a player says of a cay as they land ("Telling a chain variant") SHALL be said once in a run for each island of the journey: whoever the coast guard sets down again on an island they left does not tell it a second time. A new run, and a joiner, start with nothing told. Solo the same.

#### Scenario: Solo, set down again
- **GIVEN** exactly one player, offline, who told the lighthouse key as they landed and was then caught at sea
- **WHEN** the coast guard sets them down on it
- **THEN** they do not tell it again

### Requirement: One smoke at a time
The remark on the smoke inland SHALL wait 20 s when somebody else's signal fire has been lit on the island, whose own notice comes first, and SHALL be left out on an island where whoever keeps a fire has already called out to the player. The smoke itself is drawn as before. Solo the same.

#### Scenario: Solo, called from the camp
- **GIVEN** exactly one player, offline, whom the rafters' camp has hailed from out of view
- **WHEN** the smoke shows at the view's edge
- **THEN** the player does not remark that there must be people there

### Requirement: The first sight of a creature gives way
A first-sight line of the album SHALL NOT take the place of the hurricane's order over the player, not even one that warns: it waits. One that a danger cut short SHALL be said again only if it had been up for less than half its time, and never once the player has been taken by the guard. The guard's people ashore SHALL count as a warning, like their boat. Solo the same.

#### Scenario: Solo, a crab in the hurricane
- **GIVEN** exactly one player, offline, reading over their head that the hurricane is close and to get under a roof
- **WHEN** they see their first red crab
- **THEN** the order stays its whole time, and the crab's line comes after it

#### Scenario: Solo, caught while reading
- **GIVEN** exactly one player, offline, whose first sight of a soldier was cut short
- **WHEN** that soldier catches them
- **THEN** the line does not come back

### Requirement: Your own head waits its turn
While somebody is talking to this peer's own player, or another bubble is over their head, what they would say of their own that is no danger SHALL wait and be said once that is over: a landing line, the weather, that the hurricane passed, the smoke inland, the red tide's smell, a cave's tide, a harmless animal, a meter above its lowest step, the water know-how, and, behind a talk, a burn or a sting (behind a bubble these go as any wound: "The player finishes what they are saying"). A line the wait made old SHALL be dropped. Each peer decides for its own screen. Solo, offline, the same.

#### Scenario: Solo, the landing's line behind a talk
- **GIVEN** one offline player who lands on the shipwreck reef and opens a talk before the island's line
- **WHEN** they close it 10 s later
- **THEN** nothing of their own was said over the talk, and the island's line is said then, for its whole time

#### Scenario: Solo, too late to be news
- **GIVEN** the same player, who talks for two minutes
- **WHEN** they close the talk
- **THEN** the landing line is not said

#### Scenario: Solo, the squall came first
- **GIVEN** one offline player whose talk began before the forecast
- **WHEN** the squall falls before they close it
- **THEN** the forecast's line is not said

### Requirement: A danger does not wait for a talk
A danger SHALL be said over a talk, at once: an animal that can hurt, a meter at its lowest step or draining the health, bleeding, poison, a sunstroke, the king tide, the way out of a flooding cave, the last tide, the hurricane's warning and its start, and a hat a squall takes within 15 s. Sounds and the weather window never wait. Solo, offline, the same.

#### Scenario: Solo, thirsty in a talk
- **GIVEN** one offline player with a talk open
- **WHEN** their thirst falls below 50, and later below 25
- **THEN** nothing is said at the first, and the `thirst_25` line is said at once at the second

### Requirement: Each text at its hour
What a player says of the sun, the moon or the shade SHALL be true at the hour and under the sky it is said: a text that can come at any hour names neither as there now, or has other words for the night. The same with exactly 1 player, offline.

#### Scenario: Solo, the still under a grey sky
- **GIVEN** one offline player, thirsty, with a nailon and a plastic jug, under the norte's closed sky
- **WHEN** a minute passes, and then the sun comes out
- **THEN** they say nothing of the still while the sky is shut, and once the sun is out they say how to make water with it, set up in the open

### Requirement: The visions' notice in other words
The notice of whoever starts to see things (`seeing_things`) SHALL have at least six ways, each of which doubts what is seen, and each player's own game SHALL show the first they have not read. The same with exactly 1 player, offline.

#### Scenario: Solo, six bad mushrooms
- **GIVEN** one offline player who sees things six times
- **WHEN** each time the notice shows
- **THEN** its words were not read before

### Requirement: The sun's word under a grey sky
While the norte's level covers the sky (`cloud_from_level` in its tuning), the word beside Sed and beside Calor SHALL be "resol" / "glare" wherever it would name the sun: the heat goes on coming through those clouds. A roof ends the word as it ends the sun's. What the meters do SHALL not change. A line about a sunstroke SHALL name the heat and not the sun. Each peer works it out from the sky it knows; with exactly 1 player, offline, the same.

#### Scenario: Solo, noon under the clouds
- **GIVEN** one offline player on open sand at noon, on an island whose norte is at the grey sky's level
- **WHEN** Sed falls at the sun's pace and Calor rises
- **THEN** both rows say "resol", and under a roof neither does

#### Scenario: Solo, a choppy sea and the sun out
- **GIVEN** the same player with the norte at its first level, which brings no clouds
- **WHEN** Calor rises
- **THEN** its row says "al sol"

### Requirement: The hurricane from under a roof
When the island's hurricane starts, a player who is already where it does no harm (under a roof, or down in a dry pit or back room that the surge will not take: "Under cover where the sea stays out") SHALL say so in their own voice, and SHALL NOT be told to get inside or into a pit. Whoever is in the open is told as before. Each player's own place decides their own line; the same with exactly 1 player, offline.

#### Scenario: Solo, waiting in the family's house
- **GIVEN** one offline player under the family's roof while the hurricane is warned
- **WHEN** it starts
- **THEN** they say that this time they are under cover, and nothing sends them inside

#### Scenario: Solo, still on the beach
- **GIVEN** one offline player on the open sand while the hurricane is warned
- **WHEN** it starts
- **THEN** they say to get inside or into a pit

### Requirement: A stranger's raft is not yours
The word beside Ánimo that names a place SHALL NOT read as something about the player's own raft, whose window stands right under it: the wrecked raft of others is named by what lies there ("chaleco vacío" / "empty life vest"). A newcomer's own line as they land SHALL be true with their party beside them or far away. The same with exactly 1 player, offline.

#### Scenario: Solo, by a wrecked raft
- **GIVEN** one offline player with a sound raft of their own
- **WHEN** they stand by the wrecked raft of others
- **THEN** the word beside Ánimo speaks of the empty vest and of no raft

### Requirement: No sleeping tip with a hurricane on its way
While the island's hurricane is warned or blowing, the tip that says how the night goes by ("Fogatica y [R] al lado: descansas y la noche vuela", and its line for a party) SHALL NOT be shown: the goal says to tie the raft down and to find a roof, and a small fire gives neither. Without a hurricane the tip comes as before. The same with exactly 1 player, offline.

#### Scenario: Solo, night on the storm key
- **GIVEN** one offline player awake at night with nowhere to sleep, the hurricane two minutes away
- **WHEN** the moment of the tip comes
- **THEN** no tip is shown, and the goal goes on saying what to do before the wind comes

### Requirement: Waiting out the hurricane is no daydream
The time that a teammate does nothing at all ("Teammate state word", "En la luna") SHALL NOT run while they are under a roof or in a dry pit and the island's hurricane blows, since the goal tells them to stay there. It SHALL run out in the hurricane, and under the roof before it starts. With exactly 1 player there are no rows, and the run is the same.

#### Scenario: Two friends wait out the hurricane
- **GIVEN** a host and a client under the family's roof while the hurricane blows
- **WHEN** neither touches a key for the four minutes that it lasts
- **THEN** neither row reads "En la luna"

#### Scenario: Solo, the same storm
- **GIVEN** one offline player under the family's roof
- **WHEN** the hurricane blows
- **THEN** there is no row and no state word anywhere

### Requirement: Under cover where the sea stays out
As the hurricane comes in, the player's own line SHALL say that they are under cover only where the cell will go on sheltering them: under a roof, or in a dry pit or a house's back room that the surge does not take. Whoever stands in one that the surge will take SHALL hear the line of whoever is in the open, which sends them inside.

#### Scenario: Solo in a pit on the beach
- **GIVEN** one player, offline, in a pit dug two rings from the sea on the storm key
- **WHEN** the hurricane comes in
- **THEN** they tell themselves to get inside, and do not say that they are under cover

#### Scenario: Solo in a pit in the scrub
- **GIVEN** one player, offline, in a pit that the surge does not reach
- **WHEN** the hurricane comes in
- **THEN** they say that they are under cover and on time

#### Scenario: A roof on the shore
- **GIVEN** a player under a roof within the rings of the surge
- **WHEN** the hurricane comes in
- **THEN** they say that they are under cover: the water comes in and the roof stays

### Requirement: The visions wait on a phone too
The notice that this peer's player sees things SHALL wait for the words of the sunstroke that brought them also where the bars and the body's words take turns, as on a phone at 30 pictures a second, whichever goes first. The same with exactly 1 player, offline.

#### Scenario: Solo, a stroke between two pictures
- **GIVEN** exactly one player, offline, on a phone at 30 pictures a second
- **WHEN** a sunstroke brings visions, just before the picture of the bars or just before the one of the body
- **THEN** the body says its stroke, and the notice row says nothing of the visions until that was read

### Requirement: A long landing line turns its pages
When this peer's player cannot speak and the island's landing line takes more than two rows of the letters in use, the notice row SHALL show it whole, in pages of at most two rows, each as long as a page of a hint. A line of one or two rows shows as before.

#### Scenario: Large letters
- **GIVEN** the large letters, and a player who is dead and comes ashore with the party on the river mouth
- **WHEN** the landing line is told
- **THEN** every word of it is on the row, two rows at a time

#### Scenario: Solo, on their feet
- **GIVEN** exactly one player, offline, on their feet
- **WHEN** they land
- **THEN** they say the line in a bubble, as before

### Requirement: The sky's words wait for open eyes
What this peer's own player says of a squall felt coming, of the norte and of a weather that starts SHALL wait while their screen is covered, as with a sleeper's eyes closed. Once it is clear the player SHALL be told of what still holds, once: a squall still coming, the norte's level as it is now, the weather there is. What passed meanwhile SHALL NOT be told. The far rumble SHALL sound at once all the same. Solo, offline, the same.

#### Scenario: Solo, a norte that built overnight
- **GIVEN** exactly one player, offline, asleep while the norte rises by two levels
- **WHEN** they open their eyes
- **THEN** they say the line of the level it has reached, once

#### Scenario: Solo, a squall slept through
- **GIVEN** exactly one player, offline, asleep while a squall starts and ends
- **WHEN** they open their eyes
- **THEN** nothing is said of it

### Requirement: A place seen from the water waits for clear air
A landing line that names the way to a place SHALL wait while the weather blinds the player (fog, a squall), its time to go stale standing still, and be said once the air clears. While a hurricane closes the sea it SHALL NOT wait. A line that names no way SHALL be said in any weather. Solo, offline, the same.

#### Scenario: Solo, landing in fog
- **GIVEN** exactly one player, offline, who lands in fog on the reef with the blue hole
- **WHEN** the fog lifts
- **THEN** they tell then of the hole and the way to it, and not before

### Requirement: By then the way is from where they stand
A landing line that waited for clear air, or for a hunt to be over (art-pass "Thoughts wait while something hunts"), SHALL name the way from where the player stands by then. It SHALL go unsaid once they came within 9 tiles of the place or, when its words hold one fixed way, went that far from the landing. Solo, offline, the same.

#### Scenario: Solo, there before the fog lifts
- **GIVEN** exactly one player, offline, who lands in fog on the reef with the blue hole and walks to it
- **WHEN** the fog lifts
- **THEN** nothing is said of it

### Requirement: The warning leaves out what is done
When the hurricane is warned with the raft tied already (escape-routes "Tying the raft down"), what the player says SHALL send them to a roof and not to the raft, in three ways, in Spanish and in English. When the raft is tied while the warning still waits behind another line of theirs, it SHALL be changed for one of these, or go unsaid if they are under cover too. Solo, offline, the same.

#### Scenario: Solo, tied before it is read
- **GIVEN** exactly one player, offline, on the storm cay, whose warning waits behind another bubble
- **WHEN** they tie the raft and the bubble goes
- **THEN** the warning says that the raft is tied and sends them to a roof

### Requirement: A mend in hand keeps the goal
On an island with nothing left to mend the raft with, the goal SHALL stay on the mend while the raft is under the line its launch is warned at (50) and a mend that is open on her lacks nothing but, at most, the driftwood that lies on every beach, for a launch would undo it. A mend that still waits for what the island does not have (its rope, its cloth) SHALL NOT hold anybody there. Solo, offline, the same.

#### Scenario: Solo, on the last bar
- **GIVEN** exactly one player, offline, on the last bar, with a mend of the raft open and its rope in
- **WHEN** the goal is read
- **THEN** it says to mend the raft, and once the work is done it says to set off

### Requirement: One English name for the guards' boat and for debris
In English the guards' boat SHALL be "the patrol boat" wherever a text speaks of it, and "the launch" only the wreck that the player mends (the dawn boat keeps its whole name, "the six o'clock launch"). What floats in the raft's way SHALL be "debris" in the crossing's calls and in its caption alike. The same with exactly 1 player, offline.

#### Scenario: Brought back by the guards
- **GIVEN** exactly 1 player, offline, in English, whom the guards took and brought back
- **WHEN** the notice of the way back shows
- **THEN** it speaks of the patrol boat, and of no launch

#### Scenario: Debris called and written
- **GIVEN** exactly 1 player on a crossing in English, with sounds written on screen
- **WHEN** debris comes at the raft
- **THEN** the call and the caption both say "debris"

### Requirement: Large letters reach the run's windows
With "Grande" the windows that stand on the run's screen SHALL be read in the 16 px letters: the meters, the statuses and the word beside a row; the day, its part and the time left; the goal; the weather; each friend's name, need and errand; the raft; the companions; the names over heads, on plates and beside arrows; what a change gives or takes; the weight; a boss's name and line; the sea's bar; the rest window; what the dead can do; and the call to whoever left the keyboard. A goal too long for the room between the meters and the friends, as one that names three friends, is read in the small ones, and in two rows of them where one is still too wide. So are a friend's name, and what is said of that friend, that do not fit their window, and a raft's name and number that do not fit their row ("Almendrón 160/160"). How many of a thing a slot holds SHALL be drawn twice as large, with its picture still seen. Every window SHALL stay in its corner with its words whole and none over another, in Spanish and in English, with every meter and status on show, three friends and a squall. The places that "HUD layout" gives are those of "Normal"; with "Grande" the meters keep their 132 px of width and grow down, the clock's window goes from x 232 to 408 with the day's strip under its words, the compass stands beside it, the weather starts at x 436 in rows of at most 77 px, so its window ends before the friends', which starts at x 522, and of at most 90 px with no friends' window beside it, so that no weather, tide or norte takes more than two. A goal ends before a weather that takes two rows, without reaching the meters; beside a goal that has no room for that, the weather is read in one row of small letters. The word beside a row waits, whole, while a boss's window, the goal, what is written at sea or the flag that a danger hangs at its end lies on its place. A sign opens under the clock's window. On a phone's glass the bag keeps the size it has there, with either letters. The miles of the journey are then in the libreta. With "Normal" every window is as "HUD layout" and "Objective row" say, and a change of the setting inside a run applies at once. Solo: the same.

#### Scenario: Solo, everything on show
- **GIVEN** exactly 1 player, offline, with "Grande", in a squall, hot, wet, bleeding and with a compass, in Spanish or in English
- **WHEN** the run shows
- **THEN** the meters, the clock, the compass, the goal and the weather read in large letters, inside the view and clear of each other

#### Scenario: Solo, every hour
- **GIVEN** exactly 1 player, offline, with "Grande"
- **WHEN** any part of any day shows, in Spanish or in English
- **THEN** the day, its part and the time left are whole in the clock's window

#### Scenario: Three friends
- **GIVEN** a party of four with long names, one of them with "Grande"
- **WHEN** a friend is disconnected
- **THEN** on that screen the three friends' names and what is wrong with each are read whole, and the weather beside them is clear of them

#### Scenario: Solo, before a boss
- **GIVEN** exactly 1 player, offline, with "Grande", who runs from El Tigre with its window on show
- **WHEN** Energía falls
- **THEN** the word beside it waits, and no half of it shows beside the boss's window

#### Scenario: Back to normal, solo
- **GIVEN** exactly 1 player in a run with "Grande"
- **WHEN** they pick "Normal"
- **THEN** every window is in the place and the size it had before

#### Scenario: Solo, alone on the buoy
- **GIVEN** exactly 1 player, offline, with "Grande", on the last island in its buoy form
- **WHEN** the weather's window reads "Marejada en la orilla 2:30"
- **THEN** it takes two rows, in a window no taller than they are

#### Scenario: A long goal beside the norte
- **GIVEN** a party of four with "Grande", under a "Norte nublado", one of them across and waiting for three friends with long names
- **WHEN** the goal names them
- **THEN** the norte is read in one row of small letters, and the goal is clear of it, of the meters and of the friends' window

#### Scenario: Solo, an order to row left at noon
- **GIVEN** exactly 1 player, offline, at sea with "Grande", with "al sol" beside Calor
- **WHEN** a danger's flag hangs over that word's place
- **THEN** the word waits until the flag is gone

### Requirement: The meters make room for an open window
With "Grande", while a window the player opened (the crafting list, a trade, the raft's locker) would stand over a row of the meters, the meters SHALL be in the small letters, which leaves seven rows in sight over the tallest of those windows, and in the large ones again once it closes. Solo: the same.

#### Scenario: Solo, at the bench
- **GIVEN** exactly 1 player, offline, with "Grande", hot, wet and bleeding, with Ánimo at rest
- **WHEN** they open the crafting list
- **THEN** every meter and status is in sight over it
- **WHEN** they close it
- **THEN** the meters are in large letters again

### Requirement: What warns is seen across a room
The bar under a soldier's eye, the bars of a rope pulled together and of the trolling line, and the Músico's beats SHALL be at least 3 pixels of the picture tall, and the tide's mark SHALL be as tall as the clock's window, with pips 3 pixels tall and an arrow with a stem, whatever the size of the letters. Solo: the same.

#### Scenario: Solo, seen by a soldier
- **GIVEN** exactly 1 player, offline, in a soldier's sight
- **WHEN** the eye shows over them
- **THEN** the bar under it is 3 pixels tall and fills with how much of them has been seen

### Requirement: The question before leaving a run for later says what stays
The question behind "Guardar y salir" SHALL say to whoever plays alone that the island begins again from its shore without what they did or found on it, that health and what they lost stay lost, that thirst, hunger and energy are almost what they last began this island with ("The lost work is given back"), and that what lying down gave is kept ("Going on undoes nothing"). It SHALL NOT compare them with the landing, which whoever has left this island before is further from each time. The player's guide SHALL say the same. It SHALL fit its window whole with the longest line before it, in both languages. The host of a party reads the line of a party, which says that the island begins again and leaves the rest out.

#### Scenario: Solo, after a night's sleep
- **GIVEN** one player, offline, who landed with 20 energy and has slept it back to 85
- **WHEN** they press "Guardar y salir"
- **THEN** the question says that thirst, hunger and energy are almost as when they began on this island, and that what they slept is not lost; and as they go on they have 85

### Requirement: What whoever died reads
A player who died and watches the others, wherever they fell, SHALL be given no errand, and what the bag they left holds counts for nobody. While the friend they watch lies on the ground, also when that is the last one alive, their goal row SHALL say so with the seconds left ("Papo 'tá en el suelo · 41 s"), in the color of a warning; while that friend is on a crossing, that land is yet to be reached ("Falta llegar a tierra"); with nobody to watch, as when everybody is across, nothing. Otherwise the row gives the party's news, and never as an order (data, `watcher_lines`): what the stage being worked lacks ("Pa' la balsa: 2/5 sogas"), who has the rest, how far the work is, that the raft is loose, that the dark or the end of the hurricane is waited for, or that the raft or another way off is ready. A companion's death SHALL reach them in words of their own, three ways of them, which ask them neither to eat nor to take anything along. A page of the libreta that was waiting when they died SHALL NOT open; it stays written. With exactly 1 player a death ends the run.

#### Scenario: The friend at sea
- **GIVEN** Maikel dead on the first island and Yuni alone on the raft
- **WHEN** he looks at the goal row
- **THEN** it reads "Falta llegar a tierra" and not what a new raft would take

#### Scenario: All of it in a friend's bag
- **GIVEN** Maikel dead, and Yuni carrying all the stage lacks while the build still lacks wood
- **THEN** his row reads "Yuni trae lo que falta"

#### Scenario: The raft is ready
- **GIVEN** Maikel dead, and Yuni on her feet beside the finished raft, with the patrol boat out by day and then at night
- **THEN** her row says to wait for the dark and then to set off, and his that the dark is waited for and then that the raft is ready

#### Scenario: The friend falls
- **WHEN** Yuni goes down with 41 s left
- **THEN** Maikel's row reads "Yuni 'tá en el suelo · 41 s"

#### Scenario: A page that waited
- **GIVEN** Yuni on the ground, with the landing's page waiting for her to be up
- **WHEN** she dies
- **THEN** no page opens, and the libreta has it

### Requirement: A friend down across the sea
On a crossing, while another player is downed and off the island, the goal row of a player on their feet out there SHALL name the one with the least time left, with their seconds, and say that they need water on landing ("Al llegar, agua pa' Papo · 60 s"), in the color of a warning. A player whose crossing ended with them on the ground SHALL read "Llegaste, pero no te puedes parar", with no seconds, since the count stands still until the others land; not one the patrol took. As that crossing ends, every living player still on the island SHALL read once that they made it and that clean water is to be brought. On the final crossing nobody is told to bring water or to land with it: the run ends ashore. With exactly 1 player, offline, none of it is ever shown.

#### Scenario: Down on the same raft
- **GIVEN** Yuni on her feet and Papo down with 60 s left, on one raft
- **THEN** her row reads "Al llegar, agua pa' Papo · 60 s", and his that he is to hold on till land

#### Scenario: Yuni lands first
- **GIVEN** Maikel on the second island, and Yuni on the ground as her crossing ends
- **THEN** he reads "Yuni llegó a la otra orilla, pero no se puede parar: lleva agua limpia.", and her row "Llegaste, pero no te puedes parar"

#### Scenario: Alone
- **GIVEN** exactly 1 player, offline, on a crossing
- **THEN** the row reads "Aguanta hasta tierra"

### Requirement: Who comes back and who does not
Five seconds after a teammate dies who comes back no more this run, the living SHALL read that they do not and that they are still watching; nothing of it is said of a friend whose game is disconnected, nor on the last island of a first death. Whoever is back, and the others, on their feet or dead, SHALL read that it happens once a run. Whoever lies on the ground as a friend comes back SHALL read that help is here, and not to lend a hand; on the journey's last island, where there is no water, that there are arms to row for them. On the ground, the notice of a low Ánimo SHALL name the state and not what would lift it. With exactly 1 player, offline, only that last sentence applies.

#### Scenario: The second death
- **GIVEN** Papo, who has come back once
- **WHEN** he dies again
- **THEN** Yuni reads "Papo ya no vuelve en este viaje, pero sigue mirando y opinando. Dale, que falta menos."

#### Scenario: Back just in time
- **GIVEN** Yuni on the ground as Maikel lands, back from the dead
- **THEN** she reads "Volvió Maikel, y justo a tiempo: sin na' en la bolsa, pero con piernas pa' buscarte agua."

#### Scenario: Back just in time, on the last cay
- **GIVEN** the same two on the journey's last island
- **THEN** she reads "Volvió Maikel, y justo a tiempo: sin na' en la bolsa, pero con brazos pa' remar por ti."

#### Scenario: Alone on the ground
- **GIVEN** exactly 1 player, offline, in a last stand as their Ánimo falls
- **THEN** no notice tells them to light a fire

### Requirement: Heat in the guard's hands
What a player says of the heat, a sunstroke or a burn while the guard holds them SHALL name no roof, no water to go into and nothing in their bag, for their hands are tied: they complain of the sun and of the guard beside them, and of a burn they say what it will take once they are let go. Under a grey sky the heat goes unsaid. What they could make or have yet to learn of their body waits until they are free. Whoever speaks in slogans goes on with those. With exactly 1 player, offline, the same, for as long as the guard has them on the island.

#### Scenario: Maikel in the sun
- **GIVEN** Maikel sitting tied in the dinghy at noon, and Yuni far away
- **WHEN** his heat passes three quarters
- **THEN** both screens read over his head a line of the guard's hands ("Si me desmayo, el informe lo llena el guardia. Y son cinco copias."), and none that sends him under a roof

#### Scenario: Alone
- **GIVEN** exactly 1 player, offline, held by the guard, with aloe in the bag
- **WHEN** the sun burns them
- **THEN** they speak of aloe for when they are let go

### Requirement: A death told to whoever can hear it
A companion's death SHALL wait to be told while its reader lies on the ground, as it does over a sleeper's eyes. With exactly 1 player, offline, the same.

#### Scenario: One second from dying
- **GIVEN** Maikel on the ground with nothing to drink as El Chino dies
- **THEN** he is told once he is up, or in the words for the dead if he is not

### Requirement: One lookout and one fire
Of the jobs for free hands ashore, watching the patrol boat SHALL be told only to the last hand of the party who is on their feet, by their place in it, and never while a squall holds the boat in port; the fire that draws the guard only to the first who is. The others are told the rest of the jobs. With exactly 1 player, offline, neither is told, as before.

#### Scenario: Two friends wait for the dark
- **GIVEN** two friends by day beside a ready raft, with a patrol boat out
- **WHEN** they stand with free hands
- **THEN** one of them is told to watch the boat and the other to light the fire, and no job of the two is told to both

#### Scenario: One of them lies down until dark
- **GIVEN** the same two, and Papo lying down
- **THEN** Yuni is told of the boat and of the fire

#### Scenario: A squall
- **THEN** nobody is told to watch the boat

#### Scenario: Alone
- **GIVEN** exactly 1 player, offline
- **THEN** they are told of drinks, spares and food

### Requirement: One sentence on every screen
A sentence a player says of their own body SHALL be the same over their head on every screen, but for two who fall due at the same moment ("Spoken meter lines"): what the host counts as said by a player is taken by the others once that player has nothing left to say on their screen, where a sentence may wait for another to end or for a window to close. A player who joins a run that has been going on SHALL begin each set of sentences where the friend who has said most of it is, or the next place that is no friend's last sentence, and not at its start, except for hints that are said a given number of times a run; the friends who were there count them from the same place at once. A player who comes back goes on with their own count. With exactly 1 player, offline, nothing changes.

#### Scenario: The host's word comes while Yuni speaks
- **GIVEN** Yuni saying that she is thirsty, on her screen and on Papo's
- **WHEN** the host's counts arrive at Papo's
- **THEN** the sentence over her head stays the one she is saying

#### Scenario: Papo has a window open
- **GIVEN** Papo looking in his bag as Yuni complains of thirst on her screen
- **WHEN** he closes it and reads her sentence
- **THEN** it is the same one

#### Scenario: Papo joins on the third cay
- **GIVEN** a run in which Yuni has complained of thirst three times
- **WHEN** Papo joins and is thirsty too
- **THEN** he does not say what she has just said

### Requirement: Who left is read by whoever stays
When some of the party leave the island by any route, every living player still on it SHALL read once who left, by name, on their own screen. Where the raft left and the sea brought the wood of another, the note about it names them ("The sea brings what the next raft needs" of `island-generation`); where one friend left and a fork lies ahead, the line about the heading does ("Who is told that the heading is set" of `journey`); in every other case, whatever they left in, the notice row reads "Yuni se fue sin ti.", or "Yuni y chela se fueron sin ti." That row SHALL not add to either of those two when they name the same players, but for a player who sleeps, whose eyes the departure closes over the raft's note: they SHALL read the row's line once they are up. An alert on show that is said only once SHALL be read before it. The warning that they are about to go SHALL leave the row as they go. Whoever left, the dead, whoever is off the island and whoever joins later read none of it. Solo: nobody is ever left behind, and nothing is read.

#### Scenario: Left by another way
- **GIVEN** Yuni and Papo on an island with no fork ahead
- **WHEN** Yuni swims away without him
- **THEN** Papo reads "Yuni se fue sin ti." once, and Yuni nothing

#### Scenario: Left by the raft
- **GIVEN** the same two on an island that lays the wood of a raft
- **WHEN** Yuni leaves on the raft
- **THEN** Papo reads the note that says that Yuni took it, and no other line says that Yuni left

#### Scenario: Asleep as the raft leaves
- **GIVEN** the same two on that island, Papo asleep by a fire and Yuni up
- **WHEN** Yuni leaves on the raft, Papo's eyes close and he gets up later
- **THEN** he reads "Yuni se fue sin ti."

#### Scenario: Under an alert
- **GIVEN** the same two on an island with no fork ahead, and the raid's line on Papo's row
- **WHEN** Yuni swims away without him
- **THEN** he reads the raid's line for all its time, and then "Yuni se fue sin ti."

#### Scenario: The raft where no wood is laid
- **GIVEN** the same two on the last bar, which lays no raft's materials
- **WHEN** Yuni leaves on the raft
- **THEN** Papo reads "Yuni se fue sin ti."

#### Scenario: With a fork ahead
- **GIVEN** the same two on an island with a fork ahead
- **WHEN** Yuni leaves by a route that is not the raft
- **THEN** Papo reads "Yuni ya salió pa'" and the island, that the heading does not change, and no other line says that Yuni left

#### Scenario: Two leave at once
- **GIVEN** three friends on an island
- **WHEN** Yuni and chela leave together by a route that is not the raft
- **THEN** Papo reads "Yuni y chela se fueron sin ti."

#### Scenario: Solo leaves nobody
- **GIVEN** exactly one player, offline
- **WHEN** they leave the island by any route
- **THEN** no line says that anybody left without anybody

### Requirement: Menus in large letters on a computer
On a computer, while "Tamaño de la letra" is "Grande", every window of the shell SHALL be read in letters of 16 px, with whatever is pressed at least 24 pixels of the picture high, none over another and nothing cut or off the picture, whatever they say, in Spanish and in English, from the title and in a run: the first window, the title and its questions, the oficios, "Tu pinta", "Recuerdos" with all its sides, "Unirse", the invitation, "Toc, toc", the lobby, the summary, the ending's libreta, "Ajustes", "Sonido", "Comodidad", "Contar un fallo", "Controles", the keys, the credits, the lost connection, the run's menu, the libreta and the map. Each SHALL keep every button and setting that a computer has in it; the lobby's note gives its place to the line of who knocked, the libreta leaves out the route's heading and the line under it that names the stretch, or says that they are at sea, and the map names only the kinds that are on the chart.

The fonts, the places and the order of the focus that other requirements give for a window are those of "Normal". With "Grande" the title has what is played alone in a column at the left and with others in one at the right, the other four buttons in one row at the foot, and what the focused button does standing still between the columns.

With "Normal" every window SHALL be the one its scene draws, also after coming back from "Grande". Nothing is sent and the run is the same. Solo: the same, offline.

#### Scenario: Normal
- **GIVEN** "Normal" on a computer
- **WHEN** any of those windows opens
- **THEN** each piece of it has the place, the size and the letters of its scene

### Requirement: Large menus with keys or a gamepad
On a computer, while "Tamaño de la letra" is "Grande", every button of a window SHALL be reached with the arrows and with a gamepad. A text, or the summary's list, with more than it shows SHALL be read to its end with up and down, one step for each push of a stick and going on by itself while it is held, and only then does the press go on to the next button. In a list of buttons each push is one row, and the row with the focus is always in sight. In the libreta up and down are always the writing's, and left and right walk the notes and "Volver" ("Libreta page"). The map SHALL show the whole island, and a name beside it SHALL ring its marks when it is pressed. Solo: the same.

#### Scenario: A summary longer than its window
- **GIVEN** "Grande" and a run of 1 player that filled the summary
- **WHEN** they press down
- **THEN** the list goes on to its last line, with "Otra vez" in sight all the time

#### Scenario: The map with a gamepad
- **GIVEN** "Grande" and exactly 1 player, offline, on an island with the charts
- **WHEN** they open the map and press the name of a mark
- **THEN** the whole island is in sight and every mark of that kind is ringed

### Requirement: The size of the letters is seen as it is picked
On a computer, a change of "Tamaño de la letra" SHALL be seen at once in the window it is made in and in the ones under it, from the title and inside a run, with the focus still on the choice. On a phone the menus are always in the large letters ("Menus for a finger"), and the choice is for the words of the run. Solo: the same.

#### Scenario: Alone, picked in the middle of a run
- **GIVEN** exactly 1 player, offline, in a run with "Normal"
- **WHEN** they open the run's menu, "Ajustes" and "Comodidad" and pick "Grande"
- **THEN** "Comodidad" is in large letters at once with the focus on "Tamaño de la letra", and so is the run's menu under it, and "Normal" takes both back

### Requirement: A goodbye is read whole
What a companion calls out as a vessel leaves (why it will not ride it, or its goodbye) SHALL stay on the screen of whoever leaves for its whole time, not counting while the launch covers the picture, in its window where it was, with no tail, clear of the other windows, also when the companion's island is gone. A new call of an island they have left still opens no window. Solo, offline, the same.

#### Scenario: Solo, Tomás will not ride the raft
- **GIVEN** one offline player with Tomás beside them at the raft
- **WHEN** they launch it and he says why he stays
- **THEN** his words are up once the picture is back, for their whole time, and then go

### Requirement: The plane's question stays on the island
The question the patrol plane puts to whoever sees it come (to hide, or to wave for food) SHALL leave the notice row of a player who is no longer on the island, and any other text on that row SHALL stay. Solo, offline, the same.

#### Scenario: Solo puts to sea under the plane
- **GIVEN** one offline player reading the plane's question on the cay
- **WHEN** they launch
- **THEN** the question leaves the row

### Requirement: Nobody thinks of a fire in the rain
What the player says ashore of low spirits while it rains SHALL name no fire, in at least three ways for each step. A speaker with their own set of lines keeps it (El Recomendado's slogans name no fire). The lesson of being alone in the dark, whose cure is a fire, SHALL wait while it rains, as it does while guards are about, and be said once the rain has stopped if it still holds. Solo, offline, the same.

#### Scenario: Solo at night in the rain
- **GIVEN** one offline player alone in the dark in the rain
- **WHEN** their morale falls under 50 and then under 25
- **THEN** what they say names no fire, and that a fire would do them good is said once the rain has stopped

### Requirement: A bolt's warning in writing
With "Escribir en pantalla lo que suena" on, the sound that marks where a bolt will fall SHALL be written as what comes, "Viene un rayo" / "Bolt coming", on an island and on a crossing alike, with an arrow to its side when it will fall well to one side of whoever listens (4.5 tiles or more across). It SHALL name no ground, for at sea there is none. With exactly 1 player, offline, the same holds.

#### Scenario: Under a squall at sea
- **GIVEN** exactly 1 player, offline, with the option on, on a crossing
- **WHEN** a bolt is marked six tiles to their right
- **THEN** the corner shows "Viene un rayo" with an arrow to the right

#### Scenario: On the storm key, in English
- **GIVEN** the same player ashore with the game in English
- **WHEN** a bolt is marked ten tiles to their right
- **THEN** the corner shows "Bolt coming" with an arrow to the right

### Requirement: Room for none of it is said in words
Where a line says how much of a gain would be useful ("Sed +15 (cabían 6)"), a gain of which nothing would SHALL say so in words, "(no cabe)" in Spanish and "(no room)" in English, and never with a zero; of a raft with nothing to mend, "(ya entera)" and "(already whole)". A gain for the players nearby is measured by whoever near has the most room for it. The same with exactly 1 player, offline.

#### Scenario: Solo, a Médico's first aloe
- **GIVEN** exactly one player, offline, with every meter full and an aloe in the hand
- **WHEN** the row above the strip is drawn
- **THEN** it ends in "Salud +5 (no cabe)", and in English in "Health +5 (no room)"

#### Scenario: Solo, a mend for a whole raft
- **GIVEN** exactly one player, offline, whose raft has every point it can have
- **WHEN** the bench says what a mend brings
- **THEN** it reads "Balsa +35 (ya entera)"

#### Scenario: Maracas beside a low friend
- **GIVEN** a player with full Ánimo who holds the maracas, and a friend beside them with 40
- **WHEN** the row above the strip is drawn
- **THEN** it says the gain and nothing of room

### Requirement: Slogans for a whole run
A background with a voice of its own SHALL have, for each step of thirst, hunger, heat and energy, five lines or more, and for each step of Ánimo and Salud four or more, for a run says each several times, and at a step it has lines of its own for the common ones are not said.

#### Scenario: El Recomendado's thirst
- **GIVEN** El Recomendado's slogans
- **WHEN** those of `thirst_50` are counted
- **THEN** there are five or more, all of them formal, none twice

### Requirement: The hurricane's warning with no raft
When the hurricane is warned with no raft on the beach, what the player says SHALL send them to a roof and SHALL NOT ask them to tie one, in three ways, in Spanish and in English. The same with exactly 1 player, offline.

#### Scenario: Solo, a storm cay reached without a raft
- **GIVEN** exactly one player, offline, on the storm cay with no raft on its beach
- **WHEN** the hurricane is warned
- **THEN** what they say names the hurricane and a roof, and orders no raft tied

### Requirement: A mend takes the landing's news off the row
Once the raft has more points than it landed with, what the landing cost it SHALL leave the notice row, on show or waiting to be read whole. The next landing is told of like the first.

#### Scenario: Solo, mended with the line half read
- **GIVEN** exactly one player, offline, who reads what the landing cost the raft and mends it at once, so that the mend's own line goes over it
- **WHEN** the mend's line ends
- **THEN** what the landing cost does not come back

### Requirement: A bolt's warning goes as the bolt falls
With "Escribir en pantalla lo que suena" on, "Viene un rayo" / "Bolt coming" SHALL stay written for as long as a marked bolt takes to fall (the weather's warning, 1.5 s) and no longer, so that it never stands beside the thunder of the same bolt. Every other sound heard once SHALL stay its 2.5 s. With exactly 1 player, offline, the same holds.

#### Scenario: One bolt
- **GIVEN** exactly 1 player, offline, with the option on, on the storm key or on a crossing
- **WHEN** a bolt is marked and falls 1.5 s later
- **THEN** the corner says "Viene un rayo" until it falls, and "Trueno" alone from then on

#### Scenario: Another right behind it
- **GIVEN** the same player with "Viene un rayo" on show
- **WHEN** a second bolt is marked before the first falls
- **THEN** the words stay until the second has fallen

### Requirement: The clocks of the shore on show
The tide mark, the tide's lines and hint, and the raid's warning SHALL be shown for the island on this peer's screen: for a living player where they are, and for one who died where the friend they watch is, or on the shore they walk as a crab. With that friend away from the island none of them shows, and looking back at the same tide or the same raid is no new one. The king tide SHALL be told with nothing to carry to whoever is dead or down, and a bolt that falls near SHALL say nothing to the dead. Nothing is sent. With exactly 1 player, offline, it is always their own.

#### Scenario: The friend puts to sea
- **GIVEN** Maikel dead and watching Yuni on a cay whose tide is told
- **WHEN** she leaves on the raft
- **THEN** his screen shows no tide and no warning of crabs until she lands

#### Scenario: As a crab
- **GIVEN** Maikel dead and walking that cay as a crab, with Papo still ashore
- **WHEN** Yuni, whom he watched, sails
- **THEN** the tide and the raid go on showing for him

#### Scenario: Solo, on the beach
- **GIVEN** exactly one player, offline and alive, on that cay
- **WHEN** the tide turns
- **THEN** the tide mark and the tide's words show as ever

### Requirement: A friend is back, as the reader is
The notice that a friend came back SHALL be worded for how the reader is at the moment it goes up: on their feet, that a hand is wanted; on the ground, that help is here; dead, that the friend is back and nothing asked. With exactly 1 player, offline, it never shows.

#### Scenario: On their feet by then
- **GIVEN** Yuni on the ground as Papo comes back, with an alert on her row
- **WHEN** she is stood up before it ends
- **THEN** the row says of Papo what it says to whoever is on their feet

#### Scenario: Dead by then
- **GIVEN** the same row, and Yuni dead before it ends
- **WHEN** the notice goes up
- **THEN** it says that Papo is back and asks nothing of her

### Requirement: The cay's line and the tide's hint are alerts
What `VariantWatch` and the tide's keeper write on the notice row, for whoever is down, dead or held and has no bubble, SHALL have the priority of an alert, so no page of a hint takes the row from them. Solo, offline, the same.

#### Scenario: Solo, landed on the ground
- **GIVEN** exactly one player, offline, who lands lying on the ground with a two-page hint on the row
- **WHEN** the cay's line is written there
- **THEN** it stays for its whole reading time

### Requirement: A companion's death is read whole
When another alert takes the notice row from the line of "A companion's death is told" before that line has had half of its reading time, the row SHALL say it once more as soon as that player can read it, in the same words (in those for the dead, if they died meanwhile), and never a third time. With exactly 1 player, offline, the same.

#### Scenario: Solo, a raid in the same second
- **GIVEN** one offline player who reads that Papo is gone
- **WHEN** a second later the crabs' warning takes the row, and then leaves it
- **THEN** the row says the same of Papo again, and stays silent about it after that

#### Scenario: Solo, read in peace
- **GIVEN** the same player with nothing else on the row
- **WHEN** the line has had its time
- **THEN** it is said once

### Requirement: No water on the last island
On the journey's last island, the objective row of whoever is to stand a friend up with nothing for it in the bag SHALL say that there is no water there, with the friend's name and seconds, and not send them to look for some. On every other island it reads as before. With exactly 1 player, offline, it never shows.

#### Scenario: A friend down on the last cay
- **GIVEN** two players on the journey's last island, one downed with 40 s left and the other with an empty bag
- **WHEN** the goal row is read
- **THEN** it says that there is no water here for them, and the seconds

#### Scenario: With a cup in the bag
- **GIVEN** the same two with water in the bag of the one standing
- **WHEN** the goal row is read
- **THEN** it says to give it to them

### Requirement: A way shown late
A landing line that names the way to a place, or tells of a far one, and that waited for a talk, a bubble or a screen to end SHALL go unsaid if the player has come to the place meanwhile or, when its words hold one fixed way, has gone 9 tiles from the landing. One that did not wait SHALL be said. Solo, offline, the same.

#### Scenario: Solo, there before the words
- **GIVEN** exactly one player, offline, reading a page as the landing line comes due
- **WHEN** they stand at the place it speaks of as they put the page away
- **THEN** the line is not said

### Requirement: A burn in the rain
What the player says ashore of a sun burn while it rains SHALL not say that the sun is on them, in at least three ways, each of which names the aloe. On an island where no cell gives shade the lines of "Heat where there is no shade" are said instead. Solo, offline, the same.

#### Scenario: Solo, burnt and then soaked
- **GIVEN** exactly one player, offline, with a sun burn on a beach in a squall
- **WHEN** they speak of it
- **THEN** they name the aloe and the rain, and no sun overhead

### Requirement: A meter's row comes when it matters and stays
Beside "Rows that rest hide", a meter's row that comes on show SHALL stay for 8 s at least (a status's goes as the status ends), in the player's own seconds however fast a night runs. The Ánimo row SHALL NOT come for a loss while morale is 95 or more, unless the player hallucinates, carries a mourning, is alone in the dark, has a friend who is down or is being told what a rest did to it. With exactly 1 player, offline, the rows follow the local player's meters.

#### Scenario: Solo, a small loss at the top
- **GIVEN** one offline player with morale 100 and the Ánimo row hidden
- **WHEN** morale falls to 96
- **THEN** no row comes
- **AND** when it falls to 94 the row comes

#### Scenario: Solo, a row that came
- **GIVEN** one offline player whose Ánimo row has just come at 94
- **WHEN** morale is back at 100 one second later and rests
- **THEN** the row stays until 8 s after it came at least, and hides once it has rested as "Rows that rest hide" says

#### Scenario: Two friends, one of them down
- **GIVEN** two players by day, the one who stands with morale 100
- **WHEN** the other falls, too far off to be company
- **THEN** the Ánimo row comes with "cayó alguien" beside it

### Requirement: Sleep comes and goes with its dark
When this peer's own player lies down, the interact prompt and the hints SHALL be gone from the picture before it darkens, with exactly 1 player too. What is drawn over closed eyes (the sleeper's picture, the hour, what they do, the bars, the way up, the "z") SHALL come up with the dark and go down with the light, in the fade's own steps, never whole over a picture that is still seen. The standing hint about resting, and the line that says what woke them, wait for the light. When a friend gets up and this player stays lying there, the lines over their closed eyes give way at once to the small window of "Con un ojo abierto…". A cover that comes in that moment and is not theirs (the run's end, a trip) ends it: their lines do not come back under it. To everything that asks, the lines are there from the first frame of the rest and gone from the first frame on their feet. With no fade on the screen they show whole.

#### Scenario: Solo lies down
- **GIVEN** one offline player beside a pick-up, with its prompt on show
- **WHEN** they lie down to sleep
- **THEN** no frame of the darkening picture has the prompt, and halfway through the dark the lines are half there

#### Scenario: Solo gets up
- **GIVEN** that player asleep, the screen covered
- **WHEN** they press a key
- **THEN** the picture of the sleeper and the lines thin out in steps while the island comes up, and are gone when it is clear

#### Scenario: Solo, the run ends as they get up
- **GIVEN** that player with their eyes half open
- **WHEN** the screen covers for the run's end
- **THEN** no line of their sleep is drawn again, neither as it covers nor as it clears

### Requirement: The last island's landing words name no raft
What a player says on landing on the last island, the bar or the buoy, SHALL say that the sea is rising and that it is time to get off it, and SHALL NOT send them to a raft: a run can land there with no raft standing, only the pieces of one. The same with exactly 1 player, offline.

#### Scenario: Solo, on the bar
- **GIVEN** exactly 1 player, offline, landing on the last bar
- **WHEN** the landing line is said
- **THEN** it ends "A salir de aquí, que se lo traga."

### Requirement: Nothing is written over the line about resting
While the line under the goal says why this peer's player cannot sleep yet, or that they can, what is drawn over the world SHALL keep off it as it keeps off the HUD's windows: the words of a change over a head, the window of a call from far, the raft's arrow and the arrows at friends. The line SHALL NOT move for any of them; under the paper of a sign being read it stands lower, clear of it. With no such line on show nothing of them moves. The same with exactly 1 player, offline.

#### Scenario: Solo, a change under the line
- **GIVEN** exactly 1 player, offline, whose head is right under the line that says why they cannot sleep
- **WHEN** they eat and "+60 Energía" is written over them
- **THEN** it stands clear of the line, and both can be read

#### Scenario: Solo, no line
- **GIVEN** the same player with no such line on show
- **WHEN** they eat
- **THEN** the change rises over their head as ever

#### Scenario: Solo, a sign's paper open
- **GIVEN** the same player reading a sign's paper, with either size of letters
- **WHEN** they ask to sleep when they cannot
- **THEN** the answer stands under the paper, and both can be read

#### Scenario: Solo, a call from far
- **GIVEN** exactly 1 player, offline, with the line on show
- **WHEN** a companion calls from somewhere else on the island
- **THEN** the call's window stands clear of the line

### Requirement: A sign with no words yet hides no name
A friend's name and strip SHALL go under the prompt and under the plate of what somebody points at ("One sign gives way whole") only while that sign has a size on this screen. One that has just been made, or has no words, hides nothing.

#### Scenario: The plate of a moment ago
- **GIVEN** a hurt friend in view, and a plate that has just been made and has no size
- **WHEN** the next picture is drawn
- **THEN** the friend's name and strip are in it

#### Scenario: Alone
- **GIVEN** exactly 1 player, offline
- **WHEN** a prompt or a plate comes up
- **THEN** there is no name to hide, and nothing else changes

### Requirement: A crab's name gives way
The name over a dead teammate's crab SHALL lie on no other name and on no health strip: beside a named friend, or behind another crab, it SHALL go up a row at a time until it is clear, and SHALL go back to its place once they part. While somebody else's words, the prompt or a window of the HUD lie on it, it SHALL NOT be drawn. What the crab itself says stands over it, and so does the chevron over a fallen friend. A solo player has no crab.

#### Scenario: Beside a hurt friend
- **GIVEN** three players, one dead and going about as a crab and one with 60 health
- **WHEN** the crab stops at the hurt one's feet
- **THEN** both names are read whole, the crab's over the other's

#### Scenario: Two crabs together
- **GIVEN** two dead teammates whose crabs stand 5 px apart
- **WHEN** a living one looks at them
- **THEN** the nearer crab's name keeps its place and the other's is a row above it

#### Scenario: Under what somebody says
- **GIVEN** a crab behind a friend who is talking, its name under their words
- **WHEN** the picture is drawn
- **THEN** the words are read whole with no piece of a name beside them, and the name is back when they go

#### Scenario: Two crabs on one point
- **GIVEN** two crabs that stand on the same point
- **WHEN** a living one looks at them
- **THEN** the name of the one drawn over the other keeps its place, and the other's is a row above it

#### Scenario: The list open
- **GIVEN** a crab, or a hurt friend, whose name the open crafting list or a sign's paper would cut in two
- **WHEN** the picture is drawn
- **THEN** no half of the name is seen beside it

#### Scenario: A friend falls beside the crab
- **GIVEN** a crab at the feet of a friend who goes down, its name a row over theirs
- **WHEN** the red chevron shows
- **THEN** it stands over both names

### Requirement: The edge of the picture and a crab's name
At a side of the picture the name over a crab SHALL move aside, as a friend's does, so that all of it is read, and a crab that goes out of the picture SHALL take its name along. A row of letters that the top or the foot of the picture would cut SHALL NOT be drawn.

#### Scenario: The crab at the side
- **GIVEN** a crab 6 px from the left side of the picture
- **WHEN** the picture is drawn
- **THEN** its whole name stands inside, and goes back over the crab as it walks in

### Requirement: Where the island has its shade
A line that sends a player out of the sun to rest (the two hints beside "Rest button and hint", the two refusals of a siesta and of a wait in the sun, and the line that says how to join a friend who rests) SHALL name what gives the island its shade: a roof wherever the island has one, a ship's deck and one dressed on bare rock included ("bajo techo", "busca un techo"); with no roof, its mangroves, the tarp hung among them included ("entre los mangles"); with neither, the beached almendrón ("junto al almendrón"), and then the pit somebody dug, while the sea has not taken it ("en el hueco"). Where the island has no shade at all no hint SHALL be shown, and the refusal SHALL say that there is no roof there ("y aquí no hay ni un techo") and send nobody to look for one. It reads the ground of the player's own screen and changes no rule of who may rest where.

#### Scenario: Solo, among the mangroves
- **GIVEN** exactly 1 player, offline, worn out in the sun at siesta time on a mangrove island with no roof
- **WHEN** they stand there, press rest, and then stand on the roots
- **THEN** the hint reads "Pa' una siesta, [R] entre los mangles", the refusal "Al sol no hay siesta: métete entre los mangles.", and on the roots they lie down

#### Scenario: Solo, no shade at all
- **GIVEN** exactly 1 player, offline, at siesta time on the last bar
- **WHEN** they press rest
- **THEN** they read "Al sol no hay siesta, y aquí no hay ni un techo."; with a pit dug, "métete en el hueco", until the sea takes the pit

### Requirement: Food and drink are for before and after the crossing
The jobs that send free hands for drinks and for food SHALL say that they are had before setting off and carried for when the player lands, and never that they are for the trip: at sea nobody drinks, and nobody eats what they carry; only the pot of a stove that sailed lit feeds the riders (crossing "Eating from the pot at sea"). On the last island, where landing ends the run, they SHALL say only the first half.

#### Scenario: Solo, waiting for the dark
- **GIVEN** exactly 1 player, offline, by day with the raft built and nothing to drink
- **WHEN** they wait on their feet
- **THEN** the job tells them to drink before they set off and to take some for the landing; on the last island, only to drink before they set off

### Requirement: No words over closed eyes
While this peer's own player has their eyes closed, and while the dark comes over them or goes, no speech bubble SHALL be drawn: the sleeper's picture and the lines of the rest are what is read there. A bubble on show goes one frame before the picture begins to darken, as the interact prompt does, and the prompt is drawn again when the picture is clear, though its button works from the first frame on their feet. What this player was saying as they lay down is over, unless it warns and has not been up long enough to be understood; that one, and what they would say while they sleep, SHALL wait for the light and is then said for the time it had left; what has waited 15 s is not said. What has waited comes up in the place that is right by then, clear of the prompt. A friend's words go unseen and their time runs on. A page of the libreta SHALL go the same way, with the reading time it has left, and come back with the light; one that comes meanwhile waits. What goes so, a window that closes as its player lies down among it (inventory-hud "No prompt for who rests"), leaves no copy of itself in the picture that darkens. At the dominoes, and with one eye open for a friend who is up, bubbles and pages show as ever. Each peer decides for its own screen. Exactly 1 player, offline, the same.

#### Scenario: Solo lies down with something on their lips
- **GIVEN** one offline player by a fire at night, whose thought is over their head
- **WHEN** they lie down, sleep and get up
- **THEN** no frame of the dark, coming or going, has the bubble, and the thought is not said again

#### Scenario: Solo, a warning and a nap
- **GIVEN** one offline player who has just begun to say that they bleed
- **WHEN** they lie down and get up 3 s later
- **THEN** the warning is over their head again once the picture is clear, long enough to be read

#### Scenario: Solo, a page waited under the bench's list
- **GIVEN** one offline player under the hut's roof at night, the bench's list open where a page of the libreta would be
- **WHEN** they lie down and get up
- **THEN** no frame of the dark, coming or going, has the list or the page, and the page is there with the light, with all of the time it had

#### Scenario: A guest sleeps while the host talks
- **GIVEN** a host and a guest who both lie down, with a line over the host's player on the guest's screen
- **WHEN** the guest's eyes close
- **THEN** no bubble is drawn over the guest's dark

### Requirement: What is on show takes the new letters
When the size of the letters changes during a run, the line of news and the found note on show SHALL be written at once in the new size and stand where they would have stood in it, for the time they had left. It is the same with exactly 1 player, offline.

#### Scenario: Solo, back to small letters under a line of two rows
- **GIVEN** a solo player, offline, with large letters and a line of news of two rows on show
- **WHEN** they pick "Letra: Normal" and go back to the run
- **THEN** the line is in small letters, clear of the selected item's line
- **AND** it goes when its time is up, not later
