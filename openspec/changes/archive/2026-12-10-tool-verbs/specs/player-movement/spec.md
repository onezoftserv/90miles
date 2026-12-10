# Spec Delta

## ADDED Requirements

### Requirement: The tool in hand
The item in the slot a player has selected on their strip SHALL be the item in that player's hand, and it SHALL decide the verb of an interaction. Tool verbs are data rows (`game/resources/tool_verbs.tres`): a kind of target, a capability the item in hand must have, the prompt's verb, the hold (a time of its own, or a share of the target's own hold) and the uses the tool loses. An interactable names its kind; where two rows fit, the first wins. When the hold completes with a row, the hold took the row's time, the listeners are told a tool was used, and the tool loses the row's uses on the host. With nothing in hand, with an item that has no row for that kind, or with a row that only scales a hold the target does not have, the target's own verb, hold and costs SHALL be exactly what they are with no tool. An item that is carried but not selected gives no verb. The host decides: each peer tells the host which of its own slots is in hand, the host keeps it only when that slot exists, and a body no strip has ever set has nothing in hand. Solo: every tool verb is a one-player action and no target needs a tool a lone player cannot have, because each keeps its bare-hands verb.

#### Scenario: Solo, the machete knocks a coconut down
- **GIVEN** one offline player with 80 energy and a machete in the selected slot, beside a palm with 2 coconuts whose climb takes 2 s and costs 5 energy
- **WHEN** they hold interact for 1 s
- **THEN** they carry 1 coconut, the palm has 1, their energy is still 80 and the machete has one use fewer

#### Scenario: Solo, a carried machete that is not selected
- **GIVEN** the same player with the machete carried and a coconut selected
- **WHEN** they hold interact on the palm
- **THEN** the hold takes 2 s and costs 5 energy, as with no machete

#### Scenario: Solo, a blade pries a harvest out
- **GIVEN** one offline player with a knife selected beside a rope with a 4 s harvest hold
- **WHEN** they hold interact for 2 s
- **THEN** they carry the rope and the knife has lost no use

#### Scenario: Solo, a plain pick-up ignores the tool
- **GIVEN** one offline player with a knife selected beside a rope with no harvest hold
- **WHEN** they press interact
- **THEN** they carry the rope at once and the knife has lost no use

#### Scenario: The host keeps a client's hand
- **GIVEN** a host and a client
- **WHEN** the client selects its slot 5, and then names a slot that does not exist
- **THEN** the host's body for that client has slot 5 in hand after the first, and still slot 5 after the second; the host's own player's hand never changes
