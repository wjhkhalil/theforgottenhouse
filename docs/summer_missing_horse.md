# Summer Event: The Sixteenth Horse (story outline)

Status: **five rooms agreed (2026-12-28). Story and all 68 picture prompts written** (`docs/summer_prompts.md`). **All 5 rooms are built and tested on a computer.** Still to do: test on a phone, make and upload the room packs, new app version.
Live Jun 15 to Aug 31, 2027, opening in three parts. First store card due about **Jun 1**.
5 rooms, 45 things to find (8, 9, 9, 9 and 10; keys that open something in the same room are counted).
House id (planned): `sixteenth_horse`, title `"Summer Special: The Sixteenth Horse"`.

## 1. The idea

Gullhaven, summer 1962. Every June, Finch's Fair sets up on the pier beside the Halcyon Hotel. Its pride is a carousel with
sixteen painted horses. On the first morning there are fifteen. Somebody has stolen the Admiral, the best horse of them all.

Rosa Finch, who owns the fair, asks the player to find him. All summer long, the Admiral stays one step ahead.

**The big question:** who steals a wooden horse, and why?

**Two surprises:** the thief is the person who asked you to find him. And the last line tells who has known since the first day.

## 2. The truth (the writer's secret)

- **Rosa Finch** is 68. Her father built the carousel in 1908. She was 14, and he let her paint one horse: the Admiral.
- In the spring she agreed to sell it. She was tired, and it seemed sensible. She signed, and was sorry before the ink was dry.
- The contract says **"sixteen horses, complete, by midnight on 31 August, or there is no sale."**
- She was too proud to say that she had changed her mind. So on the night of 14 June she undid four bolts and hid the Admiral.
- Everybody expected her to look for him, so she had to ask somebody. She did not expect the player to be any good.
- She moves him with the hotel's luggage trolley, always just before the player arrives:
  the fairground, then the tent, then the hotel, then under the pier, then the lighthouse.
- **Madame Zephyrine** is really **Beryl Tubbs**, who used to run the post office. The Admiral spent a month under her table. She told
  everybody the truth, as a fortune, and nobody believed her.
- **Dot Pell** is ten, and rings the bell at her grandfather's hotel. She writes down everything the guests do.
- **Mr Crisp** is the buyer's man. He counts the horses once a week, and every week he writes "Fifteen". He never says why he is smiling.
- **Mr Crisp has known since 15 June.** He sat down to have his fortune told, and his knee met a hoof. He rode the Admiral in 1922,
  when he was six. He may not tell a lie in a report, so he only ever wrote what he had counted.

**Theme:** you are allowed to change your mind, and you are allowed to say so.

**Tone:** bright, silly and warm, like a seaside postcard. A whodunnit with a wooden victim. No villain, no crime that hurts anybody,
no ghosts. Rosa's reason is a little sad for a moment, in room 5, and then there are fireworks.

## 3. Rules that keep it safe

- **It stands alone.** No spoilers for the main houses. It never mentions Greaves, the lake, Vane or Hollowmere.
- **It is a different lighthouse** from House Two: red and white stripes, by the sea, in the sun, and nobody was ever kept there.
- **The fortune teller is not a stereotype.** Beryl is a retired postmistress in a borrowed shawl. The game never uses the word "gypsy",
  and she does not have an accent, a curse or a secret power.
- **No live animals in the fair.** Wooden horses only. No circus, no cages and no goldfish in bags.
- **No gambling and no alcohol.** The stalls give prizes for skill. The drinks are lemonade and tea.
- **No swimming or diving in the pictures of the pier**, and no child near deep water alone.
- **Nobody goes to prison.** You cannot steal your own horse.

## 4. Three parts

The game cannot open rooms by date yet. That is new work (see section 7).

| Opens | Rooms | How the part ends |
|---|---|---|
| **Jun 15** | 1 The Fairground, 2 The Fortune Teller's Tent | The Admiral was under the table. He has gone, and he has checked in to the hotel. |
| **Jul 13** | 3 The Hotel Lobby, 4 The Pier at Low Tide | It was somebody who loves him. He has been rowed to the lighthouse. |
| **Aug 10** | 5 The Lighthouse Ball | The truth, at midnight. |

Each part has to feel finished, because the next one is four weeks away. The menu says when the next rooms open.

## 5. The five rooms

| # | Room | Light | Twist | Script |
|---|---|---|---|---|
| 1 | **The Fairground** | bright morning, flags | the carousel turns: the plate rides past behind a horse, so catch it | `carousel_ride.gd` (new) |
| 2 | **The Fortune Teller's Tent** | striped shade, a glowing ball | the crystal ball rolls to where you point, and shows what is hidden inside things | `xray_screen.gd` as a crystal ball |
| 3 | **The Hotel Lobby** | cool marble, sun at the door | tilt the great mirror: some things can be seen only in it. A safe with a code | `wall_mirror.gd` |
| 4 | **The Pier at Low Tide** | silver evening | the sea comes in and goes out: some things can be reached only at low water | `tide_shore.gd` (new) |
| 5 | **The Lighthouse Ball** | warm night, lanterns | the beam sweeps across the terrace, and at midnight there are fireworks | `sweeping_beam.gd` + new |

