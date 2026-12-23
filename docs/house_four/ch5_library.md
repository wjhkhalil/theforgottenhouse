# House Four, Chapter Five: The Library

Status: **playable, with final artwork and sound.**

The full-size pictures are in `art_source/house_four/library/`. To change one, replace it there and run
`python3 -B tools/install_library_art.py`.

Story outline: `docs/house_four_crane_house.md`. The same night, just after midnight.

The game reads its text from `resources/levels/library_level.tres` and `resources/objects/*.tres`.

## Numbers

| | The Long Gallery | The Library |
|---|---|---|
| Objects | 27 | **28** |
| Locked layers | 23 | **24** (17 containers: 5 need an object, 2 need a code) |
| Hint wait | 150 s | **155 s** |
| Hint circle (radius / offset) | 410 / 220 | **420 / 225** |
| Code hints after | 16 and 19 | **17 and 20** |

## The twist: `scripts/cipher_list.gd` and `scripts/cipher_dial.gd`

The object list is in cipher, without pictures, on three pages. Finding the Cipher Wheel opens it on the
screen. Turning it (arrows, or drag the inner ring) rewrites the whole list at once. When it rests on the
right letter for a second, that page stays in plain words. Read pages are saved.

The rim says *"First the family. Then the son. Last of all, myself."*, so the letters are **C** (Crane),
**W** (Walter) and **L** (Lavinia). Nobody can get stuck: any object can be found without its name, finding
it shows its name, and trying all 26 letters works too.

The final letter also appears in cipher and then turns into plain words (`final_letter_cipher`).

## What the player learns

- Lavinia paid R.V. 150 pounds a quarter for six years: 24 payments, 3600 pounds. The first came out of
  the mill families' own Relief Fund.
- The nine jurors have lived rent-free since the inquest.
- Walter tried to resign in March 1985, a month before the fire. She refused.
- The vault is "dry, room for eight". The eighth place is for Edith, who thinks she is coming home.
- Lavinia is deaf in her left ear. **Chapter 7 can use this.**

## Texts

**Intro:** Every bell in the house is ringing. Walter has just left: the green lamps are still warm. Your list is in Lavinia's cipher. Find the Cipher Wheel first, then turn it until a page makes sense. Its rim tells you which three letters to try. Find the 28 hidden objects.

**Hook:** The curtain at the end stirs. Behind it a glass door stands open, and the air smells of wet earth and oranges. Then all the bells stop, at once. That is worse. Beyond the door one low lamp is burning, and on the glass wall a shadow lifts its hand.

**Letter, "The Last Entry":**

Twenty-four quarters, paid in full.

The police have R.V. He will talk. Men like that always do, once nobody is paying them.

So the keeping is over. E. will bring the seven to me tonight, by the special.

The vault is dry. It has been ready for six years, and the names are already on the plates.

E. asked me who the eighth place was for. I told her that it was hers. I said it was high time she came home to the family.

She was so happy that she cried.

I did not tell her which place I meant.

*- L.C.*

**Journal, "Toby remembers":** Four times a year we got a proper dinner. Meat, and a pudding. Dr Vane came round first and counted us out loud, one to seven, and wrote it down. Sam said it must be somebody's birthday. It wasn't. It was the day the money came. He had to count us to get paid.

## Locks

| Container | Needs |
|---|---|
| Gap in shelf | volume nine |
| Ladder shelf | ladder wheel |
| Tall clock | library clock key |
| Globe | globe key |
| Card drawers | catalogue key |
| Wall safe | code **3600** |
| Steel cupboard | code **2719** |

## Objects

| Object | Page | Where | Clue |
|---|---|---|---|
| Cipher Wheel | plain | in the room | Engraved round the rim: 'First the family. Then the son. Last of all, myself.' Three pages, and one letter to set for each. |
| Ink Blotter | 1 | in the room | Hold it up to a mirror and it says: '...the twenty-fourth, and the last.' She pressed very hard on the last word. |
| Flag Pin | 1 | in the room | It was stuck in the wall map, at Hollowmere. There is not one other pin on the whole map. |
| Stick of Sealing Wax | 1 | in the room | She has sealed a great many letters in this room. Not one of them asked for an answer. |
| Silk Bookmark | 1 | in the room | It was marking a page in a medical book: 'With enough laudanum, a patient may appear to be dead.' |
| Ear Trumpet | 1 | in the room | So Lavinia is deaf in one ear. The strap is worn on the left side. It may be worth remembering. |
| White King | 1 | in the room | Walter plays against himself in here. The king has given up. The queen has not moved once. |
| The Crane History | 1 | in the room | 'The Cranes: Two Hundred Years.' It stops in the spring of 1985. Under the last line someone has written: 'And then?' |
| Globe Key | 1 | Window seat | The globe is hollow. Walter's father kept his brandy in it. Somebody keeps something else there now. |
| Catalogue Key | 1 | Cigar box | The tag says 'Index'. Every book in this room has a number, and so has everything else in this house. |
| Page of Workings | 2 | in the room | 'A to B? A to C? A to D?' Walter was guessing in the dark. He got one page right, and pressed so hard that his pencil broke. |
| Torn Bell Pull | 2 | in the room | Every bell in the house is ringing but one. Walter has torn this one off the wall. |
| Library Plaque | 2 | in the room | 'Given to the workers of Crane's Mill. Open to all on Sundays.' No one from the mill has ever been let in. |
| Ladder Wheel | 2 | Urn | Without it the library ladder will not roll. Somebody did not want the top shelf to be reached. |
| Volume Nine | 2 | Book row | It is solid wood, with a steel tongue at the back. It isn't a book at all. It is a key. |
| Clock Case Key | 2 | Leather stool | The tall clock says midnight, and it is right. But the pendulum is knocking against something. |
| Estate Map | 2 | Map drawer | The family vault is under the chapel lawn. It has been ringed in red, with a note: 'Dry. Room for eight.' |
| Chemist's Bill | 2 | Globe | 'Laudanum, one pint every month, for Mrs Crane's nerves.' There is nothing wrong with her nerves. It is for Walter. |
| Walter's Resignation | 2 | Ladder shelf | 'I cannot manage a mill that locks its people in. March 1985.' Across it, in his mother's hand: 'Refused.' |
| Standing Order | 3 | Desk drawer | 'To R.V., Hollowmere, for keeping: 150 pounds, every quarter, until I say stop. L. Crane.' So this is where the money came from. |
| Cheque Stubs | 3 | Waste basket | Twenty-four stubs, one for every quarter since the fire. She has not missed a single one. |
| Postal Order | 3 | Coal box | 'For Toby's keep, two pounds. J. Hale.' His mother sent one every month. Lavinia cashed them all. |
| Rent Book | 3 | Deed box | Nine tenants have paid nothing at all since May 1985. They are the nine from the jury. |
| Catalogue Card | 3 | Card drawers | 'The Cranes: Two Hundred Years. Case 2, shelf 7, book 19.' Someone has underlined every number. |
| Relief Fund Book | 3 | Tall clock | The first payment to Hollowmere came out of the Relief Fund. The mill families paid for it themselves. |
| Engraver's Order | 3 | Gap in shelf | 'Eight coffin plates. Seven with these names. Leave the eighth blank until I write to you.' It is dated the week after the fire. |
| Private Account Book | 3 | Wall safe | 'R.V., for keeping.' 'Nine jurors.' 'Eleven wreaths.' She has written down the price of everything, and nothing else. |
| Train Order | 3 | Steel cupboard | 'Special to Crane Halt. Eight persons out. None to return.' It is signed by nobody, and paid for by L. Crane. |
