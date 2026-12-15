## ADDED Requirements

### Requirement: Digging in by hand
While the hurricane is warned or blowing on the island, a player with nothing in hand SHALL be able to dig a pit with bare hands on beach or dune ground: a ground recipe that needs no capability and no tool, with the prompt "[E] Cavar Hueco a mano", a 12 s hold and 10 energy. It makes the same pit as the shovel-oar's (`hueco`): shade, hiding, a stash, and shelter from the hurricane. Before the hurricane is warned and after it has passed the recipe is not offered, so no other island and no other time gets pits without a shovel. The pit is host state that every client and a late joiner see, as the shovel's is. With exactly 1 player, offline, the lone player digs by the same rule.

#### Scenario: Solo digs in with bare hands
- **GIVEN** one offline player on the storm key's dune with nothing in hand, the hurricane warned
- **WHEN** they hold interact 12 s
- **THEN** the prompt read "[E] Cavar Hueco a mano", a pit stands on their cell and their energy is 10 lower

#### Scenario: Not without a hurricane
- **GIVEN** one offline player with nothing in hand on the sandbar's dune, and the same player on the storm key after the hurricane has passed
- **WHEN** they look at the ground
- **THEN** no hand-dug pit is offered
