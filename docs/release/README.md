# Releasing v1 on Windows

Nothing here is published. The accounts and the "Public" button are the owner's. The price is decided: pay what you want (owner, 2026-12-22).

- [page.es.md](page.es.md) and [page.en.md](page.en.md): the page's text, and what the store's form asks
- The trailer, the screenshots and the cover are filmed from the running game, never drawn by hand: see below

## Where

**itch.io, pay what you want, for v1. Steam waits for v2**, when joining through Steam exists. Read on 2026-12-22; look again before paying for anything.

| Place | It costs | Wait before it is up | For v1 |
| --- | --- | --- | --- |
| [itch.io](https://itch.io/docs/creators/faq) | nothing; on a sale you choose its share (10% by default) | none by its link; a new account waits days or more to show in search | **yes**: a private draft until the day, no company, any price or none |
| [GitHub Releases](https://docs.github.com/en/repositories/releasing-projects-on-github/about-releases) | nothing | none | **yes, as the second door**: the same zip, the same day, linked from the page for whoever cannot get it from itch.io |
| [Microsoft Store](https://learn.microsoft.com/en-us/windows/apps/get-started/sign-up) | nothing | about three business days | later, maybe: it signs the program for free, but wants another package and little swearing |
| [Steam](https://partner.steamgames.com/doc/gettingstarted/appfee) | $100 a game, back only after $1,000 of sales | 30 days from the payment, the Coming Soon page two weeks, reviews of days to weeks | not yet: its reviewers try online play, and today that needs an open port on the router |
| [Epic](https://store.epicgames.com/distribution/revenue-programs/revenue-share) | $100 a game | not published | no |

- **When.** itch.io holds [its own festival in late February 2027](https://itch.io/jam/new-games-demos-and-more), after Steam cancelled the one it had then. Entries close on February 15, a private draft can enter, and it wants games never released before. So the page is made ready and stays private until then.
- **Pay what you want**, with $4.99 suggested and nothing also allowed. Whoever cannot pay, or has no bank that these places take, gets the same whole game, and a friend who joins does not have to buy a copy. The festival's page names no rule about price. Keep the zip small: not everybody's connection is good.
- **Steam's calendar.** The next Next Fest is [June 14 to 21, 2027](https://partner.steamgames.com/doc/marketing/upcoming_events/nextfest/june_2027) (register by April 25, demo in by May 17). A game gets one, ever, and must not be out on Steam yet. Whether a free release elsewhere counts against it is not clear from the pages read: ask Valve.
- **AI is declared** on itch.io and on Steam: art, sound, text and code were made with its help, and nothing is generated during play. On itch.io that takes the game out of the "No AI" filter. Saying otherwise can get a page hidden.
- **The name** clashes with no other game we found, but alone a search brings up a 2007 record: always write the subtitle beside it.

## The money

On itch.io, read on 2026-12-22 ([payments](https://itch.io/docs/creators/payments), [pricing](https://itch.io/docs/creators/pricing), [how buying works](https://itch.io/docs/creators/how-buying-works)):

- **Who sells: "Collected by itch.io, paid later"**, in the seller settings. Then itch.io is the seller: it charges and hands in foreign sales tax and answers for disputed charges. With "Direct to you" both fall on the owner.
- **It asks for** its seller terms, a tax form with the owner's tax number (without a valid one it holds back 30%), and a PayPal or Payoneer account.
- **It costs** $3 once, for checking the tax form, then its share (10% unless changed) and $0.30 plus 2.9% a payment. Of $4.99 about $4.05 is left, before the fee of the transfer.
- **The money** can be asked for seven days after a sale, from $5 up. The first payout is reviewed for 10 to 14 days, sometimes longer.
- **On the page:** "$0 or donate", with 4.99 as the suggested donation. The buyer sees the amount filled in and "No thanks, just take me to the downloads" below it.
- **In January, not February.** A new account that sells its first game [waits some business days for a review](https://itch.io/docs/creators/getting-indexed) before search shows it, and the festival takes only pages that search can show.

Everything a copy carries may be sold inside a game: CC0, CC BY 4.0 (with the credit), the SIL Open Font License and MIT all allow it, and nothing that ships is "non-commercial". When something new comes in, look at that before anything else.

## The pictures

```
python3 -I tools/page/page.py --godot godot              # everything, about ten minutes a language
python3 -I tools/page/page.py --godot godot --only shots  # or trailer, or covers
```

It writes `build/page/` (not in git): `trailer-es.mp4`, `trailer-en.mp4`, `shots/<language>/` and `covers/`. What is shown, in which order and with which words is `tools/page/cut.json`; the scenes themselves are `game/tests/manual/vidriera_tomas.gd`. After any change of art, sound or text, run it again.

## The rehearsal

GitHub, Actions > Build > Run workflow makes the zip a player would download and opens it on two clean Windows machines (change `como-un-extrano`). One plays it by script. The other does what a stranger does, with Explorer, the keyboard, the mouse on the window's X and on what Windows asks, and leaves a picture of each step in `windows-stranger`, under "Artifacts". Look at all of them before a release: a program can say that a window is whole, not that it looks right.

## When a report arrives

A player's text from "Contar un fallo" (change `contar-un-fallo`) begins with the version and the last thing the game's log said of the run:

```
90 MILLAS 0.1.1499, FALLO
run: solo, seed 1500680607, island 3 mangrove_maze_3 (MANGROVE, rio), day 2 14:05 calm, tile 41,22, ...
```

1. Take that version's commit: the number after `0.1.` is how many commits led to it (`git rev-list --count`).
2. Open the same island in the editor's build, which also shows our own scripts' mistakes (a release build hides them). The island's id is its chain and its number:
   ```
   xvfb-run -a godot --path game --rendering-driver opengl3 --audio-driver Dummy --resolution 640x360 \
       res://tests/manual/capture_islands.tscn -- --chain=mangrove_maze --island=3 --variant=rio --seed=1500680607
   ```
3. A file (not a pasted text) also ends with the solo run left halfway. Saved as `viaje.cfg` in the game's folder, "Seguir el viaje" opens that very run, on the version it came from.

From a phone (1.5) it is the same text. Its line `[90] computer:` names the phone's model, and an "opened again" after a "closed" is a player who left for another program and came back. Pasted text only: a phone has no "Guardar en un archivo".

An error followed by `(x37)` came 37 times. "Attempt to disconnect a nonexistent connection" at the end of a run is the engine's and means nothing.

## What is left

In the repository:

- [ ] The credits and the licence texts a player gets, put right (change `las-cuentas-claras`)
- [ ] The final trailer, screenshots and cover, once the art and music of the last pass are in main
- [ ] The size of the download written in both pages, in place of the [brackets]
- [ ] The version: `config/version` in `game/project.godot` goes from 0.1 to 1.0 on the build that goes out

By a person:

- [ ] The one sitting in [PLAYTEST.md](../PLAYTEST.md), with a friend in another house
- [ ] The zip opened on a real Windows computer that never saw the game. The rehearsal above does it on a machine with no loudspeakers and no graphics card: what is left for a person is the sound, how smooth it runs, and the warning of a browser's own download
- [ ] The itch.io account, and the name that goes on the page as its maker
- [ ] Being paid there, in January: the steps of "The money" above
- [ ] The page as a private draft, read on a phone and on a computer by one Spanish and one English speaker
- [ ] Somebody to read the comments: the reports of what breaks come there, and the subject brings out politics too
- [ ] The draft entered in the festival by February 15, then Public when it opens

## Signing the program, or not

v1 can go out without a signature, and this is what it costs in players:

- **Most Windows computers** warn at the first start, and the page says what to press.
- **Windows 11 with Smart App Control on** does not open it at all, and [no single program can be let through](https://support.microsoft.com/en-us/windows/security/threat-malware-protection/smart-app-control-frequently-asked-questions). It starts out only on computers that came with Windows 11 or had it installed clean, and turns itself off on many of them. How many keep it on, Microsoft does not say.

[Microsoft's signing](https://learn.microsoft.com/windows/apps/package-and-deploy/smartscreen-reputation) mends the second and, with weeks of downloads, the first. It is $9.99 a month for a person in the United States or Canada, and prints that person's legal name on the program, for anybody to read. If the comments fill with "it won't open", this is what to buy.
