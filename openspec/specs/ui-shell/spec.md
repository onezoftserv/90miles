# ui-shell Specification

## Purpose
The player-facing shell of 90 Millas: how the game fills the screen, the shared look of every screen, the flow from the title through a run and back, the HUD layout at 640×360, and the settings each install keeps.

## Requirements

### Requirement: Display scaling
The game SHALL draw its 640×360 view at the largest whole-number scale that fits the window, with black bars for the rest, and with nearest filtering unless the pixel filter is Suave. At launch the window opens at the largest multiple that fits the usable screen, or fullscreen if the player chose it, unless a fixed scale (1× to 4×) is set. F11 or Alt+Enter toggles fullscreen at any time. Solo and co-op behave the same.

#### Scenario: Launch on a 1080p desktop
- **GIVEN** a 1920×1080 screen whose usable area is 1920×1040
- **WHEN** the game launches windowed with the automatic scale
- **THEN** the window is 1280×720 and the view is drawn at 2×

#### Scenario: Fullscreen on a 1080p screen
- **WHEN** the player presses F11
- **THEN** the game goes fullscreen and the view is drawn at 3×, and pressing F11 again returns to the window

#### Scenario: Fixed scale
- **GIVEN** the scale setting is 1×
- **WHEN** the game launches windowed
- **THEN** the window is 640×360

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
Every screen SHALL use one theme. The big font (Noventa Grande), at 32 px for the logo and 16 px for headings and window tabs only, has a word space of at least 5 px at 16 px. The small font (Noventa Chica) at 8 px is used for every other text: body lines, buttons, check boxes, dropdowns and their lists, text fields and error lines. Both are drawn without smoothing. One window kit is drawn only in master palette colours, each piece with a 1 px dark outline and corners rounded by a stepped pixel: dark windows 94% opaque over the world, cream paper windows for notes, paper panels in menus, and sea-blue buttons with a sun-yellow focus ring. Player-facing text is Spanish first. Keyboard and gamepad move the focus on every screen.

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
- **GIVEN** the title screen with "Jugar solo" focused
- **WHEN** the button is drawn
- **THEN** its sun-yellow focus ring follows the button's stepped corner and no backdrop pixel shows between the ring and the button

#### Scenario: Digits in a text field
- **GIVEN** a solo player, offline, on the join screen
- **WHEN** they type "192.168.1.70"
- **THEN** the field draws it in the small font at 8 px, every digit as wide, and the buttons below it are in the small font too

### Requirement: Screen flow
The game SHALL open on the title screen. Solo goes straight to a run, with no lobby and nothing waiting for another player. Hosting opens the lobby; while a slower backend opens the session the lobby says "Abriendo la partida…" and only "Salir" works, which cancels, and asking to host again while it opens does nothing; if hosting fails the title says why. Joining opens the join screen, then the lobby, or the run if one is under way; a join requested from outside the game opens the join screen already connecting, and a join failure always shows on the join screen. When every player still in the run is dead the run summary shows, then the title or a new run; in co-op the host's "Otra vez" opens a new lobby on the host and every connected client, with nobody joining again. A disconnected player keeps the run open until they are removed. Losing the host shows the host-lost screen, then the title.

#### Scenario: Solo from the title
- **GIVEN** the title screen
- **WHEN** the player picks "Jugar solo"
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
- **GIVEN** a client in a run
- **WHEN** the host disconnects
- **THEN** the host-lost screen shows, and "Volver" returns to the title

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
- **THEN** the lobby shows on both, listing both players, and the client's lobby shows as soon as the host's call arrives, before the host's answer fills in its list

### Requirement: Title screen
The title screen SHALL show the logo over an animated sea, the buttons "Jugar solo", "Hospedar partida", "Unirse", "Ajustes", "Controles", "Créditos" and "Salir", a panel describing the focused button, and the game version. The first button has focus on arrival, unless the first-launch name window is open over the menu. While a solo run waits (core-services "The solo run kept in a file") "Seguir el viaje" SHALL stand first, its line naming the island and the day.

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
- **WHEN** they pick "Jugar solo"
- **THEN** the game asks "¿Empezar otro viaje?", saying the other is lost, with "Cancelar" focused

### Requirement: Join screen
The join screen SHALL take a host's IP or name with an optional `:port` (default 7777). A blank or badly written address or a port outside 1 to 65535 is refused with a message and nothing connects. While connecting it shows "Conectando…", the address cannot be edited and "Volver" has the focus. On failure it shows the reason's line, keeps the address and focuses "Conectar"; "Volver" cancels a join under way and returns to the title. Solo never shows this screen.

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
The lobby SHALL show four seats, the host first and marked, then the others in join order, with empty seats reading "Libre"; its heading counts who is aboard ("A bordo (2/4)"). Only the host can start ("Empezar viaje"), alone or with others; clients see that they wait for the host. The host's lobby shows its local addresses first, then how others join from the active backend ("Inviting from the lobby"). A lobby opened by "Otra vez" says "Otro viaje con el mismo grupo.". Solo never shows the lobby.

#### Scenario: Two players meet
- **GIVEN** a host named Yuni in the lobby
- **WHEN** a client named Papo joins
- **THEN** both lobbies read "A bordo (2/4)" over the seats Yuni (anfitrión), Papo, Libre and Libre, and only Yuni's has "Empezar viaje"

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
- **THEN** both lobbies say "Otro viaje con el mismo grupo." and read "A bordo (2/4)" once the client is listed

#### Scenario: The host closes the lobby
- **GIVEN** a host's lobby with a joined client
- **WHEN** the host picks "Cerrar partida"
- **THEN** "¿Cerrar la partida? Los demás vuelven al inicio." shows with "Cancelar" focused; "Cancelar" keeps the lobby, and "Cerrar" returns the host to the title and the client to the host-lost screen

#### Scenario: A host alone closes at once
- **GIVEN** exactly 1 player hosting, with nobody joined
- **WHEN** they pick "Cerrar partida"
- **THEN** the title shows with no question asked and the game is offline

### Requirement: HUD layout
During a run the HUD SHALL keep to a 640×360 budget. The meters sit in one window inside (4,4) to (136,90), 132 wide, Salud first, each row a label, a thin bar at a fixed x and the value; Salud, Sed, Hambre and Energía always show, Ánimo and Calor only while they are not at rest ("Rows that rest hide"), Calor last, drawn as a thermometer (survival-meters "HUD bars"), and status rows follow only while they apply; the window is as tall as the rows on show. A label turns a steady orange at the warning step (50 or less, heat 50 or more) and a steady alert red at the critical one (25 or less, heat 75 or more), where the bar's outline and value also pulse; the label never pulses. Under the meters window, 2 px below its bottom edge and as wide as it, sits the raft chip while there is a raft ("Raft chip"). The clock row (the day phase window) sits top-centre at (152,4) to (380,18), the journey row under it at (152,20) to (380,30) ("Journey row"), the objective row under that inside (152,32) to (380,42), and the weather window keeps (384,6) to (464,16). In co-op, teammates are listed top-right inside x 502 to 636, each with their name, a health bar over a thirst bar and a state word, and a teammate's name and health strip show over their head while health is not full. The bottom band is the inventory's and the centre holds no panel. An open sign note sits top-centre under the clock row, clear of the meters, the teammate list and the centre; the journey row and the objective row yield to it, and to any paper card whose rect reaches into their band. The libreta's paper card sits under the objective row at (200,44), 240 wide, clear of the meters and the teammate list, so both rows stay in view while it is read (under the note label while that shows); while the viewer rides a crossing, whose strip owns that band, it keeps the sign note's place and the rows yield to it. The interact prompt keeps clear of the card. The secret cay's needle sits at (384,20) to (408,44), and the note label at (140,46) to (500,66).

(Base: the `hud-clarity` change's text of this requirement. Moved by this change: the objective row, one row down, from (152,20)-(380,30); the meters window's height, which now follows its rows. Kept: every other rect.)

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
- **THEN** Papo's block reads "Caído" beside his health bar, and his name and health strip show over his head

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
- **THEN** the journey row's rectangle is (152,20) to (380,30), the objective row lies inside (152,32) to (380,42) centred under it, and neither overlaps the clock row, the weather window, the needle's place, the note label, the teammate list's place or the crossing's strip

#### Scenario: The longest teammate block
- **GIVEN** a host with three clients, one named with 16 characters whose client is disconnected
- **WHEN** the host's HUD is drawn
- **THEN** the teammate list lies inside x 502 to 636 and y 4 to 90, shows that whole name and "Desconectado", and overlaps neither the clock row, the objective row, the needle's place nor the sign note's place

#### Scenario: The top band holds together
- **GIVEN** a solo run, offline, with exactly 1 player in a squall carrying the broken compass, with the objective row showing its longest line in Spanish and in English
- **WHEN** the HUD is drawn
- **THEN** the meters window, the clock row, the objective row, the weather window, the needle and the note label's place overlap none of each other, nor the teammate list's place (x 502 to 636), nor the crossing strip's places ((220,68) to (420,80) and (160,81) to (480,91))

### Requirement: Settings
The settings screen SHALL hold the player name, fullscreen, the scale (automatic or 1× to 4×), the pixel filter, "Reducir destellos" (reduce flashes, off by default) and "Volumen" (0 to 100 % in steps of 10, default 80 %; audio "Volume level"), and keep them per install across launches. A volume change is heard at once. Esc and the gamepad back button return to the previous screen from every menu screen, except the host's lobby: closing it ends the lobby for everyone, so only "Cerrar partida" does that, after a question while anyone else is aboard.

#### Scenario: Name kept
- **GIVEN** a player who sets the name "Dayana" and closes the game
- **WHEN** the game starts again
- **THEN** the name is "Dayana" and it is the name the lobby shows

#### Scenario: Esc in the host's lobby
- **GIVEN** a host in the lobby with a joined player
- **WHEN** the host presses Esc
- **THEN** the lobby stays open; a client pressing Esc in its lobby leaves it

#### Scenario: Reduce flashes kept
- **GIVEN** a player who ticks "Reducir destellos" and closes the game
- **WHEN** the game starts again
- **THEN** the box is still ticked and hits and uses show without flashes

