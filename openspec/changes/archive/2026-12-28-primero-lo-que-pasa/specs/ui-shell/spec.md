## ADDED Requirements

### Requirement: No words over closed eyes
While this peer's own player has their eyes closed, and while the dark comes over them or goes, no speech bubble SHALL be drawn: the sleeper's picture and the lines of the rest are what is read there. A bubble on show goes one frame before the picture begins to darken, as the interact prompt does, and the prompt is drawn again when the picture is clear, though its button works from the first frame on their feet. What this player was saying as they lay down is over, unless it warns and has not been up long enough to be understood; that one, and what they would say while they sleep, SHALL wait for the light and is then said for the time it had left; what has waited 15 s is not said. What has waited comes up in the place that is right by then, clear of the prompt. A friend's words go unseen and their time runs on. A page of the libreta SHALL go the same way, with the reading time it has left, and come back with the light; one that comes meanwhile waits. What goes so, a window that closes as its player lies down among it (inventory-hud "No prompt for who rests"), leaves no copy of itself in the picture that darkens. At the dominoes, and with one eye open for a friend who is up, bubbles and pages show as ever. Each peer decides for its own screen. Exactly 1 player, offline, the same.

#### Scenario: Solo lies down with something on their lips
- **GIVEN** one offline player by a fire at night, whose thought is over their head
- **WHEN** they lie down, sleep and get up
- **THEN** no frame of the dark, coming or going, has the bubble, and the thought is not said again

#### Scenario: Solo, a warning and a nap
- **GIVEN** one offline player who has just begun to say that they bleed
- **WHEN** they lie down and get up 3 s later
- **THEN** the warning is over their head again once the picture is clear, long enough to be read

#### Scenario: Solo, a page waited under the bench's list
- **GIVEN** one offline player under the hut's roof at night, the bench's list open where a page of the libreta would be
- **WHEN** they lie down and get up
- **THEN** no frame of the dark, coming or going, has the list or the page, and the page is there with the light, with all of the time it had

#### Scenario: A guest sleeps while the host talks
- **GIVEN** a host and a guest who both lie down, with a line over the host's player on the guest's screen
- **WHEN** the guest's eyes close
- **THEN** no bubble is drawn over the guest's dark

## MODIFIED Requirements

