## Why

A patrol boat that comes over the horizon is heard for twenty seconds, louder and louder, until it is as loud as one that passes in front of the player. Then its lap begins, and the motor is as loud as the boat is near. On most beaches it begins its lap far off, so at its loudest the motor is cut to nothing in half a second. In four whole runs of the bot that happened 34 times, the first of them at the twentieth second of every run. It sounds like a fault, and it says the wrong thing: that the boat has gone, as it begins to look for them.

## What Changes

- **The motor goes along the shore.** As the lap begins, it goes down from its loudest to what the boat's distance gives, over six seconds. A boat that begins its lap near by is heard as before.

## Impact

- Specs: `audio`, one requirement brought up to date. Its newest text is in `la-mar-con-lo-suyo`, so that change is archived first.
- Code: `PatrolSwell`, and one number in the sound bank (`motor_settles_s`). Nothing in the simulation, the saves or the network changes, and nothing in when the march plays.
