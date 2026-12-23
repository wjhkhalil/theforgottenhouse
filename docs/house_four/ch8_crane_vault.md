# House Four, Chapter Eight: The Crane Vault

Status: **playable, with final artwork and sound.**

The full-size pictures are in `art_source/house_four/crane_vault/`. To add or change one, put it there and run
`python3 -B tools/install_crane_vault_art.py`.

Story outline: `docs/house_four_crane_house.md`. The same night, ten to three in the morning.

The game reads its text from `resources/levels/crane_vault_level.tres` and `resources/objects/*.tres`.

## Numbers

| | Lavinia's Rooms | The Crane Vault |
|---|---|---|
| Objects | 30 | **31** |
| Locked layers | 26 | **27** (19 containers: 6 need an object, 2 need a dial number, and so does the door) |
| Hint wait | 165 s | **170 s** |
| Hint circle (radius / offset) | 440 / 235 | **450 / 240** |
| Code hints after | 19 and 22 | **20 and 23** |

## The twist: `scripts/dial_lock.gd` and `scripts/vault_finale.gd`

There is no keypad. Every number lock is a dial from 0 to 39: turn it (arrows, or drag it round) and press
Set, three times. The vault door itself has one, and it uses three facts from earlier chapters.

When the last object is found, the view goes to the steps. Lavinia stands in the doorway, and eight lanterns
come across the lawn behind her, one by one.

## What the player learns

- The seven coffins hold only sand and the things that were taken from the seven.
- The order to chain the doors is in Lavinia's own hand.
- Two people sign as witnesses: Walter, and Mrs Penny.
- The special comes in at 02.50, one night late, with eight policemen in the seats meant for the seven and Edith.
- Lavinia is arrested. Toby reads out eighteen names: the eleven who died and the seven who did not.
- **Quiet hook for House Five:** Edith asks for paper and writes "Dear Mara".

## Texts

**Intro:** Seven coffins, seven brass plates, and one more, with no name. Toby goes in first. 'Come on,' he says. 'I want to see what I weighed.' The locks in here have dials: turn one to a number and press Set, three times. Find the 31 hidden objects.

**Ending:** She comes down the steps in her grey gloves. 'Walter,' says Lavinia Crane, 'come away from there.' He does not move. 'No, Mother,' he says. 'I'm standing up.' Behind her, eight lanterns are coming across the lawn. On Sunday, at the mill gate, Toby Hale reads out eighteen names. And in a cell, a long way off, Edith asks for a sheet of paper, and writes: 'Dear Mara.'

**Letter, "Seven Plates":**

To Tobias, Ruth, Albert, Ivy, Samuel, Dora and Winifred,

I took down your plates myself this morning. I am having the brass made into a door handle. It will be on the inside.

I won't ask you to forgive me. I sawed through one chain and thought that I had done my part. Then I believed what I was told, because it was easier to be sad than to go and look.

The library is open on Sundays now. There is no lock on it.

I have read your names aloud in every room of this house. It needed to hear them.

Walter Crane
The last one, I hope.

**Journal, "Toby remembers":** I always thought I'd shout at her. I'd practised it for six years. Then she came down the steps, and she was just an old lady with wet shoes. She looked at me and said, 'Who is this?' She really didn't know. So I told her. I said, 'I'm Tobias Hale. I was nine. There was a chain on the door.' And somebody wrote it down.

## Locks

| Container | Needs |
|---|---|
| The vault door | dial **7 - 11 - 12** (seven taken, eleven dead, 12 April) |
| Small coffin | Coffin Screwdriver |
| Eighth coffin | Eighth Key |
| Stone tomb | Crane Seal |
| Poor box | Poor Box Key |
| Lamp cupboard | Lamp Cupboard Key |
| Grille | Long Cutters |
| Steel cupboard | dial **14 - 9 - 3** |
| Iron box | dial **2 - 30 - 38** |

## Objects