#### Scenario: Volume kept
- **GIVEN** a solo player, offline, on a fresh install, whose "Volumen" reads 80 %
- **WHEN** they step it down three times to 50 % and close the game
- **THEN** the game starts again at 50 %, and the level was applied to the sound as each step was taken

### Requirement: Player name
The player name SHALL be at most 16 characters, default "Balsero". Cleaning removes control characters and the marks that change text direction or draw nothing (zero-width characters, bidi overrides and isolates). A blank or unprintable name falls back to "Balsero".

#### Scenario: Name cleaned
- **WHEN** the player enters a 30-character name with control characters
- **THEN** the control characters are removed and the name is cut to 16 characters

#### Scenario: A name with a right-to-left override
- **GIVEN** a name that wraps "Yuni" in a right-to-left override
- **WHEN** it is cleaned
- **THEN** it reads "Yuni", with no direction marks left

### Requirement: Run summary
The run summary SHALL show what endings-progression's "Run summary", "Run summary totals", "Cause of death on the run summary", "Death one-liners" and "Restart from the summary" define, one row per player of the run with their name and fate, in the shell's theme. Those requirements own the summary's content and buttons. In solo it lists the one player. What the run won SHALL stand right under the players, above the libreta. "Recuerdos" SHALL open the Recuerdos page over the summary on every peer, and Volver or Esc SHALL come back to it. Up and down SHALL scroll the list, so a keyboard or a gamepad reaches all of it.

#### Scenario: Solo summary
- **GIVEN** a solo player who died after 3 minutes
- **WHEN** the summary shows
- **THEN** it lists their name as dead and a run length of 3:00, and offers "Otra vez" and "Volver al inicio"

#### Scenario: Co-op summary
- **GIVEN** a host Yuni and a client Papo who both died
- **WHEN** their summaries show
- **THEN** each lists Yuni and Papo as dead; Yuni's offers "Otra vez" and "Volver al inicio", and Papo's only "Volver al inicio"

#### Scenario: Solo, points spent before going again
- **GIVEN** a solo player whose run has just banked 3 points
- **WHEN** they press "Recuerdos", buy Soga, go back and press "Otra vez"
- **THEN** the new run starts with 1 rope, with no title in between

### Requirement: Inventory band and world marks
During a run the HUD's bottom band (y 306 to 360) SHALL hold the local player's inventory strip, its selected item's line and refusal line, and the crafting list opens above it at the left edge (4,162 to 244,302) while the player is at a workbench (inventory-hud). In the centre the HUD draws only marks anchored to something in the world: a teammate's name tag, the interact prompt, the hidden mark and, on the frame of the view, the raft-site arrow ("Raft-site arrow"). Solo the same.

#### Scenario: Marks in the centre
- **GIVEN** a solo player standing within 1 tile of a coconut, crouched in brush
- **WHEN** the HUD is drawn
- **THEN** the interact prompt shows over the coconut and the hidden mark over the player, both anchored to their world positions, and no panel covers the centre

#### Scenario: The band in co-op
- **GIVEN** a host with one client
- **WHEN** each peer draws its HUD
- **THEN** the strip and its lines lie inside y 306 to 360 and overlap neither the meters, the clock row nor the teammate list

### Requirement: Teammate state word
In co-op, a teammate's row SHALL end with one state word, the first that applies: "Muerto" when dead, "Desconectado" while disconnected with their body waiting, "Caído" when downed, "Sin señal" while silent (coop-networking "A silent teammate is said"), "Descansa" while they lie down to rest (not at the dominoes table), else none. "Desconectado", "Sin señal" and "Descansa" are grey. Every peer, a later joiner included, reads the same word for a teammate. Solo has no teammate rows.

#### Scenario: A dropped teammate on a client
- **GIVEN** a host and two clients, Dayana and Papo, in a run
- **WHEN** Papo's client disconnects
- **THEN** Papo's row reads "Desconectado" on the host's HUD and on Dayana's, not "Caído"

#### Scenario: A late joiner sees the same word
- **GIVEN** Papo's client disconnected and his body waits on the sandbar
- **WHEN** another client joins the run during his 90 s
- **THEN** Papo's row on the joiner's HUD reads "Desconectado"

#### Scenario: Back from a drop
- **GIVEN** Papo's client disconnected and Dayana's HUD shows his row as "Desconectado"
- **WHEN** Papo joins again within 90 s from the same install
- **THEN** Papo's row on Dayana's HUD and on the host's shows no state word, and if his meters had him downed it reads "Caído"

#### Scenario: Dead comes first
- **GIVEN** Papo's client disconnected and his body waits
- **WHEN** his meters kill him before he is removed
- **THEN** his row reads "Muerto" on every peer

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

### Requirement: Spectating a teammate
In co-op, a player whose meters say dead SHALL watch a living teammate instead of their own body: their view follows that teammate's body and stays inside that body's view limits, on the island or on a crossing's sea. A rider waiting on the next island's shore watches the same way until the party lands. The run summary still shows when every player still in the run is dead. Solo has no teammate to watch: a solo death goes straight to the run summary.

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
- **THEN** it follows Papo's body and the line reads "Mirando a: Papo (desconectado)"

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
While a player watches a teammate, the HUD's bottom band SHALL read "Mirando a: <name>" with the keys that switch. The meters panel shows the watched teammate's meters. The inventory strip and the interact prompt are hidden, and quick chat still works. When watching ends, the HUD shows the player's own meters again. The line's text is HUD text data. A dead player SHALL also read, above the ánima keys, whether they come back at the next landing or no more this run; 5 s after a teammate dies who can still come back, the living SHALL read that they do if the party reaches the next island; and at that landing everyone SHALL read who is back. Solo never shows any of these lines.

#### Scenario: The line and the meters
- **GIVEN** Yuni is dead and watches Papo, whose thirst is 30
- **WHEN** Yuni looks at the HUD
- **THEN** the bottom band reads "Mirando a: Papo" with the switch keys, the thirst bar reads 30, and Yuni's inventory strip is hidden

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
HUD and menu text SHALL have a contrast of at least 4.5:1 against the fill it is drawn on, except the alert red, which may go down to 4:1 on the dark window for a short alert word (Sangrando, Caído, Muerto), a critical meter's label or a pulsing value. HUD text is the small font at 8 px. In menus the logo is the big font at 32 px and headings and window tabs at 16 px; buttons, fields and body text are the small font at 8 px. Meter labels sit on the window, never on a bar.

#### Scenario: Meter labels on the window
- **GIVEN** a solo run, offline, with exactly 1 player and every meter at 50
- **WHEN** the meters window is drawn
- **THEN** each label is cream on the dark window at 13:1 or more, and no label pixel lies on a bar

#### Scenario: Menu text
- **WHEN** the title, settings, lobby, join, credits and run summary screens are drawn
- **THEN** every label drawn on a panel or a button that is not disabled reaches at least 4.5:1 against it, a heading in the big font at 16 or 32 px and everything else in the small font at 8 px

#### Scenario: Alert words
- **GIVEN** a co-op HUD showing a downed teammate and its own player bleeding
- **WHEN** "Caído" and "Sangrando" are drawn
- **THEN** each is in the alert red at 4:1 or more on the dark window

### Requirement: Pause and host-lost windows
The run menu and the host-lost screen SHALL show their title and buttons in one dark window centred in the view, over the dimmed run, with the title on a tab on the window's top edge and every button inside the window. The run menu shows in every mode (ui-shell "Run menu"). The host-lost screen shows only to clients. It closes an open run menu, takes the focus on "Volver", treats Esc and the gamepad back button as "Volver", and says what to do next.

#### Scenario: Solo pause in a window
- **GIVEN** a solo run, offline, with exactly 1 player
- **WHEN** the player presses Esc
- **THEN** a dark window centred in the 640×360 view shows the "Pausa" tab, "Seguir", "Ajustes", "Controles" and "Abandonar viaje", with focus on "Seguir", and the window lies inside the view

#### Scenario: Host lost
- **GIVEN** a client in a run with its run menu open
- **WHEN** the host disconnects
- **THEN** the run menu closes, the host-lost line, the next step and "Volver" show inside one centred dark window with its title tab, and "Volver" has the focus

#### Scenario: Esc leaves the host-lost screen
- **GIVEN** a client showing the host-lost screen
- **WHEN** the player presses Esc
- **THEN** the title shows and the game is offline

### Requirement: Menu windows
The title, settings, lobby, join, credits and run summary screens SHALL draw their panels as paper windows with even edges, their content centred, and a focused button with its ring inside the panel's inner area. An error line shows in cream on a red band: on the join screen for a failed join, and on the title for a failed host, where it stays until the title is left and no focus or pointer move clears it. Check boxes, dropdowns, their popups and scroll bars use the kit's pieces. Solo reaches the title, settings, credits and summary screens and sees them the same way.

#### Scenario: Join fails
- **GIVEN** the join screen and no host at the address
- **WHEN** the connection attempt fails
- **THEN** "No se pudo conectar." shows in cream on a red band inside the join panel, at 4.5:1 or more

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
- **WHEN** the player picks "Ajustes" and ticks "Reducir destellos"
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
"Abandonar viaje" SHALL ask "¿Abandonar el viaje?" with "Cancelar" focused beside "Abandonar", and a line for the player's role. Confirming ends this player's run with no summary. Solo returns to the title, offline. A host closes the game for everyone, and their clients show the host-lost screen. A client leaves as a disconnect does: its player waits 90 s for a rejoin (coop-networking "Disconnect handling"). "Cancelar", Esc and the gamepad back button return to the menu.

#### Scenario: Solo abandons
- **GIVEN** a solo run, offline, with exactly 1 player
- **WHEN** the player picks "Abandonar viaje" and then "Abandonar"
- **THEN** the title shows, no summary was shown, the game is offline, and the simulation is no longer frozen

#### Scenario: Cancel keeps the run
- **GIVEN** a solo run with the confirm showing
- **WHEN** the player presses Enter at once
- **THEN** "Cancelar" was focused, so the menu shows again and the run is kept

#### Scenario: The host abandons
- **GIVEN** a host with a client in a run
- **WHEN** the host confirms "Abandonar"
- **THEN** the host shows the title and the client shows the host-lost screen