The twists of rooms 1 to 4 have not been in an event before. Room 5 uses the sweeping light, as the Greenhouse at Easter did, but at night.

### Room 1: The Fairground

**Intro:** *"There were sixteen horses on the carousel last night. This morning there are fifteen. One thing is riding round
behind the horses: catch it as it passes. Find the 8 hidden objects."*

| Object | Where | Clue |
|---|---|---|
| Four Brass Bolts | in a saucer, behind the carousel step | A thief would have dropped them. These have been wiped clean, and put in a saucer. |
| Carousel Plate | riding on the carousel | 'Finch & Daughter, 1908. Sixteen horses.' She was fourteen, and he put her on the plate. |
| Blue Plume | on the coconut stall, behind the middle coconut | It is off the Admiral's bridle. None of the others has a blue one. |
| Bag of Sugar Lumps | on the carousel floor, behind a gold pole | One is missing. Who gives sugar to a wooden horse? |
| Inspector's Card | on the coconut stall, behind a coconut | 'Mr E. Crisp. Horses counted: fifteen.' He has underlined it, quite cheerfully. |
| Trolley Wheel | in the grass, behind the ticket booth | Small, with a rubber tyre. The hotel has a luggage trolley that squeaks. |
| Sale Poster | rolled up, on the boards behind the basket of flags | 'Last summer! Carousel sold!' Somebody has scratched at one word until the paper tore. |
| Tent Token | drawer in the ticket booth (opens) | 'Madame Zephyrine sees all.' On the back, in pencil: 'Mind your knees.' |

**Letter, "Pinned to the Ticket Booth":**
> To whom it may concern,
> Somebody has taken the Admiral. He is four feet high, dapple grey, with a blue bridle and a kind face.
> I have been asked to find somebody to look for him, so I am asking. I dare say that you are busy. I should quite
> understand if you did not look very hard.
> *- Rosa Finch, Finch's Fair*

**Hook:** *There are wheel marks in the grass. They go all the way to the striped tent, and they do not come out again.*

### Room 2: The Fortune Teller's Tent

**Intro:** *"Madame Zephyrine has gone to lunch, and she has left her crystal ball. Point, and it rolls there and shows what is hidden
inside things. Find the 9 hidden objects."*

| Object | Where | Clue |
|---|---|---|
| Post Office Badge | inside the velvet cushion (ball) | 'B. Tubbs.' She was the postmistress for thirty years. That is how she knows everything. |
| Horseshoe Nail | inside the hem of the tablecloth (ball) | It has been painted gold. It is much too clean to be from a real horse. |
| Sawdust Sock | inside the footstool (ball) | It was tied round something, so that it would not knock on the floor. There are three more. |
| Tea Chest Key | inside the teapot (ball) | She says that the tea leaves tell her where it is. |
| Fortune Card | behind the lampshade | 'What you seek is under your nose.' Everybody laughed. It was under the table. |
| Bowler Hat | behind the chair | 'E. Crisp.' He came on the first day, sat down, stood up again very quickly, and forgot his hat. |
| Grey Paint Pot | on the carpet, behind the curtain | Dapple grey, and still wet. Whoever took the Admiral is looking after him. |
| Appointment List | tea chest (opens with its key) | '15 June, two o'clock: Mr Crisp. Left smiling.' |
| Hotel Label | the same chest | 'The Halcyon Hotel. Heavy. This way up.' There is a hoof mark on the corner. |

**Letter, "The Fortune":**
> Dear seeker,
> I told the mayor that there was a horse under my table, and he laughed. I told the vicar, and he laughed.
> I told a gentleman in a bowler hat, and he said, "How very interesting," and drank his tea.
> He is not here now. I had to have my table back. I shall tell you one thing more, and it is free:
> it is never a stranger who wipes the bolts.
> *- Madame Zephyrine (B. Tubbs, Post Office, retired)*

**Hook:** *At the Halcyon Hotel, a new guest has signed the register. Mr A. Horse, Room 16. He would like it known that he does not want breakfast.*

**On the menu until Jul 13:** *"The hotel opens its doors on 13 July."*

### Room 3: The Hotel Lobby

**Intro:** *"Mr A. Horse checked in last night, and nobody has seen him since. Some things can be seen only in the great mirror: tilt it to
look round. Find the 9 hidden objects, and open the hotel safe."*

