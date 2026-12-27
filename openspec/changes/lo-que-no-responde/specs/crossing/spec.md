## MODIFIED Requirements

### Requirement: A call its reader can obey
A call on the crossing HUD's line row, and what the cutter's pass says, SHALL ask only what its reader can do where they are and what helps them there. Where the reader is comes from the crossing itself, never from the route's name: on a shared deck, on a board of their own, in the water with their vessel still afloat, or in the water with nothing to climb on.
- A squall's near call SHALL tell a loose rider to tie down only on a shared vessel whose route a squall throws riders from; on a board, which has no rope, it says that it will knock them off and to climb right back on; on a vessel no squall throws riders from, that nobody goes in; in the water, what it says today. One that asks nothing of its reader SHALL be said once, for the line's time.
- The cutter's warning and its call SHALL name the rope only on a shared deck, where a rider tied down is not seen; on a board they say to paddle for the dark; in the water, to keep the head low, and once it has seen the vessel, to climb aboard and paddle for the dark; a rider whose own board is gone is told that it saw the others. No line of either cutter SHALL tell anybody to get down on the deck, which hides nobody.
- A fin, the boss's included, SHALL be called to a rider in the water without the order to shoo it: to climb aboard with a vessel beside them, with none that it leaves alone who does not bleed and is not worn out, or, to one who bleeds or is worn out, that it smells them (it takes one such swimmer a pass, so it promises nobody that it is them).
- A swell SHALL NOT be called to a rider in the water, whom it does not sweep.
- A rider who goes in as their vessel breaks for good SHALL be told to swim, not to climb back up, with what they dropped if they dropped anything. A living carrier (the turtle) dives, and is not said to break.
Each peer reads its own row from what it already has; nothing more is sent. With exactly 1 player, offline, the same.

#### Scenario: Solo on a board under a squall
- **GIVEN** exactly one offline player on a board whose squall hits at 20 s
- **WHEN** the near call comes
- **THEN** the row says it will knock them off and to climb right back on, names no rope, and following it puts them back on the board

#### Scenario: Solo on the fishing boat
- **GIVEN** one offline player aboard the fishing boat, whose route no squall throws riders from
- **WHEN** the near call comes
- **THEN** the row says it throws nobody in, for the line's time, and no longer

#### Scenario: Solo, a fin with the raft beside them
- **GIVEN** one offline player in the water beside an intact raft and a fin to the west
- **WHEN** it is called
- **THEN** the row reads "¡Aleta por la izquierda! ¡Súbete, rápido!"

#### Scenario: Solo, the raft breaks under them
- **GIVEN** one offline player with empty hands aboard a raft with no tubes
- **WHEN** a hit breaks it
- **THEN** the row reads "¡Se partió! A nadar.", and with something in their hand it adds that it floats

#### Scenario: Solo, the turtle dives under them
- **GIVEN** one offline player with empty hands on La Vieja's back
- **WHEN** a hit ends her strength
- **THEN** the row reads "¡La Vieja se zambulló! A nadar.", and nothing says that she broke

#### Scenario: Two boards, one gone
- **GIVEN** two riders on a board each, one of whose boards has snapped
- **WHEN** the cutter sees the other
- **THEN** the one on a board is told to paddle for the dark, and the one in the water that it saw the others, with no order to paddle or climb

#### Scenario: A deck and a swimmer read the same light
- **GIVEN** two riders of one raft, one aboard and one in the water, as the cutter shows from the west
- **WHEN** each reads their own row
- **THEN** the one aboard is told to tie down or paddle for the dark, and the other to keep their head low

#### Scenario: Solo, bleeding in the water
- **GIVEN** one offline player swimming with nothing to climb on, bleeding, and a fin to the west
- **WHEN** it is called
- **THEN** the row reads "¡Aleta por la izquierda! Huele sangre o cansancio, y tú hueles a eso."
