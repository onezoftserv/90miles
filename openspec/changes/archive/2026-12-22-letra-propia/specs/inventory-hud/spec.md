## MODIFIED Requirements

### Requirement: Launch warning
While a launch from a built vessel would be seen by a patrol (guardacostas-stealth "Launch in view"), its launch prompt SHALL add warning lines from the HUD text file, each within one line of the prompt: by day "De día te ve la lancha." and "Sal de noche o con turbonada.", at night "La luz te 'tá alumbrando." Each peer works it out from the phase, the weather and the boats' synced state. The warning never refuses: holding still asks the host, which decides. Solo the same.

#### Scenario: Solo by day
- **GIVEN** a solo player beside a built raft on the sandbar at 14:00 in calm weather
- **WHEN** the HUD is drawn
- **THEN** the prompt reads "[E] Zarpar en la balsa" and its lines include "De día te ve la lancha." and "Sal de noche o con turbonada."

#### Scenario: Solo at night, out of the light
- **GIVEN** a solo player beside a built raft on the sandbar at 22:00, no searchlight on them
- **WHEN** the HUD is drawn
- **THEN** no warning line shows

#### Scenario: A client sees the warning
- **GIVEN** a host and a client beside a built raft on the sandbar at 14:00 in calm weather
- **WHEN** the client draws its HUD
- **THEN** its launch prompt shows the day warning, as the host's does

### Requirement: Give key on the item line
While a standing teammate is within 1 tile and the player is not on a crossing, the selected item's line SHALL end with the give key, the give verb and that teammate's name: "Coco · [F] Beber · [G] Dar: Papo". When that does not fit the line's width the name is left out ("· [G] Dar"), and when that does not fit either the give part is left out; the button works all the same. The verb comes from `hud_text.tres` (`give`) and the key follows the device.

With no teammate in reach the line ends with "· [G] Soltar" instead, when it fits and the stack may be set down. With exactly 1 player it is always that.

#### Scenario: Beside a teammate
- **GIVEN** a player with a coconut selected and a teammate named Papo half a tile away
- **WHEN** the line is shown
- **THEN** it reads "Coco · [F] Beber · [G] Dar: Papo"

#### Scenario: The teammate walks off
- **GIVEN** that line showing
- **WHEN** Papo moves 2.5 tiles away
- **THEN** the line reads "Coco · [F] Beber · [G] Soltar"

#### Scenario: Solo
- **GIVEN** a 1-player run with a coconut selected
- **WHEN** the line is shown
- **THEN** it reads "Coco · [F] Beber · [G] Soltar"

### Requirement: The effect line names the cooling
The selected item's effect line SHALL name a use's lowering of Calor with the meter's word and the signed amount, after the use's other effects ("Calor -20", English "Heat -20"), cut at the row's width like any line. Solo the same.

#### Scenario: Solo selects a coconut
- **GIVEN** one offline player with a knife and a coconut, thirst, hunger and energy at 50
- **WHEN** the coconut is selected
- **THEN** the effect line reads "Sed +15 · Hambre +5 · Energía +10 · Calor -20"

### Requirement: The launch names who stays
A launch prompt SHALL add one line naming each companion who joined the party and whom the launch would leave on the island. This covers a built raft's launch prompt and the prompt of a carrier ready to take riders. A companion stays when it stands beyond the route's boarding radius of the launch point, or when the vessel would have no room for it after the players who would ride and the companions before it (the boarding rule). The line comes from the HUD text file and fits one line of the prompt:
- one companion: "Papo se queda";
- two: "Papo y Dayana se quedan";
- more, or two whose names do not fit: "Se quedan 3 compañeros".

With nobody staying there is no line. Each peer works it out from the synced companion bodies and players. The line never refuses: the hold still launches. Solo the same.

#### Scenario: Solo, Papo far from the launch
- **GIVEN** one offline player at the wreck's mended launch, and Papo standing beyond its boarding radius
- **WHEN** the HUD is drawn
- **THEN** the launch prompt's lines include "Papo se queda"