**Safe code: 1908.** Prompt: *"The year on the plate. Finch & Daughter know it."*
- 1st hint: *"The carousel plate has the year on it. It is in your Journal, under The Fairground."*
- 2nd hint: *"Finch and Daughter built the carousel in 1908."*

| Object | Where | Clue |
|---|---|---|
| Room 16 Key | in the mirror | It has never been used. He sleeps standing up. |
| Dot's Notebook | in the mirror, on the floor | 'Room 16: no luggage, no shoes, no head in the wardrobe mirror. Four feet.' |
| Dust Sheet | in the mirror | There is a point at one end, where the ears went. |
| Trunk Key | in the mirror | It hangs on the hook for Room 16. |
| Squeaky Oil Can | behind the open front door | Somebody has oiled the luggage trolley. It has squeaked since 1951. |
| Breakfast Tray | at the foot of the stairs, behind the big post | 'Room 16: one carrot.' It was sent back with a thank-you note. |
| Blue Bridle | luggage trunk (opens with its key) | It has been mended, tonight, with very small stitches. You do not mend a thing that you have stolen. |
| Register Page | the same trunk | 'Mr A. Horse.' The 'H' has a loop in it. So has the 'H' on a poster that says 'Horses'. |
| Contract | hotel safe (code) | 'Sixteen horses, complete, by midnight on 31 August, or there is no sale.' |

**Letter, "From the Notebook of Dot Pell":**
> Things I know about Room 16.
> One. He is a horse. Two. Grandpa says that he paid in advance, so it is none of our business.
> Three. Every night somebody comes to say good night to him. I heard her through the door. She said that she was sorry,
> and that it was only until the end of August.
> I did not look. I am a professional.
> *- Dot Pell, Bells and Luggage*

**Hook:** *Room 16 is empty. The trolley is at the end of the pier, and the tide is going out.*

### Room 4: The Pier at Low Tide

**Intro:** *"The sea is coming in under the pier, and going out again. Some things lie on the sand: you can reach them only at low water. Find
the 9 hidden objects."*

| Object | Where | Clue |
|---|---|---|
| Carousel Pole | on the sand (tide) | Striped like a stick of rock. He was easier to lift without it. |
| Rope Fender | on the sand (tide) | Tied with a bow. Nobody at the harbour ties a bow. |
| Odd Glove | on the sand (tide) | A small one, with grey paint on the thumb. |
| Crate Key | on the sand (tide) | On a cork, so that it floats. She has thought of everything, except the tide. |
| Deckchair Ticket | in the slats of a deckchair | 'E. Crisp, all evening.' It faces the boats. He must have seen everything. |
| Stick of Rock | behind the pier post | It says 'Gullhaven' all the way through. One end has been offered to somebody with wooden teeth. |
| Voyage Tin | behind the lobster pots | 'For the voyage.' Six sugar lumps, in a row. |
| Boat Hire Slip | crate (opens with its key) | 'One rowing boat, one evening. One lady, one horse.' |
| Torn Photograph | the same crate | A girl of fourteen with paint on her nose, and her arms round a grey wooden horse. '1908.' |

**Letter, "In a Lemonade Bottle":**
> To the person who is following me,
> You are a great deal better at this than I had hoped.
> He is not lost. He is not hurt. Nobody has sold him, which is the point.
> There is a dance at the lighthouse on the last night of August. Come to it. I will tell you everything then, if I can find
> the words. I have had all summer to look for them.
> *- The thief*

**Hook:** *Across the bay, the lighthouse lamp comes on. For a moment, on the terrace, it lights up a shape under a white sheet.*

**On the menu until Aug 10:** *"The lighthouse ball is on 10 August."* (In the story it is the last night of August.)

### Room 5: The Lighthouse Ball

**Intro:** *"It is the last night of summer, and the sale is at midnight. Some things are too dark to make out: take them while the beam is on
them. Find the 10 hidden objects."*

| Object | Where | Clue |
|---|---|---|
| Finch's Spanner | in the dark (beam) | 'R. Finch.' It fits four brass bolts. |
| The Other Glove | in the dark (beam) | Grey paint on the thumb. It was in the pocket of her good coat. |
| Paintbox Key | in the dark (beam) | She has worn it round her neck since she was fourteen. |
| Dance Shoes | in the dark (beam) | There is sand in them. She has rowed here. |
| Lemonade Glass | on the wall, behind a lantern | Two straws. Beryl and Mr Pell have been talking about knees. |
| Dot's Bell | behind the band's drum | She will ring it at midnight. She has been practising since June. |
| Mr Crisp's Report | behind the back of the folding chair | Eleven weeks, eleven lines. 'Fifteen. Fifteen. Fifteen.' |
| Father's Brush | paintbox (opens with its key) | 'For Rosa. Paint one of them any way you like.' |
| Unsent Letter | the same paintbox | 'Dear Sirs, I have changed my mind.' It is dated the first of May. She was too proud to post it. |
| **The Admiral** | under the white sheet | Sixteen. |

