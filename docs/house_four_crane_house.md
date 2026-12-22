# House Four: Crane House — Story Outline (draft for review)

Status: **All 8 chapters are playable with stand-in art. Final art, sound and a play-through on a real phone are still needed.** Target: May 2027 major update. 8 chapters.
House id (planned): `crane_house`, title `"House Four: Crane House"`.

---

## 1. Where we pick up

House Three ended with Edith Vane (married name **Crane**) caught at the gate with **eight torn
tickets**, and seven people walking out of Hollowmere under their own names. Three questions were
left open:

| Thread | Where it was planted | Answered in |
|---|---|---|
| The voice on the telephone: *"Edith? Edith, is it done?"* | `telephone_receiver.tres` (Matron's Office) | Ch 7 |
| *"I wish I had been born a Crane."* | Matron's Office letter | Ch 2, Ch 6 |
| The **eight torn tickets** and "some other way" | Ward Seven hook, `eight_tickets.tres` | Ch 1, Ch 6 |
| Who paid for Ward 7 and signed seven death certificates | whole of House Three | Ch 5, Ch 8 |

## 2. The truth (the writer's secret, revealed in pieces)

- **The Cranes** are an old, respected family. Their money comes from **Crane's Mill**.
- In **April 1985** the mill caught fire. **Lavinia Crane**, the family matriarch, had ordered the
  fire doors chained to stop pilfering. People died. **Seven people got out** and could swear to
  the chains: some worked there, and some, like Toby (9, of 4 Mill Row), were only on the stairs.
- Lavinia did not murder them. She did something colder: she paid **Dr Robert Vane** to certify
  them dead "of consumption" and shut them away in Ward 7, where nobody would ever ask for them.
  Vane's sister Edith, married to Lavinia's son **Walter Crane**, was the matron who kept them.
- Edith was never a Crane in Lavinia's eyes, only a servant who married well. That is the
  bitterness behind *"I wish I had been born a Crane."*
- **The eight torn tickets** (seven patients plus Edith) were to the coast, a false trail. The
  "other way" was a special train to **Crane Halt**, the family's private railway stop. Edith was
  not rescuing the seven. She was *delivering* them to Lavinia for good. The voice on the telephone was Lavinia.
- **Walter Crane** is the grey heart of the story: weak, kept under his mother's thumb, and he
  knew. In the end he chooses to help.

**Theme:** a family name used as a wall. Houses One to Three were about finding the people who
were lost. House Four is about the people who made sure they stayed lost.

**Who plays:** the player again helps Eleanor ("Ellie") and Mara. One of the seven, **Tobias
"Toby" Hale**, comes with them as the eyewitness. His memories drive the clues.

## 3. The eight rooms

Rule: every chapter gets a **new mechanic** that no earlier house has used. These scripts already
exist and must **not** be reused as a chapter's main twist: lantern, steam, power cuts, riddles,
tide, bats, torn pieces, air supply, frost, sweeping beam, wind, candles, patrol, bell board,
drying rail, steam valves, look-alikes, x-ray screen, wall mirror, midnight clock, miss catcher.

| # | Room | Lighting / mood | New twist (planned script) |
|---|---|---|---|
| 1 | **Crane Halt** (private railway platform) | rain, gas lamps, night | a **goods train shunts** back and forth; objects lying in its open wagons ride in and out of view (`shunting_train.gd`) |
| 2 | **The Servants' Hall** | dim kitchen range | the list shows **silhouettes only**, no names: match an object to its shadow (`objective_silhouettes`) |
| 3 | **The Nursery** | moonlight, music box | **wind-up toys** wander the floor carrying objects; catch a toy to take what it carries before it wriggles free (`clockwork_toys.gd`) |
| 4 | **The Long Gallery** (two screens wide) | grey dawn | furniture under **dust sheets**: drag a sheet away, and the dust it raises hides that spot for a few seconds (`dust_sheets.gd`) |
| 5 | **The Library** | green reading lamps | names in the **Crane family cipher**; a decoder wheel found in the room turns cipher into plain words (`cipher_list.gd`) |
| 6 | **The Orangery** | one low lamp | some objects are known only by their **shadow on the glass**: find the thing that casts it (`shadow_play.gd`) |
| 7 | **Lavinia's Rooms** | firelight, she is in the next room | a **noise meter**: wrong clicks and creaking boards wake her; she rings for the butler and the search pauses (`noise_meter.gd`) |
| 8 | **The Crane Vault** (finale, family mausoleum) | torchlight | a **rotary dial lock** in place of the keypad, and seven empty coffins: proof of seven false burials (`dial_lock.gd`) |

## 4. Chapter by chapter

### Ch 1 — Crane Halt
- **Opening:** Edith will say nothing. Her eight tickets to the coast were torn up: she meant
  to take the seven "some other way". The railway's books show a special that night from
  Hollowmere's goods siding to **Crane Halt**, a stop with no town, on no public timetable.
- **Find:** the stationmaster's log (a train ordered "for the family" on the night of the fire
  bell), a reserved-carriage label for **eight**, Toby's mill badge in a lost-property box.
