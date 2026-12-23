## ADDED Requirements

### Requirement: A companion in trouble wakes the sleepers
While every living player on the island rests with their eyes closed (a siesta, a wait, the night's sleep or the family's bed; not at the dominoes table), the host SHALL look after the companions on that island. It SHALL wake every sleeper, and each SHALL read a line with the companion's name, when a companion:

- has thirst 0, so its health is going: "%s te sacude: ni una gota en el pomo. Sin agua no llega a mañana.";
- has thirst 0 or hunger 0 and its health at or under the line at which its badge says "'Tá mal": "¡%s 'tá en las últimas! Agua o comida, y que sea ya.";
- dies: "%s no despertó. Ya le debe 'tar haciendo el cuento entero a San Pedro."

Each SHALL be told once: whoever lies down again sleeps on until it gets worse, and lying down is never refused for it. A trouble that ends is told again if it comes back. While any player on the island is up nobody is woken for it, and a death that somebody was awake for is not told later. With several companions in trouble at once the worst off is named. The host decides and tells each client which companion it was. A companion's drains and what they cost do not change. The rule is the same with exactly one player, offline.

#### Scenario: Solo, she runs dry
- **GIVEN** one offline player asleep by a fire, and El Chino beside them with thirst 1 and an empty flask
- **WHEN** his thirst reaches 0
- **THEN** the player wakes with his health still whole and reads "El Chino te sacude: ni una gota en el pomo. Sin agua no llega a mañana."

#### Scenario: Solo, back to sleep knowing it
- **GIVEN** that player, who lies down again with no water to give
- **WHEN** 20 s of the night pass
- **THEN** they sleep on; they are woken again when his health falls to 40, and once more if he dies

#### Scenario: Solo, awake
- **GIVEN** one offline player on their feet while a companion runs dry and dies
- **WHEN** they lie down afterwards
- **THEN** they read no line about it and sleep on: the badge had told them

#### Scenario: Solo, only hungry
- **GIVEN** one offline player asleep and a companion with hunger 0, thirst 50 and full health
- **WHEN** 20 s pass
- **THEN** nobody is woken

#### Scenario: Two players
- **GIVEN** a host and a client, both asleep, and Marisol with nothing left to drink
- **WHEN** her thirst reaches 0
- **THEN** both wake, and both read her name
