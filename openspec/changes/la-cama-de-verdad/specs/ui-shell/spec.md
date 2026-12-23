## MODIFIED Requirements

### Requirement: The goal while a friend is on the ground
While a friend lies downed on the same island, the objective row of the one who is to go SHALL read "Dale agua a <name> · N s" when something in their bag would stand the friend up, and "Búscale agua a <name> · N s" when nothing would, N the seconds the friend has left, in the color of a warning. One player goes for each fallen friend: somebody with such a drink before somebody without, then the nearest. The others keep their own goal. While a hurricane is announced the friend comes before its goals; while it blows, only a friend under cover with the drink in the bag of the one who goes, and otherwise the hurricane's goal stands. With exactly 1 player nobody else can fall, and the row while they are down themselves is unchanged.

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