### Requirement: Eyes closed
While this peer's own player rests, its screen SHALL be covered by the screen fade (`ScreenFade.fade_out`, held for as long as the rest lasts, past the fade's safety time): a warm dark for a siesta or a wait for the dark, night blue for sleep (`rest_tuning.tres`). The cover hides the picture and the whole HUD, so the player sees no creature, no boat, no warning and no prompt; sound is unchanged. Over the cover and under the run menu, drawn on the same screen as the cover (not in the world's picture under it), the peer reads the hour now (which runs as fast as the night does), what it is doing ("Echando una siesta…", "Esperando la noche a la sombra…" or "Durmiendo…"), the party count in a party of two or more ("X de N durmiendo" asleep, "X de N descansando" in a siesta or a wait), their own energy as the HUD's bar with its number and the arrow of what it really does ("Trend marks on the meters"), beside it their Salud the same way when they lay down hurt or are hurt meanwhile (its arrow falls while hunger, thirst or a poison takes more than the rest gives, and none shows while it stands still), and "Cualquier tecla o botón pa' levantarte", with a picture of who sleeps over the lines ("Who sleeps is seen") and three small "z" rising and fading from this player's head in it. No hint or short line shows through a cover that is not the rest's own (travel, the run's end). Any key, button or mouse press, or a gamepad's trigger that has a work of its own (the attack's), asks the host to get the player up, and does no more than that (inventory-hud "No prompt for who rests"). The cover, the "z", the short lines and the bar's pulse keep the player's own time however fast the night runs. When the rest ends the cover clears in `open_eyes_s`, and a reason from the host shows as one line for its reading time, never under `note_s` seconds. Every peer draws a small "z z" over each resting body. This is drawing only: it changes nothing on the host. One offline player sees all of it on their own screen.

#### Scenario: Solo closes and opens their eyes
- **GIVEN** one offline player who starts a siesta
- **WHEN** 0.6 s pass, then 8 s more, then they press a key
- **THEN** the screen is fully covered after 0.6 s and still covered 8 s later, the title reads "Echando una siesta…", and after the press the cover clears and the mark over the body is gone

#### Scenario: Solo watches their energy come back
- **GIVEN** one offline player with energy 20 asleep by a fire
- **WHEN** 60 s of the night pass
- **THEN** the bar over their closed eyes has gone from 20 to 62; when they get up it goes and the HUD's own bar reads the same

#### Scenario: Solo, hurt
- **GIVEN** one offline player with 60 health and 20 energy asleep by a fire
- **WHEN** the night goes by
- **THEN** two bars stand side by side over their closed eyes, both rising; whoever lay down whole sees only their energy

#### Scenario: The lines are seen in a real run
- **GIVEN** one offline player on the first island, under the hut at night, in the game's shell
- **WHEN** they lie down to sleep
- **THEN** the cover closes, and over it, on the same screen, they read the hour, "Durmiendo…", their energy and "Cualquier tecla o botón pa' levantarte"; when they get up the lines go and the cover clears

### Requirement: Telling the hurricane
On the storm key each peer's HUD SHALL tell the hurricane from the synced weather: while it is warned the weather window reads "Ciclón" with the time left before it comes in (minutes and seconds), and while it blows "Ciclón" with a boss bar of the time it has left; this peer's own player says a line in a bubble only this peer sees when the hurricane is warned (on landing), when it comes in and when it passes (or, with no standing player of its own, the notice row shows the line's short hint). A player who joins or comes back while it is still on its way SHALL say the warning too, for there is time to heed it; one who comes while it blows, or after, is not told what already came. As it comes in, the bar SHALL wait while it would cover something the storm is seen to take (art-pass "The hurricane is seen to take what it takes"), and that line, whose bubble goes wherever there is room, while any of that is in this peer's picture: at most the two seconds that it can last. What this peer's own player was saying as the storm comes in, unless it warns, SHALL fade at once, so the wreck is seen and the storm's line waits for no joke; what they still had to say of it, the lines that waited behind it, and any thought that comes meanwhile SHALL come after the storm's line, and nobody on this peer's screen says a word about a meter until that line is said. A line that warns (an animal that can hurt, a wound, a sunstroke, a meter that is killing them) stays its time, and so does what warns behind it; the storm's line comes after that, and a thought that waited there comes after the storm's line like any other. On a peer whose own count gets there first, both SHALL also wait for the host's word that the storm is in, 2 s at most. What a player says who has never seen a hurricane (its line in the album) SHALL come after that line and never over it. A refused launch shows the line that nothing leaves until the hurricane passes. Drawing only: nothing is sent for it. With exactly 1 player, offline, the lone player's HUD tells the same.

#### Scenario: Solo reads the countdown
- **GIVEN** one offline player 30 s after landing on the storm key
- **WHEN** the HUD is drawn
- **THEN** the weather window reads "Ciclón 2:00" and the player said the warning line once

#### Scenario: The storm's bar
- **GIVEN** one offline player 60 s into the hurricane
- **WHEN** the HUD is drawn
- **THEN** a boss bar named "El ciclón" stands three quarters full

#### Scenario: Joining before it comes
- **GIVEN** a host on the storm key with the hurricane warned
- **WHEN** a client's HUD comes up there before it breaks
- **THEN** the client's player says the warning line once, and with the hurricane already blowing it is not said

#### Scenario: Solo, the raft is under the bar's place
- **GIVEN** one offline player whose raft lies where the storm's bar opens
- **WHEN** the hurricane takes it
- **THEN** the bar comes once the raft's pieces are gone, and not before

#### Scenario: Solo, the raft at their feet
- **GIVEN** one offline player who stands north of their untied raft and has never seen a hurricane
- **WHEN** it comes in
- **THEN** no bubble opens while the raft is going, then they say what to do about the storm, and the line for the first sight of it after that

#### Scenario: A guest ahead of the host
- **GIVEN** a client beside the party's untied raft whose own count reaches the storm half a second before the host's word
- **WHEN** the hurricane comes in
- **THEN** on the client's screen the bar opens once and the line is said once, both after the raft has gone

#### Scenario: Solo, thirsty as the storm comes in
- **GIVEN** one offline player who begins to say that they are thirsty, beside their untied raft
- **WHEN** the hurricane comes in a second later
- **THEN** their words are gone within 0.25 s, the raft is seen to go, and the storm's line is said as soon as it has gone

#### Scenario: Solo, a danger was being told
- **GIVEN** one offline player who is saying that they bleed
- **WHEN** the hurricane comes in
- **THEN** that line stays until it can be read, and the storm's comes after it

#### Scenario: Solo, a thought behind a danger
- **GIVEN** one offline player whose thought about the rain was cut short by a wound and waits behind the wound's line, beside their untied raft
- **WHEN** the hurricane comes in
- **THEN** they read the wound's line, see the raft go with no thought over it, read the storm's line, and then the thought

#### Scenario: A guest's joke
- **GIVEN** a guest whose player says on the guest's screen that it is hot, beside the party's untied raft
- **WHEN** the host's storm comes in
- **THEN** on the guest's screen those words fade and the storm's line follows the raft's loss
