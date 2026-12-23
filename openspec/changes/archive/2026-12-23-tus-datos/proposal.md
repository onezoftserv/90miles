# tus-datos

## Why

Google Play asks every game, also one that collects nothing, for two things about the player's data: a page on the web and the same text inside the game. The people who will play this one have their own reasons to ask who is listening.

## What Changes

- On a phone, and only there, the credits have a "Tus datos" button. It opens a page that says, in plain Spanish or English, what the game keeps, what leaves the phone when playing with others, what a report carries, and which permissions it asks for.
- `docs/release/privacy.md` is the same text for the store's form and for anybody with a browser.
- Tests hold the words to the code: the two texts are the same, the phone's copy asks for no permission they do not name, and nothing in the game calls a web address (`telefono-nuevo` adds what they say of Android's backup).

## Impact

- Specs: `phone-play`.
- **Windows looks and plays the same.** Its page on itch.io already says the same thing.
