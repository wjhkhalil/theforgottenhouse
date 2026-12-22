# House Four: Crane House — Story Outline (draft for review)

Status: **draft, not yet built.** Target: May 2027 major update. 8 chapters.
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
- Years ago the mill caught fire. **Lavinia Crane**, the family matriarch, had ordered the fire
  doors chained to stop pilfering. People died. **Seven workers survived** and could swear to the
  chains.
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
| 2 | **The Servants' Hall** | dim kitchen range | the list shows **silhouettes only**, no names: match an object to its shadow (`silhouette_list.gd`) |
| 3 | **The Nursery** | moonlight, music box | **wind-up toys** wander the floor carrying objects; wind a toy down to make it stop (`clockwork_toys.gd`) |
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
- **Opening:** Lavinia has kept her grown son's nursery exactly as it was, like a shrine.
- **Find:** Walter's childhood things, a toy mill, the mill manager's keys hidden in a toy box.
- **Reveal:** Walter was manager of the mill on the day it burned. He saw the chains, and has
  hidden what he knows in the one room his mother never touches.
- **Letter:** *"Under the Rocking Horse"*: Walter, as a grown man, writing to nobody: *"I told
  Mother about the doors. She said I was tired. She says I must rest. I have rested for six years."*

### Ch 4 — The Long Gallery
- **Find:** portraits of every Crane, one with its nameplate prised off, a newspaper cutting
  about the **Crane's Mill fire** pasted behind a frame.
- **Reveal:** the official story: *a tragic accident, no survivors from the east floor.*
  Toby: *"There were survivors. There were seven of us."*
- **Letter:** *"Behind the Frame"*: the inquest verdict, with Vane's signature as medical witness.

### Ch 5 — The Library
- **Find:** the household accounts in Lavinia's private cipher; once decoded, one payment
  every quarter to *"R.V., Hollowmere, for keeping"*, for six years.
- **Reveal:** the money behind Ward 7 came from this house.
- **Letter:** *"The Last Entry"*: in cipher, decoded on screen: *"R.V. arrested. E. to bring
  the seven here. Final arrangements."*

### Ch 6 — The Orangery
- **Find:** Edith's letters to Walter, hidden in a plant pot; a signet ring; Walter's
  medicine bottle (laudanum, from Vane's dispensary).
- **Reveal:** Edith wanted out and begged Walter to leave with her. Lavinia had kept her son
  drugged and quiet. *"I wish I had been born a Crane"*: if she had been, she would have been
  heard.
- **Letter:** *"Never Read"*: Edith's last letter to Walter: the eighth place on the special was hers. She
  was coming home with the seven because Lavinia promised her a place in the family at last.
- **Hook:** a hand on the orangery door. Walter Crane, sober, says: *"She's awake. Be quiet."*

### Ch 7 — Lavinia's Rooms
- **Opening:** Walter keeps watch while you search his mother's rooms. The only rule is don't wake her.
- **Find:** a telephone with the Hollowmere exchange number written beside it, the
  **chain key** from the mill doors kept in her jewel case, the key to the family vault.
- **Reveal:** the voice on the telephone was Lavinia. *"Is it done?"* meant: *are they on the train?*
- **Letter:** *"Is It Done?"*: a page from Lavinia's diary that night, calm and terrible.

### Ch 8 — The Crane Vault (finale)
- **Opening:** the family mausoleum is under the chapel lawn, and the dial lock was Walter's father's.
- **Find:** seven coffins with seven brass plates (the names from Ward Seven), all **empty**;
  the burial register; the original mill fire-door order in Lavinia's hand.
- **Ending:** with Walter as a witness, the police come for Lavinia. Toby reads the seven names
  aloud at the mill memorial, the right way this time.
- **Final letter:** *"Seven Plates"*, from Walter, to the seven: an apology that doesn't ask
  for forgiveness. Signed *"Walter Crane. The last one, I hope."*
- **Optional hook for House Five:** Edith, in her cell, asks for paper, and writes to Mara.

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
3. **Timeline:** the mill fire is in **1946**. The seven go into Ward 7 that same year, which is
   when the photo `crane_photograph.tres` (*"Robert and Edith Vane, 1946"*) was taken. House Three and
   House Four happen in **1952**, six years later. Edith's watch for *"25 years of faithful
   service"* means she started nursing around 1927, so Walter is an adult (about 50) and was
   the mill's manager, not a child.
4. **Keep a quiet House Five hook** (Edith writing to Mara from her cell). The Crane story is
   complete on its own, and the hook costs one line. It can be dropped later if House Five goes
   somewhere else.