#### Scenario: A client abandons
- **GIVEN** a host with a client named Papo in a run
- **WHEN** Papo confirms "Abandonar"
- **THEN** Papo's game shows the title, and the host's HUD lists Papo as "Desconectado" while his player waits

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
While the player name is "Balsero" and this install has never been asked, the title SHALL open a name window over the menu: "¿Cómo te llamas?", a text field with the focus and "Listo". "Listo" or Enter saves the cleaned name, and a blank keeps "Balsero". Esc skips. Either way the install is marked as asked and never asked again; "Ajustes" still changes the name. A join from outside the game goes ahead, and the window waits for a later title.

#### Scenario: A first launch, solo
- **GIVEN** a fresh install, offline, with exactly 1 player
- **WHEN** the title shows
- **THEN** the name window is open with the text field focused, and no title button has the focus

#### Scenario: A name given
- **GIVEN** the name window on a first launch
- **WHEN** the player types "Dayana" and presses Enter
- **THEN** the name is "Dayana" and saved, the window closes, "Jugar solo" has the focus, and the next launch opens no window

#### Scenario: Skipped
- **GIVEN** the name window on a first launch
- **WHEN** the player presses Esc
- **THEN** the name stays "Balsero", the window closes, and the next launch opens no window

#### Scenario: A name already chosen
- **GIVEN** an install whose saved name is "Yuni" from before this change
- **WHEN** the title shows
- **THEN** no name window opens

### Requirement: Clock strip
The clock row SHALL show, left to right: the day count ("Día 2"; "Day 2"), from 1 at the run's start and never reset by travel; a strip of one day from dawn to dawn, coloured by phase (dawn, day with its midday stretch marked, dusk, night), with a sun-yellow marker at the time of day; the time left ("Time left before dark"); and the phase word ("Phase words"). Drawing only. With exactly 1 player, offline, it reads the local sky and freezes with the solo pause.

#### Scenario: A solo morning
- **GIVEN** a solo run, offline, with exactly 1 player, on day 1 at 09:00
- **WHEN** the clock row is drawn
- **THEN** it reads "Día 1", the moon mark with "11h" and "Mañana", and the marker stands an eighth of the way along the strip

#### Scenario: Travel keeps the day
- **GIVEN** a solo run, offline, with exactly 1 player, that reached the coast cay on day 2
- **WHEN** the clock row is drawn
- **THEN** it reads "Día 2"

### Requirement: The clock follows the host
The clock row SHALL read the session's sky: the host's clock, which every client follows between the host's resyncs, so the row is the same on every peer to within one resync. A client never runs a day count or a time of its own beyond the host's. With exactly 1 player, offline, the player's own game is the host.

#### Scenario: A client's clock matches the host's
- **GIVEN** a host and a client in a run on day 2 at 14:00
- **WHEN** each peer draws its clock row after a resync
- **THEN** both read "Día 2", "6h" and "Mediodía", with the marker at the same place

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
The objective row SHALL name the local player's current goal in the session's language ("Objective while building the raft", "Objective at launch and at sea"), in a line that fits, inside (152,32) to (380,42), and be hidden when no goal applies, while a sign note is open or a paper card shows in its place, while a screen is over the run and while the run summary shows. It reads only synced state, so a client's row follows the host's. Drawing only. With exactly 1 player, offline, the run can be won by following the row alone.

#### Scenario: A solo player's first frame
- **GIVEN** a solo run, offline, with exactly 1 player, once the run's opening card has left
- **WHEN** the HUD is drawn
- **THEN** the row reads "Arma la balsa: 0/6 madera" in a thin dark window inside (152,32) to (380,42), centred under the clock row

#### Scenario: The opening card leaves the rows in view
- **GIVEN** a solo run, offline, with exactly 1 player, whose opening card shows
- **WHEN** the HUD is drawn
- **THEN** the card's top-left corner is at (200,44), under the objective row, and the objective row and the journey row both show

#### Scenario: A card at sea covers the row
- **GIVEN** a solo player, offline, with exactly 1 player, riding a crossing while a libreta card shows
- **WHEN** the HUD is drawn
- **THEN** the card is at (200,22), the objective row and the journey row are hidden, and both show the moment the card leaves

#### Scenario: The sign note covers the row
- **GIVEN** a solo player, offline, with the objective row shown
- **WHEN** they open the hut note, and then close it
- **THEN** the objective row is hidden while the note is open and shows again after

#### Scenario: English
- **GIVEN** a solo player, offline, in English, with an empty inventory on the sandbar
- **WHEN** the HUD is drawn
- **THEN** the objective row reads "Build the raft: 0/6 wood"