| Object | Where | Clue |
|---|---|---|
| Guard's Lamp | in the room | It is off the special. The train came in at ten to three, exactly on time and one night late. Eight people have got down from it. |
| Black Umbrella | in the room | It was not here when you came in. |
| Long Cutters | in the room | Walter brought them. 'I had to use a saw last time,' he says. |
| Roll of Names | in the room | Toby has written out the seven names in his best hand. He has left room above them for eleven more. |
| Wilted Wreath | in the room | One of the eleven that were charged to the mill. They were never sent to the families. They were brought here, out of the way. |
| Mason's Tally | in the room | 'Places cut. Right wall 9. Floor 3. Left wall 14.' There has always been plenty of room for Cranes. |
| Bag of Sand | in the room | Four and a half stone: the weight of a boy of nine. Somebody sat down and worked that out. |
| Row of Candle Stubs | in the room | Walter was let out one day a year, to light them. He has never missed an April. He thought that they were in here. |
| Stone Crane | in the room | A crane on watch holds a stone in its foot. If it falls asleep, the stone drops and wakes it. This one dropped its stone long ago. |
| Walter's Shoes | in the room | He stopped to put them on before he came down. 'You can't say this sort of thing in bare feet,' he says. |
| Inspector's Card | in the room | 'East floor: 38 workers, 30 windows, 2 doors.' On the back: 'Both doors found open.' He was shown them on a Sunday. |
| Order of Service | in the room | 'For the Seven.' No priest, no hymns and no guests. It took four minutes. She timed it. |
| Ruth's Apron | Coffin ruth | The pockets are full of other people's buttons. She used to mend for the whole of the East Floor in her tea break. |
| Albert's Watch | Coffin albert | 'To A. Finch, for forty years at Crane's Mill.' They had given it to him that same morning. |
| Ivy's Return Ticket | Coffin ivy | 'Sheffield. Sunday, 14 April 1985.' Her family were shown this coffin, closed. They were told that it was fever. |
| Sam's Dance Tickets | Coffin samuel | 'The Palais, Saturday. Admit one.' There are two of them. He has never told anybody who the other one was for. |
| Dora's Union Card | Coffin dora | 'D. Quill, shop steward.' She had asked for that chain to be taken off three times, in writing. |
| Winnie's Wages | Coffin winifred | 'W. Dace. Friday 12 April.' It has never been opened. They had stopped her ten pence for being late back from dinner. |
| The Supper Tin | Small coffin | Toby opens it, and shuts it again. 'That's Mum's supper,' he says. He had carried it all the way up the stairs. |
| Folded Napkin | Eighth coffin | So Lavinia kept her promise to Edith, in her own way. She did lay a place for her. |
| Augustus's Letter | Stone tomb | 'Lavinia, unlock the doors. You can't keep people by keeping them in. A.' She put it where nobody would ever read it. |
| Burial Register | Steel cupboard | 'Seven received, 19 April 1985. Not opened, by order.' Even the priest had asked. He signed for them all the same. |
| The Fire Door Order | Iron box | 'The east floor doors are to be chained at night. L. Crane.' It is in her own hand. She had buried it with the dead. |
| Memorial Plate | Grille | 'In memory of the eleven.' There are no names. A note is stuck to the back: 'Names are extra.' |
| Mrs Penny's Statement | Poor box | 'I put it in the milk. I will say so to any judge you like. Dorcas Penny.' She has signed every page twice. |
| Witness Form | Lamp cupboard | 'I, Walter Crane, was there.' It took him six years to write five words, and he has pressed hard on every one. |
| Coffin Screwdriver | Tool bag | It is bright with use. The smallest coffin has been opened before: Lavinia had them take the sand out and weigh it again. |
| Eighth Key | Flower urn | It has never been used. The ribbon has been tied in a bow, as if it were a present. |
| Crane Seal | Prayer desk | The bird on the seal is the bird on the tomb. Press one into the other. |
| Poor Box Key | Kneeler | Lavinia had it hidden, in case anyone gave money to the wrong poor. |
| Lamp Cupboard Key | Candle box | Somebody has been down here tonight already, and left the lamp cupboard ready for you. |

## Test

`godot --path . --disable-vsync --max-fps 120 res://tests/crane_finale_test.tscn -- --room=crane_vault`
