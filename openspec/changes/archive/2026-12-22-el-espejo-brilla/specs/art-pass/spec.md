# art-pass delta

## ADDED Requirements

### Requirement: The mirror's light
While a player holds the hail of a route that asks for the mirror (the fishing boat's), by day under a clear sky and with the mirror in their bag, the glass SHALL show over their head on the carrier's side, catch the sun and throw a beam and a patch of light on the carrier where it is drawn, on and off fewer than three times a second. With "Reducir destellos" on it SHALL stay lit, small, and never blink. It SHALL end with the hold. Every peer SHALL show it for every player from what it already holds; nothing is sent for it. Drawing only. With exactly 1 player, offline, it is the same.

#### Scenario: Solo, the hail at noon
- **GIVEN** one offline player beside the fishing boat at 12:10 under a clear sky with a mirror
- **WHEN** they hold the hail
- **THEN** the glass over their head flashes and the boat's side lights up with it, until they let go or the boat stops

#### Scenario: Solo, a fire at night
- **GIVEN** the same player at 20:15 beside a lit fire, the mirror still in the bag
- **WHEN** they hold the hail
- **THEN** no light of the mirror shows

#### Scenario: A teammate hails
- **GIVEN** a host and a client by the boat at noon
- **WHEN** the host's player holds the hail with a mirror
- **THEN** the client's screen shows the light over the host's player

### Requirement: A carrier keeps off the beach
A route's carrier that swims or sails by (the fishing boat, the dolphins) SHALL be drawn out from the shore cell it is called from, by the shortest step up to its own reach that leaves its picture wholly on water, or the one that leaves least of it ashore when none does. A carrier that lies on the shore (a wreck, a moored boat, a turtle being tended) SHALL not move. The cell it is called from, and every rule read from it, SHALL stay the same. Drawing only.

#### Scenario: Solo, the boat off a straight beach
- **GIVEN** one offline player on a beach whose last cell of water is where the fishing boat is called from
- **WHEN** the boat shows
- **THEN** all of it is drawn on the water, and it is called from the same place
