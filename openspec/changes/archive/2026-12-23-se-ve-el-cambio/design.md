## Reference games

No mechanic changes: a look is drawing only, and no rule of the four reference games is borrowed or rejected here. In all four a hero is told apart by the whole figure, never by the face alone, and that is the rule this change adds.

## Decisions

- **The clothes, not the body.** At 16×28 px the head is half of the figure and the hair covers most of it; what is left is the clothes. The body's sheet is shared with the people of the cays, so it stays as it is.
- **A denim skirt.** Five cuts were drawn and compared in the four seat colours, from the front, the side and the back. Shorter shorts with a bare waist did not read at the game's size. A khaki skirt read by its outline alone. The denim one reads by outline and colour (36, 22 and 34 px from a man's, against 2, 1 and 0 before). A seat is still told by its T-shirt. A test asks for 20 px or more from every side, in every hair and seat.
- **Cut from the same T-shirt** by the "clothes" recipe (`cada-cual-con-lo-suyo`), so every pose and gesture follows the rules every outfit follows. The shirt keeps its hem and its neck: the first cut had it open at the neck and short at the waist, but half of the gestures paint the shirt again from drawings everybody shares (`tools/art/gestures.txt`), so her waist showed and hid with every word she said. What is hers begins under the belt, where the gestures move the legs and do not draw them. A test holds the shirt to be one.
- **The hair comes with the body** as the four seats already pair them: 1 with 7, 4 with 3. Any other hair was picked by hand and stays. What each body wore is remembered while the game is open (`GameSettings.hair_left`, not saved: a hair is only ever lost by closing the game between the two changes, and only one of the four usual ones), so there and back ends where it began. Picking a hair by hand forgets that: the one picked last goes with the player.
- **The stick** asks the engine whether this event is the one that pressed it (`Input.is_action_just_pressed_by_event`), and the moves after it still count as handled, so the focus does not run away.
- **The seat** is the one the host already deals and sends for the lobby's picture (`cuatro-en-la-balsa`). Nothing new is sent. Outside a lobby it is the first one, which is a lone player's.
