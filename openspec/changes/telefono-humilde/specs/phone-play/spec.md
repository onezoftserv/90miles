## ADDED Requirements

### Requirement: A phone at 30 works half as often
While a phone is asked for 30 pictures a second, the world SHALL take 30 steps a second of twice the length, at the same speed and by the same rules, unless that phone hosts others, which SHALL take 60. What only tells the player something and waits for no button SHALL be brought up to date at least every second picture, with no time lost. A computer SHALL step and look as it did.

#### Scenario: Alone on a slow phone
- **GIVEN** exactly 1 player in a run on a phone that draws 30, with no network
- **WHEN** they walk east for a second
- **THEN** they are as far as they would be at 60, and the world has taken 30 steps

#### Scenario: A phone that hosts
- **WHEN** a phone that draws 30 hosts a friend
- **THEN** its world takes 60 steps a second

#### Scenario: A phone that joined
- **WHEN** a phone that takes 30 steps a second hears the host's step 600
- **THEN** it reads 10 seconds, as a computer does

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
