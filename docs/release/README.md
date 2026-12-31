# Releasing v1 on Windows

Nothing here is published. The accounts and the "Public" button are the owner's. The price is decided: pay what you want (owner, 2026-12-22).

**"The Claude"** in this page is any conversation of this project in the Claude app. When a step says to write to it, copy what is between quotes.

- [page.es.md](page.es.md) and [page.en.md](page.en.md): the page's text, and what the store's form asks
- [form.md](form.md): what to put in each box of itch.io's form, with the pictures and the colours
- [faq.es.md](faq.es.md) and [faq.en.md](faq.en.md): what players will most likely ask, answered, to paste in the comments
- On the day: [The day, in order](#the-day-in-order). When something breaks after it: [the owner's part of a fix](#the-owners-part)
- The trailer, the screenshots and the cover are filmed from the running game, never drawn by hand: see below

## Where

**itch.io, pay what you want, for v1. Steam waits for v2**, when joining through Steam exists. Read on 2026-12-22; look again before paying for anything.

| Place | It costs | Wait before it is up | For v1 |
| --- | --- | --- | --- |
| [itch.io](https://itch.io/docs/creators/faq) | nothing; on a sale you choose its share (10% by default) | none by its link; a new account waits days or more to show in search | **yes**: a private draft until the day, no company, any price or none |
| [GitHub Releases](https://docs.github.com/en/repositories/releasing-projects-on-github/about-releases) | nothing | none | **yes, as the second door**: the same zip, the same day, linked from the page for whoever cannot get it from itch.io |
| [Microsoft Store](https://learn.microsoft.com/en-us/windows/apps/get-started/sign-up) | nothing | about three business days | later, maybe: it signs the program for free, but wants another package and little swearing |
| [Steam](https://partner.steamgames.com/doc/gettingstarted/appfee) | $100 a game, back only after $1,000 of sales | 30 days from the payment, the Coming Soon page two weeks, reviews of days to weeks | not yet: its reviewers try online play, and today whether two houses reach each other depends on their routers |
| [Epic](https://store.epicgames.com/distribution/revenue-programs/revenue-share) | $100 a game | not published | no |

- **When.** itch.io holds [its own festival in late February 2027](https://itch.io/jam/new-games-demos-and-more), after Steam cancelled the one it had then. Entries close on February 15, a private draft can enter, and it wants games never released before. So the page is made ready and stays private until about a week before.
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
- **The account in January, Public a week early.** A new account that sells its first game [waits some business days for a review](https://itch.io/docs/creators/getting-indexed) before search shows it, counted from the day it goes Public: a draft waits in no queue, and the festival promotes only pages that search can show. Ask itch.io's support which day to press the button in January, the same day the draft is entered in the festival, without waiting for the opening day: the message is written below, in [By a person, in order of time](#by-a-person-in-order-of-time).

Everything a copy carries may be sold inside a game: CC0, CC BY 4.0 (with the credit), the SIL Open Font License and MIT all allow it, and nothing that ships is "non-commercial". When something new comes in, look at that before anything else.

## The pictures

```
python3 -I tools/page/page.py --godot godot              # everything, about ten minutes a language
python3 -I tools/page/page.py --godot godot --only shots  # or trailer, or covers, or press
```

It writes `build/page/` (not in git): `trailer-es.mp4`, `trailer-en.mp4`, `shots/<language>/`, `covers/` (itch.io's cover and banner also as GIFs that move), `clips/`, three pieces of the trailer of 10 to 16 seconds for the short posts, `moving/`, three pictures without words for the page's text, and `90-millas-prensa.zip`, all of it with a note of what a journalist may do with it. What is shown, in which order and with which words is `tools/page/cut.json`; the scenes themselves are `game/tests/manual/vidriera_tomas.gd`. After any change of art, sound or text, run it again.

## Making a zip

The same four steps for the first zip, for the day's and for a fix. They put the game nowhere, but the repository is public: whoever is signed in to GitHub can find the zip there, so do not pass that page's address around.

1. Signed in to GitHub, open [the Build's page](https://github.com/onezoftserv/90miles/actions/workflows/build.yml) and press **Run workflow**, at the right. Leave "Branch" in `main` and the box empty (only a fix fills them in), and press the green button.
2. Reload the page. The new line on top is yours: open it. It takes about half an hour, more when other work is in the queue; you can close the page and come back.
3. It needs three green ticks: "Make the Windows zip", "Play it on Windows" and "Open it as a stranger would". (The fourth line, "Show the pictures to a Claude", is not for you: whatever its color, go on.) If one of the three is red, do not use that zip, even if it is there. Write to the Claude: "The Build came out red, mend it", with the page's address, and when it says that it is mended begin again at step 1.
4. At the bottom of the same page, "Artifacts". Press a name to download it:
   - `90-millas-<version>-windows.zip` is the game. Its version is `0.1.` and a number until the day before the release, and `1.0.` and a number from then on. GitHub keeps it 90 days.
   - `windows-stranger` is a zip of numbered pictures: what a stranger sees, step by step (kept 7 days). Extract it and look at them in order. Text cut off, a black window, an error or something that goes off the screen is bad: send that picture to the Claude and do not use the zip.
   - `windows-check` is for the Claude.
   - In a fix there is also `only-to-try-against`: the old copies, with the fault still in them. Never upload it anywhere.

**Opening it on your own computer** brings two warnings with every new zip, and they are normal. In Edge, beside the download: the three dots, "Keep", "Show more", "Keep anyway". In Windows: "More info", "Run anyway". Then "Extract all": inside the folder you get there is another, with "90 Millas.exe" in it.

The Build opens the zip on two clean Windows machines (change `como-un-extrano`): one plays it by script, the other does what a stranger does, with Explorer, the keyboard, the mouse on the window's X and on what Windows asks.

## When a report arrives

This is the Claude's work. **If you are the owner, skip it:** send the player's text whole to the Claude, as [the owner's part](#the-owners-part) says. When a comment only says that the game closed, paste answer 7 of [faq.es.md](faq.es.md) or [faq.en.md](faq.en.md) under it: it tells them how to get the text.

A player's text from "Contar un fallo" (change `contar-un-fallo`) begins with the version and the last thing the game's log said of the run:

```
90 MILLAS 0.1.1499, FALLO
run: solo, seed 1500680607, island 3 mangrove_maze_3 (MANGROVE, rio), day 2 14:05 calm, tile 41,22, ...
```

1. The version says which commit it was made of: `python3 -I tools/build/build.py --which 0.1.1499`. The one on top is the copy that was open when the text was made. When the run comes from an older session (its title says "LA ÚLTIMA VEZ QUE JUGASTE" / "THE LAST TIME YOU PLAYED", or "LA ÚLTIMA VEZ QUE EL JUEGO SE CERRÓ DE GOLPE" / "THE LAST TIME THE GAME CLOSED SUDDENLY"), take the version from the line `[90] opened` under that title: the player may have updated since.
2. Open the same island in the editor's build, which also shows our own scripts' mistakes (a release build hides them). The island's id is its chain and its number:
   ```
   xvfb-run -a godot --path game --rendering-driver opengl3 --audio-driver Dummy --resolution 640x360 \
       res://tests/manual/capture_islands.tscn -- --chain=mangrove_maze --island=3 --variant=rio --seed=1500680607
   ```
3. A file (not a pasted text) also ends with the solo run left halfway. Saved as `viaje.cfg` in the game's folder, "Seguir el viaje" opens that very run, on the version it came from.

From a phone (1.5) it is the same text. Its line `[90] computer:` names the phone's model, and an "opened again" after a "closed" is a player who left for another program and came back. Pasted text only: a phone has no "Guardar en un archivo".

An error followed by `(x37)` came 37 times. "Attempt to disconnect a nonexistent connection" at the end of a run is the engine's and means nothing. So are the same words, or "is already connected to given callable", with `focus_entered` or `tree_exited`: they come when a list in "Ajustes" opens or closes.

A black or broken picture, with the game running behind it, may be the video driver. Ask for one try, and say that we have not made it ourselves: right click on "90 Millas.exe", "Create shortcut", open the shortcut's Properties and at the end of "Target", after the last quote, write a space and `--rendering-driver opengl3_angle`. It draws through Direct3D 11 instead of OpenGL, which Godot already does by itself when the card has no OpenGL 3.3.

## Giving everybody a fix

Rehearsed on 2026-12-23 with two real copies, one with a fault put in on purpose (the libreta closed the game) and one that mends it (change `el-remiendo`):

- **The player** sees on the title that the game closed suddenly, and the text of "Contar un fallo" names the line of our script it was on. (A mistake that does not close the game leaves no line: then somebody has to open the same island, step 2 of the section above.)
- **Their run and their Recuerdos** stay. The new copy, opened on the same computer, reads the same profile and goes on with the kept run: same island, same day, same bag. Going back to the old copy works too.
- **The first release that carries `que-viaje-es` names no older copy.** An older guest would not know what kind of trip it is, and would count a clave in their own Recuerdos.
- **A friend with the old copy** can join when the fix names their version, whoever hosts, also in a party's kept run. When it does not name it, nobody loses anything: the join screen says who has the older one and that they need the new download.
- **Nobody is told.** The game calls no server, and itch.io gives no notice to whoever downloaded from the browser. They find out on the page, in a post if they follow it, or when a friend cannot get in.
- **Windows warns again** with each new zip, as the first time.

### The owner's part

About an hour of your time, and nothing is public until step 4. The waiting is longer: the Claude mends it, then the Build takes some twenty minutes, and twenty more for each old version in its box.

1. Write to the Claude, with the player's text pasted whole and the file if they sent one: "This came from a player. Mend it in v1 and in main. When it is in, tell me three things: what to write in the Build's box, what to do in the game to see it mended, and the text for GitHub and the devlog, in Spanish and in English."
2. When it answers, [make the zip](#making-a-zip) with two things changed: "Branch" in `v1`, and in the box what it gave you (versions, like `1.0.1650`, or nothing). The Build makes those older copies again and tries the new one against each: the saves of one opened with the other, and two whole runs between both.
3. Download the zip and [open it on your own computer](#making-a-zip). It finds your saves by itself: do not copy or move anything. It goes well when your run and your Recuerdos are there, and when you do what the Claude told you and it no longer fails. If it still fails, or something of yours is missing, stop here: write to the Claude what you saw, and when it answers begin again at step 2. Players still have the old copy, and nothing has changed for them.
4. itch.io, Edit: upload the new zip **first** and tick Windows; then delete the old one, and Save. In that order the page never goes without a file.
5. GitHub, [Releases](https://github.com/onezoftserv/90miles/releases), "Draft a new release". Open "Choose a tag", type a `v` and the zip's version, like `v1.0.1652`, press "Create new tag", and in "Target" choose `v1`. Title: `90 Millas 1.0.1652`. Below it, the text that the Claude gave you. Drop in the same zip, tick "Set as the latest release" and press Publish. Never delete the older releases: their files are what players still have.
6. itch.io, "Devlog" on the game's page, a post of the kind "General update", with the same text. It reaches those who follow the page.
7. Answer whoever reported it. They are the best tester the game has.

### The Claude's part

1. Find the commit (`build.py --which`), see it fail, and write the test that fails with it.
2. **v1 is mended on a branch of its own, `v1`**, because main goes on with 1.5 and v2 and a player who wants the libreta mended did not ask for those. The fix goes in by a pull request against `v1`, as small as it can be (`merge_check.py <number> --base origin/v1` before merging it), and by another against main.
3. That branch is made the day of the release, from the commit of the tag `v1.0` and before anything else goes into main, and the same day `config/version` goes up to 1.5 in main. Until both are done nothing stops two different copies from being `1.0.1652`; afterwards a Build refuses it.
4. **Which versions go in the box:** each one that players may still have, if the fix leaves alone what [steam.md](../v2/steam.md#what-v1-has-to-change) lists: the messages, the synced properties, the names of the content, and whatever a guest works out alone (the journey, the islands, what appears by chance, how fast they walk). Texts, sounds, screens and numbers that only the host uses can change. If it touches one of those, the box stays empty and everybody has to download it. The box takes six at most: each adds two whole runs, some twenty minutes on GitHub's Windows machine. When there are more, the newest six.
5. Write the owner's three things. The text says what was mended, that the run and the Recuerdos stay, and whether friends with the old copy can still join. **The one of the rehearsal, as an example. It is not to be pasted:**

   > **1.0.1652.** Ya no se cierra al abrir la libreta. Tu viaje y tus Recuerdos siguen donde los dejaste: saca la carpeta nueva del zip y borra la vieja del juego. Si a un socio tuyo todavía le queda la 1.0.1650, pueden jugar juntos igual. Gracias al que avisó.
   >
   > **1.0.1652.** Opening the libreta no longer closes the game. Your run and your Recuerdos are where you left them: take the new folder out of the zip and delete the game's old one. If a friend still has 1.0.1650, you can play together anyway. Thanks to whoever told us.

   When the new copy cannot name the old one, the sentence about the friend is another: "Pa' jugar juntos, todos tienen que bajar esta." / "To play together, everybody needs this one."
6. If "Play it on Windows" is red, its log says which copy and which step. An older version that does not pass is left out of the box.

Not tried: the steps on itch.io and GitHub, because nothing is published yet, and more than two players with different copies. A party's kept run between two versions was tried by hand; the Build does not try it.

## What is left

### The Claude's part

- [x] The final trailer, screenshots and cover, filmed on 2026-12-23 and sent to the owner in the chat (again after any change of art, sound or text): both trailers and the picture YouTube shows for them (`covers/trailer-card.png`); the cover and the banner (each as `.gif` and `.png`); the five screenshots and the three moving pictures that [form.md](form.md#pictures) names; and for the last step of the day, the short clips in both languages and `90-millas-prensa.zip`
- [x] The computer both pages ask for, measured once more on 2026-12-23 with the last drawings in, and what the pages say stands. All of it comes from one laptop (Intel Core i7-13700H, built-in graphics), held to two of its slow cores. On the heaviest cay, the last reef at night: 57 frames a second alone, and 33 for the one who hosts four, without counting what the real connections cost. On the first cay: 96 and 71. Up to 923 MB of memory, and about 10 seconds to open. The years, the processor, the 4 and the 8 GB are worked out from that, so both pages keep saying that nobody has opened it on an old computer. A card without OpenGL 3.3 is not ruled out: Godot then draws through Direct3D 11 by itself
- [ ] The page's address in `tools/build/LEAME.txt`, in both languages, as soon as the owner gives it (January, not the day)
- [ ] The version: `config/version` in `game/project.godot` goes from 0.1 to 1.0 the day before (step 1 below)
- [ ] The series (change `la-serie`), in every release's pull request from the one that brings the clave: `python3 -I tools/build/serie.py write --godot godot` on an imported checkout writes [serie.txt](serie.txt) and raises `Serie.NUMBER` when this copy deals otherwise than the last release did (`--raise` when the trip is clearly easier or harder and no part moved: it lists the data files that changed). It compares with the last release's card as it is where the branch left main, so run it again after a late mend: the number is the same, never one higher (give `--raise` again if you gave it). Do not raise the number by hand: it is refused. A release that raises the series goes out just after 07:00 UTC, when the daily turns
- [x] Counted from the first copy that goes out, because it cannot be mended afterwards: what v2's achievements will ask for (change `lo-vivido-cuenta`)
- [x] A way to give everybody a fix, tried with two real copies (change `el-remiendo`)

### By a person, in order of time

- [ ] **A first zip**, half an hour, nearly all of it waiting: [Making a zip](#making-a-zip). It is the one for the next two lines and for January's draft, so keep it on your computer: GitHub throws it away after 90 days. Send it to your friend as a document by WhatsApp, or by a Google Drive link: at about 80 MB it does not fit in most e-mail
- [ ] **The one sitting** in [PLAYTEST.md](../PLAYTEST.md), with a friend in another house: an hour and a half. As early as you can, because what it finds is mended before the films go up. Then send your notes to the Claude: "This is from the sitting. Mend it, and when it is in, film everything again and send me here both trailers and every picture that form.md names. Tell me which day I will have them." The YouTube and page lines below use those files: if they have not come by the middle of January, ask again
- [ ] **The zip opened on a real Windows computer that never saw the game**, half an hour. The rehearsal does it on a machine with no loudspeakers and no graphics card: what is left for a person is the sound, how smooth it runs, and the warning of a browser's own download. The best one for this is an old laptop, of about 2015 with two cores and 4 GB: none has run the game, and the page says so. If it runs well there, tell the Claude to take that line out of both pages and out of answer 8 of the ten; if not, to raise what they ask for
- [ ] **The itch.io account**, an afternoon, and days more if they ask for papers. Its user name is part of the page's address, and that address goes inside every zip: choose it once and do not change it. The name shown as the maker can be another. Then being paid, the same afternoon, with your tax number and your PayPal or Payoneer account at hand: [the seller settings](https://itch.io/user/settings/seller), "Collected by itch.io, paid later", accept the seller terms and fill in the tax form. What it costs and when it pays is in [The money](#the-money)
- [ ] **A YouTube account, and both final trailers there as Unlisted**, an hour: what to write is in [form.md](form.md#youtube-twice). itch.io takes the film's address, not the file, and a film there cannot be swapped for a newer one. YouTube asks a new account to confirm a phone number before it takes your own picture for the film
- [ ] **The page as a private draft**, one to two hours with [form.md](form.md). To open the form: signed in to itch.io, the arrow beside your name at the top right, "Dashboard", "Create new project". If it asks first whether you want to sell things there, say yes. To come back another day: Dashboard, 90 Millas, Edit. Where the text has the size in [brackets], write that of the zip you upload. Then tell the Claude: "The page's address is ...". It looks like `https://<your user name>.itch.io/90-millas`; if yours has a question mark in it, that is the draft's secret link: leave out the question mark and what follows. Then go back to YouTube and add that address to the description of both films
- [ ] **The draft on GitHub**, ten minutes, after itch.io's: [the second door](form.md#the-second-door-github-releases), with the page's address in place of both brackets. Save draft, never Publish
- [ ] The page read on a phone and on a computer by one Spanish and one English speaker, with the draft's [secret link](form.md#before-showing-it-to-anybody)
- [ ] **The festival**, in January, the day the draft is saved: on [its page](https://itch.io/jam/new-games-demos-and-more), "Join" first, then submit the page. It can still be changed afterwards. Entries close on February 15 at about 1 in the afternoon in Florida (check the hour on the page), and those who joined are told the opening day, not published yet
- [ ] That same day, a message to [itch.io's support](https://itch.io/support), because their answer can take days: "My first paid page is a draft entered in New Games, Demos and More. Which day should I make it Public, so that search already shows it when the festival opens?"
- [ ] Steam's fair, decided in January: if you want a place in Next Fest, ask Valve before the day whether a free release elsewhere counts against it ([steam.md](../v2/steam.md), "Steam's fair"). Our advice is not to plan around it: tick this and forget it
- [ ] Who reads the comments, chosen before the day: the reports of what breaks come there, and the subject brings out politics too. On GitHub, "Watch", "Custom", only "Issues" ticked, sends an e-mail for each one (they are on). The answers are in [faq.es.md](faq.es.md) and [faq.en.md](faq.en.md)

The names of the buttons on itch.io, YouTube and GitHub come from their help pages and from memory, not from a signed-in screen: one may say it a little differently.

## The day, in order

**Which day.** The one itch.io's support or the festival tells you, about a week before it opens. If by February 12 nobody has answered: Tuesday, February 16, 2027 (entries close the day before, a holiday).

**How long.** Step 1 is the day before. Steps 2 to 6 fit in one morning, about three hours, half of them waiting; if the Build comes out red, some hours more. Nothing is announced or on the page until step 5, so until then you can stop and go on another day.

1. **The day before, the Claude: about an hour.** Write to it: "Tomorrow v1 goes out. Put config/version at 1.0 in main, see that LEAME.txt has the page's address, and tell me what changed in the page, the form and the pictures since I filled in the draft. From when you finish until I write 'v1 is out', nobody merges anything into main, except what a red Build needs." Wait until it says that it is merged and green.
2. **The zip: an hour.** [Make it](#making-a-zip), look at its pictures and download it. Its name has to begin with `90-millas-1.0.` and have only a number before `-windows.zip`: one with `0.1` is January's, and one with letters after the number was not made from main. Now [open it on your own Windows computer](#making-a-zip), past its two warnings: see `v1.0.` and the same number in the corner, press "Jugar a solas", walk for a minute, close it. Open LEAME.txt: the page's address is there twice. Only then go on. If any of this is not so, do not use that zip: write to the Claude what you did and what you saw, with a picture of the screen, and "Mend it in main". When it says that it is mended and green, begin this step again with a new zip. Nothing is public yet, so it can also be tomorrow.
3. **itch.io's draft: half an hour.** Dashboard, 90 Millas, Edit.
   - Delete January's file, upload this one, wait for the bar to end and tick Windows.
   - Write its size in the text, without decimals, in the row "Size" and in the row "Pesa": GitHub shows it beside the zip's name, about 80 MB.
   - Change what the Claude told you in step 1.
   - Change "Release status" to Released: this alone publishes nothing. **Leave Visibility in Draft.** Press Save.
   - It went well when two things are true. The Edit page shows one file, with Windows ticked. And [the secret link](form.md#before-showing-it-to-anybody), opened in a private window, shows the size in both languages and plays the trailer. Nobody can download from that link yet: that is normal.
4. **GitHub's draft: ten minutes.** Write to the Claude: "Put the tag v1.0 on the commit" and the ten letters and numbers in brackets on the first line of LEAME.txt. Wait until it says that the tag is there. Then open [Releases](https://github.com/onezoftserv/90miles/releases), the one marked Draft, the pencil: choose the tag `v1.0`, drop in the same zip, Save draft. It went well when the list shows it as Draft, with `v1.0` and one zip.
   - If the Claude cannot put the tag: open "Choose a tag", type `v1.0`, press "Create new tag", and in "Target", under recent commits, choose the one that begins with the same letters and numbers.
5. **Make it public: ten minutes.** What people download from now on stays with them, so take a last look: the zip opened well on your computer, and each draft has that one file.
   - YouTube Studio, Content, each of the two trailers: see that the page's address is in the description, change Visibility from Unlisted to Public, Save.
   - itch.io, Edit, Visibility: Public, Save.
   - GitHub, the draft, the pencil: "Set as the latest release" ticked, "pre-release" not, Publish release. For the minutes in between, the page's link to GitHub finds nothing. That is normal.
6. **As a stranger: half an hour.** In a private window, signed in nowhere, open the itch.io page and [the zip on GitHub](https://github.com/onezoftserv/90miles/releases/latest). itch.io has to let you go on without paying. Download from each and open the game once: both say the same number in the corner.
7. **Tell people**, only when step 6 went well. In WhatsApp, Facebook and Instagram, wherever your people are: a clip, the "Frase corta" at the top of [page.es.md](page.es.md) (or the "Short line" of [page.en.md](page.en.md)), and the address of the itch.io page. The press zip goes to whoever asks for it, by a Drive link. And write to the Claude: "v1 is out. Make the branch v1 from the tag v1.0, and raise main's number to 1.5." Until it says that both are done, nobody merges anything into main.

**If something is wrong in step 6:**

- *It asks for money and does not let you go on.* itch.io, Edit, Pricing: "$0 or donate", Save.
- *The trailer does not play on the page.* YouTube Studio, Content: that film is Private. Change it to Public, Save. If it already is, the address in the page's form is another: copy the film's again.
- *The link to GitHub finds nothing.* The release is still a Draft, or marked "pre-release": the pencil, no tick in "pre-release", a tick in "Set as the latest release", Publish.
- *The wrong file, or another number in the corner, in one of the two.* Change it there for the zip of step 2 and touch nothing else.
- *The game does not open from either.* itch.io back to Draft, and "pre-release" ticked on GitHub. Then write to the Claude: "v1 does not open, and it is hidden again. Make the branch v1 from the tag v1.0 and raise main's number to 1.5. Then mend it in v1 and in main. When it is in, tell me three things: what to write in the Build's box, what to do in the game to see it mended, and the text for GitHub, in Spanish and in English." When it answers, do steps 2 to 5 of [the owner's part of a fix](#the-owners-part). Then itch.io Public again, and steps 6 and 7 of this list, without the message to the Claude in step 7. Do not hurry: nobody saw it yet.

**That evening, and every day of the first week,** read the comments and the Issues, and answer with [the ten answers](faq.es.md). Something will break, and then it is [the owner's part of a fix](#the-owners-part). Never delete the release or its zip: it is the copy that players have.

## Signing the program, or not

v1 can go out without a signature, and this is what it costs in players:

- **Most Windows computers** warn at the first start, and the page says what to press.
- **Windows 11 with Smart App Control on** does not open it at all, and [no single program can be let through](https://support.microsoft.com/en-us/windows/security/threat-malware-protection/smart-app-control-frequently-asked-questions). It starts out only on computers that came with Windows 11 or had it installed clean, and turns itself off on many of them. How many keep it on, Microsoft does not say.

[Microsoft's signing](https://learn.microsoft.com/windows/apps/package-and-deploy/smartscreen-reputation) mends the second and, with weeks of downloads, the first. It is $9.99 a month for a person in the United States or Canada, and prints that person's legal name on the program, for anybody to read. If the comments fill with "it won't open", this is what to buy.
