# House Four, Chapter Four: The Long Gallery

Status: **playable, with final artwork and sound.**

The full-size pictures are in `art_source/house_four/long_gallery/`. To change one, replace it there and run
`python3 tools/join_long_gallery.py` (background only) and `python3 tools/install_long_gallery_art.py`.
Story outline: `docs/house_four_crane_house.md`. The same night, just before midnight.

The game reads its text from `resources/levels/long_gallery_level.tres` and `resources/objects/*.tres`.

## Numbers

| | The Nursery | The Long Gallery |
|---|---|---|
| Objects | 26 | **27** |
| Locked layers | 22 | **23** (16 containers: 5 need an object, 2 need a code) |
| Hint wait | 145 s | **150 s** |
| Hint circle (radius / offset) | 400 / 215 | **410 / 220** |
| Code hints after | 15 and 18 | **16 and 19** |

## The twist: `scripts/dust_sheets.gd`

Ten dust sheets cover parts of the room. Click one to pull it off. Its dust hides what is under it for
4 seconds. Three sheets within 9 seconds fill the whole gallery with dust for 7 seconds. Sheets and dust
are never a wrong tap. In a saved game, a sheet stays off once something under it was found or opened.

## What the player learns

- The public was told: eleven dead, and seven survivors "too ill to speak", nursed at the Cranes' expense.
- Vane's seven death certificates were never made public. They were for the files, and to convince Walter.
- The inquest was fixed: nine jurors were Crane tenants, and the photograph of the chain was not shown.
- Ivy Pell, from Sheffield, was staying with her aunt on Mill Row and went to see the machines.
- Lavinia's portrait shows a steel key on her chain: the padlock key, for Chapter 7.

## Texts

**Intro:** Bare footprints lead into the dark. Under the eyes of eight dead Cranes, everything is covered in dust sheets. Click a sheet to pull it off, then wait for the dust to settle. Pull off too many at once and you will not see a thing. Find the 27 hidden objects.

**Hook:** At the far end a door stands ajar, with green light behind it, and somebody is whispering numbers. Then the clock strikes twelve. Upstairs a door opens. For a moment there is no sound at all. Then every bell in the house begins to ring.

**Letter, "Behind the Frame":**

My dear Lavinia,

It went just as you wished. The jury was out for nine minutes.

Dr Vane was excellent. He told them that the seven are far too ill to be questioned. Nobody asked to see them.

There was one awkward moment. A Mrs Hale stood up at the back, and said there had been a chain on that door all winter. I told her that grief plays tricks on us. She said, 'Then what is my boy's excuse for being ill?' I had her helped outside.

I have marked photograph 14 'not shown'. Do keep it somewhere safer than my office.

You will never hear of this again.

*- Hugh Ferrars, Coroner*

**Journal, "Toby remembers":** Mum wasn't on the East Floor that night. They had sent her down to the packing room, and nobody told me. When I got outside I saw her right across the yard. She was shouting my name. I waved. The nurse said, 'You'll see her tomorrow.' I kept on asking if it was tomorrow yet.

## Locks

| Container | Needs |
|---|---|
| High picture | picture pole |
| Papered picture | glaziers knife |
| Glass case | display key |
| Curio cabinet | curio key |
| Statue base | marble hand |
| Iron chest | code **1874** |
| Black box | code **0305** |

## Objects

| Object | Where | Clue |
|---|---|---|
| Bare Footprint | in the room | A grown man, no shoes. He keeps close to the wall, where the boards don't creak. He has walked here at night before. |
| Spent Match | in the room | It is still warm. Walter is only a few minutes ahead of you. |
| Prised Nameplate | in the room | 'EDITH, WIFE OF WALTER.' There is a pale patch on the wall where her portrait used to hang. |
| Gallery Guidebook | in the room | 'Crane's Mill was opened by Josiah Crane in 1874. The Gallery is closed until further notice.' It has been closed since the fire. |
| Long Grey Feather | in the room | It is from the stuffed crane. Somebody opened that glass case in a hurry, and not long ago. |
| Opera Glasses | in the room, under a sheet | Look at Lavinia's portrait through them. The painter has given her a gold chain, and on it hangs a plain steel key. |
| Wreath Ribbon | in the room, under a sheet | 'With deepest sympathy, the Crane Family.' There is a bill pinned to it: eleven wreaths, charged to the mill. |
| Marble Hand | in the room, under a sheet | It has been snapped off a statue. Old Josiah was pointing at something, and somebody did not like it. |
| Black Armband | in the room, under a sheet | Seven stitches in white thread, on the inside. Walter wore it for the seven, until his mother cut it off him. |
| Ivory Piano Key | in the room, under a sheet | Edith used to play. When she went to Hollowmere, every string in this piano was cut. |
| Auction Label | in the room, under a sheet | 'Lot 14. Portrait of Mrs W. Crane. NOT for sale. To be burnt.' |
| Picture Pole | Umbrella stand | For lifting pictures down without a ladder. The hook has fresh gilt on it. |
| Mill Fire Cutting | Card table, under a sheet | 'ELEVEN DEAD AT CRANE'S MILL. Seven survivors too ill to speak, nursed at the family's expense. Inquest to open on 3 May.' Walter was shown seven death certificates. He was never shown this. |
| Glass Case Key | Blue vase | The tag says 'Trophies'. It was dropped into the vase where a cleaner might never look. |
| Glazier's Knife | Helmet | Picture framers use these to cut the paper off the back of a frame. There is brown paper on the blade. |
| Easter Postcard | Red sofa, under a sheet | 'Having a lovely Easter at Auntie's on Mill Row. On Friday she's taking me to see the big machines. Home Sunday! Love, Ivy.' It never reached Sheffield. |
| Curio Cabinet Key | Plinth | It was under the bust of a judge. Lavinia has a sense of humour. |
| Sheet Music | Piano stool | 'For Walter, from E.' She has written over the last line: 'When I may sit at the table, I shall play this for you.' |
| Letter of Thanks | Writing box, under a sheet | 'Dear Mrs Crane, God bless you for paying for my Toby's bed. They say I can't see him yet. J. Hale.' |
| Relief Fund Slip | Collection box | 'Mill Families' Relief Fund, 412 pounds.' It was all paid into one account: 'House repairs.' |
| Photograph 14 | High picture | A burnt door with a chain across it. It is stamped in red: 'NOT SHOWN TO THE JURY.' |
| Jury List | Papered picture | Nine of the twelve rent their homes from the Cranes. The foreman was Mr Pruitt, the stationmaster. |
| Silver Fire Axe | Glass case | 'To Mrs Augustus Crane, for her courage on the night of 12 April 1985.' She was at dinner. |
| Reel of Tape | Curio cabinet | A man's voice, practising. 'The seven remember nothing, sir. The seven remember nothing.' It is Dr Vane. |
| Dark Lantern | Statue base, under a sheet | There are two hooks in here and only one lantern. Walter has taken the other, and gone on to the Library. |
| Builder's Drawing | Iron chest | 'East floor doors to open OUTWARD, and never to be locked. J. Crane.' They knew. They had always known. |
| Inquest Report | Black box, under a sheet | 'Verdict: accident. All doors were open. Medical witness, Dr R. Vane.' It is a lie from the first line to the last. |