- **Reveal:** the train was ordered by the house. Someone was waiting for the seven.
- **Letter:** *"Instructions to the Stationmaster"*, an order on Crane notepaper, unsigned:
  carriage to be met by the car, no porters, lamps out.
- **Hook:** a car's headlamps go past on the hill road, towards a house with one window lit.

### Ch 2 — The Servants' Hall
- **Opening:** the old cook still lives there, and lets you in by the back door.
- **Find:** the wages book (Edith listed as "E. Vane, housemaid" *before* she married),
  a wedding photograph with Edith cut out of it.
- **Reveal:** Edith was a servant here. She married the son, and the family never forgave her.
- **Letter:** *"From the Cook's Drawer"*: the cook writes about the night Walter brought a
  servant home as his bride, and what Lavinia said.

### Ch 3 — The Nursery
- **Opening:** the toys are all wound up and wandering, and the bed is empty.
- **Find:** the burnt coat, seven named ark animals, a copybook of *"There was no chain"*, the cut chain.
- **Reveal:** Walter managed the mill, warned his mother about the chain, and sawed it open himself.
  He has been drugged and called a liar ever since. He believed the seven were dead.
- **Letter:** *"Under the Rocking Horse"*: ends *"The dead do not take trains."*

### Ch 4 — The Long Gallery
- **Opening:** Walter's bare footprints lead past the family portraits, all under dust sheets.
- **Find:** the hidden photograph of the chained door, the jury list, Mrs Hale's letter, the inquest report.
- **Reveal:** the official story: *an accident, eleven dead, seven survivors too ill to speak.* The
  inquest was fixed, so nobody ever asked to see the seven.
- **Letter:** *"Behind the Frame"*: the coroner tells Lavinia it went just as she wished.

### Ch 5 — The Library
- **Opening:** the bells are ringing, and Walter has just left the desk where he was trying letters.
- **Find:** the Cipher Wheel, the standing order, 24 cheque stubs, the engraver's order for eight plates.
- **Reveal:** the money behind Ward 7 came from this house, and first from the families' own Relief Fund.
- **Letter:** *"The Last Entry"*: in cipher, decoded on screen. Edith cried with joy at being given the
  eighth place. *"I did not tell her which place I meant."*

### Ch 6 — The Orangery
- **Opening:** the bells have stopped. One low lamp, and eight things known only by their shadows.
- **Find:** 25 years of Edith's letters, Walter's wedding ring, two unused boat tickets, the full medicine
  bottle, the poppy seeds, the gardener's note about seven coffins of the wrong weight.
- **Reveal:** Edith begged Walter to leave with her in 1965 and he never came. The poppies for the draught grew here.
- **Letter:** *"Never Read"*: Edith's last letter. She is coming home on the special with the seven,
  because Lavinia has promised her a place. After Chapter 5 the player knows which place.
- **Hook:** Walter's shadow lifts its hand, and he is there: *"She's awake. Be quiet. Mrs Penny is taking her some hot milk."*

### Ch 7 — Lavinia's Rooms
- **Opening:** Walter keeps watch while you search his mother's rooms. Every sound fills the bar.
- **Find:** the Hollowmere telephone number, the padlock key on her gold chain, a false passport, Walter's
  committal paper, Mrs Hale's letters, the key to the vault.
- **Reveal:** the voice on the telephone was Lavinia. She means to leave by the boat train in the morning.
- **Letter:** *"Is It Done?"*: a page from Lavinia's diary, calm and terrible.
- **Hook:** Walter telephones the police at Hollowmere: the special has eight seats, *"You will need them all."*

### Ch 8 — The Crane Vault (finale)
- **Opening:** a dial lock on the door, set to 7, 11 and 12: the seven, the eleven, the day in April.
- **Find:** seven coffins full of sand, one thing of each of the seven, an eighth coffin laid for Edith, the
  burial register, the fire-door order in Lavinia's hand, two signed witness statements.
