# Spec Delta

## ADDED Requirements

### Requirement: Recipes only the run gives
A recipe with `taught_only` SHALL be known to no player at the start of a run, whatever their background: the crafting list does not show it and the host starts no craft of it. A player makes it only once the run taught it to them or lent it to them. It is never set on a recipe a run needs to be won. The first is `raft_amarre`, a mend worked at the raft (1 rope, 10 s, +45 integrity), so it can be made on a reef, which has no workbench.

#### Scenario: Nobody starts with the lashing, solo
- **GIVEN** 1 player, offline, of any background
- **WHEN** their known recipes are listed and the host is asked for `raft_amarre`
- **THEN** the list does not hold it and the host returns no recipe

### Requirement: Lent recipes
A TEACH_RECIPE effect whose param is `lend` SHALL lend its recipe to each player it lands on for `count` makes, on the host. A lent recipe is known like a learned one and the crafting list shows the makes left after its name ("Amarre marinero (2)"). Each make of it by that player spends one (a raft job when the player opens it, a bench craft when it completes); after the last the player no longer knows it. A second loan of the same recipe adds its makes, up to 9. A recipe the player already knows for good is not lent; a recipe on loan that the run then teaches is known for good and loses its count. The owning peer alone is told, in the message that already carries what it has learned; a client cannot lend itself a recipe, and a malformed entry from the host is dropped. Nothing is kept between runs. The same for exactly 1 player offline, with nothing sent.

#### Scenario: Two makes, solo
- **GIVEN** 1 player, offline, lent the lashing for 2 makes, at a raft with 10 integrity
- **WHEN** they open the mend twice, each finished and the raft set back to 10
- **THEN** each mend leaves the raft at 55, the count goes 1 then 0, the recipe is no longer known and a third job does not open

#### Scenario: A bench craft spends a make
- **GIVEN** 1 player, offline, lent a recipe for 1 make
- **WHEN** the crafter completes it
- **THEN** the recipe is no longer known

#### Scenario: Loans add and learning ends them
- **GIVEN** a player lent the lashing for 1 make and then for 2
- **WHEN** the run teaches them the lashing
- **THEN** they had 3 makes, then know it for good with no count, and a new loan is refused

#### Scenario: A loan reaches the client
- **GIVEN** a host and a client
- **WHEN** the host lends the client's player the lashing for 2 makes and one make is then spent
- **THEN** the client's own copy shows 2 makes and then 1, and the host's own player does not know the recipe

#### Scenario: The effect's words
- **GIVEN** a favour whose effect lends the lashing for 2 makes
- **WHEN** its line is asked in Spanish and in English
- **THEN** it reads "Presta: Amarre marinero (2 usos)" and "Lends: Sailor's lashing (2 uses)"
