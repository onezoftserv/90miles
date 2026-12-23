## ADDED Requirements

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