- **Ending:** the special comes in at 02.50, one night late, with eight policemen. *"No, Mother. I'm standing
  up."* Lavinia is arrested. On Sunday, at the mill gate, Toby reads out eighteen names.
- **Final letter:** *"Seven Plates"*, from Walter, to the seven: an apology that doesn't ask
  for forgiveness. Signed *"Walter Crane. The last one, I hope."*
- **Quiet hook for House Five:** Edith, in her cell, asks for paper, and writes: *"Dear Mara."*

## 5. Quality bar (nothing ships until all are true)

- [ ] Every clue's text points at something: a later room, a reveal or a letter. No filler objects.
- [ ] Every letter is under ~120 words, in the writer's own voice, and ends on a turn.
- [ ] Facts stay consistent with Houses One to Three (names, the 01.25 train, the seven names, Edith = E. Crane = E. Vane).
- [ ] Every mechanic has Inspector settings, works on a phone (tap, drag, pinch), and can show a `notice(...)`.
- [ ] Difficulty starts one step above **Ward Seven** (hint wait 130 s, radius 370 / offset 200)
      and passes the existing difficulty test for every chapter.
- [ ] Final art and sound for every chapter, no placeholder drawings.
- [ ] Each chapter is fully played on desktop and phone before the next one starts.

## 6. Decisions

1. **Lavinia is arrested**, not dead before trial. Every house so far ends with the guilty person
   caught in person (Greaves, Vane, Edith). Letting her die would rob the player of that payoff.
2. **Toby gets his own voice**: each chapter adds one short memory from him to the journal
   (`journal.gd`), tied to that room. He is the eyewitness, so his voice carries the emotion
   that letters alone can't.
3. **Timeline** (checked against the clues in Houses One to Three):
   - 1961: Walter marries Edith, a housemaid at Crane House. 1979: she becomes matron at Hollowmere.
   - **April 1985: the mill fire.** Toby Hale, aged 9, is admitted to Hollowmere the same year
     (`buried_satchel.tres` / the 1985 admission book). Vane signs seven false death certificates.
   - 1987: Mara is declared dead. **About 1991: Houses Three and Four**, six years after the fire.
     Toby is 15, Edith is in her fifties, Walter about 55, Lavinia over 80.
   - The 1946 photograph is only Robert and Edith as children. It does not date the fire.
   - Toby's mother worked on the East Floor and is alive. She was told he was ill, not dead.
   - 1955: Edith comes to Crane House as a housemaid. 1966: she qualifies as a nurse, paid for by Lavinia.
   - The night of the fire: the seven are taken to the Crane House kitchen, and Mrs Penny, the cook,
     gives them hot milk with Vane's draught in it. Walter comes in black with soot, his hands burnt.
   - 1991: Walter is kept drugged in his old nursery, which locks from the outside. He is awake,
     and sent the toy crane down in the food lift ("I AM NOT ASLEEP").
   - Friday 12 April 1985, 22.40: Walter (born 1936) sawed through the chain and got the seven out. He
     carried Toby. Lavinia told him that all seven had died, and he believed it until tonight.
   - Lavinia kept the only key to the padlock. It turns up in Chapter 7.
   - Tonight Walter has slipped out of the nursery, barefoot, through a small door behind the cupboard
     into the Long Gallery. He is first met in Chapter 6.
   - The fire killed eleven. The public was told that the seven were alive but too ill to speak. Vane's
     death certificates were only for the files, and to convince Walter.
   - Ivy Pell, from Sheffield, was staying with her aunt on Mill Row and went to see the machines.
   - The padlock key hangs on Lavinia's gold chain, as painted in her portrait.
   - At midnight Lavinia finds the nursery empty and every bell rings. Walter is ahead, in the
     Library, with the other dark lantern.
   - Walter goes on from the Library into the Orangery. The bells stop. Chapter 6 starts from this.
   - Lavinia is deaf in her left ear (the ear trumpet), for Chapter 7.
   - 1965: Walter buys two tickets to Halifax and does not come. Edith waits on the quay until dark.
   - The special was due with the seven the night before and never came. Tonight Walter telephones Hollowmere,
     and eight policemen come in its eight seats. It reaches Crane Halt at 02.50.
   - The vault holds eight places. The eighth plate is for Edith, who believes it is a seat at the table.
4. **Keep a quiet House Five hook** (Edith writing to Mara from her cell). The Crane story is
   complete on its own, and the hook costs one line. It can be dropped later if House Five goes
   somewhere else.
