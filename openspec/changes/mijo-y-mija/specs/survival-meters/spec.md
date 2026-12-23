## ADDED Requirements

### Requirement: Who sleeps in the family's bed is seen
While players lie in the storm key family's bed, the bed on the island and the one on the sleep screen SHALL show their own heads, asleep, under the blanket and inside the net: one to four, each in their own look. A player who sleeps elsewhere is not shown in it. It is drawing only.

#### Scenario: Solo, a woman sleeps in it
- **GIVEN** exactly one offline player, a woman
- **WHEN** she lies down in the family's bed
- **THEN** the head on the pillow has her hair and her skin

#### Scenario: Two in one bed
- **GIVEN** two players
- **WHEN** both lie in it
- **THEN** two heads are seen