### Requirement: Objective while building the raft
While the raft is not built, the objective row SHALL read the level's raft site and the local player's synced inventory. On a site with build stages it reads only what the stage being worked still needs (with every earlier stage's), the same items the site's prompt names; on a site without stages, the whole recipe. For the first such input, in recipe order, whose count in the site plus the inventory is below the need: "Arma la balsa: N/M <noun>" (N that sum, M the need, the noun the item's short name). Once all are covered: "Lleva to' pa' la balsa" until the site holds them, then "Dale a la balsa: P%", the build's progress. Solo, the counts are the player's own.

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
- **WHEN** the host deposits 6 driftwood in the raft site
- **THEN** the client's objective row reads "Arma la balsa: 0/2 cámaras"

### Requirement: Objective at launch and at sea
While the local player has left the island on a crossing, the objective row SHALL read "Aguanta hasta tierra" ("Hold on till land"). Otherwise, while the island's built raft stands under the line its launch is warned at (50), it reads "Remienda la balsa: 18/100" ("Mend the raft: 18/100") with the raft's integrity and maximum, by day and by night. Otherwise, while the island's raft is built and the launch would not wait for the dark ("Objective waits for the dark"), it reads the island's launch line (content-data "Launch lines"), or the default "Zarpa pa'l norte" ("Set off north"). With exactly 1 player, offline, the lines are the same.

#### Scenario: Built, then at sea
- **GIVEN** a solo player, offline, on the sandbar at night with the raft built
- **WHEN** the HUD is drawn, and again after they launch
- **THEN** the row reads "Zarpa pa'l cayo", then "Aguanta hasta tierra" for the whole crossing

#### Scenario: The coast cay uses the default line
- **GIVEN** a solo player, offline, who reached the coast cay with an intact raft, at night
- **WHEN** the HUD is drawn
- **THEN** the objective row reads "Zarpa pa'l norte"

#### Scenario: Solo lands with a broken raft
- **GIVEN** a solo player, offline, on an island by day whose beached raft is at 18 of 100
- **WHEN** the HUD is drawn, and again with the raft mended to 53
- **THEN** the row reads "Remienda la balsa: 18/100", then "Espera la noche pa' zarpar" while a patrol boat would see the launch

### Requirement: Objective waits for the dark
While the island's raft is built, a patrol boat is out on the island and the day phase is one in which that boat's searchlight is off (dawn, day, dusk), the objective row SHALL read "Espera la noche pa' zarpar" ("Wait for dark to set off"), unless a squall or a weather that blinds sight is falling. It matches island-pressure's launch rule (owner, 2026-11-23): by day the patrol sees every launch; a squall keeps it in port. Solo, offline, the same.

#### Scenario: A solo player builds by day
- **GIVEN** a solo player, offline, on the sandbar at 09:00 with the raft built and a patrol boat out
- **WHEN** the HUD is drawn
- **THEN** the objective row reads "Espera la noche pa' zarpar"

#### Scenario: Night or a squall opens the window
- **GIVEN** the same player and boat
- **WHEN** the phase turns to night, or a squall starts falling by day
- **THEN** the objective row reads "Zarpa pa'l cayo"

#### Scenario: No boat, no wait
- **GIVEN** a solo player, offline, on an island with the raft built and no patrol boat out, at 09:00
- **WHEN** the HUD is drawn
- **THEN** the objective row reads the island's launch line

### Requirement: The objective keeps secrets
The objective row SHALL never name the island the party stands on, and never name, count or point at a secret item, the chest or the hidden cay (secret-cay "Secrecy"); it reads only the level's raft site and raft, never another build site. With exactly 1 player, offline, the same holds.

#### Scenario: Nothing secret
- **GIVEN** a solo player, offline, on the hidden cay carrying the map and the broken compass, with its raft site empty
- **WHEN** the HUD is drawn
- **THEN** the objective row reads "Arma la balsa: 0/6 madera" and names neither the cay, the chest, the map nor the compass

### Requirement: Raft-site arrow
While the current island's raft site or built raft has its centre outside the view, the local player's HUD SHALL draw one small arrow pointing at it, where the line from the view's centre to the site crosses the frame (8,96) to (632,300), which keeps it off the HUD's windows, the horizon band and the bottom band. It points at the level's site by its name, never at another build site or anything secret. Solo, it points from the player's own view.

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

### Requirement: When the raft-site arrow hides
The raft-site arrow SHALL be hidden while the site is on screen, while the local player has left the island on a crossing, while the crafting list or a sign note is open and while a screen is over the run. With exactly 1 player, offline, the same holds.

#### Scenario: No arrow at sea
- **GIVEN** a solo player, offline, on a crossing
- **WHEN** the HUD is drawn
- **THEN** no raft-site arrow shows

### Requirement: Journey row
The HUD SHALL show the run's progress in one thin dark row at (152,20) to (380,30): on the left the words "Milla %d de %d" ("Mile %d of %d"), the miles from Cuba of the island the party stands on and the journey's total (`Journey.mile_at`, `Journey.total_miles`); on the right a track of the whole journey, to scale, with one pip per stop at its mile (cream once reached, sun yellow and taller for the island the party stands on, dark ahead) and a green land mark at the far end. The island is the island keeper's current index, the same on every peer. During a crossing the miles advance with that crossing's progress (`Journey.mile_between`), the island left counts as reached and a sun-yellow marker stands on the track at the miles sailed. A crossing to or from an off-graph island (the secret cay) is no leg of the journey: the row keeps the mile of the island left from its start to its end and the marker rests on that island's pip. The row is hidden while a sign note is open, while a paper card shows in its place and while a screen is over the run. A journey of other stops and miles is a data edit (`journey.tres`). Drawing only: it reads what the peer already holds and sends nothing. With exactly 1 player, offline, it reads the local run.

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
When the party arrives on an island whose act (`Journey.act`) differs from the act of the island it left, the journey row SHALL show the act's name (`Journey.act_name`: "El arrecife"; "The reef") in the sun yellow in place of the miles for 4 seconds of the time the row is on show, then the miles again; a paper card covering the row holds the name back until it leaves. The run's first island announces nothing. The name never blinks or fades. With exactly 1 player, offline, it shows the same.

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

### Requirement: Raft chip
While the session has a built raft on the island (built there, or beached by a crossing) and during a crossing on a vessel, the HUD SHALL show the raft chip: a dark window 2 px under the meters window, as wide as it and 19 px tall, with the words "Balsa %d/%d" ("Raft %d/%d": the integrity rounded up, and its maximum), one pip per fitting a raft can take, in the catalog's order (clavazón, defensas, toldo), cream when the raft has it and dark when not, and under them a 2 px bar of the integrity over its maximum. The words and the bar are cream, the warning orange while the integrity is under the launch's warning line (`launch_warn_below`, 50) and the alert red while it is under the refusal line (`launch_refuse_below`, 30). Ashore the chip reads the raft's state as the host sends it to every peer; at sea it reads the vessel of the viewer's crossing with the crossing strip's words, and the strip then leaves its own integrity words out and gives its whole width to the track. A vessel that is not a raft keeps the strip's steps (orange at half its maximum or less, red at a quarter or less) and shows no fitted pip. With no raft, for swimmers, and while a screen is over the run, there is no chip. It never moves or blinks. Drawing only. With exactly 1 player, offline, it reads the local raft.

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
Each meter row SHALL show, in the value column's hundreds place (the 8 px left of a value under 100), a mark for the meter's recent rate: nothing while it is steady or moves slower than its resting drain, one small down arrow while it falls at about its resting drain or faster, two while it falls fast, and one up arrow while it rises. The rate is the mean over the last 3 seconds of the values the HUD already holds, worked out on the peer that draws it, so nothing is sent for it; under half a second of history shows nothing, and a rebind, a spectate switch and a death start over. The thresholds come from the survival tuning: Sed one arrow at its resting drain and two from halfway to its sun or swim drain; Hambre one at rest and two from halfway to working; Salud one at a bleed's drain and two from half the drain of dying of thirst; Ánimo one at a night alone's drain and two at twice it; Calor one up arrow while it rises at half its rise or more and one down arrow while it cools, never two. A fall is cream, a fast fall the warning orange, a rise the health green; Calor's colours are the other way round (a rise orange, a fall green). A value that reads 100 fills its column and shows no mark. The marks never move, blink or fade, with "Reducir destellos" on or off. With exactly 1 player, offline, the marks read the local simulation.

#### Scenario: Resting thirst
- **GIVEN** a solo player, offline, with exactly 1 player, whose thirst is 70 and falls at the resting drain for 4 seconds
- **WHEN** the HUD draws the Sed row
- **THEN** one cream down arrow shows left of the value

#### Scenario: Thirst in the sun
- **GIVEN** the same player, whose thirst then falls at the sun's drain for 4 seconds
- **WHEN** the HUD draws the Sed row
- **THEN** two orange down arrows show

#### Scenario: Thirst at night
- **GIVEN** a solo player, offline, with exactly 1 player, whose thirst falls at the night's drain
- **WHEN** the HUD draws the Sed row
- **THEN** no mark shows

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
The Calor row SHALL be hidden while heat is 0 and not rising, and shown the moment heat is above 0. The Ánimo row SHALL be hidden while morale is 80 or more and has not fallen in the last 3 seconds, and shown while it is under 80 or falling. Salud, Sed, Hambre and Energía always show, as do the status rows while they apply. The meters window is as tall as the rows on show and never wider than 132. With exactly 1 player, offline, the rows follow the local player's meters.

#### Scenario: A rested player
- **GIVEN** a solo player, offline, with exactly 1 player, at the run's start in the shade
- **WHEN** the HUD is drawn
- **THEN** the meters window shows Salud, Sed, Hambre and Energía and is 132 by 46

#### Scenario: Heat returns the row
- **GIVEN** the same player, who steps into the sun
- **WHEN** heat rises above 0
- **THEN** the Calor row shows at once as the last meter row, and hides again once heat is back at 0 and has stopped falling

#### Scenario: Morale falling above 80
- **GIVEN** a solo player, offline, with exactly 1 player, alone at night with morale 90
- **WHEN** morale falls
- **THEN** the Ánimo row shows, stays while morale is under 80, and hides again once morale is 80 or more and steady

#### Scenario: Status rows under four bars
- **GIVEN** a solo player, offline, with exactly 1 player, who bleeds with heat 0 and morale 100
- **WHEN** the HUD is drawn
- **THEN** "Sangrando" shows under Energía

### Requirement: Teammates show thirst
In co-op each teammate block SHALL show, under the health bar and inside the same 22×10 cell, a thinner thirst bar (22×4, sharing one line with the health bar's 22×6) on the Sed ramp, filled from the teammate's thirst as this peer already receives it; no new state is sent. A sliver of thirst shows at least one pixel, and a dead teammate shows no thirst bar. The block keeps its 128×20. With exactly 1 player, offline, there is no teammate list and so no thirst bar.

#### Scenario: A thirsty teammate
- **GIVEN** a host and a client, the client's thirst at 35
- **WHEN** the host's HUD is drawn
- **THEN** the client's block shows the thirst bar about a third full under the health bar

#### Scenario: A dead teammate
- **GIVEN** a co-op run with Papo dead
- **WHEN** a teammate's HUD is drawn
- **THEN** Papo's block reads "Muerto" and shows no thirst bar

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
The meters window's Ánimo row SHALL keep the label "Ánimo" whatever the shown player's state, adding no row. The shown player's mark is the tier's word below the resting tier ("Bajón", "Hundío"; "Low", "Sunk" in English), "Visiones" ("Visions") while visions are forced at a tier that has none of its own, or the mourning word while a death holds Ánimo under its ceiling, and none otherwise; the words come from `animo_tuning.tres` and `duelo_tuning.tres`. When the local player's own mark comes or changes to another word, the notice row SHALL say it once as news ("Ánimo: Bajón"); a mark that lifts says nothing, and a watched teammate's mark is not said. The row SHALL show while that player is hallucinating even when morale is at rest. A solo player's HUD shows the same.

#### Scenario: Solo label
- **GIVEN** one offline player's HUD
- **WHEN** morale is 40, then 10, then 100
- **THEN** the Ánimo row's label reads "Ánimo" each time, and the mark is "Bajón", "Hundío" and none

#### Scenario: Solo mark on the notice row
- **GIVEN** one offline player's run HUD, the notice row empty
- **WHEN** morale drops to 40
- **THEN** the notice row reads "Ánimo: Bajón" as news, and the Ánimo row still reads "Ánimo"

#### Scenario: Forced visions at rest
- **GIVEN** one offline player at morale 100 whose Ánimo row is hidden
- **WHEN** visions are forced
- **THEN** the row shows reading "Ánimo", the notice row reads "Ánimo: Visiones", and the window has gained that row and no other

### Requirement: Ánimo veil
Each client SHALL draw the shown player's tier over the world, under the HUD's windows: the screen loses the share of colour and gains the dark edge the tier's data names (Bajón 35 % and 15 %, Hundío 70 % and 40 %), moving there at the data's rate per second so that no tier change is a single-frame jump, and clearing the same way. It is drawn from values that peer already has and changes nothing in the run. A dead player has none.

#### Scenario: Solo veil
- **GIVEN** one offline player whose morale drops to 40
- **WHEN** 0.1 s pass, and then 10 s
- **THEN** the colour lost is above 0 and under 10 % at first and 35 % at the end

### Requirement: Los aparecidos
While the local player is hallucinating, alive, not downed and no screen is over the run, their client SHALL draw at most one phantom at a time, chosen by a pure function of the run seed, that player's peer id and the clock (8 s slots, about 6 in 10 holding one): a pale still figure at the edge of the view, or a dark low shape if that spot is water (3 to 6 s, fading in and out); the raft-site arrow flickering where the real arrow would sit (0.8 to 1.6 s); or a patrol chip's outline blinking on the horizon band (0.8 to 1.6 s). A figure SHALL fade away when the player comes within 72 px of where it stands and not return in its slot, and every phantom goes when the player stops hallucinating. Phantoms are never sent to any peer, never added to the run's scene, and nothing in the simulation reads them: no meter, position, inventory, creature or patrol changes because one was shown or dispelled. They are never a pick-up, a named person, a voice with words or a count of anything. With "Reducir destellos" on, the false marks do not blink. One offline player sees them by the same rules.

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

### Requirement: A teammate who is seeing things
Each client SHALL draw a small mark (three dots drifting over the head) over every other living player whose synced `hallucinating` flag is on, and never that player's phantoms. No mark is drawn over the local player, whose own cue is the Ánimo row and the veil; so in a solo run there is no mark and nothing is lost.

#### Scenario: Host and client
- **GIVEN** a host and a client, and the host forces visions on the client's player
- **WHEN** the flag reaches the client
- **THEN** the client's view shows that player's phantoms and no mark; the host's view shows the mark over that player and no phantom

#### Scenario: Solo
- **GIVEN** one offline player seeing things
- **WHEN** the view is drawn
- **THEN** no mark is drawn

### Requirement: Spoken meter lines
When a living player's thirst, hunger, energy, Ánimo or Salud falls below 50 or below 25, or their Calor rises above 50 or above 75, their character SHALL say one short handwritten line in the speech bubble over their head. When their thirst or hunger reaches 0 they SHALL say a line that names it as what is killing them (at least two lines each), and while either is at 0 that line is said in place of any Salud line. The heat lines name a roof or the water, and never a palm as shade. The lines are content (`game/resources/dialogue/meter_voices.tres`): at least eight per meter and step and at least three for each wound, cure and swim, in Spanish with the spoken contractions and in English, some of them hints about what to do. Each set of lines SHALL start a run where a run's worth of them in a row (four) is what the host's player has not read, in the order they are written, or read the longest ago when all were, by the host's profile; every joiner gets those places, and how many times each player has spoken from each set, with the state of the run. The nth time a player speaks from a set, the variant is (the set's start + the player's look slot + n) modulo the number of variants, a wound's set too, so the same line is never said twice running. In a run with no such places the start is the run seed. Every peer works this out from the meters the host replicates and shows the line over the speaker, so teammates see it; nothing is sent for a line and it never changes the simulation. Each peer keeps the lines its screen showed, its own player's and the others', in its profile when the run ends, is given up or is replaced by a new one. A solo player, offline, sees their own lines the same way, by their own profile.

#### Scenario: A solo player gets thirsty
- **GIVEN** a solo run, offline, with exactly 1 player whose meters are full
- **WHEN** their thirst falls to 45
- **THEN** a bubble over their own head shows one of the `thirst_50` lines in Spanish, the one the set starts at, for the show time in the tuning

#### Scenario: Calor counts the other way
- **GIVEN** a host and a client, both on their feet
- **WHEN** the host raises the client's Calor to 60
- **THEN** the host and the client each show the same `heat_50` line over the client's player, and nothing over the host's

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
- **WHEN** they give the run up, start another and get thirsty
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
While a living teammate on the local player's island has their centre outside the view, the local player's HUD SHALL draw one small arrow pointing at them, where the line from the view's centre to them crosses the frame (8,96) to (632,300), in one of eight directions, tinted so it is told apart from the raft-site arrow. A downed teammate's arrow SHALL be in the alert colour, blink (steady with reduce flashes on) and carry their name beside it. Each peer draws its own pointers from the positions and states it already has; nothing is sent and the simulation never changes. Solo there is no teammate and no companion with a body in the world, so nothing is shown; the rule for a companion who falls behind is added when companions exist.

#### Scenario: Solo shows nothing
- **GIVEN** a solo run, offline, with exactly 1 player
- **WHEN** the player walks until the raft site is out of view
- **THEN** no teammate pointer is drawn and the raft-site arrow shows as before

#### Scenario: A teammate walks off
- **GIVEN** a host and a client standing together
- **WHEN** the client's player is moved far to the east of the host's view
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
A teammate pointer and a downed teammate's name SHALL never cover a HUD window, the raft-site arrow, another pointer or another name: a pointer whose place is taken moves along its edge of the frame to the nearest clear place within the tuning's steps, downed teammates first, and is not drawn where there is none; a name with no clear place is left out. No pointer is drawn for a teammate who is in view, dead, on a crossing or not drawn in the world, and none at all while the local player is at sea or the crafting list, a sign note or a full screen is up. Solo, nothing is drawn in any of these cases.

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

### Requirement: Screen fade
The shell SHALL own one screen fade, drawn over the HUD and the screens and under the run menu, on this peer only. It is drawing only: it SHALL never delay, pause or change the simulation, take input away from the game, or send anything to another peer; the host waits for no peer's fade, and the game is live under it. Its times and colours are data (`game/resources/fade_tuning.tres`): 0.4 s out, 0.4 s in, a 1.5 s hold while a libreta line shows and 0.15 s otherwise. A key, button or mouse press later than 0.25 s into a travel or ending fade clears it within 0.2 s and still reaches the game. The screen SHALL never stay covered: 5 s after it stopped being clear the fade clears itself, whatever asked for it. The fade runs while the tree is paused. Other features drive it through `fade_out(colour, seconds)`, which covers the screen until `fade_in(seconds)` (asking again starts the 5 s anew), and `is_busy()`. Exactly 1 player, offline, gets every fade; nothing here needs a teammate.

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

### Requirement: Fade around travel
This peer's own launch, the end of its own crossing and every island load (the next island, a restart after a capture, a release) SHALL fade to black and back; a crossing's end and the island loaded after it are one fade. The line the libreta writes for the island reached SHALL read on the covered screen under its day and mile header, and the libreta card still shows it afterwards; an island that writes no line (island 1, an island restarted) holds only the short time, and a note about someone met is never a loading line. The island is loaded, the players are landed and the clock runs exactly as with no fade: in the same frame, on the same cells, with the same meters.

#### Scenario: Solo travel
- **GIVEN** one offline player whose crossing from the sandbar ends
- **WHEN** the coast cay loads
- **THEN** the fade to black that the crossing's end started is still the one running, it shows the libreta's line for island 2 under "Día 1 · Milla 20", and the screen is clear 0.4 + 1.5 + 0.4 s after it began

#### Scenario: The game does not wait
- **GIVEN** the same solo crossing's end run three times: with the fade stepped by hand, running, and stuck covered
- **WHEN** the island has loaded and 30 ticks pass
- **THEN** the island loaded in the same frame each time, the player stands on the same cell with the same health, energy and thirst, the tree is not paused and the clock ran the same

#### Scenario: Solo launch
- **GIVEN** one offline player at their raft
- **WHEN** the raft launches
- **THEN** the crossing already runs, the screen fades to black with no line and is clear 0.95 s later

### Requirement: Fade at the run's end
When the run ends, the screen SHALL fade to white on a peer whose player landed at the journey's end and to black on every other peer and for every other ending (death, the cutter); with "Reducir destellos" on, the landing's fade is a soft tone from the data, never full-screen white. The summary or the landing card is shown at once, as before, and the fade clears over it.

#### Scenario: A solo death
- **GIVEN** one offline player who dies of thirst
- **WHEN** the run ends
- **THEN** the summary is the screen on show in that frame, the fade is black, and it is clear within 2 s

#### Scenario: A solo landing
- **GIVEN** one offline player leaving the journey's last island alive
- **WHEN** the run ends
- **THEN** the fade is white, and with "Reducir destellos" on it is the soft tone

### Requirement: Death moment
When a player goes down or dies in front of a peer, that peer SHALL lower its Efectos, Ambiente and Música buses, under the levels the player gave them, by the tuning's amount for the fall and the hold and then bring them back; the Master bus (the volume setting) is not touched, and the buses are put back when the run's HUD goes. For a teammate who went down, a "go get them" cue SHALL run for the tuning's time: their off-screen pointer is drawn larger, through the teammate pointers' own emphasis, and while they are in view a chevron in the alert colour is drawn over them (bobbing; steady with reduce flashes on). The cue ends when they stand or die. In co-op the local player's view SHALL rest on their own body for the tuning's time after they die before they watch a teammate; a body that died while its player was away is watched from at once. The moment has no word, no count and no joke. Solo there is no teammate: the duck is the same, no cue is drawn, and the death goes to the run summary as before.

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
- **THEN** the cue is over and their pointer is drawn at its own size

#### Scenario: The view rests first
- **GIVEN** two players in co-op
- **WHEN** the local player dies
- **THEN** the view stays on their own body for the hold, and then follows the teammate

#### Scenario: The client's side
- **GIVEN** a host and a client
- **WHEN** the host player goes down on the host
- **THEN** the client's buses duck and the client's HUD runs the cue for the host player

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
The run HUD SHALL show one badge for each NPC travelling with the party, up to the tuning's limit, stacked in the left column under the raft chip (under the meters window while there is no chip) at the meters window's width, wider only when its need would not show whole, and never past the notes' column. A badge SHALL be a HUD window of the window kit showing the companion's name, a health bar over a row that holds a thirst bar and a hunger bar side by side (thirst on the left half, hunger on the right, on the Sed and Hambre ramps' base colours), and the one line of what they need now. A companion with no meters shows no bars; one who is gone shows the name greyed and the tuning's line, with no bars and no count. With no companion the badges are hidden. The badges SHALL hide while a screen is over the run, SHALL lie inside the 640×360 view, SHALL NOT overlap the meters window, the raft chip, the clock, the notice row or the inventory strip, and SHALL be kept clear of by the interact prompt as any HUD window. They SHALL read what this peer holds and write nothing. A solo player's HUD shows them the same.

#### Scenario: One companion, solo
- **GIVEN** one offline player and an NPC travelling with them at full health, thirst and hunger
- **WHEN** the HUD refreshes
- **THEN** one badge shows the NPC's name, three full bars and no need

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
While the shown player's morale ceiling is under 100, the Ánimo row SHALL stay on show, and at the resting Ánimo tier its label SHALL read the luto word ("De luto", "In mourning") in place of "Ánimo"; a lower tier's name or the visions word takes the label as before. The row shows no number of deaths and gains no new element. It is the same for a solo player's HUD, which never has a lowered ceiling.

#### Scenario: The row names the weight
- **GIVEN** a player at full morale whose Ánimo row is hidden
- **WHEN** a teammate dies and their ceiling becomes 85
- **THEN** the row shows, its bar reads 85 or less and its label reads "De luto"; after the rite the label reads "Ánimo" again

### Requirement: Choosing a background
"Jugar solo" SHALL first open a window headed "¿Qué oficio llevas?" listing every background file by its Spanish name, the saved one marked and focused; choosing one there saves it with the install, closes the window and starts the solo run, and Esc or "Volver" closes it, starts nothing and gives "Jugar solo" the focus back. The lobby SHALL have a row "Tu oficio: <name>", for the host and for every client, that opens the same window over the lobby; choosing there saves it and the row shows it. Ajustes SHALL keep a row "Oficio: <name>" that opens the same window. In every window the focused background shows its description, its skill line, the recipes only it knows ("Sabe hacer: …"), what it starts the run with ("Lleva: …", each item by its Spanish name with its count past one; "Lleva: lo que tiene puesto" for none) and its manía. Choosing one saves it with the install at once and closes the window; Esc or "Volver" closes it keeping the one it had. A fresh install plays the Pescador; a malformed saved value falls back to it. When a run starts, each peer's own player takes the background its install saved: the host checks that the sender owns the player and that the id names a background, keeps the first choice of the run and tells that peer. Inside a run the Ajustes row is hidden, as the name is. Each skill line SHALL name only what the game does for that background. A solo player chooses and plays the same way, offline, with nothing sent.

#### Scenario: Picking the Médico
- **GIVEN** a fresh install with Ajustes open
- **WHEN** the player presses "Oficio: Pescador", focuses "Médico" and presses it
- **THEN** the window showed "Sabe hacer: Suero casero", "Lleva: Sábila ×2, Trapo ×2" and the Médico's manía, the row now reads "Oficio: Médico", and the next solo run's player is a Médico

#### Scenario: Jugar solo asks the oficio first
- **GIVEN** an install that saved the Pescador, at the title
- **WHEN** the player presses "Jugar solo", focuses "Mecánico" and presses it
- **THEN** the window read "¿Qué oficio llevas?" with the Pescador focused and "Lleva: Alicate, Clavos ×4" on the Mecánico, no run had started before the pick, and the run that starts is a Mecánico's, saved with the install

#### Scenario: Volver keeps the title
- **GIVEN** an install that saved the Médico, at the title
- **WHEN** the player presses "Jugar solo", then "Volver"
- **THEN** no run starts, "Jugar solo" has the focus and the Médico is still saved

#### Scenario: A client picks in the lobby
- **GIVEN** a client in the lobby whose install saved the Pescador
- **WHEN** they press "Tu oficio: Pescador" and pick "Médico"
- **THEN** the row reads "Tu oficio: Médico", and when the host starts the run the client's player is a Médico

#### Scenario: One background a run
- **GIVEN** a client whose player is a Médico in a run
- **WHEN** that client asks to be a Músico
- **THEN** the host still holds Médico and the client is told so

### Requirement: Eyes closed
While this peer's own player rests, its screen SHALL be covered by the screen fade (`ScreenFade.fade_out`, held for as long as the rest lasts, past the fade's safety time): a warm dark for a siesta or a wait for the dark, night blue for sleep (`rest_tuning.tres`). The cover hides the picture and the whole HUD, so the player sees no creature, no boat, no warning and no prompt; sound is unchanged. Over the cover and under the run menu, drawn on the same screen as the cover (not in the world's picture under it), the peer reads the hour now (which runs as fast as the night does), what it is doing ("Echando una siesta…", "Esperando la noche a la sombra…" or "Durmiendo…"), the party count in a party of two or more ("X de N durmiendo" asleep, "X de N descansando" in a siesta or a wait), and "Cualquier tecla pa' levantarte", with three small "z" rising and fading beside the title. No hint or short line shows through a cover that is not the rest's own (travel, the run's end). Any key, button or mouse press asks the host to get the player up. When the rest ends the cover clears in `open_eyes_s`, and a reason from the host shows as one line for `note_s` seconds. Every peer draws a small "z z" over each resting body. This is drawing only: it changes nothing on the host. One offline player sees all of it on their own screen.

#### Scenario: Solo closes and opens their eyes
- **GIVEN** one offline player who starts a siesta
- **WHEN** 0.6 s pass, then 8 s more, then they press a key
- **THEN** the screen is fully covered after 0.6 s and still covered 8 s later, the title reads "Echando una siesta…", and after the press the cover clears and the mark over the body is gone

#### Scenario: The lines are seen in a real run
- **GIVEN** one offline player on the first island, under the hut at night, in the game's shell
- **WHEN** they lie down to sleep
- **THEN** the cover closes, and over it, on the same screen, they read the hour, "Durmiendo…" and "Cualquier tecla pa' levantarte"; when they get up the lines go and the cover clears

### Requirement: Rest button and hint
The input map SHALL have a `rest` action (R on the keyboard, the right stick's button on a gamepad), listed on the Controles card as "Descansar, dormir" with its current bindings. While this peer's own player is on their feet and a rest would be accepted where they stand (by the rules a peer can read: the hour, the ground, the shade, a lit fire or a roof), the screen shows the standing hint "[R] Echar una siesta", "[R] Esperar la noche" or "[R] Acostarte a dormir" (followed by the hours of sleep dawn still asks, "(5 h y descansas)", or by "(ya no descansas)" when the night left is too short for them) with the button's label for the device in use; within `wait_hint_tiles` (6) of a ready raft that waits for the dark, a player in the sun reads "Pa' esperar la noche, [R] a la sombra"; a player awake at night with nowhere to sleep reads "Fogatica y [R] al lado: la noche vuela" once a night, for `night_tip_s` (10) after `night_tip_after_s` (8) of it, while at least `night_tip_left_s` (90) of night is left, the island's raft is not built and no threat is known; otherwise no hint. A line too wide for the room beside the meters window goes under it. A solo player sees the same hint.

#### Scenario: The hint follows the place
- **GIVEN** one offline player at 12:40
- **WHEN** they stand in shade, then in the sun, then at night by a lit fire, then the fire goes out
- **THEN** the hint reads "[R] Echar una siesta", nothing, "[R] Acostarte a dormir (5 h y descansas)", nothing

#### Scenario: Solo, told how the night goes by
- **GIVEN** one offline player on their feet at nightfall, with no fire or roof near and the raft not built
- **WHEN** 9 s pass, then 10 more
- **THEN** the strip reads "Fogatica y [R] al lado: la noche vuela", then nothing for the rest of that night

### Requirement: Ánima keys
While the local player is dead and watches a living teammate in co-op, the HUD SHALL show one hint line above the watching line naming three keys (interact: Señalar, use: Avisar, give: Arrimar) for the device in use, and pressing one SHALL ask the host to do it at the spot the player looks at: the mouse's place in the world on a keyboard, the walk stick's lean from the watched teammate on a gamepad, kept within reach of that teammate. The local player sees a faint cursor at that spot; nobody else does. A player who only waits on the shore has no such keys. Solo: the HUD has no ánima keys, hint or cursor.

#### Scenario: Dead and watching
- **GIVEN** a co-op player whose body died and who watches a teammate
- **WHEN** they press interact
- **THEN** one ask to point is sent, at a spot within reach of the watched teammate

#### Scenario: Alive, or solo
- **GIVEN** a living co-op player, or a solo player
- **WHEN** they press interact
- **THEN** no ask is sent and no hint line shows

### Requirement: Ánima marks
Every peer SHALL draw what the host says an ánima did, in the world, faint and brief: a pale ring where they pointed, pale streaks blowing across the spot of a warning from the threat's side with a quiet cue, and a small puff where a nudged item came to rest. Each fades and is gone within the mark's time (data). The marks are drawing only.

#### Scenario: A mark fades
- **GIVEN** a mark just shown
- **WHEN** half its time passes, then the rest
- **THEN** it is fainter, then gone

### Requirement: Apuntes
While this peer's own player is in play, on their feet, and either standing still or moving crouched or crawling, a creature within sight (9 tiles; 18 for the patrol boat) that is not on to anyone SHALL count as watched: its synced brain state is none of its note's aware or away states, a kind that stirs is calm, and for the patrol boat and its soldiers the player's own open eye is shut. A thin line SHALL fill over a watched creature. After 10 unbroken seconds of watching a kind, its handwritten entry (one per creature kind, Spanish and English) SHALL be written in this peer's libreta as one more line, shown as any line is, once per kind a run; a frame in which the kind is not watched starts its count again. Notes last the run and are never sent to another peer. A note SHALL be "in use" when written while fewer than 3 are; the libreta page SHALL list every note under the lines with what it gives and a mark while in use, and a press SHALL put it in use or take it out, a fourth taking the place of the one longest in use. With exactly one player, offline, all of this is the same.

#### Scenario: Solo, ten seconds of watching a crab
- **GIVEN** exactly one offline player standing still 3 tiles from a crab that wanders
- **WHEN** 10 s pass
- **THEN** the libreta holds the crab's entry ("El cangrejo de noche primero mira lo que tú cargas…"), the note is in use, and further watching writes nothing more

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

### Requirement: A background opened by landing
A background whose data sets `needs_win` SHALL be offered only on an install whose profile holds a landed run. The profile (`perfil.cfg`, beside the settings file) SHALL keep `won` from the first run that ends with the party on land, for good, and never a count. Until then the oficio window SHALL list such a background after the others as "<name>  (cerrado)", show one line saying how it opens in place of its description, skill, recipes and manía, and a press on it SHALL pick nothing and leave the window open. Once `won` is kept it is listed (still last) and picked like any other. The host does not check it. Exactly one player, offline, unlocks it by landing alone. Tests use a scratch profile and remove it.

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
A background whose data names a `voice_dialogue_id` SHALL speak from that dialogue in place of the common lines: its meter lines from the state named like the meter step ("thirst_25"), by the same timing and picking rules, and its quick-chat phrases from the state `quick_chat` in wheel order. A step or slot that dialogue lacks SHALL fall back to the common line. El Recomendado's dialogue SHALL hold two or more slogans per meter step and one per quick-chat slot, each in formal Spanish with an English translation, each invented (no real slogan, quote, person or brand), with no spoken contraction. Every other background keeps the common lines. With exactly one player, offline, he reads his slogans over his own head.

#### Scenario: Solo, his thirst speaks a slogan
- **GIVEN** exactly one offline player playing El Recomendado
- **WHEN** his thirst falls below 25
- **THEN** the bubble over him is one of his `thirst_25` slogans, such as "¡La sed es un rezago del pasado que superaremos con disciplina!"

#### Scenario: His quick chat is a slogan
- **GIVEN** the same player
- **WHEN** he says quick-chat slot 2 ("¡Agua!" for anyone else)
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
While the local player is on an island, the HUD SHALL show a tide mark in the gap left of the clock window, touching neither it nor the meters window: a column of water, low over sand at low tide and high at high tide; an arrow for the way the tide turns next (up at low tide, down at high tide); and three pips that go out as the turn comes, one left in the last third. Inside the tide's warning time the arrow and pips are orange. The mark reads this peer's tide and changes nothing; with no tide (a crossing) it is hidden. It is the same for 1 player offline.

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

### Requirement: Spoken water know-how
A player SHALL say, in the meter lines' bubble, how to make water when they hold what it takes: thirsty (under 50) with a nailon and a plastic jug and no still standing on the island; thirsty within 3 tiles of a lit fire with a plastic jug and the pot (in the bag or standing on that fire); and in the squall's warning with a packed catcher (a tarp alone makes no catcher off the bench). Each is said once per island (the rain line once per warning), and only when the player is free to speak, like the meter lines; a peer that does not know a teammate's bag does not say it for them.

#### Scenario: Solo, thirsty with the still's parts
- **GIVEN** a solo run, offline, with exactly 1 player on a reef carrying a nailon and a plastic jug, and no still on the island
- **WHEN** their thirst falls under 50
- **THEN** a still line shows over them once, and falling under 50 again on the same island says nothing more

#### Scenario: A still already up says nothing
- **GIVEN** the same player with a still standing on the island
- **WHEN** their thirst falls under 50
- **THEN** no still line shows

#### Scenario: The squall's warning with a kit
- **GIVEN** a solo player carrying a packed rain catcher
- **WHEN** the squall's warning starts
- **THEN** a rain line shows over them once

### Requirement: The map page
The run menu's "Mapa" SHALL open a paper page inside the 640×360 view with the island this peer's player stands on, north up: seen cells in full ink, cells only the charts showed lighter, nothing where the map knows nothing; the landmarks it knows; this player in red and the other living players on the island in ink; a line with the island's name and how it was drawn, or "En el mar" at sea; a legend. Solo: one offline player sees the same page, the run frozen under it.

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
On an island that floods (weather-daynight "The last tide") this peer's own player SHALL say on landing that the tide is rising and to work on the raft, and at each step the step's line, once (the notice row when they cannot speak). A step under a screen or in the dark breaks its wave then and is told after it, as the tide then stands. The weather window counts the time the ground has left, with the step's hint; the tide mark lights a pip per step to come. The norte says nothing there. The same with exactly 1 player, offline.

#### Scenario: Solo hears the tide rise
- **GIVEN** a solo player on a final bar
- **WHEN** the first step floods ring 1
- **THEN** the player's bubble says the first step's line once, the weather window reads "Sube la marea 3:00" and the tide mark lights two pips

#### Scenario: The norte keeps quiet on the bar
- **GIVEN** a solo player on a final bar whose norte level rises to 1
- **WHEN** the HUD reads it
- **THEN** no norte line is said

#### Scenario: Solo knows from the landing
- **GIVEN** one offline player landing on the bar or on the buoy
- **WHEN** the picture clears
- **THEN** they say that the tide (or the swell) is rising and to get to work on the raft, and the weather window reads "Marea" with the minutes and seconds left of the six

#### Scenario: A step behind the inventory
- **GIVEN** one offline player with the inventory open when a step comes
- **WHEN** they close it
- **THEN** the splash was heard as the step came, and they say its line now, once

### Requirement: Telling the hurricane
On the storm key each peer's HUD SHALL tell the hurricane from the synced weather: while it is warned the weather window reads "Ciclón" with the time left before it comes in (minutes and seconds), and while it blows "Ciclón" with a boss bar of the time it has left; this peer's own player says a line in a bubble only this peer sees when the hurricane is warned (on landing), when it comes in and when it passes (or, with no standing player of its own, the notice row shows the line's short hint). A refused launch shows the rough-sea line. Drawing only: nothing is sent for it. With exactly 1 player, offline, the lone player's HUD tells the same.

#### Scenario: Solo reads the countdown
- **GIVEN** one offline player 30 s after landing on the storm key
- **WHEN** the HUD is drawn
- **THEN** the weather window reads "Ciclón 2:00" and the player said the warning line once

#### Scenario: The storm's bar
- **GIVEN** one offline player 60 s into the hurricane
- **WHEN** the HUD is drawn
- **THEN** a boss bar named "El ciclón" stands three quarters full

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
- **THEN** the player says "Allá pa'l este se ve un carguero trepao en el arrecife. Ahí adentro algo bueno tiene que quedar." once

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
The libreta page's route SHALL mark every fork this peer's player knows. Under a fork stop's miles it lists the short name of every island that stop offers this run (its content file's short name, or its name when it has none), one a line, in the order the stop deals them. The island the party stood on at a stop passed or stands on now, and the heading of the next stop (the stop's first offer while nobody has turned it), are in ink; every other island listed is faded. This peer knows the fork of every stop passed and of the next stop (each is told on landing), and every stop that the top of a lookout showed this peer's player while they stood on the lookout's island (the lighthouse's top shows every stop left); its libreta keeps what a lookout showed for the rest of the run. A stop that is not a fork shows its miles alone. The marks fit the route's column in both languages. Local and read-only: nothing is sent and the run does not change. With exactly 1 player, offline, the page is the same.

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
On a storm key that drew the hotel, this peer's own player SHALL say once, as any chain variant's landing line is told, "¡Un hotel a medio hacer, allá pa'l sur! Si aguantó tanto ciclón, aguanta otro con nosotros adentro." (English: "A half-built hotel, off to the south! If it's stood this many hurricanes, it'll stand one more with us inside."), with the way it lies on that island. The map page names the island "El hotel a medio hacer". A standard storm key says no variant line.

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
When the day count goes up, the clock row's "Día N" SHALL show in the sun yellow for 3 s and then return to the row's colour. The first day a peer shows SHALL not be marked.

#### Scenario: Solo, first dawn
- **WHEN** one player offline sees the night end and the count go from 1 to 2
- **THEN** "Día 2" shows in the sun yellow for 3 s

### Requirement: The raft chip's words are never cut
The raft chip SHALL show its words ("Balsa 120/120") on a row of their own, with the integrity bar and the fitting pips on the row under them, so the longest words fit however many fittings the catalog has.

#### Scenario: Eight fittings
- **WHEN** the catalog has eight fitting recipes and the raft reads 120/120
- **THEN** "Balsa 120/120" shows whole

### Requirement: HUD windows never stack
The rest hint's line SHALL sit under any HUD window of its session that lies on its strip (the libreta's card, the note label) and return to its strip when that window leaves.

#### Scenario: The run's first card
- **WHEN** one player offline stands where a rest is possible while the libreta's first card shows
- **THEN** "Echar una siesta" shows under the card, not behind it

### Requirement: At sea the paper leaves the water ahead clear
While the viewer rides a crossing, the libreta's card SHALL sit with its bottom at y 300, clear of the top of the view where hazards come in, and the clock and journey rows SHALL stay shown.

#### Scenario: The first card on the water
- **WHEN** a solo player launches while a libreta page shows
- **THEN** the card sits low and the rock coming down from ahead stays in view

### Requirement: The island's warnings stay on the island
A player away from the island (launched by a route, at sea or waiting on the next shore, or held off it as a taken captive) SHALL NOT be shown the island's raid warning or raid line, a patrol or squad call window, or the patrol's horizon chip, and SHALL NOT hear its landing steps. A warning or call on show as they leave SHALL go. Teammates still on the island see and hear them as before.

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

### Requirement: Spoken water lines
A player SHALL say, in the meter lines' bubble, a "swimming tires" line the first time they swim in a run, and a "winded" line when they become winded in the water, again only after they had their breath back. The lines are handwritten data in the meter voices' dialogue (states `swim_first` and `winded`) and are said like the meter lines: not while down, hidden or already speaking. With exactly 1 player, offline, the player says them over themself.

#### Scenario: Solo, the first swim
- **GIVEN** a solo run, offline, with exactly 1 player who has not swum yet
- **WHEN** they start swimming
- **THEN** a "swimming tires" line shows over them, and swimming again later says nothing more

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
- **THEN** a disc stands before the "11h" left until dark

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
While somebody on the island whom this peer's player has not met stands out of the view, the player's HUD SHALL show one wisp of smoke at the view's edge, where the line from the view's centre to them leaves the raft-site arrow's frame: the nearest first, then the next. A person is met once the player has been within `met_tiles` (9) of them with them in view, and everyone within `camp_tiles` (10) of that person is met too. The smoke says that somebody is there, not who. There is none for a person whose data says they hide, in weather that keeps patrols in port or blinds sight, for a player at sea, held or taken, or under a screen, and it never covers a HUD window or an arrow. On the first `lines_a_run` (2) islands where it shows, the player remarks on it once, in a bubble only that peer sees. Each peer draws its own; nothing is sent and the simulation never changes. The numbers are data (`smoke_sign_tuning.tres`).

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

### Requirement: Menus with a gamepad alone
Every menu SHALL work with a gamepad alone: the D-pad or the left stick moves the focus to every button that can be pressed, A presses the focused one and B goes back as Esc does. While a window is open over a screen, the focus SHALL stay inside that window.

#### Scenario: A solo run with the gamepad
- **GIVEN** exactly 1 player, offline, on the title with only a gamepad
- **WHEN** they press A on "Jugar solo" and choose an oficio with A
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
The Controles card SHALL offer "Cambiar teclas" on the title and in the run menu: a list of the actions with their key and their gamepad button. Choosing one and pressing another input SHALL change it at once, on this install only, and keep it across launches. Every key the HUD names SHALL be the chosen one. "Restablecer" SHALL bring back the game's own.

#### Scenario: A new key
- **GIVEN** exactly 1 player, offline, in "Cambiar teclas" from the title
- **WHEN** they choose "Interactuar" and press T
- **THEN** T interacts and E no longer does, prompts read "[T]", and it is still so after the game starts again

#### Scenario: Co-op
- **GIVEN** a host with a client in a run
- **WHEN** the client changes a key in the run menu
- **THEN** only the client's own keys change, and the run goes on meanwhile

### Requirement: Every action keeps an input of its own
An input another action uses SHALL be swapped with it. Inputs the menus, the slots and the pause need SHALL be refused, and Esc or Start SHALL give up a change.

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
With "Grande" the words read in a run SHALL be drawn with 16 px letters: talk and scene cards, signs and found texts, the libreta's card, notes, notices, prompts and speech bubbles in rows 16 px apart, and the item card, the crafting list and the trade, choice, dominoes, locker and set-piece panels in rows 15 px apart, with the item line over the slots as tall as its letters. Each window grows to hold its text, stays clear of the meters, the clock, the notice row and the slots, and no word is lost. The item card and the crafting list read over the libreta's card. The meters, the clock, the weight, the digits on the slots, the sky panel and the menus keep their size. Solo: the same.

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
A run's HUD SHALL name the inputs of the device the player used last from its first frame, whichever screen they used it on. The mouse's pointer SHALL hide while a gamepad is in use and show again when the mouse moves or a key or a mouse button is pressed.

#### Scenario: A solo run begun with a gamepad
- **GIVEN** exactly 1 player, offline, on the title
- **WHEN** they press A on "Jugar solo" and the run starts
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

#### Scenario: Anfitrión
- **WHEN** a heading reads "IP del anfitrión"
- **THEN** its "f" and its "i" are two letters

### Requirement: Sound window
Ajustes SHALL open a "Sonido" window, from the title and inside a run, with "General" (the volume Ajustes also shows), "Música", "Ambiente" and "Efectos", each 0 to 100 % in steps of 10. A step is saved and heard at once, on this computer only. A step button at its end is off and hands the focus to the other one of its row. Esc and "Volver" return to Ajustes.

#### Scenario: Quieter music
- **GIVEN** exactly 1 player on the title, offline
- **WHEN** they open Ajustes, "Sonido" and step "Música" down three times
- **THEN** the title's music is quieter at once, "General" is as it was, and the next launch keeps 70 %

#### Scenario: The same volume in both windows
- **WHEN** the player lowers "General" and goes back
- **THEN** Ajustes shows the new "Volumen"

### Requirement: Sounds in writing
The "Sonido" window SHALL have "Escribir en pantalla lo que suena", off on a fresh install, saved and applied at once, on this computer only. While it is on, a window in the lower left corner of the run's HUD SHALL name each sound that has words as it is heard, with an arrow on the side it comes from when it comes from one, for 2.5 s. The same sound heard again SHALL keep its row. A looping warning SHALL stay written while it is heard, and another loop SHALL be written as it starts to be heard. The window SHALL hold three rows, or two of large letters; a new sound takes the place of the one that would go first, and warnings SHALL leave a row for the rest. It SHALL stay clear of the strip and the notice row, and hide while a screen covers the run. A sound too far to be heard is not written, and the volume changes nothing. It never changes the simulation.

#### Scenario: A bark to the left
- **GIVEN** exactly 1 player, offline, with the option on and the volume at 0 %
- **WHEN** a dog barks to their left
- **THEN** the corner shows "Ladrido" with an arrow to the left, and it goes after 2.5 s

#### Scenario: A patrol's motor
- **GIVEN** the option on
- **WHEN** a patrol's motor is heard for a minute and fades
- **THEN** "Motor: patrulla" stays for that minute and goes soon after

#### Scenario: Two motors and a clap of thunder
- **GIVEN** two warnings that stay on show
- **WHEN** it thunders
- **THEN** all three are written

#### Scenario: Off
- **GIVEN** a fresh install
- **WHEN** a run is played
- **THEN** no sound is written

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
When a client loses the host during a run, the host-lost screen SHALL say that the player's body waits 90 seconds if the game is still open, and SHALL offer "Volver a entrar", with the focus, above "Volver". It joins the same host again through the join screen, which says how the try goes and keeps the address for another. With no host to go back to, or outside a run, the screen is as before. Solo never shows it.

#### Scenario: One press back
- **GIVEN** a client that lost its host during a run
- **WHEN** the player presses "Volver a entrar"
- **THEN** the join screen shows the same address, connecting

#### Scenario: Leaving instead
- **WHEN** the player presses "Volver" or Esc
- **THEN** the title shows

### Requirement: Nothing covers what the player is saying
While the local player has a speech bubble, the coast guard's loudhailer window SHALL be placed clear of it, and the libreta's card SHALL move to the foot of the screen when the bubble reaches it and stay there until it leaves. Solo the same.

#### Scenario: Solo, the first sight of the coast guard
- **GIVEN** one offline player whose bubble names the patrol boat
- **WHEN** the boat hails and a libreta page shows
- **THEN** neither the hail's window nor the card overlaps the bubble

### Requirement: Pasting an invitation
The join screen SHALL take the whole message the host sent and keep only its address. "Pegar" reads what was copied, only when pressed, and leaves the focus on "Conectar"; with no address in it, the screen says so and keeps what was there.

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
"Desde otra casa" in the host's lobby and "Invitar" in the host's run menu SHALL open a window with the steps for a friend in another house: the router's usual page, the UDP port the host opened and this computer's address, and the public address to look up and write. "Copiar invitación" copies a message with the version, how to join and that address, and keeps the address on this computer for next time. Solo and clients never see it.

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
On the Recuerdos page every keepsake's button SHALL show its whole name with the tick of a chosen one, in Spanish and in English, with no letter cut by the button's edge.

#### Scenario: Solo, the longest name chosen
- **GIVEN** one offline player who has opened every keepsake
- **WHEN** they choose the Medalla de la Caridad
- **THEN** the button reads "Medalla de la Caridad  ✓", tick included

### Requirement: The quick press
In co-op the quick-chat button let go within 0.2 s SHALL point: at the spot under the mouse, or on a gamepad at the thing nearest where the walk stick leans. Held longer, it opens the wheel, whose phrases all fit inside its window with a line under them saying what the quick press does. The Controles card has a row for it.

#### Scenario: A quick press
- **WHEN** a player presses and lets go of Q within 0.1 s
- **THEN** the wheel never shows, no phrase is said and the spot under the mouse is pointed at

### Requirement: Marks from the party
A pointed spot SHALL show for 6 s on every peer ashore as four corners in the pointer's clothing colour, with a plate giving their name and what this peer sees there, in its own language. It follows a creature that moves. A concealed item or a creature in hiding is never named. When the spot is out of view the plate stands at the edge of the view with an arrow, clear of the HUD's windows and the other arrows.

#### Scenario: A coconut in view
- **WHEN** Papo points at a coconut in Yuni's view
- **THEN** Yuni reads "Papo: ¡Mira! Coco" over it

#### Scenario: Something hidden
- **WHEN** Papo points where a concealed item lies
- **THEN** Yuni reads "Papo: ¡Mira!" and no name

### Requirement: Words from out of view
A quick-chat phrase said by a teammate ashore who is out of view SHALL show at the edge of the view for 4 s, with an arrow toward them. While they are in view their bubble is enough. Solo has no teammate and shows none.

#### Scenario: Help from far away
- **GIVEN** Papo is out of Yuni's view to the east
- **WHEN** he says "¡Ayuda!"
- **THEN** Yuni reads "Papo: ¡Ayuda!" at the east edge

### Requirement: The raft is everyone's
In co-op, the counts of "Objective while building the raft" SHALL also include what teammates carry who are standing, connected, free and on the same island. When they cover everything still missing and the local player carries none of it, the row reads "Otros traen lo que falta" ("The others have the rest"). With exactly 1 player the counts are the player's own.

#### Scenario: A teammate has a tube
- **GIVEN** an empty raft site, Papo carrying 1 inner tube and Yuni nothing
- **WHEN** the HUD is drawn on either screen
- **THEN** both rows read "Arma la balsa: 1/2 cámaras"

#### Scenario: Nothing left to fetch
- **GIVEN** Papo carries all the current stage still needs and Yuni none of it
- **THEN** Yuni's row reads "Otros traen lo que falta" and Papo's "Lleva to' pa' la balsa"

#### Scenario: Papo goes down
- **WHEN** Papo is downed
- **THEN** what he carries no longer counts

#### Scenario: Alone
- **GIVEN** exactly 1 player, offline, carrying 1 inner tube
- **THEN** the row reads "Arma la balsa: 1/2 cámaras"

### Requirement: Friends who rest say so
While teammates rest and the local player is on their feet and free to rest, the hint row SHALL read how many of the party rest and how to join them, or what is missing where they stand (shade, a fire, a roof in the hurricane). While teammates only take a siesta, a player who cannot take one there reads nothing. A resting player whose party has one player up reads that player's name after the count. Solo shows none of it.

#### Scenario: One waits, one works
- **GIVEN** a host and a client by day beside a raft that waits for the dark, the client resting in shade
- **WHEN** the host's player stands in shade, then in the sun
- **THEN** the host reads "1 de 2 descansan. [R] y el tiempo vuela", then "1 de 2 descansan. [R] a la sombra", and the client reads "1 de 2 descansando. Falta" and the host's name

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
"Guardar y salir" SHALL ask first, saying where the run goes on and what is lost, with "Cancelar" focused. Confirming keeps the run and shows the title. While anybody in the run is at sea, caught or fallen, the menu SHALL say why not and ask nothing. When the file can't be written the run SHALL go on and a notice say so.

#### Scenario: Solo leaves
- **GIVEN** a solo run, offline, with exactly 1 player on an island
- **WHEN** they pick "Guardar y salir" twice
- **THEN** the title shows with "Seguir el viaje" focused

#### Scenario: At sea
- **GIVEN** a solo player crossing on a raft
- **WHEN** they pick "Guardar y salir"
- **THEN** the menu says there is nowhere to stop on the open sea and stays open

#### Scenario: A teammate down
- **GIVEN** a host with a client whose player lies downed
- **WHEN** the host picks "Guardar y salir"
- **THEN** the menu says somebody is down and stays open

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
A landing line that speaks of a place SHALL name the way there from the landing, one of eight (north, northeast, east and so on; between two when the shorter side is at least half the longer), true on every seed: the hotel, the quarry, the blue hole, both faces of the lighthouse and a plain reef's empty raft. On the family's storm cay it says a plank house with people in it stands that way and takes a hurricane, after the storm's own warning. The same with exactly 1 player, offline.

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
- **WHEN** they pick "Jugar solo"
- **THEN** the oficio window opens with no question

### Requirement: A window over the settings dims them
"Comodidad" and "Sonido" SHALL dim the settings behind them while they are open, as every other window over a page does.

#### Scenario: Solo, the sound window
- **GIVEN** one player on the settings, on the title or in a run
- **WHEN** they open "Sonido"
- **THEN** the settings behind it are darker than the window, and are bright again when it closes

### Requirement: Opening the game to the internet
The host's window for a friend in another house SHALL offer "Abrir por internet", which asks the router to let the game's port in. Nothing is asked before that press. While the router answers the button waits and the window says so. Once open, the public address is written in its place, with its port where the router gave another, the steps by hand go away, "Copiar invitación" has the focus and the button reads "Cerrar por internet". When the router does not answer or says no, the window says which and keeps the steps by hand. When the router has no public address, it says that a friend should host. A platform whose friends need no port has no button, and solo and clients never see it.

#### Scenario: One press, exactly 1 player hosting
- **GIVEN** exactly 1 player hosting on UDP port 7780, with a router that says yes
- **WHEN** they press "Abrir por internet" and then "Copiar invitación"
- **THEN** the message copied holds the router's public address and port 7780

#### Scenario: Only looking
- **WHEN** the host opens the window and closes it again
- **THEN** the router was asked nothing

#### Scenario: A router with it turned off
- **WHEN** no router answers
- **THEN** the window says it may have UPnP turned off and shows the steps by hand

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

Every way SHALL name the same thing, give the way to the same place, tell the same advice and take at most 120 characters. Each peer chooses for its own screen; nothing is sent and the run does not change. Solo: the same with exactly 1 player, offline.

#### Scenario: Solo, four runs
- **GIVEN** exactly one player, offline, on a new profile
- **WHEN** the norte's first level comes in each of four runs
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