The Admiral can be taken only when the other nine have been found.

**On-screen moment:** Dot rings midnight. The sheet slides off, and fireworks go up over the sea.

**Ending:** *"I stole him," says Rosa. "I could have said no. I stole my own horse instead." Mr Crisp looks at his watch. "One minute past
midnight," he says. "Fifteen horses counted. No sale, I am afraid." He does not look afraid at all.*

**Final letter, "One Year Later":**
> Dear friend,
> The carousel is turning again, with sixteen horses. Miss Finch has painted a new sign. It says "Not For Sale", in very large letters,
> and she reads it out to anybody who will stand still.
> I have left my old firm. I take the tickets now, and I count the horses every evening. It is a pleasure to get the right answer.
> You will wonder whether I ever suspected. On 15 June, I sat down in a tent to have my fortune told, and my knee met a hoof.
> I knew him at once. I was six when I rode him, in 1922, and he has not changed.
> I have never told a lie in a report. But nobody asked me where the sixteenth one was.
> *- Edwin Crisp, Tickets*

## 6. Clues that play fair

A player who pays attention can guess both surprises.

- **Rosa:** the clean bolts (1), "I should quite understand if you did not look very hard" (letter 1), the wet paint (2), "never a stranger" (letter 2),
  the mended bridle and the looped H (3), the girl with paint on her nose (4).
- **Mr Crisp:** the cheerful card (1), "Mind your knees" (1), the hat and "Left smiling" (2), the bowler hat in letter 2, the deckchair (4), the report (5).

## 7. What has to be built

- **Rooms that open by date (done):** an `"opens"` date for each room in `holiday_event.gd`. A room that is not open yet shows its date in the menu, and
  "Continue" waits for it. Tests for the day before, the day itself and the last day. The five earlier events must not change.
- **Event entry:** dates, rooms and menu text. **Main menu (done):** a new look (`"seaside"`): sun on the sea.
- **`carousel_ride.gd` (done):** fifteen horses go round, and the plate rides behind one of them.
- **`xray_screen.gd` (done):** it has settings for the crystal ball picture, its colour and its messages.
- **`wall_mirror.gd` (done):** no change needed. The mirror must come after the hidden objects in the scene.
- **`tide_shore.gd` (new, done):** the sea comes towards the player over flat sand. `tide_water.gd` could not do this: it fills a boat slip from below.
- **`sweeping_beam.gd`:** ready. **Midnight (`midnight_ball.gd`, new, done):** the Admiral waits for the other nine, as the gold egg does in `noon_light.gd`, then the sheet falls and
  the fireworks go up.
- **Phone:** two of the twists follow the finger (the ball, the mirror), so dragging the picture must still work. Test on a real phone.
- **Object ids:** some names are already used (`makers_plate`, `dance_card`, `trunk_key`, `spanner`, `hand_bell`), so every new object gets an id of its own.
- **Pictures, 68** (12, 13, 17, 12 and 14): 5 backgrounds, 45 objects, 12 for the 6 containers (closed and open), 1 carousel horse, 1 crystal ball,
  3 mirror views of the lobby, and 2 of the Admiral (under the sheet, and without it).
- **Sound (optional):** fairground organ, gulls, waves, a hotel bell and fireworks.
- **All five rooms go into the June app version,** so that no new version is needed in the middle of summer.

**Numbers to keep the same everywhere:** 16 horses, 15 on the carousel. Four bolts. 1908, 1922 and 1962. Rosa is 68, and was 14 in 1908. Mr Crisp was six in 1922.
Room 16. He counts once a week for eleven weeks. The sale ends at midnight on 31 August.

## 8. Difficulty

It rises from room 1 to room 5: the wait between hints is 25, 30, 35, 40 and 50 seconds, and the hint circle gets wider (140 to 190).
The safe gives its first help after 4 wrong codes, and the answer after 7, because its clue was found a month earlier.

## 9. Target dates

| By | What |
|---|---|
| Apr 16 | Pictures for rooms 1 and 2 (the Fairground first) |
| May 7 | Pictures for rooms 3, 4 and 5 |
| May 24 | All rooms built and tested, also on a phone |
| Jun 1 | First store card sent, room packs uploaded, app version sent for review |
| Jun 15 | Part 1 live |
| Jun 29 | Second card sent (Jul 13 to Aug 9) |
| Jul 27 | Third card sent (Aug 10 to Aug 31) |

## 10. Decisions

1. Five rooms, opening in three parts (the user, 2026-12-28).
2. The dates, the twists, the names and the ending are suggestions until the user has read this.
