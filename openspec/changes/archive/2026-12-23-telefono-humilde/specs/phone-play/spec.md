## ADDED Requirements

### Requirement: A phone at 30 works half as often
While a phone is asked for 30 pictures a second, its world SHALL take 30 steps a second of twice the length, at the same speed and by the same rules, alone and with friends. While the night runs fast it SHALL take as many as the night needs. What only tells the player something and waits for no button SHALL be brought up to date at least every second picture, with no time lost. A computer SHALL step and look as it did.

#### Scenario: Alone on a slow phone
- **GIVEN** exactly 1 player in a run on a phone that draws 30, with no network
- **WHEN** they walk east for a second
- **THEN** they are as far as they would be at 60, and the world has taken 30 steps

#### Scenario: Joined to a friend's computer
- **WHEN** a player on a phone that draws 30 walks east for a second
- **THEN** the host is told 60 steps of a sixtieth of a second, as by a computer, and their figure walks as evenly

#### Scenario: A phone that hosts
- **WHEN** a phone that draws 30 hosts a friend on a computer
- **THEN** its animals and its player are drawn there at the pace they walked, by a time that counts 60 steps a second

#### Scenario: Asleep, alone
- **GIVEN** exactly 1 player who sleeps on a phone that draws 30
- **WHEN** the night runs at its fastest
- **THEN** no step of the world is longer than a tenth of a second of its own time

### Requirement: What has not changed is not drawn again
A bar, the clock, a palm in still air, a creature with no mood to show and the buttons and the bag on a phone's glass SHALL NOT be drawn again while they look the same, and SHALL be drawn in the first picture in which they do not. On a computer nothing SHALL look different.

#### Scenario: Standing still, alone
- **GIVEN** exactly 1 player in a run on a phone, with no finger on the glass
- **WHEN** ten pictures go by
- **THEN** the buttons and the bag are not drawn again, and a thumb on the stick is seen in the next one

### Requirement: Nobody's hand, half the pictures
A phone that nobody has touched for 6 seconds SHALL be asked for 30 pictures a second, in play and in menus, and for its own pace again at the next touch, key or button of a gamepad. A finger that stays on the glass SHALL count as a touch.

#### Scenario: Waiting for the night, alone
- **GIVEN** exactly 1 player on a phone that holds 60
- **WHEN** they stand still for 10 seconds and then push the stick
- **THEN** the phone is asked for 30 after 6 seconds and for 60 at the push

### Requirement: A copy to try measures its phone
On the title of a copy made to be tried, a press on its numbers SHALL measure the phone in the title, on the first island, on the last reef at night alone and with four players, and at sea in a squall, and then show each one's pictures a second, work for a picture, and memory, and write them to the phone's log. The player's own profile, settings and kept run SHALL stay as they were. A player's copy SHALL have no such measure.

#### Scenario: One phone, one person
- **GIVEN** a copy made to be tried, with a kept run of exactly 1 player
- **WHEN** they press the numbers on the title and wait
- **THEN** a page says what each place cost, and a second press brings back the title with the kept run