#### Scenario: Solo, Papo beside the launch
- **GIVEN** one offline player and Papo, both at the mended launch
- **WHEN** the HUD is drawn
- **THEN** no stay line shows

#### Scenario: A client sees the warning
- **GIVEN** a host and a client, Papo following them far from the mended launch
- **WHEN** the client works out its launch prompt
- **THEN** it says "Papo se queda", as the host's does

### Requirement: A long notice shows in two rows
A line on the notice row wider than the row SHALL show whole, broken at its spaces into two rows, the row growing up one row so its bottom stays where one row's is. The row SHALL still report the whole line as shown. A short line keeps the one row.

#### Scenario: Solo, a line wider than the row
- **GIVEN** a 1-player run, offline
- **WHEN** a line half as wide again as the row shows
- **THEN** it shows whole in two rows above the selected item's line

#### Scenario: Solo, the raid leaves its nest
- **GIVEN** a 1-player run on an island with a raid, offline
- **WHEN** the raid line ("¡Los cangrejos, caballero! Pa'l agua o pa' la candela.") shows
- **THEN** it shows whole above the selected item's line

### Requirement: The raft's prompt shows its state
A built raft's launch prompt SHALL add a line with its integrity and maximum as this peer has them ("Balsa 90/120"), then, when it has fittings, their Spanish names in fitted order, whole, on two lines at most; names that do not fit become a count ("+4"). The raft's list shows the same lines at its head. Below half its maximum it adds the raft's warning line, which never refuses a launch. Solo the same.

#### Scenario: Solo at a worn raft
- **GIVEN** a solo player beside the coast cay's beached raft at 48 of 100 with no fittings
- **WHEN** the HUD is drawn
- **THEN** the prompt reads "[E] Zarpar en la balsa", its lines read "Balsa 48/100" and the raft's warning line, and holding E for 1 s still launches the raft

#### Scenario: A fitted raft
- **GIVEN** a solo player beside a beached raft at 90 of 120 with the clavazón and a toldo
- **WHEN** the HUD is drawn
- **THEN** its lines read "Balsa 90/120" and "Clavazón · Toldo", and no warning line shows

#### Scenario: Four fittings wrap whole
- **GIVEN** a solo player beside a beached raft at 90 of 120 with the clavazón, the defensas, a toldo and the tarp sail
- **WHEN** the HUD is drawn
- **THEN** its lines read "Balsa 90/120" and "Clavazón · Defensas · Toldo · Vela de lona"

#### Scenario: Five fittings wrap whole
- **GIVEN** a solo player beside a beached raft at 90 of 120 with the clavazón, the defensas, a toldo, the tarp sail and the lantern
- **WHEN** the HUD is drawn
- **THEN** its lines read "Balsa 90/120", "Clavazón · Defensas · Toldo · Vela de lona" and "Farol"

#### Scenario: Nine fittings end on a count
- **GIVEN** the same raft with all nine fittings, the locker first
- **WHEN** the HUD is drawn or the raft's list opens
- **THEN** the fittings read "Cajón · Clavazón · Defensas · Farol" and "Fogón de lata · Relleno de goma · +3"

### Requirement: The card shows its words whole
The item's description SHALL take the rows the card's other rows leave, up to the tuning's limits, and every shipped item's card SHALL show whole in Spanish and English. A line wider than the card SHALL break at its words, indented, and only a single word wider than a row is cut. When there is no room, the description gives way first.

#### Scenario: Solo, an unknown fruit
- **GIVEN** exactly one player, offline, holding a fruit nobody has named
- **WHEN** its card shows
- **THEN** the note reads "Ni idea de qué es: comida o veneno" whole

#### Scenario: No room
- **GIVEN** a card whose numbers fill every row
- **WHEN** it is built
- **THEN** the numbers show and the description does not
