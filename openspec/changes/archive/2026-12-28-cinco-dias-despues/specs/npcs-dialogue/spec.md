## ADDED Requirements

### Requirement: What a text says of a rule is the rule
The texts below SHALL say what the game does, in both languages; whoever changes the rule changes the words:
- the norte: with no sun the still stops, and that is all the water that stops;
- the crocodile, in the album and in the tip after a death: it hunts at night and in fog;
- the iguana's page: on its tail side it sees little, and at midday next to nothing;
- the needlefish: nobody can light the stove at sea or put it out, so its first sight speaks only of one that already burns, and its hint is to set off at night with none lit, or to hold a torch away from it;
- the almendrón: a squall tears a good piece off it and does not sink it;
- the storm cay's chair, in the ending not yet seen: there is one where the cay has the family's house;
- the libreta among the mangroves: the guard does not see whoever hides in the roots;
- the player's own voice at sea: a hide does not heal by itself there;
- the quarry's pit: it holds old rainwater from the start;
- whatever gets somebody up from the ground gets up whoever is down, a teammate or not.

#### Scenario: Solo, a norte over the still
- **GIVEN** exactly 1 player, offline, on the day the sky closes
- **WHEN** the norte is announced
- **THEN** they read that the still does not drip, and never that there is no water to be had

#### Scenario: Solo, fog on the river
- **GIVEN** exactly 1 player, offline, who died to a crocodile by day in fog
- **WHEN** the summary gives its tip
- **THEN** it says "De noche o con neblina"

### Requirement: In the hurricane nobody sends the player to the ground
While the island's hurricane blows, what a companion says of it SHALL never send the player to the ground or face down: lying down in the open protects from nothing. Whoever gives an order SHALL say a roof or inside, in words that hold for somebody in the open and for somebody already under cover.

#### Scenario: Solo, eight who give an order
- **GIVEN** exactly 1 player, offline, with a companion on the storm cay
- **WHEN** they talk while the hurricane blows
- **THEN** Papo, Dayana, Marisol, Yusnavy, Tania, Tomás, Alfredo and El Chino each say a roof or inside with their own joke, and Ramón and Yunior give no order

### Requirement: Caridad's own light
Whoever knows Caridad from another run SHALL hear of a lighthouse with no power, and not of one that is dark: she may have lit it by hand that very night. She SHALL offer the lesson for a night with stars, and put it off to wherever the sky clears.

#### Scenario: Solo, the lamp is lit
- **GIVEN** exactly 1 player, offline, who has known Caridad before, on a night when her lamp burns
- **WHEN** they greet her
- **THEN** no greeting says that the lighthouse is dark or has not been lit
